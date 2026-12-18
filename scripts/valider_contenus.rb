require "date"
require "pathname"
require "uri"
require "yaml"

ROOT = Pathname.new(__dir__).join("..").expand_path
MAX_IMAGE_SIZE = 2 * 1024 * 1024
MEDIA_FIELDS = %w[photo affiche logo].freeze
URL_FIELDS = %w[site lien].freeze
REQUIRED_FIELDS = {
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
REQUIRED_LISTS = {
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

def web_url?(value)
  return false unless value.is_a?(String)

  uri = URI.parse(value)
  %w[http https].include?(uri.scheme) && present?(uri.host)
rescue URI::InvalidURIError
  false
end

def validate_local_file(value, path, errors)
  return if value.match?(%r{\Ahttps?://}i)

  relative = Pathname.new(value)
  if relative.absolute? || value.split("/").include?("..")
    errors << "#{path} doit utiliser un chemin relatif à l'intérieur du dépôt."
    return
  end

  file = ROOT.join(relative).expand_path
  unless file.file?
    errors << "#{path} : fichier introuvable « #{value} »."
  end
end

def validate_values(value, path, errors)
  case value
  when Hash
    value.each do |key, child|
      child_path = "#{path}.#{key}"
      if MEDIA_FIELDS.include?(key) && child.is_a?(String)
        validate_local_file(child, child_path, errors)
      end
      if URL_FIELDS.include?(key) && present?(child) && !web_url?(child)
        errors << "#{child_path} doit être une adresse http:// ou https:// valide."
      end
      validate_values(child, child_path, errors)
    end
  when Array
    value.each_with_index do |child, index|
      validate_values(child, "#{path}[#{index}]", errors)
    end
  end
end

def validate_markdown_links(body, path, errors)
  body.scan(/!?\[[^\]]*\]\(([^)]+)\)/).flatten.each do |destination|
    target = destination.strip.split(/\s+/).first.to_s
    next if target.empty? || target.start_with?("#") || target.match?(%r{\A(?:https?:|mailto:|tel:)}i)

    file = target.split("#", 2).first.split("?", 2).first
    next if file.empty?

    validate_local_file(URI::DEFAULT_PARSER.unescape(file), "#{path} (lien Markdown)", errors)
  end
end

def validate_fields(item, required, path, errors)
  unless item.is_a?(Hash)
    errors << "#{path} doit être un bloc de champs."
    return
  end

  required.each do |field|
    errors << "#{path}.#{field} est obligatoire." unless present?(item[field])
  end
end

def validate_duplicates(items, path, errors)
  seen = {}
  items.each_with_index do |item, index|
    next unless item.is_a?(Hash)

    key = yield(item)
    next unless present?(key)

    normalized = key.to_s.strip.downcase
    if seen.key?(normalized)
      errors << "#{path}[#{index}] duplique #{path}[#{seen[normalized]}] : « #{key} »."
    else
      seen[normalized] = index
    end
  end
end

errors = []
files = Dir[ROOT.join("_rubriques/*.md")].sort
slugs = files.map { |file| File.basename(file, ".md") }

(REQUIRED_FIELDS.keys - slugs).each do |slug|
  errors << "_rubriques/#{slug}.md est obligatoire."
end
(slugs - REQUIRED_FIELDS.keys).each do |slug|
  errors << "_rubriques/#{slug}.md n'est pas une rubrique reconnue."
end

files.each do |file|
  slug = File.basename(file, ".md")
  path = Pathname.new(file).relative_path_from(ROOT).to_s
  lines = File.readlines(file)

  unless lines.first&.strip == "---"
    errors << "#{path} doit commencer par une ligne ---."
    next
  end

  closing_index = lines.each_index.find { |index| index.positive? && lines[index].strip == "---" }
  unless closing_index
    errors << "#{path} : la seconde ligne --- est manquante."
    next
  end

  begin
    data = YAML.safe_load(lines[1...closing_index].join, permitted_classes: [Date, Time], aliases: false)
  rescue Psych::Exception => error
    errors << "#{path} : YAML illisible. Vérifiez les guillemets, les deux-points et l'indentation. Détail : #{error.message.lines.first.strip}"
    next
  end

  unless data.is_a?(Hash)
    errors << "#{path} : le haut du fichier doit contenir des champs YAML."
    next
  end

  validate_fields(data, REQUIRED_FIELDS.fetch(slug, []), path, errors)
  validate_values(data, path, errors)
  validate_markdown_links(lines[(closing_index + 1)..].to_a.join, path, errors)

  REQUIRED_LISTS.fetch(slug, {}).each do |list, required|
    items = data[list]
    unless items.is_a?(Array)
      errors << "#{path}.#{list} doit être une liste."
      next
    end

    items.each_with_index do |item, index|
      validate_fields(item, required, "#{path}.#{list}[#{index}]", errors)
    end
  end

  if slug == "partenaires" && data["partenaires"].is_a?(Array)
    data["partenaires"].each_with_index do |partner, index|
      next unless partner.is_a?(Hash) && present?(partner["reseaux"])

      networks = partner["reseaux"]
      unless networks.is_a?(Array)
        errors << "#{path}.partenaires[#{index}].reseaux doit être une liste."
        next
      end
      networks.each_with_index do |network, network_index|
        validate_fields(network, %w[nom lien], "#{path}.partenaires[#{index}].reseaux[#{network_index}]", errors)
      end
    end
    validate_duplicates(data["partenaires"], "#{path}.partenaires", errors) { |item| item["nom"] }
  end

  if slug == "membres" && data["membres"].is_a?(Array)
    validate_duplicates(data["membres"], "#{path}.membres", errors) do |item|
      "#{item["prenom"]} #{item["nom"]}".strip
    end
  end

  if slug == "lieux" && data["parcours"].is_a?(Array)
    validate_duplicates(data["parcours"], "#{path}.parcours", errors) { |item| item["openrunner"] }
  end
end

Dir[ROOT.join("photos/**/*")].each do |file|
  next unless File.file?(file) && File.size(file) > MAX_IMAGE_SIZE

  path = Pathname.new(file).relative_path_from(ROOT)
  errors << "#{path} dépasse 2 Mo ; réduisez l'image avant de la publier."
end

if errors.empty?
  puts "#{files.length} rubriques validées : champs, listes, liens et médias locaux sont cohérents."
else
  warn "Contenu à corriger :"
  errors.each { |error| warn " - #{error}" }
  exit 1
end
