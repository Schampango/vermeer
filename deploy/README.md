# Auf den Webserver bringen (Apache)

Jedes Spiel ist eine einzige HTML-Datei ohne weitere Abhängigkeiten. Es bekommt einen
eigenen Webroot und eine eigene Subdomain:

| Spiel | Subdomain | Webroot | Quelle im Repository |
|---|---|---|---|
| Vermeer | `vermeer.worstit.de` | `/var/www/vermeer.worstit.de` | `spielen/vermeer/` |
| Hanse | `hanse.worstit.de` | `/var/www/hanse.worstit.de` | `spielen/hanse/` |

Das Repository liegt einmal außerhalb der Webroots (`/opt/amiga-spiele`). Disks,
Werkzeuge und Quellcode sind so nicht über das Web erreichbar.

## Einmalig einrichten (Debian/Ubuntu, als root)

Vorher müssen beide Subdomains per DNS (A- bzw. AAAA-Eintrag) auf den Server zeigen.

```sh
# Quelle holen, Deploy-Skript verlinken, Spiele in die Webroots legen
git clone https://github.com/Schampango/vermeer.git /opt/amiga-spiele
ln -s /opt/amiga-spiele/deploy/amiga-deploy.sh /usr/local/bin/amiga-deploy
amiga-deploy

# VirtualHosts einrichten
cp /opt/amiga-spiele/deploy/apache/*.worstit.de.conf /etc/apache2/sites-available/
a2enmod deflate headers
a2ensite vermeer.worstit.de hanse.worstit.de
apachectl configtest && systemctl reload apache2

# HTTPS mit Let's Encrypt (ergänzt Port 443 und die Umleitung von HTTP)
apt install certbot python3-certbot-apache
certbot --apache -d vermeer.worstit.de -d hanse.worstit.de
```

Danach: <https://vermeer.worstit.de> und <https://hanse.worstit.de>

## Aktualisieren

```sh
amiga-deploy
```

Holt die neue Fassung von GitHub und kopiert sie in die Webroots. Apache muss dafür
nicht neu geladen werden.

## CentOS/RHEL/Fedora

- Die beiden `.conf`-Dateien nach `/etc/httpd/conf.d/` kopieren und darin
  `${APACHE_LOG_DIR}` durch `logs` ersetzen; `a2enmod`/`a2ensite` entfällt.
- `dnf install certbot python3-certbot-apache`, neu laden mit `systemctl reload httpd`.

## Gut zu wissen

- **Spielstände** liegen im Browser der Spieler (localStorage) und gelten pro Domain.
  Spielstände aus einer anderen Adresse (z. B. der Claude-Vorschau) dort herunterladen
  und mit „Spielstand importieren“ wieder hochladen.
- Andere Pfade oder Domain: `REPO=… WWW=… DOMAIN=… amiga-deploy`
  (siehe Kopf von `amiga-deploy.sh`); dann auch die `.conf`-Dateien anpassen.
