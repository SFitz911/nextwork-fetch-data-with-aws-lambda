"""Assertions run against the mocked AWS account after `terraform apply` (see local-test.sh)."""
import json
import os

import boto3

EP = os.environ.get("AWS_ENDPOINT_URL")  # unset = real AWS
OUT = {k: v["value"] for k, v in json.load(open(os.environ["TF_OUTPUTS"])).items()}
ec2 = boto3.client("ec2", endpoint_url=EP)
s3 = boto3.client("s3", endpoint_url=EP)
iam = boto3.client("iam", endpoint_url=EP)
PASSED = []


def check(name, cond, detail=""):
    if not cond:
        raise SystemExit(f"FAIL: {name} {detail}")
    PASSED.append(name)
    print(f"PASS: {name}" + (f" ({detail})" if detail else ""))

lam = boto3.client("lambda", endpoint_url=EP)
fn = lam.get_function(FunctionName=OUT["function_name"])["Configuration"]
check("Lambda deployed with nodejs20.x runtime", fn["Runtime"] == "nodejs20.x" and fn["Handler"] == "index.handler")
pol = iam.get_role_policy(RoleName=OUT["role_name"], PolicyName="UserDataGetItemOnly")["PolicyDocument"]["Statement"][0]
check("inline policy: only dynamodb:GetItem on the UserData table", pol["Action"] == ["dynamodb:GetItem"] and pol["Resource"] == OUT["table_arn"])
import subprocess
r = subprocess.run(["node", "lambda/test.mjs"], capture_output=True, text=True, env={**os.environ, **({"AWS_ENDPOINT_URL": EP} if EP else {})})
print(r.stdout.strip()); print(r.stderr.strip()[-500:])
check("Node.js handler tests pass against the mocked DynamoDB", r.returncode == 0)

print(f"ALL {len(PASSED)} CHECKS PASSED")
