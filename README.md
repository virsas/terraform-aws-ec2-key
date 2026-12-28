# Terraform AWS EC2 Key Module

A Terraform module for managing [Amazon EC2 key pairs](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-key-pairs.html). The module either imports a public key you already own or generates a brand new key pair locally with the `tls` provider and registers its public half with EC2.

## Features

- **Key Pair Import**: Registers an existing OpenSSH public key with EC2 under a chosen key name.
- **Key Pair Generation**: Optionally generates a new private key locally and uploads the derived public key, so no key material has to be prepared beforehand.
- **Algorithm Choice**: Supports `RSA` and `ED25519` private keys, validated at plan time.
- **Configurable Key Size**: Sets the RSA key size to `512`, `1024`, `2048` or `4096` bits, defaulting to `4096`.
- **Full Key Material Outputs**: Exposes the private key in OpenSSH and PEM form, the matching public keys, and the MD5 and SHA256 fingerprints.

---

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0 |

## Providers

| Name | Version | Notes |
|------|---------|-------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.0, < 7.0 | Creates the EC2 key pair. |
| <a name="provider_tls"></a> [tls](#provider\_tls) | n/a | Generates the private key when `generate_key` is `true`. |

> [!NOTE]
> The module uses `tls_private_key` but `versions.tf` only declares the `aws` provider. Terraform resolves `hashicorp/tls` implicitly, so the version is unconstrained. Pin it in the calling configuration if you need a reproducible version.

---

## Usage Examples

### Basic Example

Register a public key you already have with EC2:

```hcl
module "ec2_key" {
  source = "git::https://github.com/virsas/terraform-aws-ec2-key.git?ref=v3.0"

  name = "vss-application"
  key  = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQ... stefan@example.com"
}
```

### Advanced Example (Generated RSA Key)

Let the module generate a 4096 bit RSA key pair and register the public half. The `key` variable is ignored in this mode:

```hcl
module "ec2_key_generated" {
  source = "git::https://github.com/virsas/terraform-aws-ec2-key.git?ref=v3.0"

  name                  = "vss-application-generated"
  generate_key          = true
  private_key_algorithm = "RSA"
  private_key_bits      = 4096
}

output "private_key" {
  value     = module.ec2_key_generated.private_key_openssh
  sensitive = true
}
```

### ED25519 Example

Generate an ED25519 key pair instead. The `private_key_bits` variable is only used by the RSA algorithm and is ignored here:

```hcl
module "ec2_key_ed25519" {
  source = "git::https://github.com/virsas/terraform-aws-ec2-key.git?ref=v3.0"

  name                  = "vss-application-ed25519"
  generate_key          = true
  private_key_algorithm = "ED25519"
}
```

---

## Resources

| Name | Type |
|------|------|
| [aws_key_pair.vss](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/key_pair) | resource |
| [tls_private_key.vss](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_name"></a> [name](#input\_name) | Name of the EC2 key pair. Must be unique within the AWS account and region. | `string` | n/a | yes |
| <a name="input_key"></a> [key](#input\_key) | OpenSSH formatted public key to register. Required unless `generate_key` is `true`, in which case it is ignored. | `string` | `""` | no |
| <a name="input_generate_key"></a> [generate\_key](#input\_generate\_key) | Generate a new private key locally instead of supplying an existing public key. | `bool` | `false` | no |
| <a name="input_private_key_algorithm"></a> [private\_key\_algorithm](#input\_private\_key\_algorithm) | Algorithm of the generated private key. Allowed values are `RSA` and `ED25519`. | `string` | `"RSA"` | no |
| <a name="input_private_key_bits"></a> [private\_key\_bits](#input\_private\_key\_bits) | Size of the generated RSA key in bits. Allowed values are `512`, `1024`, `2048` and `4096`. | `number` | `4096` | no |

---

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_id"></a> [id](#output\_id) | The ID of the EC2 key pair. |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the EC2 key pair. |
| <a name="output_name"></a> [name](#output\_name) | The name of the EC2 key pair. |
| <a name="output_type"></a> [type](#output\_type) | The type of the EC2 key pair, either `rsa` or `ed25519`. |
| <a name="output_fingerprint"></a> [fingerprint](#output\_fingerprint) | The fingerprint of the public key as reported by EC2. |
| <a name="output_private_key_id"></a> [private\_key\_id](#output\_private\_key\_id) | The ID of the generated `tls_private_key`, or an empty string when `generate_key` is `false`. |
| <a name="output_private_key_openssh"></a> [private\_key\_openssh](#output\_private\_key\_openssh) | The generated private key in OpenSSH format. Marked `sensitive`, so it is redacted from plan and apply output. |
| <a name="output_private_key_pub_openssh"></a> [private\_key\_pub\_openssh](#output\_private\_key\_pub\_openssh) | The generated public key in OpenSSH format. |
| <a name="output_private_key_pem"></a> [private\_key\_pem](#output\_private\_key\_pem) | The generated private key in PEM (RFC 1421) format. Marked `sensitive`, so it is redacted from plan and apply output. |
| <a name="output_private_key_pub_pem"></a> [private\_key\_pub\_pem](#output\_private\_key\_pub\_pem) | The generated public key in PEM (RFC 1421) format. |
| <a name="output_private_key_pub_fingerprint_md5"></a> [private\_key\_pub\_fingerprint\_md5](#output\_private\_key\_pub\_fingerprint\_md5) | The MD5 fingerprint of the generated public key. |
| <a name="output_private_key_pub_fingerprint_sha256"></a> [private\_key\_pub\_fingerprint\_sha256](#output\_private\_key\_pub\_fingerprint\_sha256) | The SHA256 fingerprint of the generated public key. |

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
