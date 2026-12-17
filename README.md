# Personal Site: Jonas Daniel Dela Cruz

A static, single-page portfolio site made of plain HTML, CSS and JavaScript. It has no build step and no dependencies.

## Files

| File | Purpose |
|---|---|
| `index.html` | All content (hero, about, skills, projects, experience, contact) |
| `styles.css` | Styling, with light theme and mobile layout |
| `script.js` | Footer year and mobile menu toggle |

## Run locally

Opening `index.html` in a browser works. To serve it over HTTP, which is closer to how it will run on AWS, use one of these:

```powershell
# Python
python -m http.server 8080
# or Node
npx serve -l 8080
```

Then open http://localhost:8080.

## Fill in your details

Search `index.html` for `PLACEHOLDER`. Items with a dashed orange outline in the browser still need real info:

- Project demo and source links
- Photo: add it as `images/jonas.jpg` and replace the `.avatar` div

When everything is filled in, delete the "Placeholders" block in `styles.css`.

## Deploying to AWS

Hosting is **S3 (private) + CloudFront (Origin Access Control) + Route 53** for `jonasdaniel.com`, with `www.jonasdaniel.com` redirecting to the apex. The infrastructure is defined in `infra/site.yaml` (CloudFormation, deployed in `us-east-1`).

The TLS certificate is managed outside the stack: an ACM certificate in **us-east-1** (CloudFront only accepts certificates from that region) for `jonasdaniel.com` and `www.jonasdaniel.com`, DNS-validated in Route 53. It must be ISSUED before deploying.

One-time infrastructure setup (creates the bucket, distribution and DNS records):

```powershell
aws cloudformation deploy --stack-name personal-site --template-file infra/site.yaml --region us-east-1 --profile <profile> `
  --parameter-overrides CertificateArn=<us-east-1 ACM certificate ARN>
```

Publish or update the site (uploads only `index.html`, `styles.css`, `script.js`, plus `images/` and `resume.pdf` if present, then invalidates the CloudFront cache):

```powershell
.\deploy.ps1 -Profile <profile>
```

The profile needs CloudFormation, S3, CloudFront and Route 53 permissions in account 590183732733.
