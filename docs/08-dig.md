# 8. El nombre de una IP: dig

!!! abstract "En una frase"
    Normalmente preguntas «¿qué IP tiene google.com?». Con `dig -x` preguntas **al revés**: «¿cómo se llama esta IP?».

!!! tip "Analogía"
    Es la **guía telefónica inversa**: tienes el número y buscas el nombre del dueño.

🛡️ **chewie**

```bash
dig -x 8.8.8.8 +short
dig -x 1.1.1.1 +short
```

![dig -x](img/41_dig_x.png)

| IP | Nombre |
|---|---|
| 8.8.8.8 | `dns.google.` |
| 1.1.1.1 | `one.one.one.one.` |
| 9.9.9.9 | `dns9.quad9.net.` |
| 157.240.5.60 | `whatsapp-cdn-shv-01-mad2.fbcdn.net.` (WhatsApp en Madrid) |

Por dentro, el DNS da la vuelta a la IP (`8.8.8.8.in-addr.arpa`) y busca un registro **PTR** (*pointer*).

!!! info "Si no sale nada"
    No todas las IP tienen nombre inverso, y las privadas (192.168.x.x) nunca lo tienen en internet.
