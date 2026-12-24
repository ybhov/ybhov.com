# Infrastructure

OpenTofu configuration for ybhov.com:

- a private S3 bucket that only CloudFront can read
- a CloudFront distribution
- an IAM role that GitHub Actions assumes to deploy from `main`
- optionally, a certificate and DNS records for the domain

It replaces the old CDK stack (`ybhovStack`) with new resources; it does not import the old ones.

## First-time setup

You need OpenTofu 1.10 or later and AWS credentials for the account.

1. Create a bucket for the state file:

   ```sh
   aws s3api create-bucket --bucket <state-bucket> --region us-east-2 \
     --create-bucket-configuration LocationConstraint=us-east-2
   aws s3api put-bucket-versioning --bucket <state-bucket> \
     --versioning-configuration Status=Enabled
   ```

2. Copy `backend.hcl.example` to `backend.hcl` and fill in the bucket name.

3. If the account already has a GitHub Actions OIDC provider, set `create_github_oidc_provider` to
   `false` in `terraform.tfvars` and commit the change. To check:

   ```sh
   aws iam list-open-id-connect-providers
   ```

4. Create the infrastructure:

   ```sh
   tofu init -backend-config=backend.hcl
   tofu apply
   ```

5. Save each value in the `github_actions_variables` output as a repository variable in GitHub
   (Settings > Secrets and variables > Actions > Variables).

6. Deploy the site by running the "Build and Deploy" workflow on `main` from the Actions tab.

## Adding the domain

The site uses its CloudFront URL until `domain_name` is set. Before setting it, check that:

- the domain is still registered and its nameservers match a public Route 53 hosted zone in this
  account
- the zone has no existing A or AAAA record for `ybhov.com`, since creating a duplicate fails
- no other CloudFront distribution lists `ybhov.com` as an alias

Then set `domain_name = "ybhov.com"` in `terraform.tfvars`, run `tofu apply`, and commit the change.
If it isn't committed, the next apply from another copy of the repository removes the domain.

## Removing the old CDK stack

Once the new site is live, delete the `ybhovStack` CloudFormation stack. This removes the old
bucket and everything in it, the old distribution, and the `ybhov-ui-github-user` IAM user with its
access key. The `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `S3_BUCKET`, `CLOUDFRONT_ID` and
`COOLIFY` secrets in GitHub can then be deleted too.

## Checks

These need no AWS access:

```sh
tofu init -backend=false
tofu fmt -check
tofu validate
tofu test
```
