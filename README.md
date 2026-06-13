# 🗳️ Kubernetes Voting App — Cats vs Dogs!

A **real-world microservices application** deployed on Kubernetes using a Kind cluster on AWS EC2. This project demonstrates how multiple Kubernetes resources work together to build, deploy, and manage a complete voting system.

> **Vote for your favorite: 🐱 Cats or 🐶 Dogs — and see live results!**

---

## 📸 Screenshots

| Vote Page (Port 9090) | Result Page (Port 9091) |
|---|---|
| ![Vote UI](screenshots/vote-ui.png) | ![Result UI](screenshots/result-ui.png) |

---

## 🏗️ Architecture

```
                    ┌─────────────────────────────────────────────┐
                    │              KUBERNETES CLUSTER              │
                    │            Namespace: voting-app             │
                    │                                             │
  User Browser      │  ┌──────────────┐     ┌──────────────┐     │
  (Port 9090)  ────────▶│   Vote Pod   │────▶│    Redis     │     │
  Vote Page         │  │  (Flask App) │     │ (Temp Store) │     │
                    │  │  Replicas: 2 │     │  Replicas: 1 │     │
                    │  └──────────────┘     └──────┬───────┘     │
                    │                              │              │
                    │                       ┌──────▼───────┐     │
                    │                       │   Worker     │     │
                    │                       │ (Background  │     │
                    │                       │  Processor)  │     │
                    │                       │  Replicas: 1 │     │
                    │                       └──────┬───────┘     │
                    │                              │              │
                    │                       ┌──────▼───────┐     │
                    │                       │ PostgreSQL   │     │
                    │                       │ (Permanent   │     │
                    │                       │  Database)   │     │
                    │                       │ StatefulSet  │     │
                    │                       └──────┬───────┘     │
                    │                              │              │
  User Browser      │  ┌──────────────┐            │              │
  (Port 9091)  ────────▶│ Result Pod   │◀───────────┘              │
  Result Page       │  │  (Node.js)  │                            │
                    │  │  Replicas: 1 │                            │
                    │  └──────────────┘                            │
                    │                                             │
                    │  ┌──────────────┐     ┌──────────────┐     │
                    │  │  DaemonSet   │     │   CronJob    │     │
                    │  │(Log Collect) │     │  (Cleanup)   │     │
                    │  │ 1 per node   │     │ Every 10 min │     │
                    │  └──────────────┘     └──────────────┘     │
                    └─────────────────────────────────────────────┘
```

---

## 🔄 Data Flow — What Happens When You Vote

```
1. You click "Cats" 🐱 on Vote Page
         │
         ▼
2. Vote Pod (Python Flask) receives your click
         │
         ▼
3. Vote is saved to Redis (temporary fast storage)
         │
         ▼
4. Worker Pod picks up the vote from Redis
         │
         ▼
5. Worker saves the vote to PostgreSQL (permanent database)
         │
         ▼
6. Result Pod reads from PostgreSQL every second
         │
         ▼
7. You see "Cats 100%!" on Result Page 📊
```

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| **Kubernetes** | Container orchestration |
| **Kind** | Local K8s cluster on Docker |
| **AWS EC2** | Cloud hosting |
| **PostgreSQL 15** | Permanent database (StatefulSet) |
| **Redis 7** | Temporary fast cache (Deployment) |
| **Python Flask** | Vote frontend UI |
| **Node.js** | Result frontend UI |
| **.NET** | Worker background processor |
| **BusyBox** | Lightweight containers for monitoring |

---

## 📊 Kubernetes Resources Used

| Resource | Name | Purpose | Real-Life Analogy |
|---|---|---|---|
| **Namespace** | `voting-app` | Isolated environment | Office floor 🏢 |
| **Secret** | `db-secret` | Stores DB password (base64) | Password safe 🔒 |
| **ConfigMap** | `app-config` | Stores DB name config | Notice board 📋 |
| **StatefulSet** | `db` (PostgreSQL) | Permanent database with PVC | Bank locker 🗄️ |
| **Deployment** | `redis` | Fast temporary cache | Sticky note 📝 |
| **Deployment** | `vote` (2 replicas) | Voting UI frontend | Voting booths 🗳️ |
| **Deployment** | `worker` | Processes votes (background) | Vote counter 👷 |
| **Deployment** | `result` | Shows live results | Results TV 📊 |
| **DaemonSet** | `log-collector` | Collects logs on every node | CCTV cameras 📹 |
| **CronJob** | `vote-cleanup` | Cleanup task every 10 min | Janitor 🧹 |
| **Service** | `db` (ClusterIP) | Internal DB access | Phone number ☎️ |
| **Service** | `redis` (ClusterIP) | Internal Redis access | Phone number ☎️ |
| **Service** | `vote-svc` (NodePort:30001) | Expose Vote UI | Front door 🚪 |
| **Service** | `result-svc` (NodePort:30002) | Expose Result UI | Front door 🚪 |
| **Init Containers** | `wait-for-db`, `wait-for-redis` | Wait for dependencies | Bouncer 🚪 |
| **PVC** | `db-data` (1Gi) | Persistent storage for DB | External hard disk 💾 |

---

## 📁 Project Structure

```
voting-app-k8s/
│
├── 📁 namespace/
│   └── namespace.yml              # Isolated environment
│
├── 📁 config/
│   ├── secret.yml                 # DB credentials (base64 encoded)
│   └── configmap.yml              # App configuration
│
├── 📁 database/
│   ├── postgres-statefulset.yml   # PostgreSQL with persistent storage
│   └── postgres-service.yml       # Internal DB service
│
├── 📁 cache/
│   ├── redis-deployment.yml       # Redis fast cache
│   └── redis-service.yml          # Internal Redis service
│
├── 📁 frontend/
│   ├── vote-deployment.yml        # 🗳️ Vote UI (Python Flask)
│   └── vote-service.yml           # Expose Vote UI (NodePort)
│
├── 📁 backend/
│   ├── worker-deployment.yml      # Background vote processor
│   ├── result-deployment.yml      # 📊 Result UI (Node.js)
│   └── result-service.yml         # Expose Result UI (NodePort)
│
├── 📁 monitoring/
│   ├── log-daemonset.yml          # Log collector on every node
│   └── cleanup-cronjob.yml        # Scheduled cleanup task
│
├── deploy.sh                      # One-click deployment script
└── README.md                      # This file!
```

---

## ⚙️ Prerequisites

- AWS EC2 instance (t2.medium or higher recommended, 4GB+ RAM)
- Ubuntu 20.04+
- Docker installed
- Kind cluster set up with 1 control-plane + 2 worker nodes
- kubectl installed and configured
- socat installed (`sudo apt install socat -y`)

---

## 🚀 Deployment Guide

### Option 1: Manual Step-by-Step

```bash
cd ~/voting-app-k8s

# Step 1: Create Namespace
kubectl apply -f namespace/namespace.yml

# Step 2: Apply Configs & Secrets
kubectl apply -f config/secret.yml
kubectl apply -f config/configmap.yml

# Step 3: Deploy Database
kubectl apply -f database/postgres-service.yml
kubectl apply -f database/postgres-statefulset.yml

# Step 4: Wait for DB to be Running
kubectl get pods -n voting-app -w
# Wait until db-0 shows 1/1 Running, then Ctrl+C

# Step 5: Deploy Redis
kubectl apply -f cache/redis-deployment.yml
kubectl apply -f cache/redis-service.yml

# Step 6: Deploy Vote Frontend
kubectl apply -f frontend/vote-deployment.yml
kubectl apply -f frontend/vote-service.yml

# Step 7: Deploy Worker & Result
kubectl apply -f backend/worker-deployment.yml
kubectl apply -f backend/result-deployment.yml
kubectl apply -f backend/result-service.yml

# Step 8: Deploy Monitoring
kubectl apply -f monitoring/log-daemonset.yml
kubectl apply -f monitoring/cleanup-cronjob.yml

# Step 9: Verify everything
kubectl get all -n voting-app
```

### Option 2: One-Click Deploy

```bash
chmod +x deploy.sh
./deploy.sh
```

---

## 🌐 Accessing the UI

### For Kind Cluster on EC2 (using socat)

```bash
# Get Kind worker node IP
kubectl get nodes -o wide

# Expose using socat (replace <NODE-IP> with your worker node IP)
socat TCP-LISTEN:9090,fork,reuseaddr TCP:<NODE-IP>:30001 &
socat TCP-LISTEN:9091,fork,reuseaddr TCP:<NODE-IP>:30002 &
```

### EC2 Security Group — Add Inbound Rules

| Type | Port | Source |
|---|---|---|
| Custom TCP | 9090 | 0.0.0.0/0 |
| Custom TCP | 9091 | 0.0.0.0/0 |

### Open in Browser

```
🗳️ Vote Page:    http://<EC2-Public-IP>:9090
📊 Result Page:  http://<EC2-Public-IP>:9091
```

---

## 🧪 Testing & Verification

### Check all resources
```bash
kubectl get all -n voting-app
```

### Check worker is connected to DB
```bash
kubectl logs deployment/worker -n voting-app
# Should show: "Connected to db"
```

### Check votes in database
```bash
kubectl exec -it db-0 -n voting-app -- psql -U postgres -d postgres -c "SELECT * FROM votes;"
```

### Check log collector
```bash
kubectl logs daemonset/log-collector -n voting-app
```

### Check CronJob history
```bash
kubectl get jobs -n voting-app
```

### Test self-healing (delete a pod and watch it come back!)
```bash
kubectl delete pod -l app=vote -n voting-app
kubectl get pods -n voting-app -w
```

### Test scaling
```bash
kubectl scale deployment vote --replicas=5 -n voting-app
kubectl get pods -n voting-app
```

---

## 🔧 Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| `OOMKilled` | Pod needs more memory | Increase `resources.limits.memory` in YAML |
| `Init:0/1` or `Init:0/2` | Init container can't reach DB/Redis | Check if `db` and `redis` services exist: `kubectl get svc -n voting-app` |
| `nc: bad address` | Service DNS not resolving | Service is missing — create it with `kubectl apply -f` |
| `CrashLoopBackOff` | App crashing on start | Check logs: `kubectl logs <pod-name> -n voting-app` |
| `Pending` | Not enough resources on node | Check node resources: `kubectl describe nodes` |
| Browser not loading | Security Group or socat issue | Verify socat running (`jobs`) and AWS inbound rules |
| Worker says "Waiting for db" | Wrong DB credentials or service missing | Check Secret has correct base64 values and `db` service exists |

---

## 🎓 Concepts Learned

### Kubernetes Resources
- [x] **Namespace** — Isolated environments for projects
- [x] **Secret** — Secure password/credential storage
- [x] **ConfigMap** — External configuration management
- [x] **StatefulSet** — Stateful apps with persistent storage
- [x] **Deployment** — Stateless app management with replicas
- [x] **DaemonSet** — Run pods on every node
- [x] **CronJob** — Scheduled periodic tasks
- [x] **Service (ClusterIP)** — Internal pod-to-pod communication
- [x] **Service (NodePort)** — Expose apps outside cluster
- [x] **Init Containers** — Dependency management before app starts
- [x] **PVC** — Persistent storage that survives pod restarts
- [x] **ReplicaSet** — Auto-created by Deployment for pod management

### DevOps Skills
- [x] Multi-tier microservice architecture
- [x] Container orchestration with Kubernetes
- [x] YAML manifest writing
- [x] Debugging pod failures (OOMKilled, CrashLoopBackOff)
- [x] DNS resolution in Kubernetes
- [x] Port forwarding and network exposure
- [x] kubectl commands for managing resources

---

## 📌 Useful kubectl Commands

```bash
# View all resources
kubectl get all -n voting-app

# View pod logs
kubectl logs <pod-name> -n voting-app

# Go inside a pod
kubectl exec -it <pod-name> -n voting-app -- /bin/sh

# Scale deployment
kubectl scale deployment vote --replicas=5 -n voting-app

# Restart all deployments
kubectl rollout restart deployment -n voting-app

# Delete all pods (they auto-recreate)
kubectl delete pods --all -n voting-app

# Delete everything
kubectl delete all --all -n voting-app

# Delete entire namespace
kubectl delete namespace voting-app
```

---

## 🧹 Cleanup

```bash
# Delete entire project
kubectl delete namespace voting-app

# Stop socat
killall socat
```

---

## 👤 Author

**SHAIKH SHOAIBUDDIN**
- Role: Administrator / DevOps Learner
- Location: Hyderabad, Telangana
- Project: Kubernetes Voting App — Hands-on Learning

---

## 📄 License

This project is for **educational purposes**. The voting app Docker images are from [Docker Samples](https://github.com/dockersamples/example-voting-app).

---

## ⭐ If this helped you learn Kubernetes, give it a star! ⭐
