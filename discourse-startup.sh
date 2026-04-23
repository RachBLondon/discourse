#!/bin/bash
# Discourse Development Environment Startup Script
# Run this in a CX workspace to start Discourse with visual browser access

set -e

echo "============================================================"
echo "  Discourse Development Environment Setup"
echo "============================================================"
echo ""

# Check if we're in the right directory
if [ ! -f "Gemfile" ] || [ ! -f "config/application.rb" ]; then
    echo "Error: Please run this script from the Discourse repository root"
    exit 1
fi

echo "Step 1: Starting system services (PostgreSQL & Redis)..."
if command -v service &> /dev/null; then
    sudo service postgresql start 2>/dev/null || echo "PostgreSQL may already be running"
    sudo service redis-server start 2>/dev/null || echo "Redis may already be running"
elif command -v systemctl &> /dev/null; then
    sudo systemctl start postgresql 2>/dev/null || echo "PostgreSQL may already be running"
    sudo systemctl start redis-server 2>/dev/null || echo "Redis may already be running"
fi

# Wait for services
sleep 2

echo ""
echo "Step 2: Setting up database..."
# Check if database exists
if ! psql -h localhost -U discourse -lqt 2>/dev/null | cut -d \| -f 1 | grep -qw discourse_development; then
    echo "  Creating database..."
    bin/rails db:create 2>/dev/null || echo "Database may already exist"
fi
echo "  Running migrations..."
bin/rails db:migrate

echo ""
echo "Step 3: Installing JavaScript dependencies..."
if [ ! -d "node_modules/.pnpm" ]; then
    pnpm install
fi

echo ""
echo "Step 4: Starting Discourse servers..."
echo "  - Rails API will start on port 3000"
echo "  - Ember CLI will start on port 4200"
echo ""

# Create a script to manage both servers
cat > /tmp/discourse-servers.sh << 'SERVEREOF'
#!/bin/bash
echo "Starting Rails server on port 3000..."
cd /workspace/discourse
bin/rails server -b 0.0.0.0 -p 3000 &
RAILS_PID=$!

echo "Starting Ember CLI on port 4200..."
sleep 5
bin/ember-cli &
EMBER_PID=$!

echo ""
echo "============================================================"
echo "  Discourse is now running!"
echo "============================================================"
echo ""
echo "  Rails API:    http://localhost:3000"
echo "  Ember Dev:    http://localhost:4200"
echo "  (The Ember dev server proxies API calls to Rails)"
echo ""
echo "  Press Ctrl+C to stop both servers"
echo "============================================================"
echo ""

# Wait for either process to exit
wait $RAILS_PID $EMBER_PID
SERVEREOF

chmod +x /tmp/discourse-servers.sh
/tmp/discourse-servers.sh
