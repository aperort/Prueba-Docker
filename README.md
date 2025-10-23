# 🧭 Práctica DNS: Configuración de un Servidor

**Autor:** Alfonos Perales Ortiz  
**Repositorio:** `dns-paso-a-paso`

---

## Descripción
Este repositorio documenta la práctica de instalación, configuración y verificación de un servidor DNS usando **Bind9**. El despliegue está automatizado con **Vagrant** y un script de provisión `bootstrap.sh`. La documentación está en `doc/` y todas las configuraciones se mantienen en `config/`.

El objetivo es:
- Configurar un servidor DNS maestro para una zona local (por ejemplo `tunombre.test`).
- Crear zonas de resolución directa e inversa.
- Automatizar despliegue con Vagrant y bootstrap.
- Verificar funcionamiento con `dig` y `nslookup`.
- Mantener control de versiones (mínimo 10 commits).

---

## 🛠️ Herramientas necesarias
Asegúrate de tener instaladas las siguientes herramientas en la máquina anfitriona:

- **VirtualBox** (o cualquier hipervisor compatible)
- **Vagrant**
- **Git** (y cuenta en GitHub)
- **Editor de texto/IDE** (recomendado: VS Code)
- Conexión a internet para descargar Vagrant boxes y paquetes

> Dentro de la VM se instalará:
> - `bind9`
> - `bind9utils`
> - `bind9-doc`
> (Distribución recomendada: Debian / Ubuntu)

---

## 📁 Estructura del repositorio

```
dns-paso-a-paso/
│
├── Vagrantfile              # Configuración de la VM
├── bootstrap.sh             # Script de provisión (instalación y despliegue)
├── config/                  # Ficheros de configuración que se copiarán al servidor
│   ├── named.conf.options
│   ├── named.conf.local
│   ├── tunombre.test.dns
│   └── tunombre.test.rev
├── doc/
│   └── README.md            # Documentación, capturas y explicaciones paso a paso
├── .gitignore
└── README.md                # Este fichero
```



## Pasos a seguir
Lo primero antes de empezar es comprobar que tenemos bien configurado el vagrantfile. Es importante configurar bien la ip ya que si no lo haceos, vagrantfile se creará por defecto con el adaptador puente NAT y con ese ajuste no podremos realizar bien la práctica.
Una vez realizada la configuración comenzaremos editando el archivo named. Poniendo la siguiente línea. " OPTIONS = "-u bind -4". Esto sirve para poder decirle a Bind que solo vamos a utilizar IPv4.


El primer paso para la creación del servidor DNS es editar el archivo named.conf.options, ubicado en "/etc/bind" para poder configurar las opciones globales del servidor, como las direcciones IP desde las que aceptará consultas, los servidores DNS a los que reenviará las solicitudes no resueltas (forwarders), y otras directivas de seguridad y rendimiento.

![Captura named.conf.option](Images/Editando-named.conf.options.png)
![Captura named.conf.option2](Images/Editando-named.conf.options2.png)
Tras comprobar que la configuración está bien realizada, continuamos con la edición del archivo named.conf.local. Este archivo vamos a editarlo una primera vez para crear el archivo de zona de resolución directa y después otra vez para crear el archivo de zona de resolución inversa.

![Captura named.conf.local](Images/editando-named.conf.local.png)
Aquí es la primera vez que editamos el archivo named.conf.local y le hemos dicho que el archivo de zona de resoluciónd directa está en la ubicación /var/lib/bind/alfonso.test.dns.

Una vez terminada esta parte, crearemos el archivo y lo editaremos de la siguiente manera:

![Captura alfonso.test.dns](Images/Editando-alfonso.test.dns.png)
El siguiente paso será volver a editar el archivo named.conf.local para decirle en que ubicación estará el archivo de zona de resolución inversa.

![Captura named.conf.local2](Images/editando-named.conf.local2.png)
Una vez configurado y guardado pasamos a crear el archivo de zona.

El archivo de la zona de resolución inversa debe tener el siguiente aspecto:

![Captura alfonso.test.rev](Images/Editando-alfonso.test.rev.png)

## Comprobaciones
Lo primero es comprobar con el comando checkzone si está bien escrito todo y no hay ningún error.

![Captura Comprobaciones-Checkzone](Images/Comprobaciones-OK.png)
Una vez que estén correctos, reiniciaremos el sistema con bind9 y comprobaremos su estado.

![Captura Comprobaciones-Estado](Images/Estado-OK.png)

Ahora pasaremos a comprobar que funciona el servidor con los comandos dig y nsloockup.

![Captura Comprobaciones-Dig](Images/digwindows.png)
![Captura Comprobación Nsloockup](Images/nslookupwindows.png)

---

---

## 🧩 Cuestiones finales

### 1️⃣ ¿Qué pasará si un cliente de una red diferente a la tuya intenta usar tu DNS? ¿Le funcionará? ¿Por qué, en qué parte de la configuración puede verse?
Normalmente **no** le funcionará. En `named.conf.options` se define una ACL (por ejemplo `acl "confiables" { 192.168.X.0/24; };`) y la directiva `allow-recursion { confiables; };` que permite consultas recursivas **solo** a los hosts de esa lista.  
Además, el servidor puede estar detrás de un firewall que bloquee el puerto 53. Si un cliente externo no está en la ACL, recibirá un rechazo o solo respuestas no recursivas.

---

### 2️⃣ ¿Por qué tenemos que permitir las consultas recursivas en la configuración?
Porque los clientes normalmente no conocen toda la cadena de resolución, así que necesitan que el servidor realice las consultas por ellos.  
Sin recursión, solo respondería a los dominios que administra directamente.  
Por seguridad, la recursión debe limitarse a redes o hosts **confiables**, evitando convertir el servidor en un *open resolver*.

---

### 3️⃣ ¿El servidor DNS que acabáis de montar es autoritativo? ¿Por qué?
Sí, **para las zonas declaradas como `type master`** en `named.conf.local` (por ejemplo, `tunombre.test`).  
Un servidor autoritativo responde con datos propios de sus archivos de zona (SOA, NS, A, PTR) sin consultar a otros servidores.

---

### 4️⃣ ¿Dónde podemos encontrar la directiva `$ORIGIN` y para qué sirve?
La directiva `$ORIGIN` aparece en los **archivos de zona** (como `/var/lib/bind/tunombre.test.dns`) y define el **dominio base** para los nombres relativos dentro del archivo.  
Por ejemplo, si `$ORIGIN tunombre.test.`, el registro `www` equivale a `www.tunombre.test.`.

---

### 5️⃣ ¿Una zona es idéntica a un dominio?
No exactamente.  
Un **dominio** es un nombre en el espacio DNS (por ejemplo `example.com`), mientras que una **zona** es la parte del espacio que un servidor administra directamente.  
Un dominio puede coincidir con una zona o subdividirse en varias zonas delegadas.

---

### 6️⃣ ¿Cuántos servidores raíz existen?
Existen **13 identificadores raíz oficiales (A–M)**, aunque cada uno tiene **muchas instancias físicas** distribuidas por el mundo mediante Anycast para mejorar rendimiento y redundancia.

---

### 7️⃣ ¿Qué es una consulta iterativa de referencia?
Es una consulta en la que el servidor devuelve la **mejor respuesta que conoce**, normalmente una **referencia** hacia otro servidor más autoritativo.  
El cliente repite el proceso con el nuevo servidor hasta llegar al que contiene la respuesta final.

---

### 8️⃣ En una resolución inversa, ¿a qué nombre se mapearía la dirección IP `172.16.34.56`?
En la zona inversa, los octetos se escriben **en orden inverso** dentro del dominio `in-addr.arpa`.  
La dirección `172.16.34.56` se representaría como:

```
56.34.16.172.in-addr.arpa.
```

Normalmente se crea una zona para 34.16.172.in-addr.arpa (si trabajas con la red 172.16.34.0/24) y dentro pones:

```
56 IN PTR nombre.tunombre.test.
```

De ese modo 172.16.34.56 se resuelve hacia nombre.tunombre.test. mediante el registro PTR.

---

## 📦 Entrega final

Para completar la práctica, asegúrate de:

1. Haber realizado **todos los pasos de configuración y comprobación** descritos.  
2. Incluir en el repositorio:
   - El fichero `Vagrantfile` correctamente configurado.  
   - El script `bootstrap.sh` funcional.  
   - Las carpetas `config/` y `doc/` con sus contenidos.  
   - Este `README.md` documentado y formateado.  
3. Haber realizado al menos **10 commits significativos** mostrando el progreso del trabajo.  
4. Subir el proyecto a un **repositorio privado en GitHub** con el nombre `dns-paso-a-paso`.  
5. Entregar en Moodle:
   - El **enlace al repositorio**.  
   - El **ZIP descargado desde GitHub** (botón verde “Code” → “Download ZIP”).  

---

## 🧠 Conclusión

Esta práctica te permite comprender en profundidad:
- El funcionamiento de un **servidor DNS** y sus zonas de resolución directa e inversa.  
- El uso de **Bind9** y sus archivos de configuración principales.  
- Cómo aplicar **Infraestructura como Código** con Vagrant y scripts de provisión.  
- El valor del **control de versiones** con Git y GitHub en un entorno técnico real.

Gracias a esta práctica, se adquiere una visión completa del ciclo de despliegue y administración de servicios en red de forma automatizada y documentada.

---

## ✉️ Autor

**Nombre:** Alfonso Perale Ortiz  
**Curso:** Diseño de Aplicaciones Web  
**Año:** 2025  

