# Схемы

Схема SVG ниже относится к первой итерации с единым ЦП ([ADR-001](../adr/ADR-001-central-portal.md)). В текущей модели проведение конкретного аукциона передано мастер-оператору площадки создания ([ADR-007](../adr/ADR-007-auction-master.md)), а ведение оригинала Short list, кабинета комиссии и сверки рейтинга закреплено за внешним специальным информационным порталом ([Q-006](../questions/Q-006-admission-owner.md), `agreed`). Актуальные sequence-диаграммы взаимодействий — в сквозных руководствах [аукциона](../integrations/platforms/auction-lifecycle.md), [предотбора](../integrations/platforms/prequalification-lifecycle.md) и [ночного рейтинга](../integrations/platforms/rating-and-execution-lifecycle.md). См. [обзор](../overview.md).

[Карта интеграций предыдущей итерации](cp-integration-map.svg): допуск ведётся в ЦП, сведения приходят от площадок, состояние допуска возвращается операторам.

![Карта интеграций](cp-integration-map.svg)

Пустой блок — источник нужен, данные уточняются. Зелёный — понятны предметные данные и потребность; это не подтверждение готового API. Стрелки показывают логический поток, прямой маршрут подключения ещё не выбран.

В `archive/` сохранены ранние наброски из первой беседы ([auction-architecture-v1.svg](archive/auction-architecture-v1.svg), [cp-integration-map-v1.svg](archive/cp-integration-map-v1.svg)). Они не являются текущей моделью; асимметрия Hayotbirja и передача допуска как входа были исправлены.
