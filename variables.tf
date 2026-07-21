variable "name" {
  description = "Key name. Required value"
  type        = string
}

variable "key" {
  description = "Public key. Required value"
  type        = string
  default     = ""
}

variable "generate_key" {
  description = "In case you don't have a key, you can generate one."
  type        = bool
  default     = false
}

variable "private_key_algorithm" {
  description = "Key algorithm, defaults to RSA. However, ED25519 is supported too."
  type        = string
  default     = "RSA"

  validation {
    condition           = contains(["RSA", "ED25519"], var.private_key_algorithm)
    error_message       = "Expected values: RSA, ED25519."
  }
}

variable "private_key_bits" {
  description = "Size of the generated RSA key, in bits. Defaults to 4096."
  type        = number
  default     = 4096

  validation {
    condition           = contains([512, 1024, 2048, 4096], var.private_key_bits)
    error_message       = "Expected values: 512, 1024, 2048, 4096."
  }
}