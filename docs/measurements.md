# Заміри (для звітів)

## ЛР 3, п. 4 — три операції по 500 мс
| Дата | Послідовно | Одночасно (Future.wait) |
|---|---|---|
| 2026-12-15 | 1511 мс | 504 мс |

Після ввімкнення `unawaited_futures` і `discarded_futures` аналізатор у наявному коді зауважень не дав: асинхронних викликів до цього моменту в проєкті не було.

## ЛР 4, п. 3–5 — залежності (2026-12-15)
- Прямі: `args` 2.7.0, `http` 1.7.0, `path` 1.9.1; dev: `lints` 6.1.0, `test` 1.34.0.
- Транзитивних пакетів: 45 (більшість тягне `test`).
- `dart pub outdated`: «Found no outdated packages» — оновлювати нічого.

## ЛР 2, п. 4 — `==` і `hashCode` у `Set` (2026-12-21)
Два окремо розібрані однакові рядки `Training.fromCsv(...)`:

| Варіант | `identical(a, b)` | `a == b` | розмір `{a, b}` |
|---|---|---|---|
| з `==` і `hashCode` | false | true | 1 |
| лише `==` (hashCode тимчасово прибрано) | false | true | 2 |

Без `hashCode` об'єкти рівні за `==`, але мають різні хеш-коди за замовчуванням, тому `Set` кладе їх у різні кошики і не помічає дубля. Аналізатор при цьому видає `hash_and_equals`: «Missing a corresponding override of 'hashCode'».

## ЛР 3, п. 2–3 — асинхронне сховище і «забутий await» (2026-12-21)
- Повторний замір: послідовно 1510 мс, одночасно 505 мс.
- Після `await repo.save(...)` у сховищі 1 запис і `load` його повертає.
- Виклик `save` без `await`: одразу після нього у сховищі все ще 1 запис, через 600 мс — 2. Тобто код іде далі раніше, ніж дані записані.
- Якщо написати просто `repo.save(second);`, аналізатор з лінтом `unawaited_futures` видає: «Missing an 'await' for the 'Future' computed by this expression. Try adding an 'await' or wrapping the expression with 'unawaited'» (`unawaited_futures`); у демонстрації виклик свідомо обгорнуто в `unawaited(...)`, щоб показати намір.

## ЛР 2, п. 6 — запечатаний клас і switch без default (2026-12-22)
Спершу підтипів було чотири (біг, велосипед, плавання, йога). Після додавання п'ятого `Walking` без нової гілки у `restHours` аналізатор видав помилку:

```
error - lib/model/activity.dart:63:30 - The type 'Activity' isn't exhaustively matched by the switch cases since it doesn't match the pattern 'Walking()'. Try adding a wildcard pattern or cases that match 'Walking()'. - non_exhaustive_switch_expression
```

Після додавання гілки `Walking() => 0` помилка зникла. Без `sealed` компілятор цього б не помітив.
