# Звук «До закрытия»

Голоса Лео и Маркуса не записываются. Реплики читаются с экрана. Уличный шум, гул голосов и хор должны восприниматься как часть пространства. Музыка появляется только после удара на чёрном экране.

## Где искать

В [Freesound](https://freesound.org/search/) скопируй один запрос из таблицы и выбери фильтр **Creative Commons 0**. Проверь лицензию на странице каждой записи. В библиотеке есть разные лицензии, см. [пояснения Freesound](https://freesound.org/help/faq/) и [описание CC0](https://creativecommons.org/publicdomain/zero/1.0/). Метка CC0 сама по себе не подтверждает происхождение записи. Для архивного public domain материала проверь, что статус указан для самой фонограммы. Здесь приведены поисковые запросы. Проект не содержит сторонних записей.

Ищи описания с моделью рекордера, местом и условиями записи, словами *field recording*, *raw*, *unprocessed*, *binaural*. Прослушай исходник целиком. Отбрасывай клипы с узнаваемой фоновой музыкой, разборчивыми частными беседами, голосовыми тегами и генеративными эффектами. Для ритуала нужны акустический рог, низкий унисон без различимых слов и открытое пространство. Подлинные записи конкретной церемонии не требуются.

## Карта звуков

Имя в первой колонке — точное имя файла без расширения. Помести WAV или OGG в `Assets/Resources/Audio/`. На один ключ оставь один файл. Пример пути — `Assets/Resources/Audio/needles.wav`.

| Ключ | Запрос | Монтаж и воспроизведение |
|---|---|---|
| diner | american diner ambience restaurant walla no music stereo field recording | Бесшовный стереофон 60–120 с, без отчётливой речи |
| cutlery | fork knife scraping ceramic plate single clink foley | Один лёгкий звон вилки перед укусом |
| bite | soft bread bite chew mouth closed foley | Короткий приглушённый укус |
| sip | sip coffee ceramic mug swallow foley | Один глоток, без реплик |
| house | suburban living room night room tone refrigerator hum | Тихая петля для дома |
| paper | single sheet paper turn desk close mic | Шорох при осмотре |
| switch | handheld flashlight mechanical click switch | Один щелчок |
| cloth | heavy cotton coat rustle putting on jacket | Короткий шелест |
| floor | sneaker footstep wooden stairs single | Одиночный шаг по полу |
| door | wood front door latch open slow hinge | Длительность около 1,1 с |
| wind | northern california redwood forest night wind canopy field recording | Длинная стереопетля леса |
| gravel | distant car tires gravel approach slow | Въезд колонны |
| suv | large petrol engine low rpm rolling slow exterior loop | Моно, петля на каждом автомобиле |
| needles | single shoe footstep pine needles dry forest floor | Один шаг, начало без тишины |
| horn | long natural horn low note outdoor alphorn distant | Одна нота, сохрани естественный хвост |
| chant | low male choir humming unison sustained drone live field recording | Петля моно, источник у статуи с радиусом 220 м |
| fire | large bonfire crackle outdoor campfire roar field recording | Моно, петля у костра |
| ignite | dry tinder ignition fire flare short whoosh | Момент поджигания плота |
| twig | dry twig snap under shoe forest | Перед поворотом свидетеля |
| shout | crowd startled gasp distant alarm nonverbal | Единичный неразборчивый возглас, сами слова в субтитрах |
| idle | older sedan engine idle exterior low rumble exhaust loop | Моно, петля с позиции седана |
| carDoor | car doors opening exterior latch double | Два замка с разницей около 0,2 с |
| blip | muted mechanical keyboard key tap single | Необязательная замена тика, 12–25 мс |
| sting | bass drum very low single impact decay | Необязательная замена удара, 3 с |
| outro | original melancholic detuned analog synth ambient instrumental | Необязательная замена авторской темы, 32 с |

## Импорт и контроль

1. Сохрани оригиналы отдельно. Для каждого файла запиши автора, URL карточки, название, лицензию, дату проверки и обработку в [реестре](Sources.csv).
2. Для длинных петель подготовь ровный стык с кроссфейдом. В Unity для длинных файлов начни со Streaming и Vorbis. Короткие эффекты можно держать в памяти. Пространственные источники сведи в моно, фон оставь в стерео.
3. Проверь громкость в наушниках на умеренном уровне. В закусочной должны различаться приборы и шаги, на тропе хор должен нарастать по мере приближения. В доме двигатель слышен сквозь оконную раму. До финала фоновой музыки нет.
4. Без записей Soundstage пропускает соответствующие события. Собственный синтез предусмотрен только для тика интерфейса, удара и финальной музыки. Если нет подходящего хора с известным происхождением, оставь ключ пустым до получения записи с разрешением.
