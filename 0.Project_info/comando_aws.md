# Crear la clave KMS (ejecutar UNA sola vez, antes del primer deploy)
aws kms create-key \
  --description "vault-unseal-${TF_PROJECT}-${VAULT_ENV}" \
  --key-usage ENCRYPT_DECRYPT \
  --origin AWS_KMS \
  --region us-east-1 \
  --output json \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['KeyMetadata']['KeyId'])"

# Luego crear un alias legible:
aws kms create-alias \
  --alias-name "alias/vault-unseal" \
  --target-key-id "<KEY_ID_del_comando_anterior>" \
  --region us-east-1