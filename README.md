# QuestPro — Квест-бөлмелерді автоматтандыруға арналған интеллектуалды веб-сервис

## Жоба туралы

QuestPro — квест-бөлмелердің жұмысын автоматтандыруға арналған интеллектуалды веб-сервис. Жүйе пайдаланушыларға квесттерді қарауға, брондауға және төлем жасауға мүмкіндік береді. Әкімші квесттерді, бөлмелерді, брондауларды және пайдаланушыларды басқарады.

## 1. Use Case Diagram

Жүйедегі пайдаланушы мен әкімшінің негізгі функциялары көрсетілген.

![Use Case Diagram](diagrams/01-usecase.png)

## 2. Class Diagram

Жүйенің негізгі кластары, олардың атрибуттары, әдістері және байланыстары көрсетілген.

![Class Diagram](diagrams/02-class.png)

## 3. Activity Diagram

Квестті брондау процесінің негізгі әрекеттері мен орындалу реті көрсетілген.

![Activity Diagram](diagrams/03-activity.png)

## 4. Sequence Diagram

Пайдаланушы мен жүйе компоненттері арасындағы өзара әрекеттесу реті көрсетілген.

![Sequence Diagram](diagrams/04-sequence.png)

## 5. ER Diagram

Деректер қорының кестелері, атрибуттары, бастапқы және сыртқы кілттері, байланыстары көрсетілген.

![ER Diagram](diagrams/05-er.png)

## 6. C4 Context Diagram

QuestPro жүйесінің пайдаланушылармен және сыртқы жүйелермен байланысы көрсетілген.

![C4 Context Diagram](diagrams/05-c4-context.png)

## 7. C4 Container Diagram

Жүйенің негізгі контейнерлері және олардың өзара байланысы көрсетілген.

![C4 Container Diagram](diagrams/05-c4-container.png)

## 8. Database

Жобада SQLite деректер қоры қолданылады.

Деректер қоры 10 кестеден тұрады:

1. roles
2. users
3. quests
4. rooms
5. time_slots
6. bookings
7. payments
8. reviews
9. equipment
10. room_equipment

Негізгі SQL файлдары:

- `db/schema.sql` — деректер қорының құрылымы.
- `db/queries.sql` — SQL сұраныстары.

## 9. UI Design

Жобаның пайдаланушы интерфейсі Figma арқылы жобаланады.