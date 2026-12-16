variable "cognitive_account_connection_account_keys" {
  description = <<EOT
Map of cognitive_account_connection_account_keys, attributes below
Required:
    - account_key (or both of the two fields below)
    - account_key_key_vault_id (with account_key_key_vault_secret_name, reads account_key from Key Vault instead)
    - account_key_key_vault_secret_name (with account_key_key_vault_id, reads account_key from Key Vault instead)
    - category
    - cognitive_account_id
    - metadata
    - name
    - target
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    account_key                       = optional(string)
    account_key_key_vault_id          = optional(string)
    account_key_key_vault_secret_name = optional(string)
    category                          = string
    cognitive_account_id              = string
    metadata                          = map(string)
    name                              = string
    target                            = string
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_account_keys : (
        v.account_key != null || (v.account_key_key_vault_id != null && v.account_key_key_vault_secret_name != null)
      )
    ])
    error_message = "must set account_key, or both account_key_key_vault_id and account_key_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_account_keys : (
        (v.account_key_key_vault_id == null) == (v.account_key_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both account_key_key_vault_id and account_key_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_account_keys : (
        can(regex("^[a-zA-Z0-9][a-zA-Z0-9_-]{2,32}$", v.name))
      )
    ])
    error_message = "`name` must be between 3 and 33 characters long, start with an alphanumeric character, and contain only alphanumeric characters, dashes(-) or underscores(_)."
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_account_keys : (
        v.account_key == null || (length(v.account_key) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_account_keys : (
        contains(["AzureStorageAccount"], v.category)
      )
    ])
    error_message = "must be one of: \"AzureStorageAccount\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_connection_account_keys : (
        length(v.target) > 0
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

