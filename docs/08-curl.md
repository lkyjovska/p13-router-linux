# 8. ¿Llego a internet? ¿A qué velocidad? curl

!!! abstract "En una frase"
    Desde **devops** (dentro de la LAN) se comprueba con `curl` que el router le deja llegar a varias webs, y se mide la velocidad de bajada.

!!! tip "Analogía"
    `curl` es mandar a alguien a llamar a la puerta de una web y que vuelva con un papelito: **qué le contestaron**, **quién abrió** y **cuánto tardó**.

## Cinco webs de una vez

💼 **devops**

```bash
for s in www.speedtest.net www.google.com www.wikipedia.org www.debian.org www.github.com; do
  printf "%-22s " $s
  curl -s -o /dev/null -m 5 -w "%{http_code}  %{remote_ip}  %{time_total}s\n" https://$s
done
```

![curl a cinco webs](img/50_curl_webs.png)

| Código | Qué quiere decir |
|---|---|
| **200** | Todo bien, aquí tienes la página |
| **301** | «Me he mudado, ve a esta otra dirección» (también es acceso correcto) |
| **000** | No contestó nadie: así se vería una web **bloqueada** por el router |

## Velocidad de bajada

Speedtest.net necesita navegador, y las VM no tienen escritorio. Se hace lo mismo bajando 10 MB del servidor de velocidad de Cloudflare:

💼 **devops**

```bash
curl -s -o /dev/null -w "%{speed_download}\n" "https://speed.cloudflare.com/__down?bytes=10000000" \
  | awk '{printf "%.1f Mbit/s\n", $1*8/1000000}'
```

![bajada](img/51_bajada.png)

!!! info "¿Por qué ×8?"
    curl da la velocidad en **bytes** por segundo y las velocidades de internet se dicen en **bits**. 1 byte = 8 bits.
