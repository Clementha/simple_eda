#!/bin/bash

# Deployment script for real-time pub/sub demo
STACK_NAME="websocket-demo"
REGION="us-east-1"  # Change to your preferred region

echo "🚀 Deploying Real-time Pub/Sub Demo..."

# Deploy CloudFormation stack
echo "📦 Creating CloudFormation stack..."
aws cloudformation deploy \
    --template-file websocket.yaml \
    --stack-name $STACK_NAME \
    --capabilities CAPABILITY_IAM \
    --region $REGION

if [ $? -ne 0 ]; then
    echo "❌ CloudFormation deployment failed"
    exit 1
fi

# Get stack outputs
echo "📋 Getting stack outputs..."
OUTPUTS=$(aws cloudformation describe-stacks --stack-name $STACK_NAME --region $REGION --query 'Stacks[0].Outputs' --output json)

REST_API_URL=$(echo $OUTPUTS | jq -r '.[] | select(.OutputKey=="RestApiURL") | .OutputValue')
WEBSOCKET_URL=$(echo $OUTPUTS | jq -r '.[] | select(.OutputKey=="WebSocketURL") | .OutputValue')

echo "🔧 Updating web pages with API URLs..."

# Update admin.html with REST API URL
sed "s|https://[^/]*.execute-api.[^/]*.amazonaws.com/prod|$REST_API_URL|g" admin.html > admin_updated.html
mv admin_updated.html admin.html

# Update subscriber.html with WebSocket URL
sed "s|wss://[^/]*.execute-api.[^/]*.amazonaws.com/prod|$WEBSOCKET_URL|g" subscriber.html > subscriber_updated.html
mv subscriber_updated.html subscriber.html

echo "✅ Deployment complete!"
echo ""
echo "🌐 URLs (serve with local HTTP server):"
echo "   python3 -m http.server 8000"
echo "   Admin Page: http://127.0.0.1:8000/admin.html"
echo "   Subscriber Page: http://127.0.0.1:8000/subscriber.html"
echo ""
echo "🧪 Testing:"
echo "   1. Open Admin page to broadcast messages"
echo "   2. Open Subscriber page(s) in multiple tabs/windows"
echo "   3. Send a message from Admin - all subscribers update instantly!"
echo ""
echo "🗑️  To delete everything:"
echo "   aws cloudformation delete-stack --stack-name $STACK_NAME --region $REGION"