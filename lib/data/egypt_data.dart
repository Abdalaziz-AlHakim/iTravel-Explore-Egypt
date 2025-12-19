import '../models/governorate.dart';

class EgyptData {
  static const List<Governorate> governorates = [
    Governorate(
      name: 'Cairo',
      description:
          'The capital of Egypt and the largest city in the Arab world. Famous for the Giza Pyramids, the Sphinx, and the Egyptian Museum.',
      imageUrl: 'assets/images/cairo.jpg',
      places: [
        Place(
          name: 'Giza Pyramids',
          description: 'The last surviving wonder of the ancient world.',
          imageUrl: 'assets/images/pyramids.jpg',
          rating: 4.8,
          location: 'Al Haram, Giza Governorate',
          history:
              'Built during the Fourth Dynasty of the Old Kingdom of Ancient Egypt (c. 2580–2560 BC). The Great Pyramid was built for Khufu.',
          ticketPrice: 'EGP 540 (Adults)',
          contactInfo: '+20 2 33867674',
          isRecommended: true,
        ),
        Place(
          name: 'Khan el-Khalili',
          description:
              'A famous bazaar and souq in the historic center of Cairo.',
          imageUrl: 'assets/images/khan.jpg',
          rating: 4.6,
          location: 'El-Gamaleya, El Gamaliya, Cairo Governorate',
          history:
              'Established in the Mamluk era, named after Jaharkas el-Khalili, a powerful Mamluk official.',
          ticketPrice: 'Free Entry',
          contactInfo: 'N/A',
          isRecommended: true,
        ),
        Place(
          name: 'The Egyptian Museum',
          description:
              'Home to an extensive collection of ancient Egyptian antiquities.',
          imageUrl: 'assets/images/museum.jpg',
          rating: 4.7,
          location: 'Tahrir Square, Cairo',
          history:
              'Opened in 1902, it houses over 120,000 items, with a representative amount on display.',
          ticketPrice: 'EGP 300 (Adults)',
          contactInfo: '+20 2 25794596',
        ),
        Place(
          name: 'Salah El-Din Citadel',
          description:
              'A medieval Islamic-era fortification located on Mokattam hill.',
          imageUrl: 'assets/images/salah.jpg',
          rating: 4.5,
          location: 'Al Abageyah, El Khalifa, Cairo Governorate',
          history:
              'Fortified by the Ayyubid ruler Salah al-Din (Saladin) between 1176 and 1183 CE, to protect it from the Crusaders.',
          ticketPrice: 'EGP 450 (Adults)',
          contactInfo: 'N/A',
        ),
      ],
    ),
    Governorate(
      name: 'Luxor',
      description:
          'Often called the world\'s greatest open-air museum, home to the Karnak Temple and the Valley of the Kings.',
      imageUrl: 'assets/images/luxor1.jpg',
      places: [
        Place(
          name: 'Karnak Temple',
          description:
              'A vast mix of decayed temples, chapels, pylons, and other buildings.',
          imageUrl: 'assets/images/karnak.jpg',
          rating: 4.9,
          location: 'Karnak, Luxor',
          history:
              'Construction began during the reign of Senusret I in the Middle Kingdom and continued into the Ptolemaic period.',
          ticketPrice: 'EGP 450 (Adults)',
          contactInfo: 'N/A',
          isRecommended: true,
        ),
        Place(
          name: 'Valley of the Kings',
          description:
              'The burial site of almost all the pharaohs of the 18th, 19th, and 20th dynasties.',
          imageUrl: 'assets/images/valley.jpg',
          rating: 4.8,
          location: 'Luxor, New Valley Governorate',
          history:
              'Used for primary burials from approximately 1539 BC to 1075 BC.',
          ticketPrice: 'EGP 600 (Adults)',
          contactInfo: 'N/A',
          isRecommended: true,
        ),
        Place(
          name: 'Luxor Temple',
          description:
              'A large Ancient Egyptian temple complex located on the east bank of the Nile River.',
          imageUrl: 'assets/images/luxort.jpg',
          rating: 4.7,
          location: 'Luxor City, Luxor, Luxor Governorate',
          history:
              'Constructed approximately 1400 BCE. In the Egyptian language it is known as ipet resyt, "the southern sanctuary".',
          ticketPrice: 'EGP 400 (Adults)',
          contactInfo: 'N/A',
        ),
      ],
    ),
    Governorate(
      name: 'Aswan',
      description:
          'A serene city on the Nile, known for its beautiful views, the Philae Temple, and the High Dam.',
      imageUrl: 'assets/images/aswan1.jpg',
      places: [
        Place(
          name: 'Philae Temple',
          description:
              'An island temple complex dedicated to the goddess Isis.',
          imageUrl: 'assets/images/Philae.jpg',
          rating: 4.8,
          location: 'Agilkia Island, Aswan',
          history:
              'Originally located near the expansive First Cataract of the Nile in Upper Egypt and was the site of an Egyptian temple complex.',
          ticketPrice: 'EGP 450 (Adults)',
          contactInfo: 'N/A',
          isRecommended: true,
        ),
        Place(
          name: 'Abu Simbel',
          description: 'Two massive rock temples in Nubia, southern Egypt.',
          imageUrl: 'assets/images/simbel2.jpg',
          rating: 4.9,
          location: 'Abu Simbel, Aswan Governorate',
          history:
              'Originally carved out of the mountainside in the 13th century BC, during the 19th Dynasty reign of the Pharaoh Ramesses II.',
          ticketPrice: 'EGP 600 (Adults)',
          contactInfo: 'N/A',
          isRecommended: true,
        ),
        Place(
          name: 'Nubian Village',
          description:
              'Colorful villages with traditional Nubian culture and food.',
          imageUrl: 'assets/images/nubian.jpg',
          rating: 4.6,
          location: 'Gharb Soheil, Aswan',
          history:
              'One of the oldest civilizations in Africa, the Nubian people have a rich history and culture.',
          ticketPrice: 'Free / Tour dependent',
          contactInfo: 'N/A',
        ),
      ],
    ),
    Governorate(
      name: 'Alexandria',
      description:
          'The Mediterranean port city founded by Alexander the Great, known for its library and lighthouse.',
      imageUrl: 'assets/images/alex.jpg',
      places: [
        Place(
          name: 'Citadel of Qaitbay',
          description:
              'A 15th-century defensive fortress located on the Mediterranean sea coast.',
          imageUrl: 'assets/images/citadel.jpg',
          rating: 4.6,
          location: 'As Sayalah Sharq, Qesm Al Gomrok, Alexandria Governorate',
          history:
              'Established in 1477 AD by Sultan Al-Ashraf Sayf al-Din Qa\'it Bay.',
          ticketPrice: 'EGP 100 (Adults)',
          contactInfo: 'N/A',
        ),
        Place(
          name: 'Bibliotheca Alexandrina',
          description:
              'A major library and cultural center on the shore of the Mediterranean Sea.',
          imageUrl: 'assets/images/lib.jpg',
          rating: 4.7,
          location: 'Al Azaritah WA Ash Shatebi, Bab Sharqi, Alexandria',
          history:
              'A commemoration of the Library of Alexandria that was lost in antiquity.',
          ticketPrice: 'EGP 70 (Adults)',
          contactInfo: '+20 3 4839999',
          isRecommended: true,
        ),
        Place(
          name: 'Montaza Palace',
          description:
              'A palace, museum and extensive gardens in the Montaza district.',
          imageUrl: 'assets/images/motazah.jpg',
          rating: 4.5,
          location: 'Al Mandarah Bahri, Montaza 2, Alexandria',
          history:
              'Built as a hunting lodge and residence for the companion of Khedive Abbas II.',
          ticketPrice: 'EGP 25 (Gardens)',
          contactInfo: 'N/A',
        ),
      ],
    ),
    Governorate(
      name: 'Sharm El-Sheikh',
      description:
          'A resort town between the desert of the Sinai Peninsula and the Red Sea, famous for diving.',
      imageUrl: 'assets/images/sharm.jpg',
      places: [
        Place(
          name: 'Naama Bay',
          description:
              'A natural bay and the main hub for tourists in the city.',
          imageUrl: 'assets/images/naama.jpg',
          rating: 4.5,
          location: 'Sharm El-Sheikh, South Sinai',
          history: 'Developed in the 1980s as a tourist destination.',
          ticketPrice: 'Free',
          contactInfo: 'N/A',
        ),
        Place(
          name: 'Ras Mohammed',
          description:
              'A national park at the southern extreme of the Sinai Peninsula.',
          imageUrl: 'assets/images/ras.jpg',
          rating: 4.8,
          location: 'South Sinai Governorate',
          history: 'Established in 1983 as a marine reserve.',
          ticketPrice: 'EGP 200 (Adults)',
          contactInfo: 'N/A',
          isRecommended: true,
        ),
        Place(
          name: 'Soho Square',
          description:
              'Entertainment center with restaurants, shops, and a dancing fountain.',
          imageUrl: 'assets/images/soho.jpg',
          rating: 4.6,
          location: 'White Knight Beach, Sharm El-Sheikh',
          history:
              'A modern entertainment hub in the heart of Sharm El-Sheikh.',
          ticketPrice: 'Free Entry',
          contactInfo: '+20 69 3602500',
        ),
      ],
    ),
  ];
}
