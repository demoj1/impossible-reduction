---
title: "EBIRJA: постановка задачи Jira на внедрение вида торгов «Специальный аукцион»"
owner: "@unassigned"
status: draft
lang: ru-uz
source-lang: uz
provided-by: "автор репозитория; файл «EBIRJA_Maxsus_auksion_Jira_task.docx», получен 2026-12-09"
tags:
  - audience: analyst
  - audience: architect
  - doc-type: reference
related:
  - references/README.md
  - references/laws/pkm-draft-2026-11-10-special-auction_ru-uz.md
---

> **Что это за документ.** Постановка задачи о внедрении «специального аукциона» в системе EBIRJA: пересказ проекта постановления в виде требований к одной системе. В свойствах DOCX автором значится `python-docx`, даты шаблонные: файл собран программой, кто составил документ и когда — не установлено. Это не нормативный акт и не спецификация межоператорского обмена; сам документ оговаривает, что требования подлежат сверке с утверждённой редакцией.
>
> **Откуда текст.** Узбекский текст взят из `incoming/platforms/ebirja/2026-12-09/EBIRJA_Maxsus_auksion_Jira_task.txt` — производного от DOCX-оригинала в той же папке; все 519 слов извлечения вошли в этот файл. Сверено с DOCX 2026-12-10: слова совпадают; в извлечении были потеряны восемь разрывов строк внутри двух абзацев (основание и схема процесса) — здесь они восстановлены по DOCX. Картинок, сносок и колонтитулов в DOCX нет.
>
> **Перевод.** Русский текст — перевод AI-агента (`com: AI`), человеком не проверен; приоритет у узбекского текста. 2026-12-10 перевод сверен AI-агентом с терминами ЗРУ-684 и ПКМ-276 и поправлен по указанию автора репозитория; проверкой человеком это не является. Термины — те же, что в файле проекта постановления; `HKKP` (hisob-kitob-kliring palatasi) — «РКП».

# Задача Jira: внедрение в системе EBIRJA вида торгов «Специальный аукцион»

uz: Jira Task: EBIRJA tizimida “Maxsus auksion” savdo turini joriy etish
com: AI

Основание: проект постановления Кабинета Министров «О мерах по внедрению порядка закупки крупными государственными предприятиями ... посредством „специального аукциона“».
Планируемая дата: 1 января 2027 года.
Примечание: документ является проектом постановления, окончательные требования будут приведены в соответствие с утверждённой редакцией.

uz: Asos: Vazirlar Mahkamasining “Yirik davlat korxonalari tomonidan ... ‘maxsus auksion’ orqali xarid qilish tartibini joriy etish chora-tadbirlari to‘g‘risida”gi qaror loyihasi.
Rejalashtirilgan sana: 2027-yil 1-yanvar.
Eslatma: hujjat qaror loyihasi bo‘lib, yakuniy talablar tasdiqlangan tahrirga moslashtiriladi.
com: AI

## 1. Цель

uz: 1. Maqsad
com: AI

Разработать отдельный вид торгов «Специальный аукцион», предназначенный для закупки работ и услуг для крупных государственных предприятий по принципу понижения стартовой цены.

uz: Yirik davlat korxonalari uchun ishlar va xizmatlarni boshlang‘ich narxni pasaytirish tamoyili asosida xarid qilishga mo‘ljallangan alohida “Maxsus auksion” savdo turini ishlab chiqish.
com: AI

## 2. Заказчики и объявление

uz: 2. Buyurtmachilar va e’lon
com: AI

- Создавать объявление может 21 крупное государственное предприятие из приложения № 1 к проекту постановления.
- Предмет закупки — только работы и услуги; ограничения по стоимости договора нет.
- Объявление размещается не менее чем за 2 рабочих дня до начала аукциона.
- Объявление направляется сначала в структуру комплаенс-контроля заказчика, затем на модерацию оператора.
- Обязательные сведения: предмет и объём, код классификатора, срок и место исполнения, техническое задание, стартовая цена, период аукциона, проект договора.

uz: Qaror loyihasining 1-ilovasidagi 21 ta yirik davlat korxonasi e’lon yaratishi mumkin.
Xarid predmeti — faqat ishlar va xizmatlar; shartnoma qiymati bo‘yicha cheklov yo‘q.
E’lon auksion boshlanishidan kamida 2 ish kuni oldin joylashtiriladi.
E’lon dastlab buyurtmachining komplayens-nazorat tuzilmasiga, keyin operator moderatsiyasiga yuboriladi.
Majburiy ma’lumotlar: predmet va hajm, klassifikator kodi, bajarish muddati va joyi, texnik topshiriq, boshlang‘ich narx, auksion davri, shartnoma loyihasi.
com: AI

## 3. Участники

uz: 3. Ishtirokchilar
com: AI

- Участвуют только резиденты Узбекистана.
- Участник должен быть включён в список Long list и пройти отбор в Short list по соответствующему коду классификатора.
- Участник подаёт ценовое предложение через выбранного им оператора.
- Проверяются сведения о квалификации, лицензиях, разрешениях, специалистах и технике.

uz: Faqat O‘zbekiston rezidentlari qatnashadi.
Ishtirokchi Long list ro‘yxatiga kiritilgan bo‘lishi va tegishli klassifikator kodi bo‘yicha Short list saralashidan o‘tishi kerak.
Ishtirokchi o‘zi tanlagan operator orqali narx taklifini beradi.
Malaka, litsenziya, ruxsatnoma, mutaxassis va texnika ma’lumotlari tekshiriladi.
com: AI

## 4. РКП — задаток и комиссионный сбор

uz: 4. HKKP — zakalat va vositachilik yig‘imi
com: AI

| Платёж | Заказчик | Участник |
|---|---|---|
| Задаток | 3% | 3% |
| Комиссионный сбор | 0,5% | 0,5% |
| Дополнительный задаток | — | При снижении на 20% и более от стартовой цены |

uz:

| To‘lov | Buyurtmachi | Ishtirokchi |
|---|---|---|
| Zakalat | 3% | 3% |
| Vositachilik yig‘imi | 0,5% | 0,5% |
| Qo‘shimcha zakalat | — | Boshlang‘ich narxdan 20% yoki ko‘proq pasaytirilganda |

com: AI

Проценты рассчитываются от стартовой цены. По завершении аукциона задаток участников, не ставших победителями, разблокируется; задаток победителя остаётся заблокированным до исполнения или расторжения договора. Операторы обмениваются состояниями задатка.

uz: Foizlar boshlang‘ich narxdan hisoblanadi. Auksion yakunida g‘olib bo‘lmaganlarning zakalati banddan chiqariladi; g‘olibning zakalati shartnoma bajarilguniga yoki bekor qilinguniga qadar bandda qoladi. Zakalat holatlari operatorlar o‘rtasida almashiladi.
com: AI

## 5. Процесс аукциона

uz: 5. Auksion jarayoni
com: AI

- Участник может несколько раз вносить предложение ниже текущей наименьшей цены.
- Предложения передаются между операторами в режиме реального времени.
- В конце аукциона наименьшая цена автоматически становится победившей; при равной цене преимущество у предложения, зарегистрированного у основного оператора первым.
- Если ценовые предложения подали менее двух участников, аукцион считается несостоявшимся; предоставляется возможность повторного объявления.

uz: Ishtirokchi joriy eng past narxdan past taklifni bir necha marta kiritishi mumkin.
Takliflar operatorlar o‘rtasida real vaqt rejimida uzatiladi.
Auksion oxirida eng past narx avtomatik g‘olib bo‘ladi; teng narxda asosiy operatorda birinchi qayd etilgan taklif ustun.
Kamida ikki ishtirokchi narx taklifini bermasa, auksion o‘tkazilmagan hisoblanadi; qayta e’lon qilish imkoniyati beriladi.
com: AI
com: «Kamida ikki ishtirokchi narx taklifini bermasa» — буквально «если не менее двух участников не подадут ценовое предложение». Переведено по смыслу, ср. схему раздела 9: «Не менее 2 предложений? Нет → Не состоялся».

## 6. Договор и исполнение

uz: 6. Shartnoma va ijro
com: AI

- По цене победителя формируется электронный договор.
- Платежи осуществляются на основании выполненных работ или оказанных услуг и документов о приёмке — полностью или поэтапно.
- Сведения об исполнении фиксируются в системе.
- При расторжении вносятся основание, сторона, ставшая причиной, и подтверждающий документ; участник может дать пояснение в течение 5 рабочих дней.

uz: G‘olib narxi bo‘yicha elektron shartnoma shakllantiriladi.
To‘lovlar bajarilgan ishlar yoki xizmatlar va qabul qilish hujjatlari asosida to‘liq yoki bosqichma-bosqich amalga oshiriladi.
Ijro ma’lumotlari tizimda qayd etiladi.
Bekor qilishda asos, sababchi taraf va tasdiqlovchi hujjat kiritiladi; ishtirokchi 5 ish kuni ichida izoh bera oladi.
com: AI

## 7. Межоператорская интеграция

uz: 7. Operatorlararo integratsiya
com: AI

- Обмен ведётся объявлениями, ценовыми предложениями, результатами аукциона, Long list/Short list, состояниями задатка, договорами, сведениями об исполнении и рейтинге.
- Доводятся результаты голосования комиссии; интеграция разрабатывается в соответствии с утверждаемым техническим регламентом.

uz: E’lonlar, narx takliflari, auksion natijalari, Long list/Short list, zakalat holatlari, shartnomalar, ijro va reyting ma’lumotlari almashiladi.
Komissiya ovoz berish natijalari yetkaziladi; integratsiya tasdiqlanadigan texnik reglamentga muvofiq ishlab chiqiladi.
com: AI

## 8. Long list, Short list и рейтинг

uz: 8. Long list, Short list va reyting
com: AI

- Long list — сведения об участнике, классификаторе, лицензиях, работниках и технике.
- Short list — участники, имеющие право участвовать на основании решения комиссии.
- 100 баллов по деятельности за последние 24 месяца: исполнение договоров, соблюдение срока, расторжение по вине участника и отказ от заключения договора после победы.
- 60–100 баллов — вносится в комиссию; 40–59 — рассматривается дополнительно; 0–39 — в Short list не включается.

uz: Long list — ishtirokchi, klassifikator, litsenziya, xodim va texnika ma’lumotlari.
Short list — komissiya qarori asosida qatnashish huquqiga ega ishtirokchilar.
Oxirgi 24 oylik faoliyat bo‘yicha 100 ball: shartnomalar bajarilishi, muddatga rioya qilish, aybi bilan bekor qilish va g‘oliblikdan keyin shartnoma tuzishdan bosh tortish.
60–100 ball — komissiyaga kiritiladi; 40–59 — qo‘shimcha ko‘rib chiqiladi; 0–39 — Short listga kiritilmaydi.
com: AI

## 9. Схема процесса

uz: 9. Jarayon sxemasi
com: AI

Создание объявления → Комплаенс-контроль → Модерация оператора
↓
Объявление всем операторам → Аукцион → Ценовые предложения
↓
Не менее 2 предложений?
Нет → Не состоялся / повторное объявление
Да → Наименьшая цена → Победитель → Договор → Исполнение → Завершение

uz: E’lon yaratish → Komplayens nazorati → Operator moderatsiyasi
↓
Barcha operatorlarga e’lon → Auksion → Narx takliflari
↓
Kamida 2 ta taklif?
Yo‘q → O‘tkazilmadi / qayta e’lon
Ha → Eng past narx → G‘olib → Shartnoma → Ijro → Yakun
com: AI

## 10. Критерии приёмки

uz: 10. Qabul qilish mezonlari
com: AI

- Вид торгов доступен только разрешённым заказчикам.
- Участие ограничивается по Short list; проверяются сроки объявления.
- Рассчитываются задаток, дополнительный задаток и сборы.
- Победитель определяется автоматически, межоператорский обмен работает.
- Ведутся договор, исполнение, рейтинг и списки; отрицательного влияния на другие виды торгов нет.

uz: Savdo turi faqat ruxsat etilgan buyurtmachilar uchun mavjud.
Short list bo‘yicha ishtirok cheklanadi; e’lon muddatlari tekshiriladi.
Zakalat, qo‘shimcha zakalat va yig‘imlar hisoblanadi.
G‘olib avtomatik aniqlanadi, operatorlararo almashinuv ishlaydi.
Shartnoma, ijro, reyting va ro‘yxatlar yuritiladi; boshqa savdo turlariga salbiy ta’sir bo‘lmaydi.
com: AI

## 11. Примечание

uz: 11. Izoh
com: AI

Требования подготовлены на основе проекта постановления. Перед окончательным внедрением необходимо сверить их с утверждённым нормативным документом и межоператорским техническим регламентом.

uz: Talablar qaror loyihasi asosida tayyorlandi. Yakuniy joriy etishdan oldin tasdiqlangan normativ hujjat va operatorlararo texnik reglament bilan solishtirish zarur.
com: AI
