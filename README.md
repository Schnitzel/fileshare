# Linx-Server Fileshare on Lagoon

Self-hosted file/media sharing service deployed on Lagoon using Docker and Kubernetes.

## Overview

This project deploys [linx-server](https://github.com/andreimarcu/linx-server) on Lagoon for OpenClaw instances to share files easily.

### Features

- **File Sharing**: Upload, download, and share files via web interface or API
- **File Management**: Set expiration dates, access keys, and random filenames
- **Persistent Storage**: Files stored in encrypted PersistentVolumes
- **Multiple Environments**: Separate dev and production deployments
- **Container Native**: Runs in Docker/Kubernetes via Lagoon

## Local Development

### Prerequisites

- Docker
- Docker Compose

### Running Locally

```bash
docker-compose up -d
```

Access linx-server at: http://localhost:8080

## Lagoon Deployment

### Configuration Files

- `.lagoon.yml` - Lagoon deployment configuration
- `docker-compose.yml` - Local development environment (mirrors production)
- `.gitignore` - Excludes local data from version control

### Adding to Lagoon

1. Create the repository on GitHub: `github.com/schnitzel/fileshare`
2. Add your Lagoon instance SSH key to GitHub deploy keys
3. Use Lagoon CLI or UI to add the project:
   ```bash
   lagoon add project -p fileshare -r https://github.com/schnitzel/fileshare.git
   ```
4. Configure deploy target
5. Push a commit to trigger deployment

### Accessing Deployment

- **Dev**: https://fileshare.dev.example.com
- **Production**: https://fileshare.example.com

(Replace `example.com` with your actual Lagoon domain)

## File Upload & Download

### Web Interface

1. Navigate to http://localhost:8080 (local) or your Lagoon domain URL
2. Click "Choose File" or drag-n-drop
3. Optionally set expiration time or filename randomization
4. Copy the file URL to share

### API

```bash
# Upload file
curl -X PUT -d @filename.txt http://localhost:8080/upload/

# Upload with expiration (3600 seconds = 1 hour)
curl -X PUT --form file=@filename.txt \
     -F "expires=3600" \
     http://localhost:8080/upload/

# Access file
curl http://localhost:8080/selif/filename.txt

# Delete file (with delete key)
curl -X DELETE http://localhost:8080/filename
```

## Storage

Files are stored in persistent volumes:
- `/data/files/` - Uploaded file contents
- `/data/meta/` - File metadata (JSON)

Volume sizes configured in `.lagoon.yml`:
- files: 10Gi
- meta: 1Gi

## Integration with OpenClaw

OpenClaw instances can access linx-server via HTTP API:

```
Base URL: https://fileshare.example.com  (or dev URL)
Upload Endpoint: /upload/
API Format: Supports form data and JSON responses
```

Configuration needed in OpenClaw:
- `FILESHARE_URL=https://fileshare.example.com`
- Optional: API key authentication (if enabled in linx-server config)

## Troubleshooting

### Container won't start

Check logs:
```bash
docker-compose logs linx-server
# or in Lagoon:
lagoon logs -p fileshare -e production
```

### Files not persisting

Verify persistent volumes are mounted:
```bash
docker inspect fileshare-linx | grep -A 5 Mounts
```

### Lagoon deployment failed

1. Check Lagoon build logs
2. Verify .lagoon.yml syntax
3. Ensure GitHub webhook is registered
4. Check Lagoon project configuration

## Documentation

- [Linx-Server README](https://github.com/andreimarcu/linx-server)
- [Lagoon Documentation](https://docs.lagoon.sh/)
- [Docker Compose Reference](https://docs.docker.com/compose/)

## License

Linx-Server is licensed under GPL-3.0. See [LICENSE.txt](https://github.com/andreimarcu/linx-server/blob/main/LICENSE.txt) in the original repository.
