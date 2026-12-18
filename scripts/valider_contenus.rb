require "date"
require "pathname"
require "uri"
require "yaml"

ROOT = Pathname.new(__dir__).join("..").expand_path
TAILLE_IMAGE_MAX = 2 * 1024 * 1024
CHAMPS_MEDIAS = %w[photo affiche logo].freeze
CHAMPS_URL = %w[site lien].freeze
CHAMPS_REQUIS = {
  "accueil" => %w[titre chapo bouton photo photo_description titre_onglet description_moteurs],
  "presentation" => %w[titre],
  "lieux" => %w[titre sans_javascript lieux parcours],
  "semaine" => %w[titre sorties],
  "balade" => %w[titre date_course affiche affiche_description site bouton],
  "adhesion" => %w[titre tarifs],
  "bureau" => %w[titre email membres],
  "membres" => %w[titre jeu jeu_consigne jeu_compteur jeu_cache membres],
  "partenaires" => %w[titre partenaires]
}.freeze
LISTES_REQUISES = {
  "adhesion" => { "tarifs" => %w[libelle prix] },
  "semaine" => { "sorties" => %w[jour texte] },
  "lieux" => { "parcours" => %w[km texte openrunner passe_par] },
  "bureau" => { "membres" => %w[nom role] },
  "membres" => { "membres" => %w[prenom nom] },
  "partenaires" => { "partenaires" => %w[nom logo texte] }
}.freeze

def present?(value)
  !value.nil? && (!value.respond_to?(:empty?) || !value.empty?)
end

def url_web?(value)
  return false unless value.is_a?(String)

  uri = URI.parse(value)
  %w[http https].include?(uri.scheme) && present?(uri.host)
rescue URI::InvalidURIError
  false
end

def valider_fichier_local(value, chemin, errors)
  return if value.match?(%r{\Ahttps?://}i)

  relatif = Pathname.new(value)
  if relatif.absolute? || value.split("/").include?("..")
    errors << "#{chemin} doit utiliser un chemin relatif à l'intérieur du dépôt."
    return
  end

  fichier = ROOT.join(relatif).expand_path
  unless fichier.file?
    errors << "#{chemin} : fichier introuvable « #{value} »."
  end
end

def valider_valeurs(value, chemin, errors)
  case value
  when Hash
    value.each do |cle, enfant|
      chemin_enfant = "#{chemin}.#{cle}"
      if CHAMPS_MEDIAS.include?(cle) && enfant.is_a?(String)
        valider_fichier_local(enfant, chemin_enfant, errors)
      end
      if CHAMPS_URL.include?(cle) && present?(enfant) && !url_web?(enfant)
        errors << "#{chemin_enfant} doit être une adresse http:// ou https:// valide."
      end
      valider_valeurs(enfant, chemin_enfant, errors)
    end
  when Array
    value.each_with_index do |enfant, index|
      valider_valeurs(enfant, "#{chemin}[#{index}]", errors)
    end
  end
end

def valider_liens_markdown(corps, chemin, errors)
  corps.scan(/!?\[[^\]]*\]\(([^)]+)\)/).flatten.each do |destination|
    cible = destination.strip.split(/\s+/).first.to_s
    next if cible.empty? || cible.start_with?("#") || cible.match?(%r{\A(?:https?:|mailto:|tel:)}i)

    fichier = cible.split("#", 2).first.split("?", 2).first
    next if fichier.empty?

    valider_fichier_local(URI::DEFAULT_PARSER.unescape(fichier), "#{chemin} (lien Markdown)", errors)
  end
end

def valider_champs(item, requis, chemin, errors)
  unless item.is_a?(Hash)
    errors << "#{chemin} doit être un bloc de champs."
    return
  end

  requis.each do |champ|
    errors << "#{chemin}.#{champ} est obligatoire." unless present?(item[champ])
  end
end

def valider_doublons(items, chemin, errors)
  vus = {}
  items.each_with_index do |item, index|
    next unless item.is_a?(Hash)

    cle = yield(item)
    next unless present?(cle)

    normalisee = cle.to_s.strip.downcase
    if vus.key?(normalisee)
      errors << "#{chemin}[#{index}] duplique #{chemin}[#{vus[normalisee]}] : « #{cle} »."
    else
      vus[normalisee] = index
    end
  end
end

errors = []
fichiers = Dir[ROOT.join("_rubriques/*.md")].sort
slugs = fichiers.map { |fichier| File.basename(fichier, ".md") }

(CHAMPS_REQUIS.keys - slugs).each do |slug|
  errors << "_rubriques/#{slug}.md est obligatoire."
end
(slugs - CHAMPS_REQUIS.keys).each do |slug|
  errors << "_rubriques/#{slug}.md n'est pas une rubrique reconnue."
end

fichiers.each do |fichier|
  slug = File.basename(fichier, ".md")
  chemin = Pathname.new(fichier).relative_path_from(ROOT).to_s
  lignes = File.readlines(fichier)

  unless lignes.first&.strip == "---"
    errors << "#{chemin} doit commencer par une ligne ---."
    next
  end

  fin = lignes.each_index.find { |index| index.positive? && lignes[index].strip == "---" }
  unless fin
    errors << "#{chemin} : la seconde ligne --- est manquante."
    next
  end

  begin
    donnees = YAML.safe_load(lignes[1...fin].join, permitted_classes: [Date, Time], aliases: false)
  rescue Psych::Exception => e
    errors << "#{chemin} : YAML illisible. Vérifiez les guillemets, les deux-points et l'indentation. Détail : #{e.message.lines.first.strip}"
    next
  end

  unless donnees.is_a?(Hash)
    errors << "#{chemin} : le haut du fichier doit contenir des champs YAML."
    next
  end

  valider_champs(donnees, CHAMPS_REQUIS.fetch(slug, []), chemin, errors)
  valider_valeurs(donnees, chemin, errors)
  valider_liens_markdown(lignes[(fin + 1)..].to_a.join, chemin, errors)

  LISTES_REQUISES.fetch(slug, {}).each do |liste, requis|
    items = donnees[liste]
    unless items.is_a?(Array)
      errors << "#{chemin}.#{liste} doit être une liste."
      next
    end

    items.each_with_index do |item, index|
      valider_champs(item, requis, "#{chemin}.#{liste}[#{index}]", errors)
    end
  end

  if slug == "partenaires" && donnees["partenaires"].is_a?(Array)
    donnees["partenaires"].each_with_index do |partenaire, index|
      next unless partenaire.is_a?(Hash) && present?(partenaire["reseaux"])

      reseaux = partenaire["reseaux"]
      unless reseaux.is_a?(Array)
        errors << "#{chemin}.partenaires[#{index}].reseaux doit être une liste."
        next
      end
      reseaux.each_with_index do |reseau, index_reseau|
        valider_champs(reseau, %w[nom lien], "#{chemin}.partenaires[#{index}].reseaux[#{index_reseau}]", errors)
      end
    end
    valider_doublons(donnees["partenaires"], "#{chemin}.partenaires", errors) { |item| item["nom"] }
  end

  if slug == "membres" && donnees["membres"].is_a?(Array)
    valider_doublons(donnees["membres"], "#{chemin}.membres", errors) do |item|
      "#{item["prenom"]} #{item["nom"]}".strip
    end
  end

  if slug == "lieux" && donnees["parcours"].is_a?(Array)
    valider_doublons(donnees["parcours"], "#{chemin}.parcours", errors) { |item| item["openrunner"] }
  end
end

Dir[ROOT.join("photos/**/*")].each do |fichier|
  next unless File.file?(fichier) && File.size(fichier) > TAILLE_IMAGE_MAX

  chemin = Pathname.new(fichier).relative_path_from(ROOT)
  errors << "#{chemin} dépasse 2 Mo ; réduisez l'image avant de la publier."
end

if errors.empty?
  puts "#{fichiers.length} rubriques validées : champs, listes, liens et médias locaux sont cohérents."
else
  warn "Contenu à corriger :"
  errors.each { |erreur| warn " - #{erreur}" }
  exit 1
end
