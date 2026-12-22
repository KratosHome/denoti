# Denoti

Після виконання кожної задачі вказуй у відповіді повну версію з поля
`version` у `denoti/pubspec.yaml`, включно з номером збірки. Якщо збірку
встановлено на пристрій, окремо зазначай підтверджену версію на ньому.

Якщо зміни варто запушити, додай у відповідь готовий текст коміту.

## Graphify

Для `$graphify` або `/graphify` використовуй локальні інструкції
`denoti/.agents/skills/graphify/SKILL.md`, якщо вони доступні.
Запускай команди з кореня репозиторію. За замовчуванням індексуй лише
код через `graphify extract . --code-only`. Для оновлення карти й звіту
після індексації запусти `graphify cluster-only . --no-label`.
Для пошуку зв’язків використовуй
`graphify query`, `graphify path` або `graphify explain` і звіряй висновки з кодом.

## Mobile iOS Design

Для `$mobile-ios-design` або `/mobile-ios-design` використовуй локальні
інструкції `denoti/.agents/skills/mobile-ios-design/SKILL.md`, якщо вони
доступні. Для екранів Flutter застосовуй рекомендації Apple щодо інтерфейсу
й доступності, а приклади SwiftUI використовуй у нативних компонентах iOS.
