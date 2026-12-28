# Asgarx Support pour Windows x64

[Télécharger Installer-Asgarx-1.0.2.cmd](https://github.com/lybertybox443/asgarx-support-windows/releases/download/v1.0.2/Installer-Asgarx-1.0.2.cmd)

Les deux fenêtres doivent afficher `ASGARX SUPPORT WINDOWS  v1.0.2`. Si le message exact `Droits administrateur requis.` apparaît, fermer la fenêtre et ouvrir le fichier avec le numéro de version. Ce message venait de la version 1.0.0.

Pour une première installation sur un PC Windows x64. Double-cliquer sur le fichier, accepter la demande administrateur et saisir `OUI` pour installer le service RustDesk. Le lanceur s’arrête si RustDesk est déjà installé à son emplacement habituel ou actif.

Le lanceur est un script non signé. Il récupère la version stable officielle de RustDesk sur GitHub, vérifie le SHA-256 et la signature Authenticode de Purslane puis configure le client pour `support.srv1.asgarx.com` avec WebSocket sécurisé, mises à jour automatiques et approbation par clic. Le service peut contacter les serveurs publics avant l’application des réglages.

Après installation, contrôler le statut en ligne et les réglages réseau. Accepter uniquement les demandes d’assistance attendues. En cas d’erreur après installation, vérifier les réglages manuellement avant toute session.

Les [tests Windows Server 2022 et 2025](https://github.com/lybertybox443/asgarx-support-windows/actions/runs/52288261938) vérifient la relance RunAs, les droits et le téléchargement signé sur des machines administratrices. Ils ne couvrent ni la confirmation UAC interactive ni l’installation du service.

Pour tester uniquement ce parcours depuis PowerShell, exécuter `.\Installer-Asgarx-1.0.2.cmd --diagnostic` dans le dossier du fichier. Le diagnostic télécharge et vérifie l’installateur, puis le supprime sans le lancer.
