# Project Monterey — инструкция по добавлению чата

Это пример того, как добавить вкладку чата в окно, созданное `Gui.lua`. Пример демонстрационный: сообщения хранятся только в памяти текущего клиента и **не отправляются** другим игрокам или на сервер.

## 1. Получите готовое приложение

`Gui.lua` возвращает таблицу библиотеки. Если приложение уже запущено вашим загрузчиком, используйте его объект `app` — второе окно создавать не нужно. Для отдельного примера:

```lua
-- library — таблица, возвращённая Gui.lua вашим загрузчиком.
local app = library.build_default_app({
    title = "My App",
})

local window = app.window
```

## 2. Добавьте вкладку и элементы чата

Вставьте этот блок после создания `app` и до завершения своего загрузчика:

```lua
local chat_tab = window:create_tab({
    title = "Chat",
    icon = "message-circle",
    layout_order = 50,
    save = false,
})

local chat_section = chat_tab:create_section({
    title = "Conversation",
    side = "Left",
})

local transcript = chat_section:create_paragraph({
    title = "Messages",
    content = "No messages yet.",
})

local composer = chat_section:create_input({
    title = "Message",
    placeholder = "Write a message...",
    max_length = 240,
})

local messages = {}
local maximum_messages = 40

local function append_message(author, text)
    author = tostring(author or "Unknown"):gsub("[%c]", " ")
    text = tostring(text or ""):gsub("[%c]", " ")
    if text == "" then return end

    table.insert(messages, author .. ": " .. text)
    while #messages > maximum_messages do
        table.remove(messages, 1)
    end

    transcript:set_content(table.concat(messages, "\n"))
end

chat_section:create_button({
    title = "Send (local demo)",
    style = "primary",
    callback = function()
        local text = tostring(composer:read() or "")
        text = text:gsub("^%s+", ""):gsub("%s+$", "")
        if text == "" then return end

        append_message("You", text)
        composer:set("", true)
    end,
})

append_message("System", "Local demo only — messages are not sent anywhere.")
```

### Что можно настроить

- `title` — подпись вкладки или секции.
- `icon` — значок вкладки; в примере используется `message-circle`.
- `layout_order` — положение вкладки в списке.
- `max_length` — ограничение длины вводимого сообщения.
- `maximum_messages` — сколько последних сообщений держать в журнале.
- `save = false` — не сохранять содержимое чата в пользовательском конфиге.

Основные методы для примера: `window:create_tab`, `tab:create_section`, `section:create_paragraph`, `section:create_input` и `section:create_button`. Журнал обновляется через `transcript:set_content(...)`, а значение поля читается через `composer:read()`.

## 3. Подключение своего внешнего чата

В примере выше нет сетевого слоя. Чтобы подключить свой сервис, замените локальный вызов `append_message("You", text)` на вызов вашего адаптера отправки, а входящие сообщения передавайте в `append_message(author, text)`:

```lua
-- Контракт-пример; chat_adapter нужно реализовать отдельно.
-- chat_adapter.send(text) отправляет сообщение вашему сервису.
-- chat_adapter.subscribe(callback) подписывает на входящие сообщения
-- и возвращает RBXScriptConnection либо функцию отписки.

-- local subscription = chat_adapter.subscribe(function(author, text)
--     append_message(author, text)
-- end)
-- app.ui_library:clean(subscription) -- освободить подписку при выгрузке GUI
```

Не вставляйте сюда секретные ключи или токены: клиентский Lua-код виден пользователю. Для реального чата отправку и права доступа проверяйте на своём сервере. Если писать могут только администраторы, сервер должен проверять их права при каждом сообщении; скрытие кнопки или вкладки на клиенте само по себе не защищает доступ.
