# WizardPHPServer

> 🐘 Dockerized PHP Hosting Stack for Local Multi-App Development

![PHP](https://img.shields.io/badge/PHP-8.1%20%7C%208.5-777BB4?logo=php)
![Apache](https://img.shields.io/badge/Apache-2.4-D22128?logo=apache)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql)
![Traefik](https://img.shields.io/badge/Traefik-v3-24A1C1?logo=traefik-proxy)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker)
![License](https://img.shields.io/badge/License-ISC-green)

## 📖 Overview

WizardPHPServer is a Docker Compose stack that hosts multiple PHP applications side by side on a single local machine. Traefik routes friendly `*.localhost` domains to two Apache + PHP servers (8.1 and 8.5), a shared MySQL 8 database powers every app, and Adminer provides a web UI for managing the database — all without polluting your host with PHP, Apache, or MySQL installations.

### ✨ Key Features

- 🧭 **Domain-Based Routing**: Traefik maps clean hostnames (e.g. `wizardpos.localhost`) to each app — no ports to remember.
- 📦 **Multi-App Hosting**: `php_8_1_server` serves WizardCart and WizardPOS; `php_8_5_server` serves DesignsGhor, WizardLMS and WizardTools — each via its own virtual hosts.
- 🐘 **Batteries-Included PHP**: PHP 8.1 and PHP 8.5 with PDO MySQL, GD, BCMath, Zip, and Intl extensions preconfigured.
- 🗄️ **Shared Database**: A single MySQL 8 instance with a persistent volume serves all applications.
- 🔍 **Database UI**: Adminer is bundled at `adminer.localhost` for quick browsing and queries.

## 🛠️ Tech Stack

- **Reverse Proxy**: Traefik v3
- **Web Servers**: Apache 2.4 (`thecodingmachine/php:8.1-v5-apache`, `thecodingmachine/php:8.5-v5-apache`)
- **Language**: PHP 8.1 & PHP 8.5
- **Database**: MySQL 8.0
- **Database UI**: Adminer
- **Orchestration**: Docker Compose

## 🚀 Getting Started

### Prerequisites

- Docker & Docker Compose
- The application repositories cloned as siblings of this directory:
  - `../DesignsGhor` (php_8_5_server)
  - `../WizardNikzo` (php_8_5_server)
  - `../WizardCart` (php_8_1_server)
  - `../WizardLMS` (php_8_5_server)
  - `../WizardOrderTracker` (php_8_5_server)
  - `../WizardPOS` (php_8_3_server)
  - `../WizardTools` (php_8_5_server)
  - `../NeedsFast` (php_8_5_server)

### Installation

```bash
# Clone the repository
git clone https://github.com/ThisIsTheWizard/WizardPHPServer.git

# Navigate to the project directory
cd WizardPHPServer

# Start the stack
docker compose up -d
```

### Local Domains

Traefik serves the apps on the following hostnames. Modern browsers resolve `*.localhost` to `127.0.0.1` automatically; otherwise add them to `/etc/hosts`.

| Service     | URL                          | Container        |
|-------------|------------------------------|-------------------|
| Adminer     | http://adminer.localhost     | adminer           |
| DesignsGhor | http://designsghor.localhost | php_8_5_server    |
| WizardNikzo (Frontier) | http://wizardnikzo.localhost | php_8_5_server    |
| WizardNikzo (WHMCS)    | http://billing.wizardnikzo.localhost | php_8_5_server    |
| WizardCart  | http://wizardcart.localhost  | php_8_1_server    |
| WizardLMS   | http://wizardlms.localhost   | php_8_5_server    |
| WizardOrderTracker | http://wizardotr.localhost   | php_8_5_server    |
| WizardPOS   | http://wizardpos.localhost   | php_8_1_server    |
| WizardTools | http://wizardtools.localhost | php_8_5_server    |
| NeedsFast   | http://needsfast.localhost   | php_8_5_server    |

### Database Access

```env
Host:     mysql   (or localhost:3306 from the host)
User:     root
Password: root
```

### Usage

```bash
# Start all services in the background
docker compose up -d

# Tail logs
docker compose logs -f

# Stop the stack
docker compose down

# Stop and remove the database volume (wipes all data)
docker compose down -v
```

## 📁 Project Structure

```
├── docker-compose.yml          # Stack definition (Traefik, Apache/PHP x2, MySQL, Adminer)
└── config/
    └── vhosts/
        ├── php81/              # Mounted into php_8_1_server
        │   ├── expose-env.conf # Passes container env vars through to Apache
        │   ├── wizardcart.conf # Vhost for wizardcart.localhost
        │   └── wizardpos.conf  # Vhost for wizardpos.localhost
        └── php85/              # Mounted into php_8_5_server
            ├── expose-env.conf  # Passes container env vars through to Apache
            ├── designsghor.conf # Vhost for designsghor.localhost
            ├── wizardnikzo.conf    # Vhosts for wizardnikzo.localhost + billing.wizardnikzo.localhost
            ├── wizardlms.conf  # Vhost for wizardlms.localhost
            ├── wizardotr.conf  # Vhost for wizardotr.localhost
            └── wizzytools.conf # Vhost for wizzytools.localhost
```

> Application source code lives in sibling directories (`../DesignsGhor`,  `../WizardNikzo`, `../WizardCart`, `../WizardLMS`,`../WizardOrderTracker`, `../WizardPOS`, `../WizardTools`) and is mounted into the respective PHP container at `/var/www/<app>`.

## 📝 License

This project is provided under the ISC License.
Feel free to use and modify it for your projects.

## 👤 Author

**The Wizard (Elias Shekh)** - [GitHub](https://github.com/ThisIsTheWizard) | [Portfolio](https://eliasshekh.com)

---

👋 Made With Love & AI
