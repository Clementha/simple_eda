# Real-time Pub/Sub Demo

Event-Driven Architecture (EDA) using AWS serverless services for real-time message broadcasting.

## Architecture
- **DynamoDB**: Store WebSocket connection IDs
- **API Gateway REST**: Receive broadcast requests from admin
- **API Gateway WebSocket**: Real-time connections to subscribers
- **Lambda Functions**: REST handler + WebSocket connection manager
- **Web Pages**: Admin (publisher) + Subscribers (consumers)

## Event Flow
```
Admin Page → REST API → Lambda → DynamoDB → WebSocket API → All Subscribers
```

## Quick Deploy

1. **Prerequisites**:
   ```bash
   # Install AWS CLI and configure credentials
   aws configure
   # Install jq for JSON parsing
   brew install jq  # macOS
   ```

2. **Deploy**:
   ```bash
   chmod +x deploy.sh
   ./deploy.sh
   ```

3. **Start Local Server**:
   ```bash
   python3 -m http.server 8000
   ```

4. **Test**:
   - Admin: http://127.0.0.1:8000/admin.html
   - Subscribers: http://127.0.0.1:8000/subscriber.html (open multiple tabs)
   - Send message from Admin → all subscribers update instantly!

## Manual Deploy

```bash
# Deploy infrastructure
aws cloudformation deploy \
    --template-file websocket.yaml \
    --stack-name websocket-demo \
    --capabilities CAPABILITY_IAM

# Get API URLs
aws cloudformation describe-stacks --stack-name websocket-demo
```

## Free Tier Usage
- **Lambda**: 1M requests/month free ✅
- **API Gateway**: 1M REST + 1M WebSocket messages free ✅
- **DynamoDB**: 25GB + 25 read/write units free ✅
- **Estimated cost**: $0-2/month

## Clean Up
```bash
aws cloudformation delete-stack --stack-name websocket-demo
```

## Files
- `websocket.yaml`: Complete CloudFormation infrastructure
- `admin.html`: Admin interface (message publisher)
- `subscriber.html`: Subscriber interface (message consumers)
- `deploy.sh`: Automated deployment script

## EDA Benefits
- **Decoupled**: Admin doesn't know about individual subscribers
- **Scalable**: Add unlimited subscribers without changing admin
- **Real-time**: Instant event propagation
- **Resilient**: Individual failures don't affect the system