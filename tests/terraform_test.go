package test

import (
	"testing"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestTerraformDevEnvironment(t *testing.T) {
	t.Parallel()

	terraformOptions := &terraform.Options{
		TerraformDir: "../environments/dev",
		Upgrade:      true,
		Vars: map[string]interface{}{
			"db_password":         "test-password-123",
			"ssh_public_key":      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... test@test",
			"acm_certificate_arn": "",
			"alert_email":         "test@test.com",
		},
	}

	defer terraform.Destroy(t, terraformOptions)

	// This will fail if no AWS credentials, but validates the plan
	// In CI, you would use real credentials
	terraform.Init(t, terraformOptions)
	
	planOutput := terraform.RunTerraformCommand(t, terraformOptions, "plan", "-out=tfplan", "-detailed-exitcode")
	t.Log(planOutput)
}

func TestTerraformModulesSyntax(t *testing.T) {
	modules := []string{
		"../modules/network",
		"../modules/security",
		"../modules/compute",
		"../modules/storage",
		"../modules/monitoring",
	}

	for _, module := range modules {
		t.Run(module, func(t *testing.T) {
			options := &terraform.Options{
				TerraformDir: module,
				Upgrade:      true,
			}
			terraform.Init(t, options)
			terraform.Validate(t, options)
		})
	}
}
