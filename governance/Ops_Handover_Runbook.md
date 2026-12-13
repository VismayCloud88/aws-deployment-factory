# Operations Handover & Knowledge Transfer (KT) Runbook

## 1. Environment Summary
- **Customer / Workload:** Enterprise 3-Tier Application (`acme-corp` Production)
- **Cloud Region & Network:** `ap-south-1`, VPC `10.20.0.0/16` (Public ALB, Private App, Isolated Private DB subnets)
- **Compute Tier:** Ubuntu 22.04 Middleware (Port 8080) + Windows Server 2022 Enterprise/ERP App Node
- **Data & Secrets:** Multi-AZ Encrypted RDS PostgreSQL 15; credentials managed via AWS Secrets Manager (`acme-corp/prod/rds-credentials`)

## 2. Access & Patch Governance
- **Server Access:** Keyless access via AWS Systems Manager (SSM) Session Manager; zero public SSH/RDP ingress.
- **Patching:** Linux (`apt` safe upgrade) and Windows (`CriticalUpdates` / `SecurityUpdates`) via Ansible / SSM Patch Manager during Sunday 02:00–04:00 IST maintenance windows.

## 3. Backup, DR & Recovery Targets
- **Backup Policy:** AWS Backup (`acme-corp-daily-backup-plan`) runs daily at 02:00 UTC with 30-day retention for resources tagged `BackupTier=Gold`.
- **Failover / Recovery:** RDS Multi-AZ handles automatic AZ failover (~60–120 seconds). Point-in-time recovery (PITR) is available within the 7-day automated backup window.

## 4. Monitoring, Escalation & Hypercare
- **Alerting:** CloudWatch Alarm (`acme-corp-alb-5xx-high`) publishes to SNS topic `acme-corp-ops-escalation-topic`.
- **Hypercare Window:** 14 calendar days post-go-live with shared Sev-1/Sev-2 ownership between Infrastructure Deployment and Cloud Operations prior to formal BAU sign-off.
