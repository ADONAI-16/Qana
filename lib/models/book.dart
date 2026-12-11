class Book {
  final String id;
  final String title;
  final String author;
  final String genre;
  final String description;
  final double rating;
  final int pages;
  final String coverColor; // hex string, used as placeholder color

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.description,
    required this.rating,
    required this.pages,
    required this.coverColor,
  });
}

// ─── Genre constants ──────────────────────────────────────────────────────────
class Genre {
  static const String sciFi        = 'Science Fiction';
  static const String fantasy       = 'Fantasy';
  static const String historical    = 'Historical Fiction';
  static const String romance       = 'Romance';
  static const String mystery       = 'Mystery & Thriller';
  static const String mythology     = 'Mythology';
  static const String literary      = 'Literary Fiction';
  static const String adventure     = 'Adventure';
}

// ─── Sample data ──────────────────────────────────────────────────────────────
const List<Book> sampleBooks = [

  // ── Science Fiction ────────────────────────────────────────────────────────
  Book(
    id: 'sf1',
    title: 'Project Hail Mary',
    author: 'Andy Weir',
    genre: Genre.sciFi,
    description:
        'A lone astronaut must save the earth from disaster in this propulsive, exciting, and ridiculously fun new science-based thriller.',
    rating: 4.8,
    pages: 476,
    coverColor: '#1a2e1a',
  ),
  Book(
    id: 'sf2',
    title: 'Dune',
    author: 'Frank Herbert',
    genre: Genre.sciFi,
    description:
        'Set on the desert planet Arrakis, Dune is the story of the boy Paul Atreides, heir to a noble family tasked with ruling an inhospitable world.',
    rating: 4.7,
    pages: 688,
    coverColor: '#3a2a0a',
  ),
  Book(
    id: 'sf3',
    title: 'The Martian',
    author: 'Andy Weir',
    genre: Genre.sciFi,
    description:
        'An astronaut becomes stranded on Mars and must use his ingenuity to survive while NASA engineers race to bring him home.',
    rating: 4.6,
    pages: 369,
    coverColor: '#2a1a0a',
  ),
  Book(
    id: 'sf4',
    title: 'Ender\'s Game',
    author: 'Orson Scott Card',
    genre: Genre.sciFi,
    description:
        'A brilliant young boy is trained at a space academy to lead Earth\'s forces against an alien threat in a story about genius, war, and moral choice.',
    rating: 4.5,
    pages: 352,
    coverColor: '#0a1a2a',
  ),

  // ── Fantasy ────────────────────────────────────────────────────────────────
  Book(
    id: 'fa1',
    title: 'The Name of the Wind',
    author: 'Patrick Rothfuss',
    genre: Genre.fantasy,
    description:
        'The riveting first-person narrative of a young man who grows to be the most notorious magician his world has ever seen.',
    rating: 4.6,
    pages: 662,
    coverColor: '#3a1a0a',
  ),
  Book(
    id: 'fa2',
    title: 'The Way of Kings',
    author: 'Brandon Sanderson',
    genre: Genre.fantasy,
    description:
        'An epic fantasy set in a world of storms, where three characters — a surgeon, a scholar, and a warrior — find their fates intertwined.',
    rating: 4.7,
    pages: 1007,
    coverColor: '#1a1a3a',
  ),
  Book(
    id: 'fa3',
    title: 'A Wizard of Earthsea',
    author: 'Ursula K. Le Guin',
    genre: Genre.fantasy,
    description:
        'A young boy with great magical talent enters a school for wizards and unleashes a terrible shadow that will haunt him across the land and sea.',
    rating: 4.3,
    pages: 197,
    coverColor: '#0a2a1a',
  ),
  Book(
    id: 'fa4',
    title: 'The Blade Itself',
    author: 'Joe Abercrombie',
    genre: Genre.fantasy,
    description:
        'A gritty fantasy following a crippled torturer, a barbarian warrior, and a disgraced nobleman drawn into a dangerous adventure.',
    rating: 4.4,
    pages: 515,
    coverColor: '#2a0a0a',
  ),

  // ── Historical Fiction ─────────────────────────────────────────────────────
  Book(
    id: 'hf1',
    title: 'The Pillars of the Earth',
    author: 'Ken Follett',
    genre: Genre.historical,
    description:
        'A sweeping epic set in 12th-century England about the building of a cathedral and the lives of the people whose fates are intertwined with it.',
    rating: 4.5,
    pages: 973,
    coverColor: '#2a1a08',
  ),
  Book(
    id: 'hf2',
    title: 'All the Light We Cannot See',
    author: 'Anthony Doerr',
    genre: Genre.historical,
    description:
        'A blind French girl and a German boy\'s paths collide in occupied France as both try to survive the devastation of World War II.',
    rating: 4.6,
    pages: 531,
    coverColor: '#1a2a38',
  ),
  Book(
    id: 'hf3',
    title: 'The Name of the Rose',
    author: 'Umberto Eco',
    genre: Genre.historical,
    description:
        'A monk and his apprentice investigate a series of mysterious deaths at a medieval Italian abbey in this intricate historical mystery.',
    rating: 4.2,
    pages: 502,
    coverColor: '#282010',
  ),
  Book(
    id: 'hf4',
    title: 'Wolf Hall',
    author: 'Hilary Mantel',
    genre: Genre.historical,
    description:
        'A richly detailed account of the rise of Thomas Cromwell in the court of Henry VIII, navigating power, loyalty, and survival.',
    rating: 4.1,
    pages: 650,
    coverColor: '#1e1208',
  ),

  // ── Romance ────────────────────────────────────────────────────────────────
  Book(
    id: 'ro1',
    title: 'Normal People',
    author: 'Sally Rooney',
    genre: Genre.romance,
    description:
        'Connell and Marianne grow up in the same small town but live in different worlds — a nuanced story of love, power, and connection.',
    rating: 3.8,
    pages: 273,
    coverColor: '#0a2a2a',
  ),
  Book(
    id: 'ro2',
    title: 'The Hating Game',
    author: 'Sally Thorne',
    genre: Genre.romance,
    description:
        'Two executive assistants share an office, a boss, and a fierce rivalry that slowly transforms into something neither expected.',
    rating: 4.0,
    pages: 374,
    coverColor: '#2a0a1a',
  ),
  Book(
    id: 'ro3',
    title: 'Beach Read',
    author: 'Emily Henry',
    genre: Genre.romance,
    description:
        'Two writers — one literary, one commercial — trade genres for the summer and find themselves trading much more than that.',
    rating: 4.1,
    pages: 361,
    coverColor: '#1a2a3a',
  ),
  Book(
    id: 'ro4',
    title: 'It Ends with Us',
    author: 'Colleen Hoover',
    genre: Genre.romance,
    description:
        'A young woman navigates love, ambition, and the cycle of abuse in this powerful and emotional story about difficult choices.',
    rating: 4.3,
    pages: 385,
    coverColor: '#2a1a28',
  ),

  // ── Mystery & Thriller ─────────────────────────────────────────────────────
  Book(
    id: 'mt1',
    title: 'Sharp Objects',
    author: 'Gillian Flynn',
    genre: Genre.mystery,
    description:
        'A disturbing psychological thriller about a journalist who returns to her hometown to cover the murders of two young girls.',
    rating: 3.9,
    pages: 254,
    coverColor: '#1a0a2a',
  ),
  Book(
    id: 'mt2',
    title: 'Gone Girl',
    author: 'Gillian Flynn',
    genre: Genre.mystery,
    description:
        'On their fifth anniversary, Nick Dunne\'s wife Amy disappears. Under pressure, strange details emerge and neither can be trusted.',
    rating: 4.0,
    pages: 422,
    coverColor: '#1e0a18',
  ),
  Book(
    id: 'mt3',
    title: 'The Girl with the Dragon Tattoo',
    author: 'Stieg Larsson',
    genre: Genre.mystery,
    description:
        'A journalist and a hacker investigate a decades-old disappearance within a powerful Swedish family in this gripping thriller.',
    rating: 4.2,
    pages: 590,
    coverColor: '#0a0a1e',
  ),
  Book(
    id: 'mt4',
    title: 'Big Little Lies',
    author: 'Liane Moriarty',
    genre: Genre.mystery,
    description:
        'Three women in a beachside town are all hiding secrets beneath polished surfaces — until one school-night trivia night unravels everything.',
    rating: 4.1,
    pages: 460,
    coverColor: '#1a1a2e',
  ),

  // ── Mythology ──────────────────────────────────────────────────────────────
  Book(
    id: 'my1',
    title: 'Circe',
    author: 'Madeline Miller',
    genre: Genre.mythology,
    description:
        'The story of the witch Circe, daughter of Helios, who discovers her powers and forges her own path among gods and mortals.',
    rating: 4.5,
    pages: 393,
    coverColor: '#1e2a10',
  ),
  Book(
    id: 'my2',
    title: 'The Song of Achilles',
    author: 'Madeline Miller',
    genre: Genre.mythology,
    description:
        'A retelling of the Iliad through the eyes of Patroclus, tracing his bond with Achilles from boyhood through the Trojan War.',
    rating: 4.6,
    pages: 378,
    coverColor: '#2a1808',
  ),
  Book(
    id: 'my3',
    title: 'Norse Mythology',
    author: 'Neil Gaiman',
    genre: Genre.mythology,
    description:
        'Neil Gaiman retells the Norse myths — from the creation of the world to Ragnarok — with vivid storytelling and dark humor.',
    rating: 4.2,
    pages: 299,
    coverColor: '#10181e',
  ),
  Book(
    id: 'my4',
    title: 'Mythos',
    author: 'Stephen Fry',
    genre: Genre.mythology,
    description:
        'Stephen Fry brings the Greek myths to life with wit and warmth, retelling the stories of gods, titans, and heroes.',
    rating: 4.3,
    pages: 416,
    coverColor: '#1a100a',
  ),

  // ── Literary Fiction ───────────────────────────────────────────────────────
  Book(
    id: 'lf1',
    title: 'The Midnight Library',
    author: 'Matt Haig',
    genre: Genre.literary,
    description:
        'Between life and death there is a library where every book provides a chance to try another life you could have lived.',
    rating: 4.2,
    pages: 304,
    coverColor: '#1a3a5c',
  ),
  Book(
    id: 'lf2',
    title: 'A Little Life',
    author: 'Hanya Yanagihara',
    genre: Genre.literary,
    description:
        'Four college friends navigate New York City and adult life, but at the center is Jude — a man whose past slowly, painfully reveals itself.',
    rating: 4.3,
    pages: 720,
    coverColor: '#0a0a14',
  ),
  Book(
    id: 'lf3',
    title: 'Piranesi',
    author: 'Susanna Clarke',
    genre: Genre.literary,
    description:
        'A man lives alone in a mysterious House of infinite halls and tidal seas, keeping meticulous journals — until a second person appears.',
    rating: 4.4,
    pages: 272,
    coverColor: '#102030',
  ),

  // ── Adventure ──────────────────────────────────────────────────────────────
  Book(
    id: 'ad1',
    title: 'The Alchemist',
    author: 'Paulo Coelho',
    genre: Genre.adventure,
    description:
        'A young Andalusian shepherd travels from Spain to Egypt in search of treasure and discovers the true riches of life along the way.',
    rating: 4.0,
    pages: 197,
    coverColor: '#2a1e08',
  ),
  Book(
    id: 'ad2',
    title: 'Life of Pi',
    author: 'Yann Martel',
    genre: Genre.adventure,
    description:
        'A young Indian boy survives a shipwreck and spends 227 days on a lifeboat in the Pacific Ocean with a Bengal tiger named Richard Parker.',
    rating: 4.2,
    pages: 319,
    coverColor: '#0a1e2a',
  ),
  Book(
    id: 'ad3',
    title: 'Into the Wild',
    author: 'Jon Krakauer',
    genre: Genre.adventure,
    description:
        'The true story of Christopher McCandless, who walked into the Alaskan wilderness alone — and never came back.',
    rating: 4.1,
    pages: 207,
    coverColor: '#0e1e0e',
  ),
];

/// Groups [sampleBooks] by genre, preserving genre declaration order.
Map<String, List<Book>> get groupedBooks {
  final order = [
    Genre.sciFi,
    Genre.fantasy,
    Genre.historical,
    Genre.romance,
    Genre.mystery,
    Genre.mythology,
    Genre.literary,
    Genre.adventure,
  ];
  final map = <String, List<Book>>{};
  for (final genre in order) {
    final books = sampleBooks.where((b) => b.genre == genre).toList();
    if (books.isNotEmpty) map[genre] = books;
  }
  return map;
}
