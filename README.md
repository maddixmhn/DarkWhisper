<div align="center">

<img src="./public/brand-assets/logo.svg#gh-light-mode-only" alt="DarkWhisper" width="420"/>
<img src="./public/brand-assets/logo_dark.svg#gh-dark-mode-only" alt="DarkWhisper" width="420"/>

### Customer conversations nobody else can hear.

[![License: MIT](https://img.shields.io/badge/license-MIT-f2b84b?style=flat-square&labelColor=0d0f14)](./LICENSE)
[![Based on Chatwoot 4.21](https://img.shields.io/badge/based%20on-Chatwoot%204.21-f3ead7?style=flat-square&labelColor=0d0f14)](https://github.com/chatwoot/chatwoot)
[![CI](https://img.shields.io/github/actions/workflow/status/maddixmhn/DarkWhisper/ci.yml?style=flat-square&labelColor=0d0f14&label=tests)](https://github.com/maddixmhn/DarkWhisper/actions)

[Site](https://whisker-site.vercel.app) · [Quick start](#quick-start) · [Private mode](#private-mode) · [فارسی](#فارسی)

</div>

DarkWhisper is a support desk and CRM you run on your own server. Live chat, email, WhatsApp, Telegram, Instagram, Bale and more arrive in one inbox, and the dashboard your team works in can disappear from the public internet.

## Why another one

| | |
|---|---|
| **The dashboard is invisible** | In private mode, strangers get a 404 where the login page would be. Your team gets in through WireGuard. Customers notice nothing. |
| **It does not phone home** | Chatwoot reports installs to its own hub. Here that is off, and a test keeps it off. |
| **Your AI, your keys** | Any OpenAI-compatible endpoint: Ollama, vLLM, LiteLLM, OpenRouter. Answers can use your own help center. |
| **CRM included** | Companies, contacts, notes, custom fields and segments. |
| **Right-to-left is first class** | Persian and Arabic in the dashboard and the widget, with a proper typeface. |
| **No paid tier** | No seat limits. Chatwoot's commercial `enterprise/` code is not in this repository, and CI fails if it ever appears. |

## Quick start

```bash
git clone https://github.com/maddixmhn/DarkWhisper && cd DarkWhisper
cp .env.example .env        # set SECRET_KEY_BASE, FRONTEND_URL and the passwords
docker build -t ghcr.io/maddixmhn/darkwhisper:latest -f docker/Dockerfile .
docker compose -f docker-compose.production.yaml run --rm rails bundle exec rails db:chatwoot_prepare
docker compose -f docker-compose.production.yaml up -d
```

## Private mode

```bash
PUBLIC_HOST=chat.example.com VPN_PEERS=alice,bob \
docker compose -f docker-compose.production.yaml -f docker-compose.private.yaml up -d
docker compose exec wireguard /app/show-peer alice    # QR code for the WireGuard app
```

| Who | Sees |
|---|---|
| Anyone | The chat widget, help center, surveys and channel webhooks |
| Your team, in the tunnel | Everything, at the same address |
| Everyone else asking for `/app`, `/super_admin` or the API | `404` |

CI proves this on every change with a real WireGuard client, including forged headers and path tricks. Two limits: the mobile app needs the tunnel too, and so do scripts that call the account API.

Private mode protects the way to your dashboard. Messages are stored readable in your own database; this is not end-to-end encryption.

## What is not here

SLA policies, audit logs, SAML sign-in and custom roles belong to Chatwoot's paid edition. We would rather write our own than pretend.

## Coming from Whisker

DarkWhisper is the new name of Whisker. Your database, settings and widget code keep working; the old repository address redirects here.

## Upstream and friends

Once a month a workflow compares us with Chatwoot and with [similar projects](./upstream/README.md), and proposes updates. A person merges them.

## فارسی

<div dir="rtl">

دارک‌ویسپر میز پشتیبانی و CRM شماست، روی سرور خودتان. گفت‌وگوی سایت، ایمیل، واتساپ، تلگرام، اینستاگرام و بله در یک صندوق جمع می‌شوند.

در «حالت خصوصی»، داشبورد از اینترنت عمومی ناپدید می‌شود: غریبه‌ها به جای صفحهٔ ورود، ۴۰۴ می‌بینند و تیم شما از راه WireGuard وارد می‌شود. برای مشتری هیچ چیز عوض نمی‌شود.

</div>

## License

MIT. A fork of [Chatwoot](https://github.com/chatwoot/chatwoot), © 2017–2026 Chatwoot Inc.; its notice is kept in [LICENSE](./LICENSE). DarkWhisper is not affiliated with Chatwoot. Security reports: [SECURITY.md](./SECURITY.md).

Powered by Maddix
