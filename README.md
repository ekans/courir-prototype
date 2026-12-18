# Site de Courir Fonsegrives

Prototype du site du club de course à pied de Quint-Fonsegrives, fabriqué avec Jekyll et publié par GitHub Pages.

[Voir le site en ligne](https://ekans.github.io/courir-prototype/)

## Modifier le contenu

Utilisez seulement ces trois dossiers :

- `_rubriques/` : les textes et les listes ;
- `photos/` : les images, rangées par usage ;
- `documents/` : les PDF à télécharger.

Ne modifiez pas `index.html`, `_config.yml`, `.github/workflows/` ou `gh-pages` pour changer un contenu.

### Pilote Sveltia CMS : accueil et balade

Le pilote concerne seulement `_rubriques/accueil.md` et `_rubriques/balade.md`. Les autres rubriques se modifient toujours manuellement.

Pendant le pilote, ouvrez l’aperçu indiqué dans les commentaires de la PR, puis ajoutez `admin/` à son URL.

1. Connectez-vous avec votre compte GitHub. Un mainteneur doit vous avoir donné le rôle **Write** sur le dépôt.
2. Ouvrez **Pilote Sveltia**, puis **Accueil** ou **Balade de la Saune**.
3. Modifiez les champs. Pour une image, ajoutez ou remplacez le fichier dans `photos/`, puis vérifiez sa description. Taille maximum : **2 Mio**.
4. Cliquez sur **Enregistrer**. Sveltia crée une branche et une PR, sans commit direct sur `main`.
5. Dans la PR, attendez les contrôles verts et ouvrez l’aperçu ajouté dans les commentaires.
6. Vérifiez le rendu sur mobile et ordinateur portable. Un mainteneur relit puis fusionne la PR sur GitHub.

Les boutons de publication sont masqués dans Sveltia, y compris sur une preview. Ne fusionnez pas vous-même : la publication reste une action humaine sur GitHub.

#### Checklist du pilote

- [ ] Seulement l’accueil, la balade et leurs images attendues apparaissent dans le diff.
- [ ] La validation Ruby et le build Jekyll sont verts.
- [ ] Sveltia a créé automatiquement la PR ; aucun commit direct n’est arrivé sur `main`.
- [ ] L’ajout et le remplacement d’une image fonctionnent, avec une description à jour.
- [ ] Le rendu est correct sur mobile et ordinateur portable, images comprises.
- [ ] Aucun bouton de publication n’est disponible dans l’admin de la preview.
- [ ] Les autres rubriques sont inchangées et un mainteneur a relu avant fusion.

### Trouver le fichier

| Fichier dans `_rubriques/` | Contenu |
|---|---|
| `accueil.md` | Photo, titre, introduction et bouton du haut |
| `presentation.md` | Présentation du club |
| `lieux.md` | Lieux et parcours |
| `semaine.md` | Sorties de la semaine |
| `balade.md` | Balade de la Saune |
| `adhesion.md` | Tarifs, démarche et bulletin |
| `bureau.md` | Membres du bureau et contact |
| `membres.md` | Trombinoscope et jeu « Qui est-ce ? » |
| `partenaires.md` | Partenaires, logos et liens |

### Modifier un texte

1. Ouvrez le fichier, puis cliquez sur le crayon **Edit this file**.
2. Changez le texte.
3. Cliquez sur **Commit changes**, en choisissant de créer une branche et une pull request (PR), sans commit direct sur `main`.

Conservez les repères du fichier :

| Emplacement | Contenu |
|---|---|
| Entre les deux lignes `---` | Titres, listes et petits textes |
| Après le second `---` | Paragraphes et liens |

- Gardez les lignes `---`, l'indentation, les noms des champs et les guillemets existants.
- Utilisez des guillemets français « » dans les textes.
- Laissez une ligne vide entre deux paragraphes.
- Écrivez un lien ainsi : `[texte du lien](https://adresse)`.

### Listes, images et documents

Pour ajouter un élément à une liste, copiez un bloc existant, collez-le au bon endroit et changez ses valeurs.

- **Sortie ou tarif** : copiez un bloc dans `semaine.md` ou `adhesion.md`.
- **Membre** : copiez un bloc dans `bureau.md` ou `membres.md`. Dans le trombinoscope, classez par nom ; sans photo, les initiales s'affichent et la carte reste hors du jeu. Pour retirer une personne, supprimez son bloc et son ancienne photo si elle n'est plus utilisée.
- **Partenaire** : déposez le logo dans `photos/partenaires/`, puis copiez un bloc dans `partenaires.md`. Renseignez `nom`, `logo` et `texte` ; `site` et `reseaux` sont facultatifs. N'ajoutez pas de dimensions au logo.
- **Parcours** : copiez un bloc `- km:` dans `lieux.md` et renseignez notamment `openrunner` et `passe_par`. Un nouveau lieu est ajouté automatiquement.
- **Image** : déposez-la dans le dossier `photos/` correspondant. Avec le même nom de fichier, elle remplace l'ancienne sans autre modification. Sinon, mettez à jour `photo`, `affiche` ou `logo`, ainsi que le texte alternatif s'il existe. Maximum **2 Mo** ; environ **400 px de large** suffisent pour un membre.
- **Bulletin PDF** : remplacez le fichier dans `documents/` sous le même nom, ou mettez à jour son lien dans `adhesion.md`.

Les photos du bureau et du trombinoscope sont recadrées automatiquement.

### Publier une modification

**Modification → pull request → contrôle → aperçu → fusion sur `main` → site en ligne**

1. Créez la PR et attendez le contrôle **Valider les contenus**.
2. Si une croix rouge apparaît, lisez le fichier et le champ indiqués, puis corrigez. L'ancienne version reste en ligne.
3. Ouvrez le lien d'aperçu ajouté dans les commentaires de la PR et vérifiez le résultat.
4. Après relecture, fusionnez la PR. Le site est mis à jour environ une minute plus tard et l'aperçu est supprimé.

Le contrôle signale notamment les champs manquants, les doublons, les fichiers absents et les images trop lourdes.

## Pour les mainteneurs

- `index.html` : mise en page et assemblage des rubriques.
- `_config.yml` : configuration de Jekyll.
- `.github/workflows/` : contrôles, aperçus et publication.
- `scripts/valider_contenus.rb` : validation des contenus.

Avec Ruby installé, lancez le même contrôle avec :

```sh
ruby scripts/valider_contenus.rb
```

### Entretenir le pilote Sveltia

- `admin/index.html` charge le CDN officiel **sans version épinglée**. Surveillez les [versions de Sveltia](https://github.com/sveltia/sveltia-cms/releases) et sa [politique de sécurité](https://github.com/sveltia/sveltia-cms/blob/main/SECURITY.md) : seule la dernière version est maintenue. Testez le pilote après chaque changement majeur.
- `admin/config.yml` est limité aux deux fichiers du pilote. Toute extension aux autres rubriques demande une PR séparée, avec validation, aperçus et tests mobile et ordinateur portable.
- OAuth utilise le [Worker officiel Sveltia](https://github.com/sveltia/sveltia-cms-auth) et une GitHub App limitée à ce dépôt. L’URL du Worker se règle dans `backend.base_url`. Les éditeurs ont besoin du rôle GitHub **Write** ; l’app demande **Contents** et **Pull requests** en lecture/écriture, pas les workflows.
- Les secrets du Worker et sa liste `ALLOWED_DOMAINS` sont configurés dans Cloudflare, jamais dans le dépôt. Le Worker se met à jour manuellement : relisez son guide et son commit avant tout redéploiement.
- Les chemins `./photos` sont intentionnels pour que les images fonctionnent dans le sous-dossier GitHub Pages et dans les previews. Ne les remplacez pas par `/photos` sans tester les deux rendus.
- `publish: false` et `direct_publish: false` retirent les commandes de publication de l’interface ; ce ne sont pas des protections GitHub. `main` doit refuser les pushes directs et exiger les contrôles ainsi qu’une relecture humaine. La médiathèque autonome est en lecture seule ; une image jointe à une rubrique suit sa PR.

<details>
<summary><strong>Voir le site en local avec Docker ou Podman</strong></summary>

N'ouvrez pas `index.html` directement : le contenu est assemblé par Jekyll. Depuis la racine du dépôt :

```sh
podman run --rm -it -p 4000:4000 -v "$PWD:/srv:Z" -w /srv docker.io/library/ruby:3.3 \
  bash -c 'gem install github-pages -v 232 --no-document && jekyll serve --host 0.0.0.0'
```

Puis ouvrez [l'aperçu local](http://localhost:4000).

</details>
