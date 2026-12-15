# Archive · Unity development notes

**The v1.0 release uses Godot.** The current Unity workflow is manual and only prepares an artifact. Tag publishing below describes the former pipeline. See [SETUP_GUIDE.md](SETUP_GUIDE.md) for the active build.

# Last Refill — build and release / Сборка и выпуск

[Player downloads / Скачать игру](https://github.com/getfers/BohemianGrove/releases) · [Actions](https://github.com/getfers/BohemianGrove/actions/workflows/unity.yml) · [Secrets](https://github.com/getfers/BohemianGrove/settings/secrets/actions)

## English

### Open the project

Install Git with Git LFS, [Unity 2022.3.62f1](https://unity.com/releases/editor/whats-new/2022.3.62f1) with Windows Build Support, and activate Unity through Unity Hub. Use the Built-in Render Pipeline and legacy Input Manager. The project already includes the input axes.

```sh
git lfs install
git clone https://github.com/getfers/BohemianGrove.git
cd BohemianGrove
git lfs pull
```

Add the cloned project folder to Unity Hub, open `Assets/Scenes/MonteRio.unity` and press Play. The scene creates its camera and scenery at runtime. In the editor, F1 returns to the title, F2 opens the house, F3 the gates, F4 the ritual approach, F5 the chase and F6 the last night. These shortcuts are excluded from player builds.

### One-click Windows build

- **Player only** — choose **Last Refill → Build Windows x64**. Keep the entire `Builds/StandaloneWindows64` directory together.
- **Player and installer** — install [Inno Setup 6.3 or later in the 6.x series](https://jrsoftware.org/isdl.php) with Russian language files. Select **Last Refill → Build Windows + Installer**. Alternatively, close the project in Unity and double-click `Build-Installer.cmd`. The output is `Builds/BohemianGrove_Setup.exe`. The installer uses a per-user folder and offers a desktop shortcut. The default local installer version is set by GameVersion in `installer.iss`. Update it before shipping.
- For custom installation paths set `UNITY_EXE` and `INNO_ISCC` to the full executable paths. Reopen Unity after changing its environment. A batch-mode failure is recorded in `Builds/installer.log`. If compilation fails, do not distribute an older file left in Builds.
- Test on a clean Windows account. Check both languages, the VHS slider, all four acts, the poster text, restarting, and uninstalling. Read [Audio.md](Docs/Audio.md) to add licensed recordings before a final content release. No external field recordings are bundled.

### Original Unity pipeline (historical)

1. The repository owner should follow [GameCI activation](https://game.ci/docs/github/activation/) and set **repository secrets** under **Settings → Secrets and variables → Actions**. Use `UNITY_EMAIL`, `UNITY_PASSWORD` and the complete contents of the activated license in `UNITY_LICENSE` for Personal. For serial-based Professional activation use `UNITY_SERIAL` in place of the license file. Keep credentials and activation files out of the repository, chat, logs and release attachments.
2. This archived workflow is manual only. Use **Actions → Legacy Unity project (manual only) → Run workflow** on main for a build test before tagging. The resulting workflow artifact is available to repository readers with GitHub access. It expires after seven days. Manual runs do not publish a release.
3. After checking the build, push a fresh version tag on the tested commit. The following commands are an example.

```sh
git push origin main
git tag -a unity-example -m "Last Refill unity-example"
git push origin unity-example
```

[Unity Builder](https://game.ci/docs/github/builder/) calls `BuildScript.BuildWindows`. The workflow verifies the player, runtime, DLL and data folder, archives the full player, then publishes the ZIP and SHA-256 checksum using [GitHub CLI](https://cli.github.com/manual/gh_release_create). Only the release job can write repository contents. Use a new tag for a new build. After a credentials error, fix the secrets and rerun the failed jobs for the existing tag.

4. To add the optional locally tested installer to the same release, use **Releases → Edit → Attach binaries** or run the following command from a signed-in GitHub CLI. Replace unity-example with the published tag. The installer is built locally, independently of the automatic ZIP.

```sh
gh release upload unity-example Builds/BohemianGrove_Setup.exe --repo getfers/BohemianGrove
```

### Data checks

Run these commands from the project root using Node.js 22+ with no npm packages.

```sh
node Tools/validate.mjs
node Tools/preview.mjs
node Tools/dialogue-test.mjs
```

The preview generator updates Diner.html and Docs/Diner.md. Commit both after editing the story. The test simulates all 32 routes in each language. An optional Windows Roslyn check using PowerShell 7 accepts `pwsh -File Tools/Compile.ps1 -Assemblies "path/to/UnityEngine/assemblies"`. It uses runtime reference DLLs only. Run Unity to test shaders, editor scripts, builds and gameplay.

## Русский

### Открытие проекта

Установите Git с Git LFS и Unity 2022.3.62f1 с поддержкой сборки Windows. Активируйте редактор через Unity Hub. Выполните команды клонирования из начала инструкции. В Unity Hub добавьте папку с Assets, Packages и ProjectSettings. Откройте `Assets/Scenes/MonteRio.unity` и нажмите **Play**. Камера и окружение появятся во время запуска. Используется Built-in Render Pipeline и стандартный Input Manager. [Архитектура и быстрые переходы F1–F6](Docs/Architecture.md) помогут проверить отдельные акты.

### Сборка в один клик

- **Только игра** — пункт **Last Refill → Build Windows x64** создаёт `Builds/StandaloneWindows64/BohemianGrove.exe` с необходимыми библиотеками и данными.
- **Игра и установщик** — установите Inno Setup версии 6.3 или новее в пределах ветки 6.x с русским языковым файлом. Выберите **Last Refill → Build Windows + Installer**. Можно также закрыть проект в Unity и дважды нажать на `Build-Installer.cmd`. Готовый файл появится в `Builds/BohemianGrove_Setup.exe`. Перед выпуском обновите GameVersion в `installer.iss`.
- Для нестандартных путей задайте переменные окружения `UNITY_EXE` и `INNO_ISCC` с полными путями до Unity.exe и ISCC.exe. При ошибке смотрите `Builds/installer.log`. Проверьте запуск, оба языка, концовку и удаление игры на чистой учётной записи Windows.

### Прежняя схема автопубликации Unity (архив)

1. Владелец репозитория добавляет в [секреты GitHub Actions](https://github.com/getfers/BohemianGrove/settings/secrets/actions) переменные `UNITY_EMAIL`, `UNITY_PASSWORD` и `UNITY_LICENSE` для Personal. Последняя содержит полный текст активированной лицензии. Для Professional с серийным номером используйте `UNITY_SERIAL` вместо файла лицензии. Не публикуйте эти значения в файлах проекта, переписке и релизах.
2. Обновление main запускает проверку двух графов диалогов, сцены и превью. Для пробной сборки без релиза используйте **Actions → Legacy Unity project (manual only) → Run workflow**. Артефакты публичного проекта доступны пользователям GitHub с правом чтения.
3. После проверки создайте и отправьте новый тег с префиксом v, например `unity-example`. Команды приведены выше. GitHub Actions соберёт Windows x64 через GameCI, проверит комплектность, упакует всю папку и выложит ZIP вместе с SHA-256 в Releases. При ошибке активации исправьте настройки и повторно запустите упавшие задания.
4. Локальный установщик можно дополнительно приложить к этому релизу через **Edit → Attach binaries** или команду `gh release upload` из английского раздела. Тег `diner-preview` содержит только автономное превью первой главы. Для него сборка Unity не запускается.

### Содержимое

[Английские реплики](Assets/Resources/Story/en.json) и [русские реплики](Assets/Resources/Story/ru.json) охватывают четыре акта, включая титры и объявления о пропаже. [Tape.shader](Assets/Resources/Tape.shader) отвечает за помехи, [Surface.shader](Assets/Resources/Surface.shader) — за материалы и воду. После правок текста выполните три команды Node.js выше и сохраните обновлённые Diner.html и Docs/Diner.md в Git. Полевые звуки подключаются отдельно по [карте звуков](Docs/Audio.md).
