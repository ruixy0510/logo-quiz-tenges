# Logo Quiz — Лого таавар

Flutter / Dart брэндийн лого таах тоглоом.

- Гүйцэтгэсэн: М.Тэнгэс — B232660141, ПХИ-3
- Хичээл: F.CSM317 — Мобайл программчлал
- Шалгасан: Ч.Түмэннасан
- Лабораторийн ажил №10

## Ашиглах

[Тоглоом нээх](https://logo-quiz-tenges.netlify.app)

19 компанийн лого, 5 ангилал, 6 оролдлого, өдөр тутмын сорил,
10 зоосны тайлбар, 20 зоосны эхний үсэг. Эхлэх зоос 100.
Анх удаа зөв таахад 30 + үлдсэн оролдлого × 5 зоос авна.
Ахиц SharedPreferences-д тухайн төхөөрөмж / хөтөч дээр хадгалагдана.

## Хөгжүүлэх

```sh
flutter pub get
flutter run -d chrome
flutter test
flutter analyze
```

## Web build / Netlify

```sh
flutter build web --release
```

`build/web`-ийн агуулгыг `public` руу хуулж commit хийнэ.
Netlify нь `netlify.toml`-ийн `public` хавтсыг нийтэлнэ.
`lib/main.dart`, `assets/brands.json` нь үндсэн эх код ба өгөгдөл.

## Лого, үсгийн эрх

Компанийн логонуудыг Simple Icons-оос авч зөвхөн сургалтын
брэнд таних жишээнд ашигласан. Барааны тэмдэг тухайн эзэмшигчийн өмч.
https://simpleicons.org — https://github.com/simple-icons/simple-icons
Noto Sans: SIL Open Font License, `assets/fonts/OFL.txt`.
