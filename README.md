# NexusFlow

**Blockchain-backed payment continuity system — routes transactions through liquidity pools when bank servers go down.**

---

## What it does

NexusFlow is a payment fallback system. It monitors live bank server status, and when a bank is unavailable, automatically routes the payment through a network of blockchain liquidity pools instead. Once the bank recovers, outstanding debts are settled back on-chain.

Think of it as a payment rail with a backup parachute.

---

## Architecture

```
                        ┌─────────────────┐
                        │  Bank Simulator  │
                        └────────┬────────┘
                                 │ HTTP poll
                                 ▼
┌──────────────┐    Kafka    ┌──────────────────┐
│  Agent 1     │────────────▶│  Agent 2          │
│ Bank Monitor │ bank_server │ Transaction Router│───▶ FastAPI (port 8000)
└──────────────┘             └────────┬─────────┘
                                      │
                            ┌─────────▼─────────┐
                            │  Agent 3           │
                            │ Liquidity Optimizer│───▶ LangGraph credit scoring
                            └─────────┬─────────┘
                                      │
                            ┌─────────▼─────────┐
                            │  React Frontend    │
                            │ (Vite + TypeScript)│───▶ Wallet (MetaMask)
                            └───────────────────┘
```

### Components

**Agent 1 — Bank Monitor**
Polls a bank simulator API every 5 seconds and publishes real-time bank availability (up/down) to Kafka for SBI, Axis Bank, and ICICI.

**Agent 2 — Transaction Router**  
Listens for bank status updates and incoming payment requests from Redis. If a bank is up, it processes the transaction normally. If down, it calls the `fallbackPayWithCrossPools()` function on-chain to route payment through the liquidity pools. Also manages debt recovery when banks come back online.

**Agent 3 — Liquidity Optimizer**  
Fetches real-time pool data, calculates credit scores using a multi-factor pipeline (staking amount, debt ratio, pool diversification), and dynamically adjusts collateral requirements.

**Smart Contracts (Solidity)**
- `PoolFactory` — deploys and tracks regional liquidity pools
- `LiquidityPool` — manages staking, fallback payments, debt, and rewards per pool
- `LPERC20` — LP token for pool share tracking
- `SimpleStakingToken` — ERC20 token used for staking

**Frontend (React + Vite + TypeScript)**
Users connect MetaMask, view pools with live stats, stake tokens, initiate fallback payments, repay debts, and manage their portfolio.

---

## Quick Start

```bash
# Prerequisites: Node.js 18+, Python 3.8+, Docker

# 1. Compile contracts
cd truffle-project
truffle compile
cd ..

# 2. Install frontend deps
npm install

# 3. Set up environment
cp .env.example .env
# Edit .env with your Kafka, Redis, and contract addresses

# 4. Run with Docker
docker-compose up --build
```

Or run agents individually:
```bash
# Terminal 1: Bank Monitor
python agent1/agent.py

# Terminal 2: Transaction Router
uvicorn agent2.agent:app --port 8000

# Terminal 3: Liquidity Optimizer
python agent3/agent.py

# Terminal 4: Frontend
npm run dev
```

---

## Tech Stack

| Layer | Tech |
|-------|------|
| Frontend | React 19, TypeScript, Vite, Tailwind CSS |
| Smart Contracts | Solidity 0.8.19, Truffle |
| Agents | Python, FastAPI, Kafka, Redis, LangGraph |
| Infra | Docker, Docker Compose |

---

## Status

Working prototype. The core payment fallback flow is functional — bank monitoring → transaction routing → pool fallback → debt recovery. The pool optimization logic in Agent 3 is basic and the contracts need a proper test suite before any real deployment.

---

## What I'd add next

- Hardhat migration with automated testing
- Cross-pool liquidity rebalancing
- Proper production error handling
- Real bank API integration (instead of simulator)
