# Github Test Client

```
SECRET="your-webhook-secret"
SIGNATURE="sha256=$(openssl dgst -sha256 -hmac "$SECRET" payload.json | sed 's/^.* //')"

curl -i -X POST "https://your-n8n-instance/webhook/github" \
  -H "Content-Type: application/json" \
  -H "X-GitHub-Event: push" \
  -H "X-GitHub-Delivery: $(uuidgen)" \
  -H "X-Hub-Signature-256: $SIGNATURE" \
  -H "User-Agent: GitHub-Hookshot/044aadd" \
  --data-binary @payload.json
  ```
