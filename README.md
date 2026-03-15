<div align="center">

# 🏢 Homelab – Unternehmensinfrastruktur

### Vollständiger Aufbau einer produktionsnahen IT-Unternehmensinfrastruktur  
### in einer virtualisierten Homelab-Umgebung – von Grund auf in 5 Tagen

<br>

![Windows Server](https://img.shields.io/badge/Windows_Server-2022-0078D6?style=for-the-badge&logo=windows&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04_LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Kali Linux](https://img.shields.io/badge/Kali_Linux-2024.x-557C94?style=for-the-badge&logo=kalilinux&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-29.2.1-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Elasticsearch](https://img.shields.io/badge/Elasticsearch-8.10.2-005571?style=for-the-badge&logo=elasticsearch&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-Latest-F46800?style=for-the-badge&logo=grafana&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-Latest-E6522C?style=for-the-badge&logo=prometheus&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE?style=for-the-badge&logo=powershell&logoColor=white)

<br>

| 📅 Dauer | 🖥️ Virtuelle Maschinen | 👤 AD-Benutzer | 🐳 Container | 🔐 Security Events |
|:--------:|:----------------------:|:--------------:|:------------:|:-----------------:|
| **5 Tage** | **3 VMs** | **87 automatisiert** | **5 Container** | **16.000+** |

<br>

> **Ausbildungsberuf:** Fachinformatiker für Systemintegration
> **Autor:** Akram
> **Zeitraum:** 17.02.2026 – 20.02.2026

</div>

---

## 📖 Projektbeschreibung

Dieses Projekt dokumentiert den vollständigen, eigenständigen Aufbau einer unternehmensnahen IT-Infrastruktur in einer isolierten Homelab-Umgebung. Ziel war es, reale Unternehmenstechnologien praxisnah zu implementieren, zu konfigurieren und zu testen — ohne vorgefertigte Lösungen oder externe Hilfe.

Die Infrastruktur umfasst einen **Windows Server 2022 Domain Controller** mit Active Directory, die vollständige **Linux-Integration** über Kerberos und SSSD, ein **containerisiertes Logging-System** mit dem ELK-Stack, ein **Echtzeit-Monitoring-System** mit Prometheus und Grafana, sowie eine abschließende **Sicherheitssimulation** mit Kali Linux — bei der über 16.000 Security-Events generiert und analysiert wurden.

---

## 📅 Tages-Dokumentation

Jeder Tag ist vollständig dokumentiert — mit allen Schritten, aufgetretenen Fehlern, Lösungen und verwendeten Befehlen.

| Tag | Thema | Dokumentation |
|-----|-------|--------------|
| Tag 1 | Windows Server 2022 & Active Directory | [📄 tag1-windows-server-active-directory.md](docs/tag1-windows-server-active-directory.md) |
| Tag 2 | Ubuntu Domain Join (Kerberos / SSSD) | [📄 tag2-ubuntu-domain-join.md](docs/tag2-ubuntu-domain-join.md) |
| Tag 3 | Docker & ELK Stack (Zentrales Logging) | [📄 tag3-docker-elk-stack.md](docs/tag3-docker-elk-stack.md) |
| Tag 4 | Grafana & Prometheus (Monitoring) | [📄 tag4-grafana-prometheus.md](docs/tag4-grafana-prometheus.md) |
| Tag 5 | Kali Linux & Sicherheitssimulation | [📄 tag5-kali-sicherheitssimulation.md](docs/tag5-kali-sicherheitssimulation.md) |

---

## 🗺️ Netzwerkarchitektur

```
╔══════════════════════════════════════════════════════════════════════╗
║              Host-Only Netzwerk (isoliert)                          ║
║              NAT: Internetzugang für alle VMs                        ║
╠══════════════════╦═══════════════════════╦═══════════════════════════╣
║                  ║                       ║                           ║
║  Windows Server  ║    Ubuntu 22.04       ║    Kali Linux             ║
║  DC01            ║    (Docker Host)      ║    (Angriffssystem)       ║
║                  ║                       ║                           ║
║  ┌────────────┐  ║  ┌─────────────────┐  ║  ┌─────────────────────┐ ║
║  │ AD DS      │  ║  │ ELK Stack       │  ║  │ Nmap 7.95           │ ║
║  │ DNS        │  ║  │ ├ Elasticsearch │  ║  │ Netcat              │ ║
║  │ Kerberos   │  ║  │ ├ Logstash      │  ║  │ Port-Scans          │ ║
║  │ LDAP       │  ║  │ └ Kibana        │  ║  │ Login-Simulation    │ ║
║  │ SMB        │  ║  │ Prometheus      │  ║  └─────────────────────┘ ║
║  │ 87 User    │  ║  │ Grafana         │  ║                           ║
║  │ 4 OUs      │  ║  │ Node Exporter   │  ║                           ║
║  └────────────┘  ║  └─────────────────┘  ║                           ║
║  RAM: 6 GB       ║  RAM: 4 GB            ║  RAM: 2 GB                ║
╚══════════════════╩═══════════════════════╩═══════════════════════════╝
                        Active Directory
                          homelab.local
```

> ⚠️ Konkrete IP-Adressen werden in dieser Dokumentation nicht veröffentlicht.

---

## 🏆 Gesamtergebnis

| Tag | Komponente | Status |
|-----|-----------|--------|
| Tag 1 | Windows Server 2022 + Active Directory + 87 User | ✅ |
| Tag 2 | Ubuntu Domain Join (Kerberos / SSSD) | ✅ |
| Tag 3 | Docker + ELK Stack (Zentrales Logging) | ✅ |
| Tag 4 | Prometheus + Grafana (Echtzeit-Monitoring) | ✅ |
| Tag 5 | Kali Linux Sicherheitssimulation | ✅ |

---

## 🗂️ Repository-Struktur

```
homelab-unternehmensinfrastruktur/
│
├── README.md
├── LICENSE
├── .gitignore
│
├── docs/
│   ├── tag1-windows-server-active-directory.md
│   ├── tag2-ubuntu-domain-join.md
│   ├── tag3-docker-elk-stack.md
│   ├── tag4-grafana-prometheus.md
│   └── tag5-kali-sicherheitssimulation.md
│
├── scripts/
│   └── powershell/
│       ├── 01_create-ous.ps1
│       ├── 02_create-users-sales.ps1
│       ├── 03_create-users-it.ps1
│       ├── 04_create-users-hr.ps1
│       ├── 05_create-users-management.ps1
│       └── 06_verify-ad-structure.ps1
│
└── configs/
    ├── elk/
    │   ├── docker-compose.yml
    │   └── logstash.conf
    ├── prometheus/
    │   ├── docker-compose.yml
    │   └── prometheus.yml
    └── kerberos/
        └── krb5.conf
```

---

## 🛠️ Verwendete Technologien

| Kategorie | Technologie | Version |
|-----------|-------------|---------|
| Virtualisierung | Oracle VirtualBox | 7.x |
| Server OS | Windows Server 2022 | Standard |
| Client OS | Ubuntu LTS | 22.04 |
| Security | Kali Linux | 2024.x |
| Verzeichnisdienst | Active Directory Domain Services | 2022 |
| Automatisierung | PowerShell | 5.1 |
| Linux-Authentifizierung | Kerberos / SSSD / Realmd | – |
| Containerisierung | Docker + Docker Compose | 29.2.1 |
| Log-Speicherung | Elasticsearch | 8.10.2 |
| Log-Verarbeitung | Logstash | 8.10.2 |
| Log-Visualisierung | Kibana | 8.10.2 |
| Log-Agent (Windows) | Winlogbeat | 8.10.2 |
| Metriken | Prometheus | Latest |
| Dashboards | Grafana | Latest |
| Linux-Metriken | Node Exporter | 1.7.0 |
| Windows-Metriken | Windows Exporter | 0.25.1 |
| Portscanning | Nmap | 7.95 |

---

## 🔐 Sicherheitshinweis

> ⚠️ Dieses Projekt wurde ausschließlich in einer isolierten, privaten Laborumgebung durchgeführt. Alle Angriffssimulationen richteten sich nur gegen eigene, kontrollierte Systeme. IP-Adressen, Passwörter und andere sensitive Konfigurationswerte wurden aus dieser Dokumentation entfernt und durch Platzhalter ersetzt.

---

<div align="center">

**Akram** — Fachinformatiker für Systemintegration (Ausbildung)

*Dieses Projekt wurde vollständig eigenständig konzipiert, implementiert und dokumentiert.*

</div>
