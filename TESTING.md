# Testing Checklist for linx-server Lagoon Deployment

## Phase 1: Local Docker Verification ✅

### Prerequisites Check
- [x] Docker installed and running
- [x] Docker Compose available
- [x] 8080 port available locally
- [x] /data/files and /data/meta directories created

### Local Deployment Test
```bash
cd /Users/michael/git/amazeeai/fileshare
docker-compose up -d
sleep 5
docker ps | grep fileshare-linx
```

**Results:**
- Container Status: ✅ Running
- Port Mapping: ✅ 0.0.0.0:8080->8080/tcp
- Volume Mounts: ✅ Configured
- Health Check: ✅ Passing (HTTP 200 on /)

### API Testing
```bash
# Test file upload
echo "test content" > /tmp/test.txt
docker exec fileshare-linx curl -F "file=@/tmp/test.txt" http://localhost:8080/upload/ 2>/dev/null

# Verify file stored
ls -lh files/
```

**Expected Results**:
- File uploaded with unique filename
- Metadata JSON created in meta/ directory
- File accessible via GET /{filename}

### Cleanup Local Test
```bash
docker-compose down
```

---

## Phase 2: Git Repository Verification ✅

### Repository Contents
```bash
cd /Users/michael/git/amazeeai/fileshare
ls -la
```

**Files Present:**
- [x] .lagoon.yml (Lagoon config)
- [x] docker-compose.yml (Local dev)
- [x] .gitignore (Excludes data/)
- [x] README.md (Documentation)
- [x] deploy.sh (Automation helper)
- [x] .git/ (Git repository)

### Git Status
```bash
git status
git log --oneline
```

**Expected Results:**
- Working tree clean
- 3+ commits with descriptive messages
- All files staged and committed

### Remote Configuration
```bash
git remote -v
```

**Expected Results:**
```
origin  https://github.com/schnitzel/fileshare.git (fetch)
origin  https://github.com/schnitzel/fileshare.git (push)
```

---

## Phase 3: GitHub Deployment

### Step 1: Create Repository on GitHub
- Navigate to https://github.com/new
- Repository name: `fileshare`
- Visibility: Public (required for webhooks)
- Do NOT initialize with README/LICENSE
- Click "Create repository"

### Step 2: Push Code
```bash
cd /Users/michael/git/amazeeai/fileshare
git push -u origin main
```

**Verify:**
- [ ] Code appears on GitHub at https://github.com/schnitzel/fileshare
- [ ] Branch: main
- [ ] All 3+ commits visible
- [ ] .lagoon.yml visible in repo root

---

## Phase 4: Lagoon Project Addition

### Prerequisites
- Lagoon account with admin access
- Lagoon CLI installed: `lagoon version`
- GitHub SSH deploy key configured (or GitHub token)

### Add Project to Lagoon
```bash
lagoon add project \
  -p fileshare \
  -r https://github.com/schnitzel/fileshare.git \
  --deploy-target your-deploy-target \
  --gitlab false \
  --github true
```

**Alternative: Check existing Lagoon instance** 
```bash
lagoon list projects
lagoon config get
```

### Configure Environments
```bash
lagoon update project -p fileshare \
  --default-branch main \
  --production-branch production
```

### Verify Project Added
```bash
lagoon projects
lagoon project info -p fileshare
```

**Expected Results:**
- Project "fileshare" listed
- Environments: dev, production configured
- GitHub webhook registered

---

## Phase 5: Deployment & Verification

### Trigger Deployment
```bash
# Push a test commit
cd /Users/michael/git/amazeeai/fileshare
git commit --allow-empty -m "Trigger Lagoon deployment"
git push origin main
```

### Monitor Deployment
```bash
# Watch build logs
lagoon deployment list -p fileshare
lagoon logs -p fileshare -e production -l 100

# Check pod status
lagoon ssh -p fileshare -e production -- kubectl get pods
```

### Expected Results
- Build starts automatically
- Build completes successfully (no errors)
- Pod created and running
- Service endpoint available

### Access Deployed Service

**Get URL:**
```bash
lagoon routes -p fileshare -e production
```

**Expected Output:**
```
fileshare-production: https://fileshare.example.com/
```

**Test Access:**
- Navigate to deployed URL
- Web UI loads (file upload form visible)
- No SSL certificate errors
- Port 8080 proxied through Lagoon ingress

---

## Phase 6: Functional Testing

### Web UI Test
1. Navigate to https://fileshare.example.com (or dev URL)
2. Verify layout loads correctly
3. Upload test file:
   - Choose file
   - (Optional) Set expiration
   - Click upload
4. Verify file appears at returned URL
5. Download and verify content

### API Test
```bash
# Upload via curl
FILESHARE_URL="https://fileshare.example.com"
curl -X PUT --data "test content" $FILESHARE_URL/upload/test.txt

# Download
curl $FILESHARE_URL/selif/test.txt

# Get file info (JSON)
curl -H "Accept: application/json" $FILESHARE_URL/test.txt
```

### Persistence Test
- Upload file
- Note filename
- Scale pod down/up
- Verify file still exists

```bash
lagoon ssh -p fileshare -e production -- ls -lah /data/files/
```

---

## Phase 7: OpenClaw Integration

### Configuration for OpenClaw Instances
Set these environment variables in OpenClaw pods:
```yaml
FILESHARE_URL: https://fileshare.example.com
FILESHARE_API_KEY: (optional, if auth enabled)
```

### API Endpoints for OpenClaw
```
Base URL: https://fileshare.example.com

Upload File:
  POST /upload/ -F "file=@filename"
  Returns URL in Location header or response

Download File:
  GET /selif/{filename}
  
List File Info:
  GET /{filename} -H "Accept: application/json"
  Returns JSON with size, expiry, sha256sum
```

### Example OpenClaw Integration
```python
import requests

FILESHARE_URL = os.getenv("FILESHARE_URL", "https://fileshare.example.com")

def upload_file(file_path):
    with open(file_path, 'rb') as f:
        files = {'file': f}
        r = requests.post(f"{FILESHARE_URL}/upload/", files=files)
        return r.headers.get('Location') or r.text.strip()

def download_file(filename, output_path):
    r = requests.get(f"{FILESHARE_URL}/selif/{filename}", stream=True)
    with open(output_path, 'wb') as f:
        f.write(r.content)
```

---

## Troubleshooting

### Container Won't Start
```bash
# Check logs
lagoon ssh -p fileshare -e production -- docker logs <pod-id>

# Common issues:
# - Volume mount failed: Check PVC status
# - Port binding error: 8080 already in use
# - Image pull error: Check registry access
```

### Deployment Stuck
```bash
# Check build status
lagoon logs -p fileshare -l 50 -follow

# Cancel and retry
lagoon deploy branch --branch main -p fileshare
```

### File Not Persisting
```bash
# Verify PVC mounted
lagoon ssh -p fileshare -e production -- mount | grep /data

# Check PVC status
lagoon ssh -p fileshare -e production -- kubectl get pvc
```

### GitHub Webhook Issues
1. Go to: https://github.com/schnitzel/fileshare/settings/hooks
2. Verify Lagoon webhook present
3. Check "Recent Deliveries" for errors
4. Re-register webhook if needed:
   ```bash
   lagoon add project -p fileshare --reset
   ```

---

## Success Criteria Checklist

- [ ] Local Docker container runs successfully
- [ ] All config files committed to git
- [ ] Code pushed to GitHub
- [ ] Project added to Lagoon
- [ ] Deployment triggered and completes
- [ ] Service accessible at Lagoon domain
- [ ] Web UI loads without errors
- [ ] File upload works
- [ ] File download works
- [ ] Files persist across pod restarts
- [ ] OpenClaw can access API endpoints
- [ ] No SSL certificate warnings

---

## Deployment Summary

**Repository:** https://github.com/schnitzel/fileshare  
**Lagoon Instance:** [your-instance-domain]  
**Dev URL:** https://fileshare.dev.example.com  
**Production URL:** https://fileshare.example.com  
**Storage:** Persistent volumes (10Gi files + 1Gi metadata)  
**Image:** andreimarcu/linx-server:latest  

---

**See README.md for full documentation**
