# StepStones CRM — WhatsApp Lead Capture: Go-Live Guide
Follow these in order. Items marked **[You/Meta]** need your Meta login or Meta's
review; **[Client]** needs the client's cooperation; **[CRM]** is done inside your
portal. The build is finished — this is purely the Meta go-live process.

--------------------------------------------------------------------------------
## STAGE 1 — Publish your app to Live  [You/Meta]  (~10 min)
Why: in Development mode Meta only delivers test webhooks. Live mode is required
for real messages.

1. developers.facebook.com → your app **Stepstones CRM**.
2. Left menu → **App settings → Basic**.
   - Fill **Privacy Policy URL** (required to publish) — e.g. a privacy page on
     your website, https://stepstones... /privacy.
   - Fill **Category** (e.g. "Business and pages") and **App icon** if asked.
   - Click **Save changes**.
3. Top of the screen there is an **App Mode** toggle: **Development → Live**.
   Flip it to **Live**. (If it refuses, it will tell you what's missing —
   usually the Privacy Policy URL or Business Verification below.)

--------------------------------------------------------------------------------
## STAGE 2 — Business Verification  [You/Meta]  (Meta takes 1–5 days)
Why: required before Meta grants WhatsApp messaging to the public.

1. business.facebook.com → **Business settings** (gear).
2. Left → **Security Centre** (you have been here) → **Business verification**.
3. Start verification for **Stepstones Digital**. You'll upload a business
   document (GST certificate / incorporation / utility bill) and confirm a
   business phone/email. Submit and wait for Meta's approval email.

--------------------------------------------------------------------------------
## STAGE 3 — App Review: whatsapp_business_messaging  [You/Meta]  (1–5 days)
Why: gives your app **Advanced Access** so it can receive messages from any
user, not just your 5 test numbers.

1. developers.facebook.com → app → left menu **App review → Permissions and
   features** (or the WhatsApp use case → **Permissions and features**).
2. Find **whatsapp_business_messaging** → click **Request advanced access**.
3. Also request **whatsapp_business_management** (advanced) if shown.
4. Provide the short use-case description and (if asked) a screencast showing a
   user messaging a WhatsApp number and the message appearing in your CRM Leads.
   (You can record the test-number flow for this.)
5. Submit. Wait for approval.

--------------------------------------------------------------------------------
## STAGE 4 — Connect the client's REAL WhatsApp number  [You/Client]
Why: Click-to-WhatsApp ads send messages to the client's real number. To receive
them on the webhook, the number must be on the WhatsApp **Cloud API**.

Two cases:

### Case A — number already on Cloud API
Nothing to migrate. Note its **phone_number_id** (Meta → WhatsApp → API Setup for
that WABA) and skip to Stage 5.

### Case B — number is in the normal WhatsApp Business App  (most clients)
Use **Coexistence** so the client keeps chatting in their app while your webhook
also gets a copy:
1. In your app → WhatsApp use case → **Quickstart / API Setup** → **Add phone
   number** → choose **"Connect a number you already use on the WhatsApp Business
   app"** (Coexistence / Embedded Signup).
2. Select the client's **Business portfolio / WABA** (or create/attach it under
   Stepstones Digital).
3. Enter the client's number → the **client approves the connection from inside
   their WhatsApp Business app** (Settings → Linked devices / the approval prompt
   Meta sends). **[Client action required]**
4. After approval the number appears under a WABA with a **phone_number_id**.

--------------------------------------------------------------------------------
## STAGE 5 — Subscribe the WABA + map in the CRM  [You/Meta] + [CRM]
1. Make sure the client's **WABA is subscribed to your app** (it inherits the
   webhook you already configured; your System User token already opted into
   "all current and future WhatsApp accounts", so new WABAs are covered). If a
   specific WABA isn't subscribed, do it via WhatsApp → Configuration for that
   account, same callback URL:
   `https://kiwyasoqgsydpofaffyp.functions.supabase.co/wa-webhook`
2. In the portal → **Ad Analytics → 💬 WhatsApp**:
   - **WhatsApp number → client**: paste the client's real **phone_number_id**,
     pick the client, **+ Map number**.
   - **Meta ad → project**: for each Click-to-WhatsApp ad, paste the **ad_id**,
     pick the project (and campaign id), **+ Map ad**.
   (Find ad_id in Ads Manager → your CTWA ad → it's the numeric Ad ID.)

--------------------------------------------------------------------------------
## STAGE 6 — Test a real Click-to-WhatsApp lead  [You]
1. From a phone, open the client's live CTWA ad → tap **Send message** → send text.
2. Portal → **Leads** → **💬 WhatsApp** filter.
3. The enquiry appears in real time: sender, message, time, **client**, **project**,
   **ad headline**, **campaign**. Done.

--------------------------------------------------------------------------------
## Repeat per client
For every project/client you run ads for: Stage 4 (connect their number) + Stage 5
(map number→client and ads→projects). Stages 1–3 are one-time for your app.

## Timeline reality
- App Live + Privacy URL: minutes.
- Business Verification: Meta 1–5 days.
- App Review (whatsapp_business_messaging): Meta 1–5 days.
- Per-client number connect: minutes once the client approves.

Until Business Verification + App Review are approved, only your test number
works. Everything in the CRM is already built and waiting.
