<div dir="rtl">

# DarkWhisper

[English](README.md) · [سایت](https://whisker-site.vercel.app)

**گفتگو با مشتری، دور از چشم دیگران.**

دارک‌ویسپر میز پشتیبانی و CRM است که روی سرور خودتان اجرا می‌شود. گفتگوی سایت، ایمیل، واتساپ، تلگرام، اینستاگرام و بله در یک صندوق جمع می‌شوند و داشبورد تیم می‌تواند از اینترنت عمومی ناپدید شود.

| ویژگی | توضیح |
|---|---|
| داشبورد پنهان | در حالت خصوصی، غریبه‌ها به جای صفحهٔ ورود ۴۰۴ می‌بینند. تیم شما از راه WireGuard وارد می‌شود. |
| بدون گزارش به بیرون | Chatwoot نصب‌ها را به مرکز خودش گزارش می‌دهد. اینجا خاموش است و یک آزمون خاموش نگهش می‌دارد. |
| هوش مصنوعی با کلید خودتان | هر سرویس سازگار با OpenAI، مثل Ollama، vLLM، LiteLLM یا OpenRouter |
| CRM | شرکت، مخاطب، یادداشت، فیلد دلخواه و بخش‌بندی |
| بدون نسخهٔ پولی | محدودیت تعداد کاربر ندارد |

## شروع سریع

</div>

```bash
curl -fsSL https://raw.githubusercontent.com/maddixmhn/DarkWhisper/develop/deployment/install.sh | bash
```

<div dir="rtl">

فقط Docker با افزونهٔ compose لازم است. این فرمان رمزها را می‌سازد، همه چیز را راه می‌اندازد و نشانی را نشان می‌دهد. برای به‌روزرسانی، دوباره همان را اجرا کنید.

</div>

<div dir="rtl">

## حالت خصوصی

</div>

```bash
PUBLIC_HOST=chat.example.com VPN_PEERS=alice,bob \
docker compose -f docker-compose.production.yaml -f docker-compose.private.yaml up -d
docker compose exec wireguard /app/show-peer alice    # QR code for the WireGuard app
```

<div dir="rtl">

ابزارک گفتگو، مرکز راهنما و وب‌هوک کانال‌ها برای همه باز می‌مانند. داشبورد، `/super_admin` و API فقط از داخل تونل دیده می‌شوند. برنامهٔ موبایل و اسکریپت‌هایی که API را صدا می‌زنند هم به تونل نیاز دارند.

حالت خصوصی راه رسیدن به داشبورد را می‌بندد. پیام‌ها در پایگاه دادهٔ خودتان به‌صورت خوانا ذخیره می‌شوند؛ این رمزنگاری سرتاسری نیست.

SLA، گزارش ممیزی، ورود SAML و نقش سفارشی مال نسخهٔ پولی Chatwoot است و اینجا نیست.

## مجوز

MIT. انشعابی از [Chatwoot](https://github.com/chatwoot/chatwoot) است و به آن وابسته نیست. [LICENSE](LICENSE) · [گزارش امنیتی](SECURITY.md)

</div>
