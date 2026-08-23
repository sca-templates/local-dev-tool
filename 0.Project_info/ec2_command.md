# 1. Crear la clave
KEY_ID=$(aws kms create-key \
  --description "vault-unseal-sca-dev" \
  --key-usage ENCRYPT_DECRYPT \
  --region us-east-1 \
  --profile terraform \
  --query KeyMetadata.KeyId \
  --output text)

# 2. Crear alias legible
aws kms create-alias \
  --alias-name alias/vault-unseal \
  --target-key-id "${KEY_ID}" \
  --region us-east-1 \
  --profile terraform

echo "Key ID: ${KEY_ID}"