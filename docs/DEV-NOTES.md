# Deploying Changes To The Frontend

To deploy changes to the frontend, follow these steps:

1. Build the React frontend locally:

```bash
npm run build
```

2. Sync the build output to the S3 bucket (--delete removes files in the bucket that are not in the build directory):

```bash
aws s3 sync dist/ s3://<your-frontend-bucket-name> --delete
```

Eventually it would be helpful to have a GitHub Actions script that runs these steps automatically whenever changes are pushed to the frontend repository.

We won't worry abt that right now though :3