# GitHub Actions → n8n Failure Diagnosis

## Purpose

This integration sends GitHub Actions workflow completion events directly to the n8n webhook. n8n filters for failed runs, retrieves the failed job and logs, redacts likely secrets, asks an AI model to diagnose the root cause, and then follows the configured notification/remediation branches.

There is no callback URL or callback job in `.github/workflows/deploy.yml`.

## GitHub repository webhook

Configure the repository webhook with:
- Content type: `application/json`.
- Event selection: **Let me select individual events**.
- Enable: **Workflow runs**.
- The configured Payload URL must be the n8n production webhook URL ending in `/webhook/github-deploy-failed`.
- Keep the webhook secret configured if the n8n endpoint validates signatures.

The repository may continue to send other events such as Check runs or Check suites. The current n8n failure filter is designed for `workflow_run`, not `check_run` or `check_suite`.

## Event contract expected by n8n

The current `Is Failed Run?` IF node expects both conditions:

```text
body.action == "completed"
body.workflow_run.conclusion == "failure"
```

Useful fields in a `workflow_run` payload include:

- `body.workflow_run.id` — run ID used to retrieve jobs.
- `body.workflow_run.name` — workflow name.
- `body.workflow_run.head_branch` — branch.
- `body.workflow_run.head_sha` — commit SHA.
- `body.workflow_run.run_attempt` — attempt number.
- `body.workflow_run.html_url` — run URL.
- `body.repository.owner.login` and `body.repository.name` — repository identity.

Expected routing:
- Completed + success → n8n False output.
- Completed + failure → n8n True output.
- Requested/in-progress or other event types → do not enter failure diagnosis.

A successful `check_suite` or `check_run` event is not a failed workflow-run event and should not be treated as one.

## Current n8n failure path

The exported workflow is organized as:

1. GitHub Webhook
2. Is Failed Run?
3. Extract Run Info
4. Get Run Jobs
5. Find Failed Job
6. Get Job Logs
7. Redact and Trim Log
8. AI Agent - Diagnose
9. Parse AI Output
10. Slack - Failure Alert
11. Safe to Re-run? — permits only the configured transient-failure retry criteria.
12. Needs File Fix? — may generate a narrowly scoped draft PR when the diagnosis meets the configured checks.
13. Draft PR and Slack notification branches.

The GitHub API credential, Anthropic credential, and Slack destination must be configured in n8n. Credential IDs in an exported workflow are instance-specific and are not portable secrets.

## Safe test procedure

The workflow in this repository validates Terraform only. It does not run `plan`, `apply`, or `destroy`.

1. Use a non-production branch such as `test/terraform-failure`.
2. Confirm the GitHub Actions workflow is present on that branch.
3. Add a deliberately invalid Terraform reference only to the test branch, for example in `terraform/environments/dev/zz_failure_test.tf`:

   ```hcl
   output "failure_test" {
     value = var.__intentional_failure_test
   }
   ```

   This is syntactically valid HCL but references an undeclared input variable, so `terraform validate` should fail.

4. Commit the file to `test/terraform-failure`. The `push` trigger includes `test/**`, so the validation workflow runs without opening a PR to `main`.
5. Confirm GitHub Actions concludes with `failure` and the repository webhook delivers a `workflow_run` event with `action: completed` and `workflow_run.conclusion: failure`.
6. Confirm n8n takes the True output and can retrieve the failed job and logs.
7. Review any AI-generated draft PR manually. Do not merge it automatically.

After the test, remove the intentional failure file from the test branch in a separate commit. Never merge the intentional failure into `main`.

## Operational cautions

- A webhook delivery proves event transport only; it does not prove that downstream GitHub API, AI, or Slack nodes work.
- A failure in a Terraform validation test should not run infrastructure changes.
- Keep GitHub credentials least-privileged. The n8n workflow needs read access to workflow runs/jobs/logs; write permissions are needed only for explicitly enabled rerun or draft-PR actions.
- Keep secret redaction enabled before sending logs to an AI model. Redaction patterns are best-effort and do not replace careful log handling.
- Verify that n8n is using its production webhook URL and that the workflow is active before expecting automatic event processing.
