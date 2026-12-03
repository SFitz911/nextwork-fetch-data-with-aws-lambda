#!/usr/bin/env bash
# Real-AWS evidence: invoke the deployed Lambda exactly like the guide's console test event.
set -u
FN=$(jq -r .function_name.value $TF_OUTPUTS)
aws dynamodb put-item --table-name UserData --item '{"userId":{"S":"1"},"name":{"S":"Test User"},"email":{"S":"test@example.com"}}'
for ev in '{"userId":"1"}' '{"userId":"2"}'; do
  echo "\$ aws lambda invoke --function-name $FN --payload '$ev'"
  aws lambda invoke --function-name $FN --cli-binary-format raw-in-base64-out --payload "$ev" /tmp/lam-out.json --query StatusCode --output text
  echo "response: $(cat /tmp/lam-out.json)"
done
