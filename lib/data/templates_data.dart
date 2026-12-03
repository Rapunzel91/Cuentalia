class StoryTemplate {
  final String name;
  final List<String> initialPages;
  const StoryTemplate({required this.name, required this.initialPages});
}

const List<StoryTemplate> storyTemplates = [
  StoryTemplate(name: 'Aventura en el bosque', initialPages: [
    'Había una vez un amiguito que vivía cerca del bosque.',
    'Un día decidió explorar los árboles altos.',
    'En el camino encontró flores y pajaritos.',
    'Un amigo nuevo apareció entre las hojas.',
    'Juntos descubrieron un sendero secreto.',
    'Al final volvieron a casa felices. Fin.',
  ]),
  StoryTemplate(name: 'Un día en el castillo', initialPages: [
    'En un castillo muy bonito vivía un amiguito.',
    'Ese día preparó una fiesta para sus amigos.',
    'Decoró el salón con globos y flores.',
    'Todos bailaron y rieron mucho.',
    'Compartieron un pastel delicioso.',
    'Fue un día inolvidable. Fin.',
  ]),
  StoryTemplate(name: 'Un viaje al espacio', initialPages: [
    'Nuestro amiguito soñaba con viajar al espacio.',
    'Subió a su cohete y contó: tres, dos, uno.',
    'Vio estrellas brillantes y la Luna sonriendo.',
    'Saludó a un planetita amigo.',
    'Recogió una estrella pequeña de recuerdo.',
    'Volvió a casa y contó su aventura. Fin.',
  ]),
  StoryTemplate(name: 'Una aventura en el océano', initialPages: [
    'En el fondo del mar vivía un pececito curioso.',
    'Quería conocer a todos sus amigos del océano.',
    'Nadó junto a tortugas y caballitos de mar.',
    'Vio corales de muchos colores.',
    'Ayudó a un cangrejito a encontrar su casa.',
    'Volvió feliz a su hogar. Fin.',
  ]),
  StoryTemplate(name: 'Un cuento sobre animales', initialPages: [
    'Había una vez muchos animalitos en la granja.',
    'Cada uno tenía un sonido especial.',
    'Un día se perdieron las huellas del camino.',
    'Entre todos siguieron las pistas.',
    'Encontraron el camino de regreso.',
    'Celebraron juntos con una gran sonrisa. Fin.',
  ]),
  StoryTemplate(name: 'Una historia de amistad', initialPages: [
    'Dos amiguitos se conocieron en el parque.',
    'Al principio eran tímidos y calladitos.',
    'Compartieron su merienda y sus juguetes.',
    'Jugaron a construir una casita de arena.',
    'Se ayudaron cuando algo salió mal.',
    'Desde entonces son los mejores amigos. Fin.',
  ]),
  StoryTemplate(name: 'Una historia para dormir', initialPages: [
    'Era de noche y la Luna brillaba en el cielo.',
    'Nuestro amiguito se preparó para dormir.',
    'Escuchó el sonido suave de los grillos.',
    'Recordó todo lo bonito del día.',
    'Su familia le dio un abrazo calentito.',
    'Cerró los ojitos y soñó bonito. Fin.',
  ]),
];

const List<Map<String, String>> characters = [
  {'name': 'Conejito', 'emoji': '🐰'},
  {'name': 'Osito', 'emoji': '🧸'},
  {'name': 'Zorrito', 'emoji': '🦊'},
  {'name': 'Tortuga', 'emoji': '🐢'},
  {'name': 'Niña Ana', 'emoji': '👧'},
  {'name': 'Gatito', 'emoji': '🐱'},
  {'name': 'Perrito', 'emoji': '🐶'},
  {'name': 'Mariposa', 'emoji': '🦋'},
];

const List<Map<String, String>> scenes = [
  {'name': 'Bosque', 'emoji': '🌳'},
  {'name': 'Jardín', 'emoji': '🌸'},
  {'name': 'Castillo', 'emoji': '🏰'},
  {'name': 'Espacio', 'emoji': '🚀'},
  {'name': 'Océano', 'emoji': '🌊'},
  {'name': 'Playa', 'emoji': '🏖️'},
  {'name': 'Casa', 'emoji': '🏡'},
  {'name': 'Montaña', 'emoji': '⛰️'},
];
