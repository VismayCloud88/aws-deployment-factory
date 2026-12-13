#!/usr/bin/env python3
"""Automated Operational Readiness Review (ORR) Validator for AWS Customer Deployments."""

import argparse
import sys
import boto3
from botocore.exceptions import ClientError


def check_security_groups(ec2, vpc_id):
    failures = []
    sgs = ec2.describe_security_groups(
        Filters=[{"Name": "vpc-id", "Values": [vpc_id]}]
    )["SecurityGroups"]

    for sg in sgs:
        for perm in sg.get("IpPermissions", []):
            from_port = perm.get("FromPort")
            to_port = perm.get("ToPort")
            if from_port is not None and any(p in range(from_port, to_port + 1) for p in (22, 3389)):
                for ip_range in perm.get("IpRanges", []):
                    if ip_range.get("CidrIp") == "0.0.0.0/0":
                        failures.append(
                            f"CRITICAL [Network]: SG {sg['GroupId']} ({sg.get('GroupName')}) exposes management port to 0.0.0.0/0."
                        )
    return failures


def check_rds_compliance(rds, db_identifier):
    failures = []
    dbs = rds.describe_db_instances(DBInstanceIdentifier=db_identifier)["DBInstances"]
    db = dbs[0]

    if not db.get("MultiAZ"):
        failures.append(f"HIGH [DR]: RDS '{db_identifier}' does not have Multi-AZ enabled.")
    if not db.get("StorageEncrypted"):
        failures.append(f"CRITICAL [Security]: RDS '{db_identifier}' storage encryption is disabled.")
    if db.get("PubliclyAccessible"):
        failures.append(f"CRITICAL [Network]: RDS '{db_identifier}' is publicly accessible.")
    return failures


def check_backup_plan(backup, plan_name):
    failures = []
    plans = [p["BackupPlanName"] for p in backup.list_backup_plans()["BackupPlansList"]]
    if plan_name not in plans:
        failures.append(f"HIGH [Backup]: Expected AWS Backup plan '{plan_name}' not found.")
    return failures


def main():
    parser = argparse.ArgumentParser(description="Validate AWS deployment against ORR governance baseline.")
    parser.add_argument("--vpc-id", required=True, help="Target VPC ID")
    parser.add_argument("--db-id", required=True, help="Target RDS DB instance identifier")
    parser.add_argument("--backup-plan", required=True, help="Expected AWS Backup plan name")
    parser.add_argument("--region", default="ap-south-1", help="AWS Region (default: ap-south-1)")
    args = parser.parse_args()

    try:
        ec2 = boto3.client("ec2", region_name=args.region)
        rds = boto3.client("rds", region_name=args.region)
        backup = boto3.client("backup", region_name=args.region)

        failures = []
        failures.extend(check_security_groups(ec2, args.vpc_id))
        failures.extend(check_rds_compliance(rds, args.db_id))
        failures.extend(check_backup_plan(backup, args.backup_plan))
    except ClientError as exc:
        print(f"AWS API ERROR: {exc}")
        sys.exit(2)

    if failures:
        print("ORR VALIDATION FAILED:")
        for item in failures:
            print(f"  - {item}")
        sys.exit(1)

    print("ORR VALIDATION PASSED: All network, encryption, Multi-AZ, and backup gates succeeded.")


if __name__ == "__main__":
    main()
