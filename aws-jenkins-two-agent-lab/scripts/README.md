# Optional helper scripts

This project intentionally keeps provisioning and Jenkins configuration manual. No helper here creates or deletes AWS resources. The pipeline's source preparation stage is self-contained and writes the sample application's three source files into the build agent workspace, so no checkout or GitHub credentials are required.

To run the checked-in sample application locally from PowerShell:

```powershell
Set-Location .\sample-app
node --version
npm run build
npm test
npm run smoke
```

The same build, tests, and health check are run in the Jenkins pipeline. The Terraform apply and destroy commands are documented in the root README for you to execute manually after review.
