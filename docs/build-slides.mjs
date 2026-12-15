const root = 'C:/Users/asus/Documents/Codex/2026-11-21/creator-hub-1-git-status-ac2bfe1/logo-quiz-flutter/';
const navy='#163D78', gold='#CE9B32', cream='#F7F3E8', ink='#192A40';
function box(s,name,text,x,y,w,h,size=22,color=ink,bold=false){
 const a=s.shapes.add({name,geometry:'textbox',position:{left:x,top:y,width:w,height:h},fill:'none',line:{style:'solid',fill:'none',width:0}});
 a.text=text;a.text.style={fontFamily:'Arial',fontSize:size+'pt',color,bold};a.text.insets=0;return a;
}
function rect(s,x,y,w,h,fill){return s.shapes.add({geometry:'rect',position:{left:x,top:y,width:w,height:h},fill,line:{style:'solid',fill:'none',width:0}});}
function page(p,title,sub){const s=p.slides.add({width:1280,height:720});s.background.fill=cream;rect(s,0,0,1280,10,gold);box(s,'heading',title,56,44,1168,66,32,navy,true);box(s,'subtitle',sub,58,120,1160,54,17,'#71674E');rect(s,56,670,1168,1,'#DCCDAD');box(s,'footer','М.Тэнгэс · B232660141 · F.CSM317',58,682,1000,22,10,navy);return s;}
function table(s,heads,rows,widths){const t=s.tables.add({rows:rows.length+1,columns:heads.length,left:58,top:196,width:1164,height:420,columnWidths:widths,values:[heads,...rows]});t.cells.block({row:0,column:0,rowCount:rows.length+1,columnCount:heads.length}).assign({textStyle:{fontFamily:'Arial',fontSize:22.6667,color:ink},fill:'#FFFFFF',margins:{left:14,right:12,top:10,bottom:8}});t.cells.block({row:0,column:0,rowCount:1,columnCount:heads.length}).assign({fill:navy,textStyle:{fontFamily:'Arial',fontSize:22.6667,bold:true,color:'#FFFFFF'}});t.borders.assign({style:'solid',fill:'#DED5BF',width:1});return t;}
function image(s,name,x,y,w,h){s.images.add({path:root+'docs/screenshots/'+name,alt:name,fit:'contain',position:{left:x,top:y,width:w,height:h}});}
function note(s,text){s.speakerNotes.text=text;}
export async function finish({presentation:p}){
 if(p.slides.items.length!==10)throw new Error('Expected 10 slides');
 let s=page(p,'QR уншуулаад шууд тоглоорой','Суулгах шаардлагагүй · утасны хөтөч дээр нээгдэнэ');
 s.images.add({path:root+'docs/qr-app.png',alt:'Logo Quiz апп нээх QR',fit:'contain',position:{left:90,top:205,width:360,height:360}});
 box(s,'steps','1. Утасны камераар QR уншуулна.\n2. Лого таах товчийг дарна.\n3. Брэндийн нэрийг бичиж шалгана.',535,218,650,180,24,ink);
 let a=box(s,'app-link','logo-quiz-tenges.netlify.app',535,455,660,48,23,navy,true);a.hyperlink={uri:'https://logo-quiz-tenges.netlify.app',isExternal:true};
 a=box(s,'github-link','github.com/ruixy0510/logo-quiz-tenges',535,533,660,64,17,navy);a.hyperlink={uri:'https://github.com/ruixy0510/logo-quiz-tenges',isExternal:true};
 note(s,'Netlify дээр нийтэлсэн хувилбар HTTP 200 өгч, хөтөч дээр тоглоомын нүүр нээгдсэнийг шалгасан. GitHub-д эх код push хийсэн. QR нь дээрх HTTPS аппын холбоосыг агуулна.');
 s=page(p,'Дүгнэлт','Flutter-ийн үндсэн widget, төлөв болон хадгалалтыг нэг аппт нэгтгэв.');
 box(s,'conclusion','Зурагт тааврын бүтэн урсгал:\nлого → хариулт → шалгалт → шагнал → ахиц',62,220,1120,112,27,navy,true);
 box(s,'implemented','Бодит лого, 6 оролдлого, хоёр төрлийн тусламж,\nөдрийн сорил болон төхөөрөмж дээрх хадгалалт.',62,370,1120,110,24,ink);
 box(s,'next','Цаашид: логоны сан нэмэх, хэрэглэгчийн бүртгэл\nболон төхөөрөмж хооронд ахиц синк хийх.',62,525,1120,82,21,'#71674E');
 note(s,'Гурван автомат тест амжилттай, flutter analyze асуудалгүй. Гар утасны харагдац, Hint, зөв хариулт болон reload дараах хадгалалтыг хөтчөөр шалгасан. Firebase, хэрэглэгчийн бүртгэл, онлайн рейтинг нь одоогоор хэрэгжээгүй.');
 return {slides:p.slides.items.length};
}
export default async function({presentation:p,input}){
 let s;
 if(input.page===1){
 s=page(p,'Брэндийг зургаар таних тоглоом','Зорилго: лого таних чадварыг богино, сонирхолтой тоглолтоор хөгжүүлэх.');
 box(s,'intro','Логог ажиглаад компанийн нэрийг бичнэ.\nТусламж авч, таасан логонуудаа цуглуулна.',62,210,690,126,26,ink);
 [['19','Компанийн лого'],['5','Салбарын ангилал'],['3','Үндсэн таб']].forEach(([v,l],i)=>{box(s,'metric'+i,v,64+i*260,405,240,86,48,navy,true);box(s,'label'+i,l,64+i*260,505,245,62,19,ink);});
 image(s,'01-home.jpg',925,180,230,456);note(s,'Энэ төсөлд кроссвордын оронд зурагт таавар сонгосон. Дэлгэцийн зураг нь ажиллаж буй Flutter web хувилбар. Эх сурвалж: lib/main.dart; assets/brands.json.');
 }
 if(input.page===2){
 s=page(p,'Функциональ шаардлага','F1–F7 · тоглогчийн үндсэн үйлдлүүд');
 table(s,['Код','Шаардлага'],[['F1','Бодит SVG лого харуулж, компанийн нэр оруулах'],['F2','Зөв, буруу хариулт болон давтагдсан хариултыг шалгах'],['F3','Нэг логонд 6 оролдлого олгох'],['F4','Тайлбар болон эхний үсгийн тусламж авах'],['F5','Чөлөөт тоглолт, ангилал, өдрийн сорил сонгох'],['F6','Таасан лого, зоос, оролдлого болон ялалтыг хадгалах'],['F7','Үр дүн, ахиц болон дараагийн логог харуулах']],[110,1054]);note(s,'Шаардлага бүрийг бодит кодын үйлдэлтэй тааруулсан. Өдрийн сорилыг тухайн өдөр дуусгавал дахин эхлүүлэхгүй. Эх сурвалж: lib/main.dart.');
 }
 if(input.page===3){
 s=page(p,'Функциональ бус шаардлага','Гар утасны харагдац, ойлгомжтой ажиллагаа, төхөөрөмж дээрх хадгалалт');
 table(s,['Код','Шаардлага','Хэрэгжүүлэлт'],[['N1','Утас, компьютер дээр нээгдэх','Responsive Flutter web'],['N2','Монгол хэлээр ойлгомжтой байх','Монгол тайлбар, Noto Sans'],['N3','Ахиц дахин нээхэд үлдэх','SharedPreferences'],['N4','Логог тогтвортой харуулах','SVG-үүдийг апптай хамт багцалсан'],['N5','QR-аар шууд нээх','Netlify HTTPS холбоос']],[90,505,569]);note(s,'Ахиц нь тухайн хөтөч, төхөөрөмж дээр хадгалагдана. Өөр төхөөрөмж рүү автоматаар синк хийхгүй. Интернетгүй бүрэн ажиллана гэж батлаагүй. Эх сурвалж: pubspec.yaml; lib/main.dart; netlify.toml.');
 }
 if(input.page===4){
 s=page(p,'Ашигласан гол widget-үүд · 1','Навигаци, оролт болон лого харуулах');
 table(s,['Widget','Зориулалт','Апп дахь хэрэглээ'],[['NavigationBar','Таб хооронд шилжих','Тоглох · Ангилал · Амжилт'],['SingleChildScrollView','Босоо гүйлгэх','Утасны жижиг дэлгэц'],['Column / Row / Wrap','Элемент байрлуулах','Карт, зоос, товчнууд'],['TextField','Хариулт бичих','Брэндийн нэр'],['SvgPicture / ImageFiltered','Лого ба бүдгэрүүлэлт','Асуултын зураг']],[380,360,424]);note(s,'Логоны бүдгэрүүлэлтийг ImageFiltered өөрчилдөг. SVG нь локал asset тул гаднын зураг ачаалах хүсэлт шаардахгүй. Эх сурвалж: lib/main.dart.');
 }
 if(input.page===5){
 s=page(p,'Ашигласан гол widget-үүд · 2','Хариу үйлдэл, төлөв болон ахиц');
 table(s,['Widget / хэрэгсэл','Зориулалт','Апп дахь хэрэглээ'],[['FilledButton / OutlinedButton','Үйлдэл эхлүүлэх','Шалгах, Hint, Үсэг'],['AlertDialog','Үр дүн харуулах','Зөв / буруу таалт'],['SnackBar','Товч анхааруулга','Хоосон, давхар хариулт'],['LinearProgressIndicator','Ахиц дүрслэх','Ангилал, нийт таасан лого'],['StatefulWidget / setState','Төлөв шинэчлэх','Тоглолтын явц'],['SharedPreferences','Локал хадгалалт','Зоос, статистик, өдрийн сорил']],[390,350,424]);note(s,'SharedPreferences бол widget биш, хадгалалтын package. Кодод ChangeNotifier эсвэл Firebase ашиглаагүй. Эх сурвалж: lib/main.dart; pubspec.yaml.');
 }
 if(input.page===6){
 s=page(p,'Аппын бодит дэлгэцүүд · 1','Нүүр → Лого таах → Үр дүн');
 [['01-home.jpg','Нүүр'],['02-game.jpg','Лого таах'],['03-result.jpg','Үр дүн']].forEach(([f,l],i)=>{image(s,f,120+i*380,188,236,456);box(s,'screen'+i,l,112+i*380,637,270,30,16,navy,true);});note(s,'Локал release build-ийг 390×844 хэмжээтэй хөтөч дээр ажиллуулж авсан бодит screenshot. Hint хэрэглэсний дараа Apple-г анхны оролдлогоор таасан.');
 }
 if(input.page===7){
 s=page(p,'Аппын бодит дэлгэцүүд · 2','Ангилал сонгох ба өөрийн ахицыг харах');
 image(s,'05-categories.jpg',185,185,230,468);image(s,'04-progress.jpg',630,185,230,468);box(s,'cap1','Ангилал',185,638,300,28,16,navy,true);box(s,'cap2','Миний амжилт',630,638,350,28,16,navy,true);note(s,'Хөтчийг reload хийхэд 150 зоос болон Apple таасан ахиц хэвээр үлдсэнийг шалгасан. Статистик нь энэ тестийн бодит үр дүн.');
 }
 if(input.page===8){
 s=page(p,'Зоос ба оролдлогын дүрэм','Тусламжийн үнэ тогтмол; анхны зөв таалтыг урамшуулна.');
 table(s,['Үйлдэл','Дүрэм'],[['Эхлэх зоос','100 зоос'],['Нэг лого','6 оролдлого'],['Тайлбар Hint','10 зоос · тоглолтод нэг удаа'],['Эхний үсэг','20 зоос · тоглолтод нэг удаа'],['Анх удаа зөв таах','30 + үлдсэн оролдлого × 5 зоос'],['Дахин таасан лого','Нэмэлт зоос олгохгүй']],[420,744]);note(s,'Жишээ: алдаагүй таавал 30 + 6 × 5 = 60 зоос. 100-аас Hint 10 хасаж 60 нэмэхэд 150 болсон. Зоос бол тоглоомын дотоод нэгж, бодит төлбөр биш. Эх сурвалж: guess(), buyHint().');
 }
 if(input.page===9){
 s=page(p,'Кодын хэрэгжүүлэлт','Brand загвар, нэрийг хэвийн болгох болон Progress өгөгдөл');
 s.images.add({path:root+'docs/progress/code.png',alt:'Visual Studio Code дээрх main.dart — нэг кодын screenshot',fit:'contain',position:{left:58,top:182,width:1164,height:458}});note(s,'Энэ бол хэрэглэгчийн хүссэн ганц кодын screenshot. norm() нь том, жижиг үсэг, зай, тэмдэгтийн зөрүүг арилгана. Brand.accepts() зөв хариултыг шалгана. Progress нь хадгалах өгөгдлийг тодорхойлно.');
 }
 return {slides:p.slides.items.length};
}

