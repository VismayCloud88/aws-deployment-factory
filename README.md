# Enterprise AWS Customer Deployment Factory

Standardized, governed Infrastructure-as-Code and Operational Readiness framework for onboarding enterprise customer environments onto AWS.

## Architecture & Lifecycle Gates
1. **Networking (`terraform/modules/networking`):** Multi-AZ VPC (`10.20.0.0/16`), Public ALB subnets, Private App & DB subnets, NAT Gateway, tiered Security Groups, and Route 53 Private Hosted Zone.
2. **Compute & IAM (`terraform/modules/compute`):** Public ALB, Ubuntu 22.04 middleware tier, Windows Server 2022 enterprise/ERP tier, and keyless AWS Systems Manager (SSM) IAM Instance Profiles.
3. **Data, Secrets & DR (`terraform/modules/data-dr`):** Multi-AZ encrypted RDS PostgreSQL 15, auto-generated credentials in AWS Secrets Manager, and tag-driven AWS Backup policies (`BackupTier=Gold`).
4. **Observability (`terraform/modules/observability`):** CloudWatch 5XX error alarms wired to SNS escalation topics.
5. **OS Configuration (`ansible/`):** Idempotent Ansible playbooks for Linux hardening/middleware and Windows IIS/firewall/patching baselines.
6. **Automated Validation & Handover (`validation/` & `governance/`):** Python (`boto3`) Operational Readiness Review (ORR) compliance validator, ORR sign-off checklist, and Operations KT Runbook.
