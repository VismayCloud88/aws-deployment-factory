# Operational Readiness Review (ORR) Sign-Off Checklist

- [ ] **Network & Hybrid:** VPC subnets, route tables, NAT/VPN connectivity, DNS zones, and Security Group/NACL rules verified.
- [ ] **Identity & Security:** Least-privilege IAM roles applied; zero `0.0.0.0/0` SSH (22) or RDP (3389) ingress; secrets stored in AWS Secrets Manager.
- [ ] **OS & Middleware (Linux/Windows):** Baseline hardening, patches, and required middleware/app services verified.
- [ ] **Data, Backup & DR:** RDS Multi-AZ/encryption enabled; AWS Backup policy active; RPO/RTO recovery steps tested.
- [ ] **Observability & Handover:** CloudWatch alarms/dashboards active; Ops/escalation runbook reviewed; KT completed for BAU support.
