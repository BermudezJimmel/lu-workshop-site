#!/usr/bin/env bash
# ssm-deploy.sh   Env needed: TARGET (staging|prod), GITHUB_SHA, ARTIFACT_BUCKET. AWS credentials come from the OIDC step.
# Never print the account id or role ARN here: this repo is public, so the logs are public.
set -euo pipefail
: "${TARGET:?}" "${GITHUB_SHA:?}" "${ARTIFACT_BUCKET:?}"
KEY="$TARGET/$GITHUB_SHA.zip"

aws s3 cp site.zip "s3://$ARTIFACT_BUCKET/$KEY" --only-show-errors
echo "Uploaded $KEY"

printf '{"commands":["/usr/local/bin/lu-deploy %s"]}' "$KEY" > params.json
CMD_ID=$(aws ssm send-command \
  --document-name AWS-RunShellScript \
  --targets "Key=tag:Env,Values=$TARGET" \
  --parameters file://params.json \
  --comment "deploy $GITHUB_SHA" \
  --query Command.CommandId --output text)
echo "Command: $CMD_ID"
sleep 5
COUNT=$(aws ssm list-commands --command-id "$CMD_ID" --query 'Commands[0].TargetCount' --output text)
if [ "$COUNT" = "0" ]; then echo "No instance has tag Env=$TARGET"; exit 1; fi

# Wait up to about 3 minutes (36 x 5 s).
for i in $(seq 1 36); do
  STATUS=$(aws ssm list-command-invocations --command-id "$CMD_ID" --query 'CommandInvocations[].Status' --output text)
  echo "[$i] status: ${STATUS:-none yet}"
  if [ -z "$STATUS" ] || echo "$STATUS" | grep -qE 'Pending|InProgress|Delayed'; then sleep 5; continue; fi
  aws ssm list-command-invocations --command-id "$CMD_ID" --details \
    --query 'CommandInvocations[].CommandPlugins[].Output' --output text
  if [ -z "$(echo "$STATUS" | tr '\t' '\n' | grep -v '^Success$')" ]; then exit 0; fi
  echo "Deploy failed: $STATUS"; exit 1
done
echo "Timed out waiting for the instance. The deploy may still finish: check release.txt."; exit 1
