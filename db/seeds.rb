# Seeds idempotentes para brewmaster.
# Ejecutar con: bin/rails db:seed

# --- Admin / productor -------------------------------------------------------
# Credencial de desarrollo del brief (password "root" < 6 chars, por eso se
# guarda saltando la validación de Devise). NO usar en producción.
admin = User.find_or_initialize_by(email: "root@root.com")
admin.name = "Maestro Productor"
admin.role = :admin
admin.password = "root"
admin.save!(validate: false)
puts "Admin: #{admin.email} (#{admin.role})"

# --- Ingredientes ------------------------------------------------------------
# Cada descripción está orientada a que la IA explique el efecto en la cerveza.
INGREDIENTS = [
  # Maltas (g)
  { name: "Malta Pale Ale", type: :malt, min: 500, max: 5000, cost: 0.004, value: 0.008,
    desc: "Malta base para la mayoría de estilos: aporta cuerpo medio, color dorado pálido y un dulzor maltoso limpio. Es el esqueleto fermentable de la cerveza." },
  { name: "Malta Pilsen", type: :malt, min: 500, max: 5000, cost: 0.003, value: 0.006,
    desc: "Malta base muy clara y delicada; da un color amarillo pálido y un perfil crujiente y seco. Ideal para lagers y estilos ligeros." },
  { name: "Malta Munich", type: :malt, min: 100, max: 4000, cost: 0.005, value: 0.009,
    desc: "Aporta profundidad maltosa, notas a pan tostado y miel, y un color ámbar. Realza el carácter a malta sin oscurecer en exceso." },
  { name: "Malta Crystal 60L", type: :malt, min: 50, max: 800, cost: 0.006, value: 0.012,
    desc: "Malta caramelizada que suma dulzor a caramelo, cuerpo y color cobrizo. En exceso vuelve la cerveza empalagosa." },
  { name: "Malta Chocolate", type: :malt, min: 20, max: 400, cost: 0.007, value: 0.014,
    desc: "Malta muy tostada que aporta color marrón oscuro y notas a chocolate y café. Se usa en pequeñas cantidades en porters y stouts." },
  { name: "Trigo malteado", type: :malt, min: 100, max: 3000, cost: 0.004, value: 0.008,
    desc: "Aporta cuerpo sedoso, turbidez y mejora la retención de espuma. Da el carácter suave y refrescante de las cervezas de trigo." },

  # Lúpulos (g)
  { name: "Cascade", type: :hop, min: 5, max: 80, cost: 0.08, value: 0.18,
    desc: "Lúpulo clásico americano con aroma floral y a pomelo. Versátil para amargor y aroma en pale ales e IPAs." },
  { name: "Centennial", type: :hop, min: 5, max: 80, cost: 0.09, value: 0.20,
    desc: "Intenso y cítrico, con notas a limón y flores. Aporta un amargor limpio y un aroma penetrante." },
  { name: "Citra", type: :hop, min: 5, max: 70, cost: 0.12, value: 0.28,
    desc: "Muy aromático, con explosión de frutas tropicales, maracuyá y cítricos. Estrella de las IPAs modernas." },
  { name: "Saaz", type: :hop, min: 5, max: 60, cost: 0.10, value: 0.22,
    desc: "Lúpulo noble checo, suave y especiado con toque herbal. Da elegancia y delicadeza a pilsners y lagers." },
  { name: "Hallertau", type: :hop, min: 5, max: 60, cost: 0.11, value: 0.24,
    desc: "Lúpulo noble alemán, terroso y floral con amargor suave. Perfecto para lagers y estilos europeos clásicos." },
  { name: "Mosaic", type: :hop, min: 5, max: 70, cost: 0.12, value: 0.26,
    desc: "Complejo y moderno: mango, arándano, pino y notas herbales. Aporta capas aromáticas profundas." },
  { name: "East Kent Golding", type: :hop, min: 5, max: 60, cost: 0.09, value: 0.20,
    desc: "Lúpulo inglés tradicional, terroso, a miel y té. Da carácter clásico a ales y bitters británicas." },

  # Levaduras (g)
  { name: "Safale US-05", type: :yeast, min: 5, max: 25, cost: 0.30, value: 0.60,
    desc: "Levadura ale americana limpia y neutra; deja que brillen el lúpulo y la malta. Fermentación fiable para IPAs y pale ales." },
  { name: "Safale S-04", type: :yeast, min: 5, max: 25, cost: 0.28, value: 0.55,
    desc: "Levadura ale inglesa que aporta ésteres frutales suaves y buena clarificación. Realza el carácter maltoso de ales británicas." },
  { name: "Safbrew WB-06", type: :yeast, min: 5, max: 25, cost: 0.28, value: 0.55,
    desc: "Levadura de trigo que genera notas a clavo y plátano. Define el perfil especiado de las weizen." },
  { name: "Saflager W-34/70", type: :yeast, min: 10, max: 25, cost: 0.40, value: 0.80,
    desc: "Levadura lager alemana de fermentación en frío; produce cervezas limpias, secas y crujientes." },

  # Adjuntos (g)
  { name: "Avena en hojuelas", type: :adjunct, min: 50, max: 600, cost: 0.002, value: 0.005,
    desc: "Aporta sensación cremosa y sedosa en boca y mejora el cuerpo. Clásico en stouts e IPAs turbias (hazy)." },
  { name: "Coriandro", type: :adjunct, min: 3, max: 30, cost: 0.015, value: 0.040,
    desc: "Semilla que suma notas cítricas y especiadas. Tradicional en witbiers junto a la cáscara de naranja." },
  { name: "Cáscara de naranja seca", type: :adjunct, min: 3, max: 30, cost: 0.020, value: 0.050,
    desc: "Aporta aroma y sabor cítrico fresco. Realza el carácter refrescante de las cervezas de trigo belgas." }
].freeze

INGREDIENTS.each do |attrs|
  ingredient = Ingredient.find_or_initialize_by(name: attrs[:name])
  ingredient.update!(
    description: attrs[:desc],
    ingredient_type: attrs[:type],
    unit: :g,
    min_qty: attrs[:min],
    max_qty: attrs[:max],
    unit_cost: attrs[:cost],
    added_value: attrs[:value],
    active: true
  )
end

puts "Ingredientes: #{Ingredient.count} (#{Ingredient.group(:ingredient_type).count})"
