/// إسناد الصور التي تتطلب ذكر المؤلف (CC BY / CC BY-SA).
/// مُولَّد من assets/photos/manifest.json.
class PhotoCredit {
  const PhotoCredit({
    required this.file,
    required this.author,
    required this.license,
    required this.licenseUrl,
    required this.sourceUrl,
  });

  final String file;
  final String author;
  final String license;
  final String licenseUrl;
  final String sourceUrl;
}

const List<PhotoCredit> photoCredits = [
  PhotoCredit(
    file: 'assets/photos/trucks/truck_quarter.jpg',
    author: "Soluvo",
    license: 'CC BY-SA 4.0',
    licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Egypt_2012_n169.jpg',
  ),
  PhotoCredit(
    file: 'assets/photos/trucks/truck_5t.jpg',
    author: "Paul Keller",
    license: 'CC BY 2.0',
    licenseUrl: 'https://creativecommons.org/licenses/by/2.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:THE_KIN_GOF_THE_ROD_(3167196946).jpg',
  ),
  PhotoCredit(
    file: 'assets/photos/trucks/truck_10t.jpg',
    author: "RachaelJDann",
    license: 'CC BY-SA 4.0',
    licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Painted_vehicule.jpg',
  ),
  PhotoCredit(
    file: 'assets/photos/trucks/truck_trailer_night.jpg',
    author: "Marc Ryckaert",
    license: 'CC BY-SA 4.0',
    licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Egyptian_Mercedes-Benz_3838_Truck_R01.jpg',
  ),
  PhotoCredit(
    file: 'assets/photos/drivers/driver_cab_ornaments.jpg',
    author: "Tarekwajeh",
    license: 'CC BY-SA 4.0',
    licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:%D8%B3%D8%A7%D8%A6%D9%82_%D9%86%D9%82%D9%84_%D9%8A%D8%B6%D8%B9_%D8%B2%D9%8A%D9%86%D8%A9_%D9%84%D9%88%D8%AD%D8%A9_%D8%AE%D8%B4%D8%A8%D9%8A%D8%A9_%D9%85%D9%83%D8%AA%D9%88%D8%A8_%D8%B9%D9%84%D9%8A%D9%87%D8%A7_%D9%85%D8%AD%D9%85%D8%AF_%D8%B1%D8%B3%D9%88%D9%84_%D8%A7%D9%84%D9%84%D9%87.jpg',
  ),
  PhotoCredit(
    file: 'assets/photos/cargo/cargo_vegetables_aerial.jpg',
    author: "Summering2018",
    license: 'CC BY-SA 4.0',
    licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Vegetable_transportation.jpg',
  ),
  PhotoCredit(
    file: 'assets/photos/routes/route_dawn_road.jpg',
    author: "Paul Grach",
    license: 'CC BY 2.0',
    licenseUrl: 'https://creativecommons.org/licenses/by/2.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Dawn_on_the_road_from_Aswan.jpg',
  ),
  PhotoCredit(
    file: 'assets/photos/routes/route_desert_highway.jpg',
    author: "Mujaddara",
    license: 'CC BY-SA 3.0',
    licenseUrl: 'https://creativecommons.org/licenses/by-sa/3.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Desert_road_-_panoramio_(2).jpg',
  ),
];
