---
name: whatsapp-api
description: Integration with WhatsApp Business Cloud API (Meta). Messaging, templates, HMAC-SHA256 webhooks, and customer service automation. Node.js and Python boilerplates.
risk: critical
source: community
date_added: '2026-03-06'
author: renat
tags:
- messaging
- whatsapp
- meta
- webhooks
tools:
- claude-code
- antigravity
- cursor
- gemini-cli
- codex-cli
---

# WhatsApp Cloud API - Professional Integration

## Overview

Integration with WhatsApp Business Cloud API (Meta). Includes messaging, templates, HMAC-SHA256 secure webhooks, and automation. Node.js and Python support.

## When to Use This Skill

- When the user mentions "whatsapp" or related topics
- When the user mentions "whatsapp business" or related topics
- When the user mentions "whatsapp api" or related topics
- When the user mentions "whatsapp chatbot" or related topics
- When the user mentions "whatsapp message" or related topics
- When the user mentions "whatsapp template" or related topics

## Do Not Use This Skill When

- The task is unrelated to the WhatsApp Cloud API
- A simpler, more specific tool can handle the request
- The user needs general-purpose assistance without domain expertise

## How It Works

This skill provides professional integration patterns for WhatsApp Business using the official Meta Cloud API. Supports Node.js/TypeScript and Python.

## Overview

The WhatsApp Cloud API is the official Meta API for sending and receiving messages via WhatsApp Business. As of October 2025, it is the only supported option (the On-Premises API has been deprecated).

**API Version:** Graph API v21.0 (2026)
**Base URL:** `https://graph.facebook.com/v21.0/{phone-number-id}/messages`
**Authentication:** Bearer Token (System User Token for production)

**Pricing 2026 (per conversation):**

| Category       | Cost              | When charged                            |
|----------------|-------------------|-----------------------------------------|
| Marketing      | $0.025-$0.1365    | Campaigns, promotions                   |
| Utility        | $0.004-$0.0456    | Order confirmations, updates            |
| Authentication | $0.004-$0.0456    | OTPs, password resets                   |
| Service        | FREE              | Responses within the 24h customer window|

**Prerequisites:**
- Meta Business Suite account (free)
- App in Meta for Developers with the WhatsApp product
- Verified phone number
- Permanent System User Token

If the user does not have a Meta Business account, refer to `references/setup-guide.md` for a complete setup guide.

---

## Decision Tree

Use this tree to determine the next step:

```
Does the user need initial setup?
├── YES → Read references/setup-guide.md
└── NO → Which language?
    ├── Node.js/TypeScript
    └── Python
    → What do they want to do?
       ├── Send messages → See "Message Types" section below
       ├── Receive messages → See "Webhooks" section below
       ├── Automate support → See "Automation" section below
       ├── WhatsApp Flows / Commerce → See "Advanced Features" section below
       ├── Manage templates → Read references/template-management.md
       └── Compliance / limits → See "Compliance & Quality" section below
```

To start a new project from scratch with a ready-made boilerplate, use the script:
```bash
python scripts/setup_project.py --language nodejs --path ./my-project

# Or for Python
python scripts/setup_project.py --language python --path ./my-project
```

---

## 1. Configure Environment Variables

```env
WHATSAPP_TOKEN=your_access_token_here
PHONE_NUMBER_ID=your_phone_number_id
WABA_ID=your_whatsapp_business_account_id
APP_SECRET=your_app_secret
VERIFY_TOKEN=custom_token_for_webhook
```

## 2. Send Simple Text Message

**Node.js/TypeScript:**
```typescript
import axios from 'axios';

const GRAPH_API = 'https://graph.facebook.com/v21.0';

async function sendText(to: string, message: string) {
  const response = await axios.post(
    `${GRAPH_API}/${process.env.PHONE_NUMBER_ID}/messages`,
    {
      messaging_product: 'whatsapp',
      to,
      type: 'text',
      text: { body: message }
    },
    { headers: { Authorization: `Bearer ${process.env.WHATSAPP_TOKEN}` } }
  );
  return response.data; // { messaging_product, contacts, messages: [{ id }] }
}
```

**Python:**
```python
import httpx
import os

GRAPH_API = "https://graph.facebook.com/v21.0"

async def send_text(to: str, message: str) -> dict:
    async with httpx.AsyncClient() as client:
        response = await client.post(
            f"{GRAPH_API}/{os.environ['PHONE_NUMBER_ID']}/messages",
            json={
                "messaging_product": "whatsapp",
                "to": to,
                "type": "text",
                "text": {"body": message}
            },
            headers={"Authorization": f"Bearer {os.environ['WHATSAPP_TOKEN']}"}
        )
        return response.json()  # {"messaging_product", "contacts", "messages": [{"id"}]}
```

## 3. Send Template Message (Outside 24H Window)

Templates are the only way to initiate a conversation with a customer. They must be approved by WhatsApp before use.

```json
{
  "messaging_product": "whatsapp",
  "to": "5511999999999",
  "type": "template",
  "template": {
    "name": "hello_world",
    "language": { "code": "en_US" },
    "components": [
      {
        "type": "body",
        "parameters": [
          { "type": "text", "text": "John" }
        ]
      }
    ]
  }
}
```

## 4. Verify Delivery

Use the test script to validate:
```bash
python scripts/send_test_message.py --to 5511999999999 --message "Integration test"
```

---

## Message Types

| Type               | Usage                                 | Limit            |
|--------------------|---------------------------------------|------------------|
| Text               | Simple text messages                  | 4096 chars       |
| Template           | Initiate conversation / outside 24h   | 1600 chars body  |
| Image              | Photos and images                     | 5MB              |
| Document           | PDFs, spreadsheets, docs              | 100MB            |
| Video              | Videos                                | 16MB             |
| Audio              | Voice messages                        | 16MB             |
| Interactive Button | Quick reply buttons                   | Max 3 buttons    |
| Interactive List   | Menu with options in sections         | Max 10 options   |
| Location           | Share location                        | lat/long         |
| Contact            | Share contact                         | vCard format     |
| Reaction           | React with emoji to a message         | 1 emoji          |

**Example - Interactive Buttons (Node.js):**
```typescript
async function sendButtons(to: string, body: string, buttons: Array<{id: string, title: string}>) {
  return axios.post(`${GRAPH_API}/${process.env.PHONE_NUMBER_ID}/messages`, {
    messaging_product: 'whatsapp',
    to,
    type: 'interactive',
    interactive: {
      type: 'button',
      body: { text: body },
      action: {
        buttons: buttons.map(b => ({
          type: 'reply',
          reply: { id: b.id, title: b.title }
        }))
      }
    }
  }, { headers: { Authorization: `Bearer ${process.env.WHATSAPP_TOKEN}` } });
}

// Usage:
await sendButtons('5511999999999', 'How can I help?', [
  { id: 'support', title: 'Support' },
  { id: 'sales', title: 'Sales' },
  { id: 'info', title: 'Information' }
]);
```

**For complete examples of all types in Node.js and Python**, read `references/message-types.md`.

---

## Webhooks

Webhooks allow you to receive messages and status updates in real-time.

### Verification (GET) - Mandatory

When you configure the webhook in Meta Developers, Meta sends a GET request to verify:

```typescript
// Node.js (Express)
app.get('/webhook', (req, res) => {
  const mode = req.query['hub.mode'];
  const token = req.query['hub.verify_token'];
  const challenge = req.query['hub.challenge'];

  if (mode === 'subscribe' && token === process.env.VERIFY_TOKEN) {
    res.status(200).send(challenge);
  } else {
    res.sendStatus(403);
  }
});
```

### Receiving Data (POST) - With HMAC-SHA256 Security

Every webhook notification comes signed in the `X-Hub-Signature-256` header. ALWAYS validate before processing:

```typescript
import crypto from 'crypto';

function validateSignature(rawBody: Buffer, signature: string): boolean {
  const expectedSig = crypto
    .createHmac('sha256', process.env.APP_SECRET!)
    .update(rawBody)
    .digest('hex');
  return crypto.timingSafeEqual(
    Buffer.from(`sha256=${expectedSig}`),
    Buffer.from(signature)
  );
}
```

**Important:** Use `crypto.timingSafeEqual` (Node.js) or `hmac.compare_digest` (Python) to prevent timing attacks. Never use simple string comparison.

### Received Events

- **messages** - Customer message (text, media, button, location)
- **statuses** - Status update (sent → delivered → read)
- **errors** - Delivery errors

**Requirements:**
- HTTPS endpoint with a valid SSL certificate
- Respond with HTTP 200 within 5 seconds
- Dev: use ngrok for local testing

**For complete setup with Node.js and Python examples**, read `references/webhook-setup.md`.

---

## Interactive Main Menu

Use buttons or lists to create a menu of options on the first interaction:

```python
# Python - Interactive List Menu

async def send_main_menu(to: str):
    await send_interactive_list(
        to=to,
        header="Welcome!",
        body="Select what you need:",
        button_text="View options",
        sections=[{
            "title": "Customer Service",
            "rows": [
                {"id": "support", "title": "Technical Support", "description": "Help with issues"},
                {"id": "sales", "title": "Sales", "description": "Explore our products"},
                {"id": "billing", "title": "Billing", "description": "Invoices and payments"},
            ]
        }]
    )
```

## State Machine for Flows

Manage conversations with a state machine. Each customer has a current state that determines how the next message will be processed:

```
START → MAIN_MENU → SUPPORT → WAITING_FOR_DETAILS → HUMAN_ESCALATION
                  → SALES → CATALOG → CHECKOUT
                  → BILLING → INVOICE_COPY
```

## The 24-Hour Window

- **Inside the window (24h after the customer's last message):** Can send any type of message for free.
- **Outside the window:** Only template messages allowed (charged by category).

## Integration with AI (Claude API)

Combine WhatsApp with AI for intelligent responses:
1. Receive message via webhook.
2. Send to AI API with conversation context.
3. Return response via WhatsApp.
4. Always keep human escalation available.

**For complete automation patterns**, read `references/automation-patterns.md`.

---

## WhatsApp Flows

Multi-screen interactive forms inside WhatsApp. Customers fill out fields without leaving the app. Defined in JSON with screens, components, and actions.
Use cases: registrations, scheduling, NPS surveys, product selection.

## Commerce & Catalog

Up to 500 products in the WhatsApp catalog. Send single-product or multi-product messages with in-app checkout.

## Template Management API

Create, list, and delete templates programmatically. Up to 6000 translations per account. Approval usually takes minutes.

## WhatsApp Channels

One-way broadcasting to unlimited subscribers. Located in the "Updates" tab of WhatsApp.

## Click-To-WhatsApp Ads

Facebook/Instagram ads with a button that opens a WhatsApp conversation. 99% open rate.

## Status Tracking

Track delivery: pending → server → device → read. Receive via status update webhooks.

**For full details on advanced features**, read `references/advanced-features.md`.
**For template management via API**, read `references/template-management.md`.

---

## Essential Checklist

- [ ] Explicit opt-in obtained before sending messages
- [ ] Opt-out mechanism implemented (keyword "STOP" or "UNSUBSCRIBE")
- [ ] Consent recorded with timestamp, method, and purpose
- [ ] Content complies with WhatsApp policies (no spam, no prohibited content)
- [ ] GDPR/Privacy compliance (legal basis defined, data subject rights)
- [ ] Appropriate message frequency (not excessive)
- [ ] Templates approved before use
- [ ] Business verification completed (for higher limits)

## Quality Rating

WhatsApp monitors the quality of your messages and assigns a rating:

| Rating    | Meaning                            | Action                            |
|-----------|------------------------------------|-----------------------------------|
| Green     | High quality, few blocks           | Maintain — eligible for upgrades  |
| Yellow    | Medium quality, needs attention    | Review content and frequency      |
| Red       | Low quality, risk of suspension    | Immediate action: reduce volume   |

**Positive signals:** High response rate, engagement, few blocks.
**Negative signals:** Blocks, spam reports, low engagement.

## Tier System (Message Limits)

As of October 2025, limits are per **Business Portfolio** (not per phone number):

| Tier         | Convos/24h    | How to achieve                           |
|--------------|---------------|------------------------------------------|
| Initial      | 250           | New / unverified account                 |
| Tier 1       | 1,000         | Auto-upgrade: 50%+ of limit for 7 days   |
| Tier 2       | 10,000        | Auto-upgrade: 50%+ of limit for 7 days   |
| Tier 3       | 100,000       | Auto-upgrade: 50%+ of limit for 7 days   |
| Unlimited    | Unlimited     | Auto-upgrade: 50%+ of limit for 7 days   |

**2026 Changes:** The 2K and 10K tiers will be removed. After business verification, an immediate limit of 100K applies.

**For the complete compliance guide**, read `references/compliance.md`.

---

## Troubleshooting

| Issue                          | Probable Cause                     | Solution                                   |
|--------------------------------|------------------------------------|--------------------------------------------|
| 401 Unauthorized               | Expired or invalid token           | Generate a new System User Token           |
| 400 Bad Request                | Malformed payload                  | Check JSON against documentation examples  |
| Template rejected              | Content violates policies          | Review and resubmit with changes           |
| Webhook not receiving          | Invalid URL or no HTTPS            | Use ngrok (dev) or valid SSL (prod)        |
| Rate limit exceeded            | Exceeded 80 msg/s                  | Implement a message queue with retry logic |
| Low quality rating             | Too many blocks/reports            | Reduce volume, improve content relevance   |
| Message not delivered          | Invalid number or not on WhatsApp  | Validate number before sending             |
| Number not verified            | OTP not completed                  | Repeat verification via SMS or phone call  |

To validate your configuration:
```bash
python scripts/validate_config.py
```

---

## References (Read as Needed)

| File                           | When to read                                      |
|--------------------------------|---------------------------------------------------|
| `references/setup-guide.md`    | Initial setup — create Meta account, config API   |
| `references/message-types.md`  | Complete examples of all message types            |
| `references/webhook-setup.md`  | Configure webhooks with HMAC security             |
| `references/automation-patterns.md` | Chatbots, queues, state machines, AI interop |
| `references/compliance.md`     | GDPR, opt-ins, quality rating, tier limits        |
| `references/api-reference.md`  | Endpoints, errors, rate limits, 2026 pricing      |
| `references/advanced-features.md` | Flows, Commerce, Channels, Ads, Tracking       |
| `references/template-management.md` | Template CRUD via API                        |

## Scripts

| Script                         | What it does                                      |
|--------------------------------|---------------------------------------------------|
| `scripts/setup_project.py`     | Creates project with boilerplate (Node.js or Py)  |
| `scripts/validate_config.py`   | Validates credentials and API connection          |
| `scripts/send_test_message.py` | Sends a test message to validate setup            |

## Boilerplate

| Directory                      | Content                                           |
|--------------------------------|---------------------------------------------------|
| `assets/boilerplate/nodejs/`   | Complete TypeScript/Express project               |
| `assets/boilerplate/python/`   | Complete Python/Flask project                     |
| `assets/examples/`             | JSON payload examples (templates, webhooks, flows)|

## Best Practices

- Provide clear, specific context about your project and requirements.
- Review all suggestions before applying them to production code.
- Combine with other complementary skills for comprehensive analysis.

## Limitations
- Use this skill only when the task clearly matches the scope described above.
- Do not treat the output as a substitute for environment-specific validation, testing, or expert review.
- Stop and ask for clarification if required inputs, permissions, safety boundaries, or success criteria are missing.
