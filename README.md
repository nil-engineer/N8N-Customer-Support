# AI Customer Support with Human Approval (n8n)

An n8n system that reads new support emails from Gmail, classifies them, drafts a reply using a knowledge base, and asks a person to approve it on Telegram before sending.

## How it works

1. **Main Orchestrator** checks Gmail on a schedule for up to 10 unread inbox emails from the last day, skipping promotions and automated senders.
2. **Classifier Agent** (Gemini) assigns a category (billing, technical, general, complaint), urgency and confidence.
3. If confidence is **0.8 or lower**, a Telegram alert asks for manual handling and the case is logged in Airtable.
4. Otherwise, **Reply Builder** looks up the customer in Airtable, searches the Supabase knowledge base and drafts a reply.
5. **HITL Approval Agent** sends the draft to Telegram with Approve and Reject buttons, waits up to 2 minutes, and logs the result in Airtable.

The orchestrator calls the other three workflows through local webhooks:

| Workflow file (in `workflows/`) | Webhook path |
|---|---|
| `Customer Support - Main Orchestrator.json` | none (scheduled) |
| `Customer Support - Classifier Agent.json` | `/webhook/classify` |
| `Customer Support - Reply Builder.json` | `/webhook/build-reply` |
| `Customer Support - HITL Approval Agent.json` | `/webhook/hitl` |

## Requirements

- n8n running at `http://localhost:5678` (or change the URLs in the orchestrator)
- Credentials for Gmail (OAuth2), Telegram (bot token), Google Gemini, Airtable (personal access token) and Supabase
- A Supabase vector table named `knowledge_base` with a `match_documents` function, already filled with your articles (the loading workflow is not included)
- For approving from another device, n8n must be reachable at the address used in the approval links

## Airtable tables

**Customers:** `Email`, `Name`, `Tier`, `Account Status`, `Notes`

**Support Audit Log:** `Session ID`, `Email From`, `Email Subject`, `Category`, `Confidence`, `Urgency`, `Draft Reply`, `Final Reply`, `Status`, `Approved At`

`Status` options: `received`, `sent`, `rejected`, `escalated_low_confidence`, `send_failed`

## Setup

1. Import the four JSON files into n8n.
2. Create the credentials and select them in each node that needs one.
3. Replace these placeholders:
   - `YOUR_TELEGRAM_CHAT_ID`
   - `YOUR_AIRTABLE_BASE_ID`
   - `YOUR_AUDIT_LOG_TABLE_ID`
   - `YOUR_CUSTOMERS_TABLE_ID`
4. Activate the three webhook workflows first, then the Main Orchestrator.
