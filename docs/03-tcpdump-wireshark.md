# 3. Grabar el tráfico: tcpdump y Wireshark

!!! abstract "En una frase"
    **tcpdump** graba los paquetes que pasan por chewie en un fichero `.pcap`, y **Wireshark** lo abre en el PC para verlo bonito.

!!! tip "Analogía"
    tcpdump sin `-w` es mirar la **cámara de seguridad en directo**: lo que pasa, se pierde. Con `-w` **grabas el vídeo** y luego lo ves tantas veces como quieras, en el reproductor que quieras.

```mermaid
flowchart LR
  A["tcpdump -w<br/>en chewie-lenka"] -->|graba| B["captura_web_8880.pcap<br/>(fichero binario)"]
  B -->|"scp (copia por SSH)"| C["D:\P13-Router\chewie\<br/>en el PC"]
  C --> D["Wireshark<br/>(gráfico, en el PC)"]
  B --> E["tshark -r<br/>(texto, en chewie)"]
  B --> F["tcpdump -r<br/>(texto, en chewie)"]
```

## Paso 1 · Grabar

🛡️ **chewie**

```bash
sudo tcpdump -i any -nn -s 0 -w ~/captura_web_8880.pcap 'tcp port 8880 or (host 192.168.11.2 and tcp port 80)'
```

| Trozo | Qué significa |
|---|---|
| `-i any` | Escucha en **todas** las tarjetas |
| `-nn` | No traduzcas IPs ni puertos a nombres |
| `-s 0` | Guarda el paquete **entero** |
| `-w fichero.pcap` | **Escribe** en un fichero (no en pantalla) |
| `'tcp port 8880 or …'` | Solo la visita a la web de leia |

## Paso 2 · Provocar tráfico

🖥️ **PC**

```powershell
curl.exe http://192.168.50.10:8880
```

Vuelve a chewie y pulsa **Ctrl + C**:

![20 paquetes](img/03_tcpdump_w_20paquetes.png)

## Paso 3 · Llevarlo al PC

🖥️ **PC**

```powershell
scp lenka@192.168.50.10:~/captura_web_8880.pcap D:\P13-Router\chewie\
```

## Paso 4 · Abrirlo en Wireshark

Doble clic en el `.pcap`. Escribe `http` en la barra de filtro:

![filtro http](img/06_wireshark_filtro_http.png)

!!! success "Se ve el DNAT"
    Cada petición sale **dos veces**: primero hacia chewie (`50.10:8880`) y luego hacia leia (`11.2:80`). Es el mismo paquete antes y después de que el portero cambie el destino.

Clic derecho → **Seguir → Flujo TCP**. En rojo lo que pide el PC, en azul lo que contesta leia:

![flujo tcp](img/07_wireshark_flujo_tcp.png)

!!! warning "HTTP va sin cifrar"
    Se puede leer la página entera. Con HTTPS solo se verían datos cifrados.

## Bonus · Lo mismo sin entorno gráfico (TShark)

🛡️ **chewie**

```bash
tshark -r ~/captura_web_8880.pcap -Y http
tshark -r ~/captura_web_8880.pcap -q -z follow,tcp,ascii,0
```
