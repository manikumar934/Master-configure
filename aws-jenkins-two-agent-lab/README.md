# AWS Jenkins Master + Two Agent Lab

This reusable learning lab creates a small AWS network and three Ubuntu 24.04 LTS EC2 instances. Jenkins installation and configuration are deliberately manual. A declarative Pipeline builds and tests a dependency-free Node.js app on `build-agent`, transfers a tarball with Jenkins `stash`/`unstash`, then simulates deployment and runs a health check on `deploy-agent`.

This is a lab, not a production Jenkins design. Each `t3.small` has 2 vCPUs and 2 GiB RAM. That is constrained for a Jenkins controller plus builds; keep concurrency low, watch memory and CPU credits, and increase instance sizes if the controller becomes unstable. AWS charges can apply for EC2 runtime, EBS, public IPv4 addresses, and data transfer. This is not guaranteed to be free.

## Architecture

```mermaid
flowchart LR
  Admin[Administrator public IP] -->|SSH 22, Jenkins UI 8080| Master[Jenkins master\nPublic + private IP]
  Internet((Internet)) <--> IGW[Internet Gateway]
  IGW --> Subnet[Public subnet\n10.0.1.0/24]
  Master -->|SSH over private IP\nmaster SG source| Build[Build agent\nPublic + private IP]
  Master -->|SSH over private IP\nmaster SG source| Deploy[Deploy agent\nPublic + private IP]
  Subnet --- Master
  Subnet --- Build
  Subnet --- Deploy
  Build -->|stash artifact| Jenkins[Jenkins controller coordination]
  Jenkins -->|unstash artifact| Deploy
```

The VPC is `10.0.0.0/16` with one public subnet (`10.0.1.0/24`), an internet gateway, and a default route. Public IPv4 addresses allow package downloads. The master security group restricts SSH and port 8080 to your configured `/32` admin IP. Each agent has its own security group; inbound SSH is allowed only from the master security group. Jenkins agent definitions must use each agent's **private IP**. There is no NAT Gateway, public website, or automatically configured Jenkins service.

## Prerequisites

- An AWS account and permission to create VPC, EC2, security groups, routes, and related resources in `ap-south-1`.
- AWS CLI v2, Terraform 1.6 or later, Git (optional), Node.js 22 LTS (for local sample checks), and OpenSSH on Windows.
- An existing EC2 key pair in `ap-south-1`, with its private key securely available to you.
- Your current public IPv4 address. The admin ingress variable must be one IPv4 address ending in `/32`.

The configuration pins AWS provider `~> 6.75`, the latest stable version found while generating this project. Provider releases change; Terraform initialization selects the newest compatible 6.x release. The AMI data lookup uses Canonical's owner ID and the Ubuntu Noble 24.04 amd64 image name.

## AWS CLI setup on Windows

In PowerShell, configure a named AWS CLI profile. The CLI prompts for credentials; do not paste credentials into project files.

```powershell
aws configure --profile jenkins-lab
aws sts get-caller-identity --profile jenkins-lab
$env:AWS_PROFILE = 'jenkins-lab'
aws configure get region --profile jenkins-lab
```

Set the region to `ap-south-1` when prompted, or pass `--region ap-south-1` to AWS CLI commands. Terraform uses the region from `terraform.tfvars` and the credentials from the environment/profile.

Find your public IPv4 address using a trusted IP lookup site, then use that address as `x.x.x.x/32`. If your ISP changes your address, update `admin_cidr` and apply the security group change before connecting again.

## EC2 key pair

Terraform refers to an **existing** EC2 key pair by name and never generates a private key. Create a key pair in the EC2 console in Mumbai (`ap-south-1`) or import an existing public key there. Keep the downloaded private key outside this project. Do not commit it.

For an OpenSSH PEM key stored in your Windows profile, restrict its ACL before use. Replace the filename with your actual private key:

```powershell
$Key = "$env:USERPROFILE\.ssh\jenkins-lab.pem"
icacls $Key /inheritance:r
icacls $Key /grant:r "$($env:USERNAME):(R)"
```

## Configure Terraform

From the project directory:

```powershell
Copy-Item .\terraform.tfvars.example .\terraform.tfvars
notepad .\terraform.tfvars
```

Set `admin_cidr` to your public IPv4 `/32`, and `key_pair_name` to the existing key pair's exact AWS name. You can change instance types, volume sizes, subnet, or availability zone as needed. The selected availability zone must be available in the selected region. `terraform.tfvars` is ignored by Git.

## Review and plan infrastructure

Run each command from `aws-jenkins-two-agent-lab`:

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out .\lab.tfplan
terraform show .\lab.tfplan
```

Review that the plan contains one VPC, subnet, internet gateway, route table and association; three security groups; and three EC2 instances with encrypted gp3 root volumes. Confirm the AMI is Ubuntu 24.04 x86_64, the key pair is correct, the master ingress uses your `/32`, and neither agent allows public SSH. Review all planned changes and estimated charges. **Only after you approve the plan yourself**, run:

```powershell
terraform apply .\lab.tfplan
```

This project does not run `apply` or `destroy` for you. A plan can become stale; if apply rejects it, create and review a fresh plan.

## Verify instances and connect

After your apply completes, inspect outputs and instance status:

```powershell
terraform output
aws ec2 describe-instances --profile jenkins-lab --region ap-south-1 `
  --filters 'Name=tag:Project,Values=jenkins-two-agent-lab' `
  --query 'Reservations[].Instances[].{Name:Tags[?Key==`Name`]|[0].Value,State:State.Name,Private:PrivateIpAddress,Public:PublicIpAddress}'
```

The master UI output is `jenkins_ui_url`, on port 8080. For SSH commands below, substitute the Terraform outputs and your local key path. The login user for the Ubuntu AMI is `ubuntu`.

```powershell
$Key = "$env:USERPROFILE\.ssh\jenkins-lab.pem"
$MasterPublic = '<jenkins_master_public_ip>'
$BuildPrivate = '<build_agent_private_ip>'
$DeployPrivate = '<deploy_agent_private_ip>'
ssh -i $Key ubuntu@$MasterPublic
```

Use ProxyJump to reach each agent through the master, targeting its **private IP**:

```powershell
ssh -i $Key -J ubuntu@$MasterPublic ubuntu@$BuildPrivate
ssh -i $Key -J ubuntu@$MasterPublic ubuntu@$DeployPrivate
```

Agent public IPs are present for outbound internet connectivity and can be convenient for console checks, but public SSH is intentionally blocked. Master-to-agent Jenkins SSH must use the private IPs shown by `terraform output`.

## Manually install and configure Jenkins

No Jenkins software, service, user, plugin, agent, or credential is configured by Terraform or user data. Perform these steps after connecting.

1. On the master, consult the [official Jenkins Linux installation guide](https://www.jenkins.io/doc/book/installing/linux/) and install a currently supported Jenkins LTS release from the official Debian repository. On every node, first check the [official Jenkins Java compatibility table](https://www.jenkins.io/doc/administration/requirements/java/) for the LTS release you selected. The table changes over time. Install a listed supported Java runtime on the master and both agents; Java 21 or 25 may be supported depending on the Jenkins release. Do not choose Java based on an old tutorial.
2. On each Ubuntu machine, install the selected supported Java package, then verify it:

   ```bash
   sudo apt-get update
   sudo apt-get install -y fontconfig openjdk-21-jre
   java -version
   ```

   Change the package to the currently supported version if the selected Jenkins LTS requires it. If using the official Jenkins apt repository, follow its current key and repository instructions from the linked official guide, then install its `jenkins` package. Do this on the master only.
3. Enable and start the service on the master, then inspect it:

   ```bash
   sudo systemctl enable --now jenkins
   sudo systemctl status jenkins --no-pager
   ```

4. Open the master URL from your allowed public IP. Unlock Jenkins with the one-time password shown by `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`. Complete the setup wizard and create an administrator account.
5. Install the **SSH Build Agents** plugin using Jenkins' Plugin Manager. Restart if Jenkins requests it.
6. Install Node.js 22 LTS on **both agents**. One Ubuntu approach is NodeSource's maintained Node.js 22 setup, followed by package install (review the current NodeSource instructions first):

   ```bash
   curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
   sudo apt-get install -y nodejs
   node --version
   npm --version
   ```

7. On the master and each agent, make sure the `ubuntu` account can run Java and the agents can run Node.js. Jenkins' SSH launcher connects as the configured SSH user; the agent process needs Java. Keep all three machines patched.
8. In **Manage Jenkins → Credentials → (global) → Add Credentials**, create an SSH Username with private key credential for user `ubuntu`, using the private key corresponding to the EC2 key pair. Store the key securely in Jenkins; never put it in this repository. If Jenkins cannot read your local PEM directly, configure the private key securely through the Jenkins credential form. Use a dedicated operator-managed key pair if your policy requires a separate Jenkins key.
9. In **Manage Jenkins → Nodes → New Node**, create two permanent agents:
   - `jenkins-build-agent`: label `build-agent`; launch method **Launch agents via SSH**; host is the build agent's Terraform **private IP**; credentials are the SSH credential above; remote root directory such as `/home/ubuntu/jenkins-agent`.
   - `jenkins-deploy-agent`: label `deploy-agent`; same launch method and credential; host is the deploy agent's Terraform **private IP**; remote root directory such as `/home/ubuntu/jenkins-agent`.
10. Save each node and inspect its log. Resolve host-key verification prompts through the plugin's documented host-key strategy; prefer known-host verification where practical. Confirm both nodes show **ONLINE**. Each has only 2 GiB RAM by default.

### SSH key forwarding considerations

The SSH Build Agents plugin makes outbound SSH connections from the controller to the agent private IP on port 22. Its inbound rule trusts the master security group. The Jenkins service must have access to the private key stored in Jenkins credentials; do not copy the PEM into this workspace or an agent.

## Create and run the Pipeline

1. In Jenkins, select **New Item**, give it a name, and choose **Pipeline**.
2. In the Pipeline section, choose **Pipeline script**. Open this project's `Jenkinsfile`, copy its complete content, and paste it into the script box. Save. No Git checkout or external repository is required.
3. Select **Build Now**. The pipeline has top-level `agent none`; every build stage runs on `build-agent`, and every deployment stage runs on `deploy-agent`. Jenkins `stash`/`unstash` transfers the tarball between them.
4. Open the build and inspect stage logs. The Source Preparation and Artifact Retrieval stages print hostname and OS; compare them to prove separate EC2 hosts executed the work. Verify the Unit Testing stage passes and the deployment smoke test prints `{"status":"ok",...}`.

The Pipeline generates the same simple app as the checked-in `sample-app` source, installs with npm, runs the Node.js built-in test runner, creates `application.tar.gz`, and extracts it under the deploy agent's job workspace in `deployment/current`. This is only a local deployment simulation and opens no web listener.

## Troubleshooting

- **No matching EC2 key pair:** confirm `key_pair_name` exists in `ap-south-1` and matches exactly.
- **Invalid admin CIDR / SSH timeout to master:** use your current public IPv4 with `/32`; check your local network firewall and the master security group.
- **Agent is offline:** use the private IP in the node configuration; confirm both machines are running, the SSH credential username/key is correct, Java is installed, and the node log explains the failure. Agent SSH is intentionally not open to your workstation.
- **Jenkins cannot reach the agent:** both instances need the same VPC/subnet routing, and each agent security group must retain its inbound SSH rule from the master SG.
- **Node or npm command missing:** install Node.js 22 LTS on both agents and confirm it is in the `ubuntu` user's `PATH` used by Jenkins.
- **Pipeline says no node with label:** confirm each node is ONLINE and the labels exactly match `build-agent` and `deploy-agent`.
- **Jenkins controller runs out of memory:** reduce concurrent work, stop unused services, or resize; `t3.small` has only 2 GiB RAM.
- **Terraform zone unavailable:** set `availability_zone` to an available zone in `aws_region`.

## Cleanup

To remove the lab after review, run from the project directory. This deletes the Terraform-managed VPC and instances after you confirm the plan:

```powershell
terraform plan -destroy -out .\destroy.tfplan
terraform show .\destroy.tfplan
terraform destroy
```

The last command prompts for confirmation. Do not proceed until the destroy plan contains only the lab resources you intend to remove. Remove local plan files and `terraform.tfstate` only after you no longer need the state; state records infrastructure identifiers. Also delete any Jenkins jobs/credentials and EC2 key pairs separately if you no longer need them (the key pair itself is not managed by this Terraform project).

## Project files

```text
aws-jenkins-two-agent-lab/
├── .gitignore
├── Jenkinsfile
├── README.md
├── ec2.tf
├── iam.tf
├── main.tf
├── networking.tf
├── outputs.tf
├── provider.tf
├── security_groups.tf
├── terraform.tfvars.example
├── variables.tf
├── versions.tf
├── sample-app/
│   ├── app.js
│   ├── package.json
│   └── test/app.test.js
└── scripts/README.md
```
