# Ubuntu support kit

🇬🇧 One Bash script that collects what a support engineer asks for first: system, network, disks, drivers, services, updates and recent errors.

🇫🇷 Un script Bash qui rassemble ce qu'un technicien support demande en premier : système, réseau, disques, pilotes, services, mises à jour et erreurs récentes.

<p dir="rtl">🇸🇦 سكربت Bash واحد يجمع ما يطلبه مهندس الدعم أولًا: النظام، الشبكة، الأقراص، التعريفات، الخدمات، التحديثات وآخر الأخطاء.</p>

## Use

Ubuntu 22.04 or later. Nothing to install.

```bash
sudo ./collect.sh ~/Desktop
```

```text
Done: /home/user/Desktop/support-pc1-20260314-081500.tar.gz
```

The script only reads information. It works without sudo too, but the logs are then incomplete and the disk health is missing. For the disk health: `sudo apt install smartmontools`.

Read the files before you send them: they contain the machine name, user names and IP addresses. Only you can open the archive.

## Tests

```bash
sudo apt install shellcheck
shellcheck collect.sh
./tests/test.sh
```

## Limits

Tested automatically on Ubuntu 22.04 and 24.04, not on other distributions. Errors go back 7 days, 500 lines at most.

## Author

Florian Foezon, field service engineer (radar, naval communications, networks) · [foezon.com](https://foezon.com)

Licence [MIT](LICENSE)
