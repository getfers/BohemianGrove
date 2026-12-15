# Last Refill 1.1 · Godot 4.5.1

**[Play the Windows release / Скачать игру для Windows](https://github.com/getfers/BohemianGrove/releases/tag/v1.1)**

## English

The distributed player is a single Windows x64 executable with an embedded pack. The ZIP contains the same file. All four acts run locally. The first-person controller, VHS shaders, low-poly scenery, timed cinematics and interactive dialogue are under [Godot](Godot). Local settings persist in the Godot user data folder. Story progress is session-only.

### Rebuild

With PowerShell 7 and Node.js 22+ on Windows, run from the repository root.

```powershell
pwsh -File Tools/build-godot.ps1
```

The script verifies the official portable editor and export templates by SHA-256 under .checks, prepares sound, material maps and text, imports the project, tests both routes, exports, launches a startup test and packages the release. Allow about 2 GB for downloaded tools. No Unity credentials or Godot login are involved.

For an existing Godot 4.5.1 installation with Windows export templates, run the following instead. Point `godot` at the console executable on your system.

```sh
node Tools/prepare-godot.mjs
godot --headless --path Godot --editor --import --quit
godot --headless --path Godot --script res://tests/play.gd --quit-after 600
godot --headless --path Godot --export-release "Windows Desktop" ../Builds/Godot/BohemianGrove.exe
```

The data preparation step copies the shared English and Russian JSON files from Assets/Resources/Story and generates 25 deterministic mono sound clips and 256 × 256 material maps. Generated assets are deliberately excluded from Git. Run preparation before opening the Godot editor and after every story edit. Use `node Tools/validate.mjs`, `node Tools/preview.mjs` and `node Tools/dialogue-test.mjs` for the shared story and optional web preview.

### Rendering checks

For screenshots, run `godot --path Godot --rendering-method forward_plus --script res://tests/play.gd -- shots` and inspect `Builds/Godot`. Repeat with `gl_compatibility` to check the fallback. Each run replaces those screenshots. Check the log for both language completions and for script or shader errors. The procedural tiles come from [surfaces.mjs](Tools/surfaces.mjs). [NOTICE.txt](Godot/NOTICE.txt) credits the head mesh.

### Releases

[GitHub Actions](https://github.com/getfers/BohemianGrove/actions/workflows/build.yml) validates main. A manual run builds an artifact. Pushing a new v-prefixed tag publishes EXE, ZIP and SHA256SUMS.txt unless a release already exists. The automatic job uses the built-in GitHub token. The Unity prototype remains in Assets for reference. Its [old workflow](.github/workflows/unity.yml) is manual only.

## Русский

Версия 1.1 собрана на Godot 4.5.1. Все ресурсы упакованы внутрь одного EXE. Для игры достаточно скачать его или распаковать ZIP. Настройки сохраняются на компьютере, а прогресс сюжета действует до выхода в меню.

Для повторной сборки на Windows из корня репозитория запустите `pwsh -File Tools/build-godot.ps1`. Нужны PowerShell 7, Node.js 22 или новее и около 2 ГБ для временных файлов. Скрипт автоматически скачает редактор и шаблоны, проверит контрольные суммы, подготовит обе локализации и создаст карты материалов 256 × 256 и 25 синтезированных звуков, проверит прохождение, соберёт игру и создаст архив. Результат появится в `Builds/Godot`.

Если Godot уже установлен, используйте команды из английского раздела. Перед открытием проекта выполните `node Tools/prepare-godot.mjs`. Для проверки графики выполните команду из раздела Rendering checks по очереди с параметрами `forward_plus` и `gl_compatibility`. Кадры сохранятся в `Builds/Godot`. Основной код лежит в Godot, а общие JSON — в Assets/Resources/Story. Исходный прототип Unity сохранён отдельно от сборки Godot.

Ветка main проходит автоматические проверки. Ручной запуск Actions создаёт артефакт без публикации. Новый тег с префиксом v запускает выпуск игры. Уже опубликованные версии остаются без изменений.
