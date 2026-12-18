# Guide d'édition du site

Ce guide s'adresse aux personnes qui modifient les contenus sans connaître Jekyll, YAML ou Markdown. Les mêmes rubriques et les mêmes champs pourront être présentés sous forme de formulaires dans Sveltia CMS ou Pages CMS.

## Que peut-on modifier ?

- Les textes et les listes sont dans `_rubriques/`.
- Les images sont dans `photos/`, rangées par usage.
- Les documents à télécharger sont dans `documents/`.

Ne modifiez pas `index.html`, `_config.yml`, `.github/workflows/` ou la branche `gh-pages` pour changer un contenu. Ces fichiers contrôlent la mise en page et la publication.

## Les rubriques

| Fichier | Contenu modifiable |
|---|---|
| `accueil.md` | Grande photo, titre, introduction, bouton, titre de l'onglet et description pour les moteurs de recherche |
| `presentation.md` | Titre et paragraphes de présentation du club |
| `lieux.md` | Lieux et parcours, avec pour chaque parcours sa distance, sa description, son numéro OpenRunner et les lieux traversés |
| `semaine.md` | Les sorties, avec leur jour, leur horaire et leur description |
| `balade.md` | Titre, date affichée, affiche, lien et textes de la Balade de la Saune |
| `adhesion.md` | Tarifs, démarche d'adhésion et bulletin PDF |
| `bureau.md` | Adresse e-mail, membres du bureau, rôles, photos et téléphone éventuel |
| `membres.md` | Titre de l'album, textes du jeu, prénoms, noms et photos des membres |
| `partenaires.md` | Nom, logo, description, site et réseaux sociaux de chaque partenaire |

## Les règles à respecter

Dans la partie haute d'un fichier, entre les deux lignes `---` :

- conservez les deux lignes `---` et l'indentation des blocs ;
- gardez les guillemets droits autour des textes qui en ont déjà ;
- utilisez les guillemets français « » à l'intérieur d'un texte ;
- ne changez pas les noms techniques des champs, comme `titre`, `photo` ou `prenom`.

Dans la partie basse, après la seconde ligne `---`, laissez une ligne vide entre les paragraphes. Un lien s'écrit `[texte du lien](adresse)`.

Pour une image ou un document, utilisez un chemin relatif comme `photos/accueil.jpg` ou `documents/bulletin-adhesion-2026-2027.pdf`, sans adresse du site et sans barre oblique au début.

## Modifier un texte

1. Ouvrez le fichier de la rubrique dans `_rubriques/`.
2. Modifiez uniquement le texte souhaité.
3. Conservez les champs techniques, les guillemets et les lignes `---` autour du contenu.
4. Créez une pull request plutôt que de publier directement sur `main`.
5. Ouvrez l'aperçu ajouté automatiquement à la pull request pour vérifier le résultat.

## Remplacer une image

1. Déposez la nouvelle image dans le dossier `photos/` correspondant à son usage.
2. Pour la remplacer sans modifier le contenu, utilisez le même nom de fichier que l'ancienne image.
3. Sinon, mettez à jour le champ `photo`, `affiche` ou `logo` avec le nouveau chemin.
4. Renseignez la description de l'image lorsque le champ existe, par exemple `photo_description` ou `affiche_description`.
5. Vérifiez que l'image fait moins de 2 Mo. Une largeur d'environ 400 pixels suffit pour les photos des membres.

Les photos de membres sont recadrées automatiquement en carré. Celles du bureau sont recadrées en portrait. Les logos des partenaires sont limités automatiquement par la mise en page : il n'y a plus de largeur ou de hauteur à saisir.

## Ajouter ou retirer une personne

Dans `bureau.md` ou `membres.md`, copiez un bloc existant commençant par `- nom:` ou `- prenom:`, collez-le à l'emplacement souhaité et changez ses valeurs.

- Dans le trombinoscope, classez les membres par ordre alphabétique des noms.
- Le champ `photo` est facultatif : sans photo, le trombinoscope affiche les initiales.
- Pour retirer une personne, supprimez tout son bloc, puis son ancienne photo si elle n'est plus utilisée.

## Ajouter un partenaire

1. Déposez son logo dans `photos/partenaires/`.
2. Copiez le bloc d'un partenaire dans `partenaires.md` et changez `nom`, `logo` et `texte`.
3. Ajoutez `site` seulement si le partenaire a un site à afficher.
4. Sous `reseaux`, copiez un bloc `- nom:` pour chaque réseau social et renseignez son `lien`.
5. N'ajoutez pas de dimensions pour le logo.

## Remplacer le bulletin d'adhésion

Déposez le nouveau PDF dans `documents/`. Vous pouvez utiliser le même nom que le fichier existant pour le remplacer directement, ou mettre à jour le lien dans `adhesion.md`.

## Vérifications et publication

Lors de la construction d'un aperçu et avant chaque publication, le contrôle **Valider les contenus** vérifie :

- la présence des rubriques et des champs obligatoires ;
- la syntaxe YAML et la structure des listes ;
- les doublons de membres, de partenaires et de parcours OpenRunner ;
- les adresses des sites et des réseaux sociaux ;
- l'existence des images, documents et liens locaux ;
- le poids des images, limité à 2 Mo.

Si le contrôle échoue, lisez le message qui indique le fichier et le champ à corriger. L'aperçu ou le site n'est pas mis à jour tant que l'erreur n'est pas résolue ; la version précédente reste en ligne.

Pour lancer le même contrôle sur un poste où Ruby est installé :

```sh
ruby scripts/valider_contenus.rb
```
