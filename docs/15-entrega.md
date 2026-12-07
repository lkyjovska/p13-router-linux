# 15. Archivos de la entrega

!!! abstract "En una frase"
    Una carpeta por ejercicio, bajada **directamente** de chewie (y de devops) al PC con `scp`.

🛡️ **chewie** → 🖥️ **PC**

```powershell
scp -r lenka@192.168.58.147:entrega D:\P13\
scp -P 2222 -r lenka@192.168.58.147:web D:\P13\entrega\ej2.4
```

`-P 2222` entra por la puerta del router que lleva a devops (el DNAT del ejercicio 2.2).

![carpeta de entrega](img/70_entrega.png)

| Carpeta | Qué hay | Descargar |
|---|---|---|
| ej2.2 | El router y su servicio | [router.sh](archivos/ej2.2/router.sh) · [router.service](archivos/ej2.2/router.service) |
| ej2.3 | Grabaciones `.pcap` (ping y traceroute) | En la carpeta de entrega |
| ej2.4 | Web dockerizada de devops | [compose.yaml](archivos/ej2.4/compose.yaml) |
| ej2.7 | Balanceador 75/25 (sección 5b) | [router.sh](archivos/ej2.7/router.sh) |
| ej2.8 | Límite de 1 Mbit/s (sección 6b) | [router.sh](archivos/ej2.8/router.sh) |
| ej2.9 | Dos WAN (sección 8) | [router.sh](archivos/ej2.9/router.sh) · [interfaces.aula](archivos/ej2.9/interfaces.aula) · [t10.conf](archivos/ej2.9/t10.conf) |
| ej2.10 | Reglas al levantar la red | [block-ping](archivos/ej2.10/block-ping) · [unblock-ping](archivos/ej2.10/unblock-ping) |

## Una grabación como ejemplo

```bash
tcpdump -nn -r ~/entrega/ej2.3/ping_google.pcap
```

![tcpdump -r](img/69_tcpdump_r.png)

Todo sale por **ens37** con la IP **.148**: la grabación demuestra el reparto de las dos WAN. 🎯
