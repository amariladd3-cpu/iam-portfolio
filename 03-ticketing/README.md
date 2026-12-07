# Project 3: IAM Access Request Ticketing (Jira Service Management)

## Goal

Practice handling identity and access requests the way an IAM or help desk team does: every request is logged, approved, acted on, verified, and closed with a written record.

## Tools

- Jira Service Management (Free plan)
- Space: IAM Access Requests (key: IAR)

## Workflow

Every ticket followed the same five steps:

1. **Request:** who needs what, and why
2. **Approval:** who approved it (or why it was denied)
3. **Action:** what was changed
4. **Verification:** how I confirmed the change worked
5. **Closure:** an internal note and a resolution, so there is an audit trail

## Tickets Completed (10)

| Ticket | Scenario |
|--------|----------|
| IAR-1 | New hire access (Sales) |
| IAR-2 | Contractor access extension, 90 days |
| IAR-3 | Department transfer, Finance to Sales |
| IAR-4 | Temporary server admin rights, 7 days |
| IAR-5 | Terminated employee (HR) |
| IAR-6 | Locked account |
| IAR-7 | Group membership request (denied, no change made) |
| IAR-8 | Shared mailbox access |
| IAR-9 | Read-only folder access with an end date |
| IAR-10 | Removal of temporary admin rights (follow-up to IAR-4) |

## Screenshots

**All 10 tickets, resolved:**

![Ticket list](ticket-list.png)

**One ticket in detail (request, internal note, resolution):**

![Ticket example](ticket-example.png)

## What This Shows

- Access is granted only with a documented approval.
- Requests can be denied, and the denial is documented too (IAR-7).
- Temporary access has an end date and a follow-up ticket to remove it (IAR-4 and IAR-10).
- Joiner, mover, and leaver requests match the PowerShell automation built in Project 2.

## Note on Scope

The tickets are simulated scenarios using the lab environment. The joiner, mover, and leaver actions were actually run in the Active Directory lab (see Project 2). The other tickets document the process and the decisions, not changes in a live production system.

## Business Impact

A consistent request, approval, and closure process creates an audit trail for every access change. That supports least privilege, makes access reviews faster, and helps meet compliance requirements.
