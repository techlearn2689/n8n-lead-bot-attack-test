# n8n lead bot: built, attacked, fixed

The files from Video 1 on the **Clear to Deploy** YouTube channel: [n8n Tutorial: I Built a Lead Bot, Then Attacked It](https://youtu.be/IUR7BrnaDSw).

The bot receives enquiries from a website form, tidies them up and marks each one "call today" or "reply this week". Version 1 lets anybody in. Version 2 does not.

## What is here

| File | What it is |
|---|---|
| `enquiry-bot-v1-not-clear.json` | The first bot. It works, but it is **not safe**. Use it for practice only. |
| `enquiry-bot-v2-cleared.json` | The fixed bot, with a key check, input checks and formula protection. |
| `attack-list.sh` | The test attacks from the video. |

## Import a workflow

1. In n8n, create a new workflow.
2. Open the menu at the top right and choose **Import from File**.
3. Pick one of the `.json` files.

Version 2 also needs a key before it will run:

1. Open the **Website form** node.
2. Under Header Auth, create a new credential.
3. Set the name to `X-Form-Key` and the value to a long random key of your own.

Never put your real key in a public file or in code that runs in the visitor's browser.

## Run the attacks

**Only test systems you own.** Use a test copy of n8n, not your live one.

1. Open `attack-list.sh` and replace `YOUR-TEST-KEY` with your test key.
2. Activate both workflows in your test copy.
3. Run:

```bash
N8N_URL=http://127.0.0.1:5678 bash attack-list.sh
```

You need `bash`, `curl` and `bc`.

## What happened in our test

Tested on n8n 2.50.20, running locally.

| Attack | Version 1 | Version 2 |
|---|---|---|
| No key | Accepted | Refused (403) |
| Wrong key | No key check | Refused (403) |
| Junk or empty form | Accepted | Refused (400) |
| Spreadsheet formula in the name | Accepted | Made harmless |
| 200 fake enquiries, no key | All accepted | All refused (403) |
| 200 enquiries **with** the correct key | No key check | **All accepted** |

## Known limits

- Version 2 has no rate limit. Anybody who has the key can still flood it, so keep the key private and add a rate limit in front of n8n.
- The workflows stop at the confirmation step. They do not include a Google Sheets step, so add and test your own.
- These are teaching examples, not a finished product. Test your own copy before you use it.

All customers in these files are made up.
