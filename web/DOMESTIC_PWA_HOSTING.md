# TODOmvp Domestic PWA Hosting Plan

Goal: provide a China-accessible HTTPS URL that iPhone Safari can open, with `index.html`, `manifest.webmanifest`, `sw.js`, and `apple-touch-icon.png` all reachable without VPN.

## Recommended Path

Use Aliyun OSS static website hosting with a custom domain that already has ICP filing.

Required resources:

- Aliyun account with OSS access.
- OSS Bucket in a mainland China region.
- Custom domain or subdomain for TODOmvp.
- Valid ICP filing for that domain.
- HTTPS certificate for the domain.

Setup outline:

1. Create an OSS Bucket in a mainland region.
2. Upload all files from this directory:
   - `index.html`
   - `styles.css`
   - `app.js`
   - `manifest.webmanifest`
   - `sw.js`
   - `icon.svg`
   - `apple-touch-icon.png`
3. Enable static website hosting and set default homepage to `index.html`.
4. Bind the ICP-filed custom domain to the Bucket.
5. Configure DNS CNAME for the domain.
6. Configure HTTPS certificate for the custom domain, either directly on OSS or through CDN.
7. Validate on iPhone Safari:
   - `https://<domain>/`
   - `https://<domain>/manifest.webmanifest`
   - `https://<domain>/sw.js`
   - `https://<domain>/apple-touch-icon.png`
   - Safari Share -> Add to Home Screen.

## Why Vercel Is Not Enough

Vercel can host this static PWA and is useful for quick global preview, but current feedback shows Frank's iPhone cannot reliably access it without VPN. That means it cannot be the acceptance URL for a China-first iPhone install flow.

## Current Blocker

The PWA package is ready for domestic static hosting, but DESBOB cannot complete the China-accessible HTTPS entry without access to the hosting resources above. The missing external resource is not app code; it is an ICP-filed domain plus domestic HTTPS static hosting.

## Official References

- Aliyun OSS static website hosting: https://help.aliyun.com/zh/oss/user-guide/hosting-static-websites
- Aliyun OSS custom domain binding: https://help.aliyun.com/zh/oss/user-guide/access-buckets-via-custom-domain-names
- Aliyun OSS access/HTTPS domain overview: https://help.aliyun.com/zh/oss/user-guide/access-and-network-overview
- Aliyun OSS ICP filing scenarios: https://help.aliyun.com/zh/icp-filing/basic-icp-service/product-overview/use-oss
