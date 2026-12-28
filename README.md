# Asgarx Support pour Windows x64

[Télécharger Installer-Asgarx-1.0.3.cmd](https://github.com/lybertybox443/asgarx-support-windows/releases/download/v1.0.3/Installer-Asgarx-1.0.3.cmd)

Double-cliquer sur le fichier et accepter la demande administrateur de Windows. Le lanceur affiche **v1.0.3** dans les deux fenêtres. La saisie de `OUI` a été supprimée.

- **RustDesk est déjà installé** dans Program Files avec son service en fonctionnement. Le lanceur répare les réglages Asgarx sans désinstaller le logiciel. Il s'arrête s'il détecte un serveur ou une clé publique différents. Il conserve le mode d’assistance avec accord local par clic.
- **Première installation.** Ce script non signé télécharge l’EXE stable officiel, contrôle le SHA-256 et la signature Authenticode de Purslane, puis installe RustDesk. Le service peut contacter les serveurs publics avant l’application des réglages.
- **Installation portable ou non standard.** La réparation automatique vise le client officiel installé à son emplacement standard, version 1.5.5 ou supérieure.

## Vérification

Attendre le message vert `7 reglages verifies`. Dans RustDesk, rouvrir **Paramètres > Réseau > Serveur ID/relais**. L’ID et le relais doivent indiquer `support.srv1.asgarx.com`, l’API `https://support.srv1.asgarx.com`. Vérifier **Utiliser WebSocket** et le statut en ligne. Seules les demandes d’assistance attendues doivent être acceptées.

Le lanceur vérifie les valeurs retournées par RustDesk et les options enregistrées dans les fichiers RustDesk2.toml du service et du compte Windows exécutant le lanceur. Si une autre identité a été utilisée pour l’élévation, le profil personnel peut être différent. La vérification locale ne teste pas la connexion au serveur.

En cas d’erreur, relever uniquement les noms signalés, par exemple `service/relay-server` ou `profil/key`. Aucun mot de passe ni identifiant n’est nécessaire.

## Import manuel de secours

Copier la ligne entière du [profil réseau](https://raw.githubusercontent.com/lybertybox443/asgarx-support-windows/main/profil-rustdesk.txt). Dans **Paramètres > Réseau > Serveur ID/relais**, cliquer sur **Importer la configuration du serveur** et valider. Activer ensuite **Utiliser WebSocket**. L’import ne contient que les quatre champs réseau.

## Choix et tests

Le [programme de lancement RustDesk](https://github.com/rustdesk/rustdesk/blob/1.5.5/libs/portable/src/main.rs#L232-L259) peut se terminer avant l'installation. Le [service temporaire d’import](https://github.com/rustdesk/rustdesk/blob/1.5.5/src/platform/windows.rs#L4110-L4149) peut avoir le même nom que le service final. La configuration attend donc le service définitif et le processus serveur stable. Elle utilise les [options du client officiel](https://github.com/rustdesk/rustdesk/blob/1.5.5/src/core_main.rs#L525-L546) et relit les valeurs enregistrées. Le lanceur ne modifie aucun fichier TOML directement.

Les tests Windows Server 2022 et 2025 utilisent un simulateur local sans lancer RustDesk. Ils couvrent les profils vides, une écriture perdue, un serveur différent, un service indisponible, une absence de persistance et un éditeur non reconnu. Le fonctionnement avec le client réel sur Windows 10 et 11 reste à confirmer.
