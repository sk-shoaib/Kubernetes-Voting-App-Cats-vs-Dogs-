#!/bin/bash
echo "🚀 Deploying Voting App..."

echo "1️⃣  Creating Namespace..."
kubectl apply -f namespace/namespace.yml

echo "2️⃣  Applying Configs & Secrets..."
kubectl apply -f config/secret.yml
kubectl apply -f config/configmap.yml

echo "3️⃣  Deploying Database..."
kubectl apply -f database/postgres-service.yml
kubectl apply -f database/postgres-statefulset.yml

echo "4️⃣  Deploying Redis Cache..."
kubectl apply -f cache/redis-deployment.yml
kubectl apply -f cache/redis-service.yml

echo "⏳ Waiting 30s for DB & Redis to start..."
sleep 30

echo "5️⃣  Deploying Vote Frontend..."
kubectl apply -f frontend/vote-deployment.yml
kubectl apply -f frontend/vote-service.yml

echo "6️⃣  Deploying Worker & Result..."
kubectl apply -f backend/worker-deployment.yml
kubectl apply -f backend/result-deployment.yml
kubectl apply -f backend/result-service.yml

echo "7️⃣  Deploying Monitoring..."
kubectl apply -f monitoring/log-daemonset.yml
kubectl apply -f monitoring/cleanup-cronjob.yml

echo ""
echo "✅ Deployment Complete!"
echo "⏳ Waiting for pods to be ready..."
sleep 10
kubectl get all -n voting-app
echo ""
echo "🗳️  Vote UI:    kubectl port-forward svc/vote-svc 8080:80 -n voting-app --address 0.0.0.0"
echo "📊 Result UI:  kubectl port-forward svc/result-svc 9090:80 -n voting-app --address 0.0.0.0"
