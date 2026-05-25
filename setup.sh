#!/bin/bash
# Volcano Bot - Quick Start Script for Local Testing
set -e

echo "🌋 Initializing Volcano Bot Local Environment..."

# 1. Create project structure if not exists
mkdir -p VolcanoBot/{agents,modes,core,tools,logs,data}
cd VolcanoBot

# 2. Create virtual environment
if [ ! -d "venv" ]; then
    echo "📦 Creating Python virtual environment..."
    python3 -m venv venv
fi

# 3. Activate and install dependencies
echo "🔧 Installing dependencies..."
source venv/bin/activate
pip install -q -r requirements.txt

# 4. Generate safe .env if missing
if [ ! -f ".env" ]; then
    echo "🔐 Generating safe .env from template..."
    cp .env.example .env
    # Auto-generate encryption key
    ENC_KEY=$(python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())")
    sed -i "s|ENCRYPTION_KEY_BASE64=.*|ENCRYPTION_KEY_BASE64=${ENC_KEY}|" .env
fi

# 5. Create sample historical data for backtesting (if needed)
if [ ! -f "data/historical_sample.csv" ]; then
    echo "📊 Generating sample backtest data..."
    python -c "
import pandas as pd, numpy as np, datetime as dt
dates = pd.date_range('2024-01-01', periods=1000, freq='1h')
df = pd.DataFrame({
    'timestamp': dates,
    'open': np.cumsum(np.random.randn(1000)) + 40000,
    'high': np.cumsum(np.random.randn(1000)) + 40100,
    'low': np.cumsum(np.random.randn(1000)) + 39900,
    'close': np.cumsum(np.random.randn(1000)) + 40050,
    'volume': np.random.exponential(100, 1000)
})
df.to_csv('data/historical_sample.csv', index=False)
print('✅ Sample data created: data/historical_sample.csv')
"
fi

# 6. Run in test mode
echo "🧪 Running Volcano Bot in TEST MODE (no real trades)..."
echo "💡 To run backtest: python tools/backtester.py"
echo "💡 To run live (after config): python main.py"
python main.py --test-mode 2>/dev/null || python tools/backtester.py

echo "✅ Setup complete. Check logs/ for output."
