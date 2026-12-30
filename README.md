# CoverOps read access for Google Cloud

A CoverOps Marketplace kit. The read-only access the CoverOps Platform uses on one Google Cloud project: the same roles its connect screen shows, as Terraform you can review. No key is created. CoverOps signs in through Workload Identity Federation, and the pool accepts one identity only. Terraform ≥ 1.6 or OpenTofu ≥ 1.6, Google provider 6.x or 7.x. Apache 2.0.

> Status: **v0.1.0, tested on 2026-12-30**: applied, re-planned with no changes and destroyed on a sandbox Google Cloud project, nothing left behind. The billing dataset option was not part of that run. Run `terraform plan` before you apply it to your project.

## What it creates

| Resource | Why | Cost |
|---|---|---|
| Service account `coverops-reader` | Who CoverOps acts as | Free |
| Viewer roles: Cloud Asset, Monitoring, Compute, and BigQuery Job User | Lists resources and use figures, and runs one query on your billing export | Free |
| Three Recommender viewer roles (`read_savings_advice`) | Reads Google's own savings advice | Free |
| Log view access to the admin audit log only (`read_change_history`) | Says who changed what. Application logs stay closed | Free |
| Workload identity pool and provider for CoverOps' identity | No key to store or lose | Free |

**Estimated monthly cost: ₹0** (estimate, at list prices). Queries on your billing export can cost a little beyond BigQuery's free tier.

## Use

```hcl
module "coverops_role" {
  source = "github.com/Cover-Ops/terraform-google-coverops-role?ref=v0.1.0"

  project_id       = "<project id>"
  coverops_issuer  = "<issuer URL from the connect screen>"
  coverops_subject = "<role ARN from the connect screen>"
}
```

Then paste the two outputs into CoverOps: Cloud, Connect account, Google Cloud. Full example: [`examples/basic`](examples/basic).

## Inputs

| Name | Description | Default |
|---|---|---|
| `project_id` | The project CoverOps may read | required |
| `coverops_issuer` | Issuer URL, from the connect screen | required |
| `coverops_subject` | Role ARN, from the connect screen | required |
| `read_savings_advice` | Read Google's savings recommendations | `true` |
| `read_change_history` | Read the admin audit log | `true` |
| `billing_dataset` | BigQuery dataset with your billing export | `""` |
| `service_account_id` | Service account name | `coverops-reader` |
| `pool_id` | Identity pool name | `coverops` |

## Good to know
- It gives no permission that changes anything. Approved fixes need a second service account, which the account's page in CoverOps sets up.
- Google keeps a deleted pool's name for 30 days. To create it again sooner, change `pool_id`.
- To end CoverOps' access, run `terraform destroy`.

## Support
Open an issue on GitHub. Want CoverOps engineers to apply it for you? See the setup service on marketplace.coverops.dev.

## Trademarks
Not affiliated with, endorsed by or sponsored by the owners of Google Cloud, Terraform, OpenTofu and GitHub. These names are used only to describe what the kit works with; any trademarks belong to their owners.
