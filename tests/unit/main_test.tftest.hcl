# Unit Tests — tf-molecule-fms-waf-policy-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Assertions are limited to values known at plan time (the tf-label id,
# module enable state, and input pass-throughs). Computed values such as
# the FMS policy arn/id are unknown under a mock provider and are NOT asserted.
#
# Run with:      terraform test -test-directory=tests/unit
# Run verbose:   terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  # tf-label context
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module inputs (valid sample values)
  # aws_fms_policy's resource_type and resource_type_list conflict, so we target
  # a single resource_type and pass resource_type_list = null (attribute absent).
  resource_type       = "AWS::ElasticLoadBalancingV2::LoadBalancer"
  resource_type_list  = null
  remediation_enabled = true
  managed_service_data = jsonencode({
    type = "WAFV2"
    preProcessRuleGroups = [{
      ruleGroupType  = "RuleGroup"
      overrideAction = { type = "NONE" }
    }]
    postProcessRuleGroups             = []
    defaultAction                     = { type = "ALLOW" }
    overrideCustomerWebACLAssociation = false
  })
}

# ---------------------------------------------------------------------------
# Test: module builds the expected tf-label id when enabled
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = module.this.id == "eg-test-thing"
    error_message = "tf-label id should be 'eg-test-thing' (namespace-stage-name)."
  }

  assert {
    condition     = module.this.enabled == true
    error_message = "Module should be enabled by default."
  }

  assert {
    condition     = local.enabled == true
    error_message = "Module local.enabled should be true by default."
  }
}

# ---------------------------------------------------------------------------
# Test: disabling the module creates no resources (context.enabled = false)
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = module.this.enabled == false
    error_message = "Module should be disabled when enabled = false."
  }

  assert {
    condition     = local.enabled == false
    error_message = "Module local.enabled should be false when enabled = false."
  }
}
