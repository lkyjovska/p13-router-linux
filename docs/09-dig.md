# 9. Nombres e IPs: dig

!!! abstract "En una frase"
    El DNS es la **agenda de teléfonos** de internet. Con `dig` se pregunta en los dos sentidos: nombre → IP (**directo**) e IP → nombre (**inverso**, con `-x`).

```mermaid
flowchart LR
  N["Nombre<br/>google.com"] -->|"dig google.com<br/>registro A"| I["IP<br/>216.58.205.238"]
  I -->|"dig -x 216.58.205.238<br/>registro PTR"| R["Nombre inverso<br/>fra15s24-in-f14.1e100.net"]
  R -.->|"no es el mismo nombre:<br/>1e100.net es el dominio<br/>de los servidores de Google"| N
  classDef a fill:#DBEAFE,stroke:#1e3a5f,color:#111
  classDef b fill:#DCFCE7,stroke:#14532d,color:#111
  class N,R a
  class I b
```

!!! success "¿Hubo que instalar algo?"
    No: `dig` viene en el paquete **bind9-dnsutils**, que Debian 13 ya trae (`which dig && dpkg -S $(which dig)`).

## Directo: nombre → IP

🛡️ **chewie**

```bash
dig google.com
```

![dig google.com](img/52_dig_google.png)

| Línea | Qué dice |
|---|---|
| `status: NOERROR` | Ha ido bien |
| `google.com. IN A` | Pregunto por el registro **A** (la IP) |
| `154 IN A 216.58.205.238` | La IP. **154** = segundos que se puede guardar en caché (TTL) |
| `SERVER: 8.8.8.8#53` | Contestó el DNS de Google, puerto 53 |

## Ida y vuelta

```bash
dig +short google.com; dig +short -x 216.58.205.238
```

![ida y vuelta](img/53_dig_ida_vuelta.png)

!!! tip "Dos curiosidades"
    - La IP de google.com **cambia** cada poco: Google tiene muchísimos servidores y el DNS reparte. Es un **balanceador** gigante.
    - El nombre inverso **no es google.com**, sino `…1e100.net`. El registro A lo pone el dueño del **nombre** y el PTR el dueño de la **IP**. (1e100 = un *googol*; `fra` = Frankfurt.)

## Inverso de varias IP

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

!!! info "Si no sale nada"
    No todas las IP tienen nombre inverso, y las privadas (192.168.x.x) nunca lo tienen en internet.
