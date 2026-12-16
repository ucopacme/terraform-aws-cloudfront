variable "s3_bucket_name" {
  description = "The name of the S3 bucket (optional if using ALB as origin)"
  type        = string
  default     = "" # Default to empty if not provided
}

variable "s3_bucket_versioning" {
  type        = string
  default     = "Disabled"
}

variable "cloudfront_function_arns" {
  description = "List of CloudFront Function ARNs to associate"
  type        = list(string)
  default     = []
}

variable "lambda_function_arns" {
  description = "List of Lambda@Edge ARNs to associate"
  type        = list(string)
  default     = []
}

variable "minimum_protocol_version" {
  description = "TLS for CloudFront"
  type        = string
  default     = "TLSv1.2_2025"
}

variable "acm_certificate_arn" {
  description = "The ARN of the custom SSL/TLS certificate for CloudFront"
  type        = string
  default     = ""
}

variable "allowed_methods" {
  description = "Allowed HTTP methods for CloudFront"
  type        = list(string)
  default     = ["GET", "HEAD"]
}

variable "compress" {
  description = "Enable or disable compress"
  type        = bool
  default     = true
}

variable "alternate_domain_names" {
  description = "List of alternate domain names (CNAMEs)"
  type        = list(string)
  default     = []
}

variable "cache_policy_type" {
  type    = string
  default = "cache-optimized" # Options can be "cache-optimized" or "caching-disabled"
}

variable "cached_methods" {
  description = "Cached HTTP methods for CloudFront"
  type        = list(string)
  default     = ["GET", "HEAD"]
}

variable "origin_id" {
  description = "The origin ID string used within the CloudFront distribution (for alb and vpc origin types)"
  type        = string
  default     = ""
}

variable "origin_domain_name" {
  description = "The domain name of the origin (ALB/NLB DNS name, used for alb and vpc origin types)"
  type        = string
  default     = ""
}

variable "origin_response_completion_timeout" {
  description = "Time (in seconds) that a request from CloudFront to the origin can stay open and wait for a response"
  type        = number
  default     = null
}

variable "alb_origin_read_timeout" {
  description = "Origin response (read) timeout in seconds for the ALB origin. Values above 60 require an account quota increase."
  type        = number
  default     = 30

  validation {
    condition     = var.alb_origin_read_timeout >= 1
    error_message = "alb_origin_read_timeout must be at least 1 second."
  }
}

variable "alb_origin_keepalive_timeout" {
  description = "Origin keep-alive timeout in seconds for the ALB origin. Values above 60 require an account quota increase."
  type        = number
  default     = 5

  validation {
    condition     = var.alb_origin_keepalive_timeout >= 1
    error_message = "alb_origin_keepalive_timeout must be at least 1 second."
  }
}

variable "alb_origin_connection_attempts" {
  description = "Number of times CloudFront attempts to connect to, and get a response from, the ALB origin (1-3)"
  type        = number
  default     = 3

  validation {
    condition     = var.alb_origin_connection_attempts >= 1 && var.alb_origin_connection_attempts <= 3
    error_message = "alb_origin_connection_attempts must be 1, 2, or 3."
  }
}

variable "alb_origin_protocol_policy" {
  description = "The origin protocol policy for the ALB"
  type        = string
  default     = "http-only"
  // should be match viewer or https-only but was hardcoded to http-only, so in case
  // backwards compatibility is needed, to keep the setting as is for older deploys
  // set default and this if not set to http-only, but have been setting https-only
  // in ucop cf+alb deploys recently
}

variable "origin_type" {
  description = "The type of the origin (s3, alb, or vpc)"
  type        = string
  default     = "s3"

  validation {
    condition     = contains(["s3", "alb", "vpc"], var.origin_type)
    error_message = "origin_type must be one of: s3, alb, vpc"
  }
}

variable "price_class" {
  description = "Price class for this distribution"
  type        = string
  default     = "PriceClass_100"
}

variable "default_root_object" {
  description = "The default root object for CloudFront"
  type        = string
  default     = "index.html"
}

variable "geo_restrictions_whitelist" {
  description = "List of country codes to whitelist"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "error_pages" {
  description = "Map of error codes to custom error response settings"
  type = map(object({
    response_page_path    = string
    response_code         = number
    error_caching_min_ttl = number
  }))
  default = null
}

variable "create_s3_bucket" {
  description = "Set to true to create a new S3 bucket, false to use existing"
  type        = bool
  default     = true
}

variable "existing_s3_bucket_name" {
  description = "The name of an existing S3 bucket to use as the CloudFront origin"
  type        = string
  default     = ""
}


variable "enable_csp" {
  description = "Enable Content Security Policy via CloudFront Response Headers Policy"
  type        = bool
  default     = false
}

variable "csp_policy" {
  description = "Content Security Policy string"
  type        = string
  default     = "default-src 'self';"
}

variable "origin_request_policy_id" {
  description = "Existing CloudFront Origin Request Policy ID"
  type        = string
  default     = null
}

variable "response_headers_policy_id" {
  description = "Existing CloudFront Response Headers Policy ID"
  type        = string
  default     = null
}


variable "cloudfront_comment" {
  description = "Comment/description for the CloudFront distribution"
  type        = string
  default     = "Managed by Terraform"
}

variable "additional_origins" {
  description = "List of additional custom origins (e.g., API Gateway)"
  type = list(object({
    domain_name         = string
    origin_id           = string
    origin_path         = optional(string, "")
    origin_read_timeout = optional(number, 60)
  }))
  default = []
}

variable "ordered_cache_behaviors" {
  description = "List of ordered cache behaviors for additional origins"
  type = list(object({
    path_pattern             = string
    target_origin_id         = string
    allowed_methods          = list(string)
    cached_methods           = optional(list(string), ["GET", "HEAD"])
    viewer_protocol_policy   = optional(string, "redirect-to-https")
    cache_policy_type        = optional(string, "caching-disabled")
    origin_request_policy_id = optional(string, null)
    cloudfront_function_arns = optional(list(string), [])
    lambda_function_arns     = optional(list(string), [])
    lambda_include_body      = optional(bool, "false")
  }))
  default = []
}

variable "web_acl_id" {
  description = "WAF Web ACL ARN to associate with the CloudFront distribution"
  type        = string
  default     = null
}

variable "custom_headers" {
  description = "List of custom headers"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "vpc_origin_name" {
  description = "Name for the CloudFront VPC origin endpoint configuration (required when origin_type is vpc)"
  type        = string
  default     = ""
}

variable "vpc_origin_arn" {
  description = "ARN of the ALB/NLB to use as a VPC origin (required when origin_type is vpc)"
  type        = string
  default     = ""
}

variable "vpc_origin_http_port" {
  description = "HTTP port for the VPC origin"
  type        = number
  default     = 80
}

variable "vpc_origin_https_port" {
  description = "HTTPS port for the VPC origin"
  type        = number
  default     = 443
}

variable "vpc_origin_protocol_policy" {
  description = "Origin protocol policy for VPC origin (http-only, https-only, match-viewer)"
  type        = string
  default     = "https-only"
}

variable "vpc_origin_ssl_protocols" {
  description = "SSL/TLS protocols for VPC origin"
  type        = list(string)
  default     = ["TLSv1.2"]
}

variable "s3_additional_origins" {
  description = "List of additional S3 origins with OAC (private buckets)"
  type = list(object({
    bucket_name = string
    origin_id   = string
    origin_path = optional(string, "")
  }))
  default = []
}

variable "s3_sse_algorithm" {
  type        = string
  default     = "AES256"
  description = "The server-side encryption algorithm to use for the S3 origin bucket. Valid values are `AES256` and `aws:kms`"
}

variable "s3_kms_master_key_arn" {
  type        = string
  default     = ""
  description = "The AWS KMS master key ARN used for SSE-KMS encryption on the S3 origin bucket"
}

variable "s3_bucket_key_enabled" {
  type        = bool
  default     = false
  description = "Whether to use an S3 Bucket Key for SSE-KMS on the S3 origin bucket"
}

variable "s3_blocked_encryption_types" {
  type        = list(string)
  default     = ["SSE-C"]
  description = "List of encryption types to block on the S3 origin bucket. AWS defaults to blocking SSE-C."
}

variable "default_cache_behavior_viewer_protocol_policy" {
  type        = string
  default     = null
  description = "Set specific default_cache_behavior viewer_protocol_policy"
}
