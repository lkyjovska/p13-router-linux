# 11. Limitar la LAN a 1 Mbit/s: hashlimit

!!! abstract "En una frase"
    Cada equipo de la LAN puede **subir como mucho 1 Mbit/s** a internet. Lo que se pasa, el router lo tira.

!!! tip "Analogía"
    Un **grifo con contador** por cada vecino: cada uno puede llenar 125 kB por segundo. Lo que sobra va al desagüe y el vecino, al ver que se le pierde agua, abre menos el grifo (eso hace TCP solo).

## ¿En qué cadena va?

| Cadena | ¿Sirve? | Por qué |
|---|---|---|
| INPUT | ❌ | Es lo que va **al router**. Lo de devops no se queda en chewie |
| OUTPUT | ❌ | Es lo que **sale del router**, no lo que viene de la LAN |
| **FORWARD** | ✅ | Es lo que **atraviesa** el router: justo esto |

```mermaid
flowchart LR
  D["devops-lenka<br/>192.168.10.2<br/>sube un archivo"] --> F{"chewie: cadena FORWARD<br/>¿viene de la LAN y sale por ens33?"}
  F -->|"no"| OK["pasa sin límite"]
  F -->|"sí"| H{"hashlimit<br/>contador para ESA IP<br/>¿supera 125 kB/s?"}
  H -->|"no (dentro del cupo)"| OK2["pasa a internet"]
  H -->|"sí (sobra)"| X["DROP<br/>TCP nota pérdidas y frena"]
  X -.->|"la velocidad baja a ~1 Mbit/s"| D
  classDef ok fill:#DCFCE7,stroke:#14532d,color:#111
  classDef no fill:#FEE2E2,stroke:#7f1d1d,color:#111
  class OK,OK2 ok
  class X no
```

## La regla

🛡️ **chewie**

```bash
sudo iptables -A FORWARD -s 192.168.10.0/24 -o ens33 \
  -m hashlimit --hashlimit-name lan_salida --hashlimit-mode srcip \
  --hashlimit-above 125kb/s -j DROP
```

| Trozo | Para qué |
|---|---|
| `-s 192.168.10.0/24 -o ens33` | Solo lo de la LAN que sale a internet |
| `--hashlimit-mode srcip` | Un contador **por cada IP**: cada equipo tiene su cupo |
| `--hashlimit-above 125kb/s` | 125 kilo**bytes**/s × 8 = 1000 kbit/s = **1 Mbit/s** |
| `-j DROP` | Lo que sobra, a la basura |

## La prueba: subir 5 MB desde devops

💼 **devops**

```bash
head -c 5000000 /dev/urandom > /tmp/prueba5M
curl -s -o /dev/null -w "%{speed_upload}\n" --data-binary @/tmp/prueba5M https://speed.cloudflare.com/__up \
  | awk '{printf "%.1f Mbit/s\n", $1*8/1000000}'
```

=== "Sin la regla"
    ![sin límite](img/54_subida_sin.png)

=== "Con la regla"
    ![con límite](img/55_subida_con.png)

![paquetes tirados](img/56_drop.png)

**4,6 → 1,0 Mbit/s** ✅ y 195 paquetes tirados. Está en `router.sh` (sección 6b), así que **sobrevive a los reinicios**. 📥 [router.sh](archivos/ej2.8/router.sh)
