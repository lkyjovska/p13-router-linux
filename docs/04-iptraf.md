# 4. Ver el tráfico en directo: iptraf-ng

!!! abstract "En una frase"
    **iptraf-ng** es un panel en la terminal que enseña, en tiempo real, cuánto tráfico pasa por cada tarjeta.

!!! tip "Analogía"
    Es el **contador de personas** de cada puerta de un centro comercial.

🛡️ **chewie** (con la ventana maximizada, necesita al menos 80 × 24)

```bash
sudo iptraf-ng
```

## Las 4 patas a la vez

Menú **General interface statistics**. Desde el PC se hace `curl` a 8880 (leia) y a 8888 (devops):

![4 patas](img/12_iptraf_general_completo.png)

ens38 (LAN) y ens39 (DMZ) suben de 0: cada visita ha pasado por **su** pata.

## Un filtro: solo la web de leia

**Filters → IP → Define new filter**, nombre `web-leia`, tecla **A** para añadir regla:

![regla](img/22_iptraf_regla_editada.png)

| Casilla | Valor | Por qué |
|---|---|---|
| Source | `0.0.0.0` / `0.0.0.0`, puerto `0` | Cualquiera puede ser el cliente |
| Destination | `192.168.11.2` / `255.255.255.255`, puerto `80` a `80` | Solo leia, solo web |
| TCP | `Y` | La web va por TCP |
| Include/Exclude | `I` | **Mostrar** solo esto |
| Match opposite | `Y` | Ver también las respuestas |

!!! warning "Las dos trampas"
    1. La **Y en mayúscula**. Con `y` no marca nada y el filtro no deja pasar nada.
    2. Después de editar, **vuelve a pulsar Apply filter**.

Después **Apply filter → web-leia** y **IP traffic monitor → All interfaces**:

![filtro funcionando](img/23_iptraf_filtro_funcionando.png)

Solo aparece la conversación PC ↔ leia:80. Todo lo demás está escondido.
