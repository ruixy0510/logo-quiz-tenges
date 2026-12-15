from pathlib import Path
from copy import deepcopy
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.enum.style import WD_STYLE_TYPE
from docx.opc.constants import RELATIONSHIP_TYPE as RT

ROOT=Path(__file__).resolve().parent.parent
APP_URL='https://logo-quiz-mn.netlify.app'

def app_link(paragraph, size=11):
    link=OxmlElement('w:hyperlink')
    link.set(qn('r:id'),paragraph.part.relate_to(APP_URL,RT.HYPERLINK,is_external=True))
    run=paragraph.add_run(APP_URL)
    run.font.name='Arial'
    run.font.size=Pt(size)
    run.font.color.rgb=RGBColor.from_string('163D78')
    run.underline=True
    link.append(run._r)
    paragraph._p.append(link)
doc=Document('C:/Users/asus/Downloads/Ugiin_Haan_widget_shaardlaga.docx')
for style in doc.styles:
    if style.style_id in ['Heading1','Heading2']:
        style.name='heading '+style.style_id[-1]
for name, ident, fmt, label in [('List Bullet',900,'bullet','•'),('List Number',901,'decimal','%1.')]:
    if name not in doc.styles:
        st=doc.styles.add_style(name,WD_STYLE_TYPE.PARAGRAPH);st.base_style=doc.styles['Normal']
        a=OxmlElement('w:abstractNum');a.set(qn('w:abstractNumId'),str(ident));lvl=OxmlElement('w:lvl');lvl.set(qn('w:ilvl'),'0')
        for tag,key,value in [('start','val','1'),('numFmt','val',fmt),('lvlText','val',label)]:
            e=OxmlElement('w:'+tag);e.set(qn('w:'+key),value);lvl.append(e)
        a.append(lvl);doc.part.numbering_part.element.append(a)
        num=OxmlElement('w:num');num.set(qn('w:numId'),str(ident));e=OxmlElement('w:abstractNumId');e.set(qn('w:val'),str(ident));num.append(e);doc.part.numbering_part.element.append(num)
        np=OxmlElement('w:numPr');e=OxmlElement('w:numId');e.set(qn('w:val'),str(ident));np.append(e);st.element.get_or_add_pPr().append(np)
if 'Table Grid' not in doc.styles:
    doc.styles.element.append(deepcopy(Document().styles['Table Grid'].element))
body=doc._element.body
for e in list(body):
    if e.tag!=qn('w:sectPr'):body.remove(e)
for name in ['Normal','Title','Heading 1','Heading 2']:
    style=doc.styles[name];style.font.name='Arial'
doc.styles['Normal'].font.size=Pt(12)
doc.styles['Normal'].paragraph_format.space_after=Pt(7)
doc.styles['Normal'].paragraph_format.line_spacing=1.08
doc.styles['Heading 1'].font.size=Pt(14)
doc.styles['Heading 1'].paragraph_format.keep_with_next=True
def p(text='',bold=False,size=None):
    a=doc.add_paragraph();r=a.add_run(text);r.font.name='Arial';r.bold=bold
    if size:r.font.size=Pt(size)
    return a
def h(text):doc.add_heading(text,level=1)
def table(head,rows,widths=None):
    t=doc.add_table(rows=1,cols=len(head));t.style='Table Grid'
    for c,v in zip(t.rows[0].cells,head):c.text=v
    repeat=OxmlElement('w:tblHeader');t.rows[0]._tr.get_or_add_trPr().append(repeat)
    for vals in rows:
        for c,v in zip(t.add_row().cells,vals):c.text=v
    for i,row in enumerate(t.rows):
        for c in row.cells:
            for a in c.paragraphs:
                a.paragraph_format.space_after=Pt(5)
                a.paragraph_format.space_before=Pt(5)
                for r in a.runs:r.font.name='Arial';r.font.size=Pt(10.5);r.bold=i==0
            if i==0:
                sh=OxmlElement('w:shd');sh.set(qn('w:fill'),'E6EAF1');c._tc.get_or_add_tcPr().append(sh)
    return t

p('Анги: ПХИ-3');p('Код: B232660141')
p('Лабораторийн ажил №10',True,24)
p('Хичээл: F.CSM317 — Мобайл программчлал',size=13)
p('Сэдэв: Logo Quiz — алдартай компанийн лого таах апп',size=13)
p('Гүйцэтгэсэн: М.Тэнгэс');p('Шалгасан: Ч.Түмэннасан')
h('1. Товч танилцуулга')
p('Logo Quiz нь компанийн логог хараад брэндийн нэрийг таах Flutter апп юм. Тоглогч нэг логонд зургаан оролдлого ашиглаж, шаардлагатай үед тайлбар болон эхний үсгийн тусламж авна. Апп нь 19 бодит лого, 5 ангилал, өдрийн сорил, зоос болон ахиц хадгалах боломжтой.')
h('Зорилго, зорилт')
p('Зорилго нь брэнд таних чадварыг зугаатай тоглолтоор шалгах, Flutter-ийн оролт, навигаци, төлөв болон локал хадгалалтыг хэрэгжүүлэх юм.')
for text in ['Логог SVG зургаар харуулж хариулт авах.','Хариултыг шалган, оролдлого болон зоосыг шинэчлэх.','Чөлөөт тоглолт, ангилал, өдрийн сорил санал болгох.','Ахиц болон статистикийг төхөөрөмж дээр хадгалах.']:
    doc.add_paragraph(text,style='List Bullet')
app_link(p('Апп: ',size=11))
p('GitHub: https://github.com/ruixy0510/logo-quiz-tenges',size=11)

doc.add_page_break();h('2. Ашигласан гол widget-үүд')
table(['Widget / хэрэгсэл','Зориулалт','Апп дахь хэрэглээ'],[
['NavigationBar','Навигаци','Тоглох, Ангилал, Амжилт таб'],['SingleChildScrollView','Гүйлгэх','Жижиг дэлгэц дээрх агуулга'],['Column, Row, Wrap','Байрлал','Карт, товч, статистик'],['TextField','Оролт','Брэндийн нэр бичих'],['SvgPicture','Зураг','Локал SVG лого'],['ImageFiltered','Дүрсний эффект','Лого бүдгэрүүлэх'],['FilledButton, OutlinedButton','Үйлдэл','Шалгах болон тусламж'],['AlertDialog','Үр дүн','Зөв / буруу таалтын цонх'],['SnackBar','Анхааруулга','Хоосон болон давхар хариулт'],['LinearProgressIndicator','Ахиц','Таасан логоны хувь'],['StatefulWidget, setState','Төлөв','Тоглолтын явц'],['SharedPreferences','Хадгалалтын package','Зоос, ахиц, статистик']])
p('SharedPreferences нь widget биш, локал хадгалалтын package юм. Кодод ChangeNotifier болон Firebase ашиглаагүй.',size=10.5)

doc.add_page_break();h('3. Шаардлагын шинжилгээ')
p('Хэрэглэгч: алдартай брэндийн логог таних чадвараа шалгахыг хүссэн сурагч, оюутан болон сонирхогч.')
doc.add_heading('Функциональ шаардлага',level=2)
table(['Код','Шаардлага'],[['F1','Бодит лого харуулж, компанийн нэр оруулах.'],['F2','Том, жижиг үсэг, зай болон тэмдэгтийн зөрүүг хэвийн болгож шалгах.'],['F3','Нэг логонд 6 оролдлого өгөх; давхар буруу хариултыг дахин тооцохгүй.'],['F4','Тайлбар Hint болон эхний үсэг авах.'],['F5','Чөлөөт тоглолт, ангилал, өдрийн сорил сонгох.'],['F6','Зоос, таасан лого, нийт таалт болон ялалтыг хадгалах.'],['F7','Үр дүнгийн цонх болон дараагийн логог харуулах.']])
doc.add_heading('Функциональ бус шаардлага',level=2)
table(['Код','Шаардлага'],[['N1','Утас болон компьютерийн хөтөч дээр responsive харагдах.'],['N2','Монгол хэлний тайлбар, кирилл дэмжих Noto Sans үсэг ашиглах.'],['N3','Ахиц тухайн хөтөч дээр дахин нээхэд хадгалагдах.'],['N4','Логог апптай хамт багцалж, гаднын зураг ачаалах хамаарлыг багасгах.'],['N5','Netlify HTTPS холбоосыг QR-аар нээх.']])

doc.add_page_break();h('4. Зоос болон тоглолтын дүрэм')
table(['Үйлдэл','Дүрэм'],[['Эхлэх зоос','100'],['Оролдлого','Нэг логонд 6'],['Тайлбар Hint','10 зоос, тоглолтод нэг удаа'],['Эхний үсэг','20 зоос, тоглолтод нэг удаа'],['Анхны зөв таалт','30 + үлдсэн оролдлого × 5 зоос'],['Дахин таасан лого','Нэмэлт зоосгүй']])
p('Жишээ: Apple-г алдаагүй таавал 60 зоос авна. Эхлэх 100 зоосноос Hint 10 зоос авч, дараа нь зөв таавал 150 зоос болно. Зоос нь тоглоомын дотоод нэгж бөгөөд бодит төлбөр биш.')
h('Ашиглах заавар')
for text in ['QR уншуулж аппыг хөтөч дээр нээнэ.','Лого таах эсвэл өдрийн сорилыг сонгоно.','Компанийн англи нэрийг бичиж хариултаа шалгана.','Шаардлагатай бол Hint эсвэл эхний үсэг авна.','Амжилт табаас таасан лого болон зоосоо харна.']:
    doc.add_paragraph(text,style='List Number')
a=doc.add_paragraph();a.alignment=WD_ALIGN_PARAGRAPH.CENTER;a.add_run().add_picture(str(ROOT/'docs/qr-app.png'),width=Inches(1.45))
a=doc.add_paragraph();a.alignment=WD_ALIGN_PARAGRAPH.CENTER;app_link(a,12)

doc.add_page_break();h('5. Аппын бодит дэлгэцүүд')
t=doc.add_table(rows=2,cols=2)
for cell,(name,label) in zip([c for r in t.rows for c in r.cells],[('01-home.jpg','Нүүр'),('02-game.jpg','Лого таах'),('03-result.jpg','Үр дүн'),('04-progress.jpg','Миний амжилт')]):
    a=cell.paragraphs[0];a.alignment=WD_ALIGN_PARAGRAPH.CENTER;a.add_run().add_picture(str(ROOT/'docs/screenshots'/name),height=Inches(2.6));a=cell.add_paragraph(label);a.alignment=WD_ALIGN_PARAGRAPH.CENTER
h('6. Дүгнэлт')
p('Flutter-ийн навигаци, текст оролт, зураг, харилцах цонх болон төлөв шинэчлэх боломжийг ашиглан тоглолтын бүрэн урсгал хэрэгжүүлэв. Хариулт шалгах, өгөгдөл хадгалах болон тоглолтын widget-ийн 3 автомат тест амжилттай болсон. Гар утасны харагдац, тусламж, зөв хариултын шагнал, дахин нээхэд ахиц үлдэхийг хөтчөөр шалгав.')
p('Ахиц нь төхөөрөмж хооронд синк хийхгүй. Цаашид логоны сан, хэрэглэгчийн бүртгэл болон онлайн ахиц хадгалах боломж нэмэхээр өргөтгөж болно.')
p('Компанийн лого, барааны тэмдэг нь тухайн эзэмшигчийн өмч. Simple Icons-оос авсан логог сургалтын зориулалтаар ашиглав. Үсэг: Noto Sans, SIL Open Font License.',size=10)
doc.core_properties.author='М.Тэнгэс';doc.core_properties.title='Logo Quiz — шаардлагын шинжилгээ'
out=ROOT/'deliverables';out.mkdir(exist_ok=True)
doc.save(out/'Logo_Quiz_Shaardlaga.docx')
print('Created',out/'Logo_Quiz_Shaardlaga.docx')
