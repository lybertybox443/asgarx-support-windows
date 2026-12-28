# Asgarx Support pour Windows x64

[Télécharger Installer-Asgarx.cmd](https://github.com/lybertybox443/asgarx-support-windows/releases/latest/download/Installer-Asgarx.cmd)

Pour une première installation sur un PC Windows x64. Double-cliquer sur le fichier, accepter la demande administrateur et saisir `OUI` pour installer le service RustDesk. Le lanceur s’arrête si RustDesk est déjà installé à son emplacement habituel ou actif.

Le lanceur est un script non signé. Il récupère la version stable officielle de RustDesk sur GitHub, vérifie le SHA-256 et la signature Authenticode de Purslane puis configure le client pour `support.srv1.asgarx.com` avec WebSocket sécurisé, mises à jour automatiques et approbation par clic. Le service peut contacter les serveurs publics avant l’application des réglages.

Après installation, contrôler le statut en ligne et les réglages réseau. Accepter uniquement les demandes d’assistance attendues. En cas d’erreur après installation, vérifier les réglages manuellement avant toute session.

Le script a fait l’objet d’une vérification syntaxique. Installation sur Windows à valider.
