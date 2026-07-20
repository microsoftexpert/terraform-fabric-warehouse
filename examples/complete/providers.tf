# examples/complete — providers.tf
#
# Plan-only example. No provider "fabric" {} configuration block — see examples/basic/providers.tf for
# the rationale (this suite's Provider pinning & boundaries convention).

terraform {
 required_version = ">= 1.12.0"
 required_providers {
 fabric = {
 source = "microsoft/fabric"
 version = "~> 1.12.0"
 }
 }
}
