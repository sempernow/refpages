# `aws` v2 CLI

## Meta

```bash
aws configure list-profiles

# SSO AuthN 
aws sso login               # --profile sbx-dev
# Verify
aws sts get-caller-identity # --profile sbx-dev
```

The statement `aws sso login --profile sbx-dev` 
DOES NOT activate or assume any IAM role.
It only authenticates the IAM Identity Center session 
and caches an access token.

Set the default profile at `~/.aws/config` to a non-admin role.
All commands not containing `--profile ...` will run as the default profle.

```ini
[profile default]
sso_session = sso-01
sso_account_id = 472158500598
sso_role_name = PowerUserAccess
region = us-east-1
```

```bash
# Role Manager : Enable/Disable
aws iam put-account-properties --properties RoleManager/Enabled=true
aws iam put-account-properties --properties RoleManager/Enabled=false

# List all AWS Regions : https://docs.aws.amazon.com/global-infrastructure/latest/regions/aws-regions.html
aws ec2 describe-regions --query "Regions[].RegionName" --output yaml
```



## EKS

```bash
# Get kubeconfig
aws eks update-kubeconfig --region <region> --name <cluster-name> --dry-run

# List clusters
aws eks list-clusters --region <region>

# Describe cluster
aws eks describe-cluster --region <region> --name <cluster-name>

# Manage node groups
aws eks list-nodegroups --region <region> --cluster-name <cluster-name>

# Scale Node Group
aws eks update-nodegroup-config --region <region> --cluster-name <cluster-name> --nodegroup-name <nodegroup-name> --scaling-config minSize=2,maxSize=5,desiredSize=3 

# List Add-ons
aws eks list-addons --region <region> --cluster-name <cluster-name>

# Describe Add-ons
aws eks describe-addon-versions --kubernetes-version <version>

# List Access / IAM
aws eks list-access-entries --region <region> --cluster-name <cluster-name>

# List OIDC Provider 
aws eks describe-cluster --region <region> --name <cluster-name> --query
"cluster.identity.oidc.issuer" --output text
```

## KMS

Customer-Managed Keys ***accrue monthly costs***

```bash
# Create symmetric key
aws kms create-key --description "My secure master key" --key-usage ENCRYPT_DECRYPT --customer-master-key-spec SYMMETRIC_DEFAULT

# Create alias
aws kms create-alias --alias-name alias/my-app-key --target-key-id <key-id-or-arn>  

aws kms list-keys

aws  kms list-aliases

# Encrypt to binary blob
aws kms encrypt --key-id alias/my-app-key --plaintext fileb://plaintext.txt --output text --query CiphertextBlob > ciphertext.bin

# Encrypt to base64 (PEM)
aws kms encrypt \
  --key-id alias/my-app-key \
  --plaintext fileb://plaintext.txt \
  --query CiphertextBlob \
  --output text > ciphertext.pem

# Decrypt if binary blob
aws kms decrypt --ciphertext-blob fileb://ciphertext.bin --output text --query Plaintext | base64 --decode > decrypted.txt

# Decrypt if base64-encoded
aws kms decrypt \
  --ciphertext-blob fileb://<(base64 -d ciphertext.pem) \
  --query Plaintext \
  --output text | base64 -d

# Enable annual automatic rotation:
aws kms enable-key-rotation --key-id <key-id-or-arn>   

# Disable key rotation:
aws kms disable-key-rotation --key-id <key-id-or-arn>

```



---

<!-- 

… ⋮ ︙ • ● – — ™ ® © ± ° ¹ ² ³ ¼ ½ ¾ ÷ × ₽ € ¥ £ ¢ ¤ ♻ ⚐ ⚑ ✪ ❤  \ufe0f
☢ ☣ ☠ ¦ ¶ § † ‡ ß µ Ø ƒ Δ ☡ ☈ ☧ ☩ ✚ ☨ ☦ ☓ ♰ ♱ ✖  ☘  웃 𝐀𝐏𝐏 🡸 🡺 ➔
ℹ️ ⚠️ ✅ ⌛ 🚀 🚧 🛠️ 🔧 🔍 🧪 👈 ⚡ ❌ 💡 🔒 📊 📈 🧩 📦 🥇 ✨️ 🔚

# Markdown Cheatsheet

[Markdown Cheatsheet](https://github.com/adam-p/markdown-here/wiki/Markdown-Cheatsheet "Wiki @ GitHub")

# README HyperLink

README ([MD](__PATH__/README.md)|[HTML](__PATH__/README.html)) 

# Bookmark

- Target
<a name="foo"></a>

- Reference
[Foo](#foo)

-->
