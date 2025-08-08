# Terraform & Azure DevOps: On-Demand IPAM with Infoblox

This project provides a framework for managing Azure networking with Terraform. It features an Azure DevOps workflow that allows developers to request IP address blocks for new VNets on-demand from Infoblox, while safely co-existing with existing infrastructure that has pre-allocated IP space.

File Structure

The project is organized to separate reusable modules, pipeline logic, and on-demand network requests.

```txt
.
├── main.tf                         # Root Terraform file for defining all infrastructure.
├── ipam_requests.tfvars.json       # IMPORTANT: File used to request new IPs for VNets.
├── README.md                       # This file.
├── scripts/
│   ├── azure-pipelines-ci.yaml          # Main pipeline for PR validation & IPAM reservation.
│   └── azure-pipelines-cleanup.yaml     # Cleanup pipeline for abandoned PRs.
└── modules/
    ├── resource-group-regional-pair/ # Module for paired Azure Resource Groups.
    └── vnet-regional-pair/           # Module for paired Azure VNets.
```

ipam_requests.tfvars.json: This is a "manifest" file. You edit this only when you need the pipeline to reserve new IP space from Infoblox for new VNets.

How It Works

The workflow is conditional, intelligently adapting based on whether new IPs are being requested. The key is the presence of the ipam_requests.tfvars.json file in a pull request.

Scenario 1: Modifying Existing Infrastructure (No IPAM Request)

This is the most common scenario, such as adding a new rule to a Network Security Group.

    A developer opens a pull request with changes to .tf files, but does not include or modify ipam_requests.tfvars.json.

    The CI pipeline (azure-pipelines-ci.yaml) triggers.

    It detects that no IPAM request file is present and skips all Infoblox steps.

    It proceeds directly to run terraform plan on your existing infrastructure.

Scenario 2: Requesting New VNets (IPAM Request)

This workflow is triggered when you need to provision new VNets with IPs from Infoblox.

    A developer opens a pull request that includes a new or modified ipam_requests.tfvars.json file. For example, to create two new VNets:

    ipam_requests.tfvars.json
    JSON

    {
      "new_vnet_requests": {
        "sales_vnet": {
          "name_prefix": "sales-vnet",
          "mask_size": 24
        },
        "analytics_vnet": {
          "name_prefix": "data-analytics-vnet",
          "mask_size": 22
        }
      }
    }

    The CI pipeline triggers and sees the request file.

    It iterates through each request in the file (sales_vnet, analytics_vnet). For each one, it calls the Infoblox API to reserve a pair of network blocks with the specified mask size.

    It aggregates all the results and generates a new file in the pipeline's memory called generated_ipam.auto.tfvars.json. This file contains the allocated CIDRs.

    The pipeline posts a single comment to the PR with all the reservation details (including the _ref identifiers needed for potential cleanup).

    terraform plan runs. Terraform automatically loads the variables from the generated file, and the plan shows the creation of the new VNets alongside any other infrastructure changes.

    If the PR is abandoned, the cleanup pipeline (azure-pipelines-cleanup.yaml) is triggered, reads the PR comment, and uses the _ref values to delete all the specific reservations from Infoblox.

Setup and Configuration

Follow these one-time setup steps to get the system running.

1. Create Pipelines in Azure DevOps

    Navigate to Pipelines and create a New pipeline.

    Point it to your repository and select "Existing Azure Pipelines YAML file".

    Set the path to scripts-ci.yaml and save.

    Repeat the process for scripts-cleanup.yaml.

2. Configure Pipeline Variables & Secrets

The pipelines need credentials to connect to Infoblox and Azure. Use an Azure DevOps Variable Group for this.

    Go to Pipelines -> Library and create a new Variable Group.

    Add the following variables, marking sensitive values as secrets (click the lock icon):

        INFOBLOX_URL: Your Infoblox WAPI URL (e.g., https://infoblox.example.com).

        INFOBLOX_USER: Your WAPI username.

        INFOBLOX_PASS: Your WAPI password.

        INFOBLOX_PARENT_REF: The _ref of the parent network container in Infoblox.

    Link this variable group to both pipelines.

3. Set Repository Permissions

The CI pipeline needs permission to post comments on your pull requests.

    Go to Project Settings -> Repositories -> (Your Repo) -> Security.

    Find the build service account (e.g., YourProject Build Service (YourOrg)).

    Set the permission Contribute to pull requests to Allow.

4. Configure Branch Policy for CI

This makes the CI pipeline a required check for pull requests targeting main.

    Go to Repos -> Branches -> main -> Branch policies.

    Under Build Validation, add a new policy.

    Select your CI pipeline (azure-pipelines-ci.yaml). Set the trigger to Automatic and requirement to Required. Save it.

5. Configure Service Hook for Cleanup

This webhook triggers the cleanup pipeline when a PR is abandoned.

    Go to Project Settings -> Service Hooks and create a new subscription for Web Hooks.

    Set the trigger to Pull request updated.

    Set the filters: Repository = Your Repo, Target branch = main, and Status = Abandoned.

    For the Action URL, use the trigger URL for your cleanup pipeline, passing the PR ID from the webhook's data. The URL format is:
    https://dev.azure.com/your-org/your-project/_apis/build/builds?api-version=6.0&definitionId=YOUR_PIPELINE_ID&pullRequestId=$(resource.pullRequestId)

