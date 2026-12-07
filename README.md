# IAM Portfolio

Hands-on identity and access management (IAM) projects built in a home lab, documented so anyone can see what I built, how I tested it, and why it matters.

**Target role:** Remote IAM / Identity Access Management Analyst (contract and contract-to-hire)
**Certification in progress:** Microsoft SC-300 (Identity and Access Administrator)

## Projects

| # | Project | Status |
|---|---------|--------|
| 1 | [Hybrid identity: on-prem Active Directory synced to Microsoft Entra ID](01-hybrid-identity/) | Complete |
| 2 | [Joiner / mover / leaver automation with PowerShell](02-ad-automation/) | Complete |
| 3 | [IAM access request ticketing in Jira Service Management](03-ticketing/) | Complete |
| 4 | [Role-based access control (RBAC) and separation of duties](04-rbac/) | Complete |
| 5 | [Access review / recertification](05-access-review/) | Complete |
| 6 | [SSO, MFA, and Conditional Access](06-sso-mfa/) | Complete |
| 7 | [Privileged access management](07-privileged-access/) | Complete |
| 8 | [Application access: app registrations, enterprise apps, and consent](08-application-access/) | Complete |

## Skills Demonstrated

- Active Directory: users, OUs, security groups, account lifecycle
- Microsoft Entra ID: Cloud Sync, provisioning agent, sync scope
- PowerShell automation for joiner, mover, and leaver processes
- Access request handling in Jira Service Management: request, approval, action, verification, closure
- Least privilege, audit trails, and documented approvals

## Lab Environment

- Windows Server running Active Directory (domain: corp.local) on AWS EC2
- Microsoft Entra ID tenant
- Jira Service Management (free plan)

## About

I'm building this portfolio to move into an IAM role. Each project folder has its own README with the goal, steps, results, and business impact.
