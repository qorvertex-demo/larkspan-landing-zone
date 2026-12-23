> **Part of the [QorVertex live demo](https://qorvertex.com).** A small sample application that shows one part of Larkspan Outfitters, a fictional retailer whose repositories span two generations of technology, coupled through shared databases, message queues and API contracts. It is intentionally minimal and not production code.

# landing-zone

> **Larkspan Outfitters is a fictional company.** This repository is sample code
> written for the QorVertex demo; the business, its people and its data are invented.

The bottom layer of Larkspan's AWS estate, owned by the cloud team: the
organization, its accounts and the guardrails every account inherits. Nothing
here knows about any application.

| directory | what | its state |
|---|---|---|
| `organization/` | AWS Organizations, the Infrastructure / Workloads / Security OUs, the network, platform, production and security accounts, service control policies | `landing-zone/organization.tfstate` |
| `identity/` | IAM Identity Center: which group administers which account (reads `organization`'s state) | `landing-zone/identity.tfstate` |

The layers above read `organization`'s outputs through `terraform_remote_state`:

```
landing-zone ─▶ network ─▶ platform ─▶ platform-infra ─▶ the services (platform-deploy)
```

## Not applied

`terraform validate` passes in each directory (`scripts/validate.sh`); nothing
has ever been applied. The account id 111111111111 is a placeholder.

## License

MIT
