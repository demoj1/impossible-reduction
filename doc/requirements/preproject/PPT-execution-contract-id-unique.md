---
title: "PPT-execution-contract-id-unique: ID договора не повторяется у разных операторов"
owner: "@unassigned"
status: draft
tags:
  - audience: analyst
  - audience: architect
  - doc-type: requirement
id: PPT-execution-contract-id-unique
scope: exchange
basis: ["NC-011#N5", "NC-011#N7", "NC-011#N8", "NC-011#N9", "NC-011#N10", "NC-011#N4"]
basis_status: draft
verified-by:
  architect:
  legal:
verified-date:
---

# PPT-execution-contract-id-unique: ID договора не повторяется у разных операторов

Вывод AI-агента от 2026-12-10 из разбора проекта ПКМ; человеком не проверен. Основание — проект, а не принятый акт, в переводе AI: требование предварительное.

## Требование

ID договора однозначен в обмене: два оператора не обозначают одним ID разные договоры, а все сведения об одном договоре несут один и тот же ID.

## Основание

- [NC-011#N5](../../../concepts/nc-011-contract-execution.md#N5), [NC-011#N7](../../../concepts/nc-011-contract-execution.md#N7), [NC-011#N8](../../../concepts/nc-011-contract-execution.md#N8), [NC-011#N9](../../../concepts/nc-011-contract-execution.md#N9), [NC-011#N10](../../../concepts/nc-011-contract-execution.md#N10) — сведения об исполнении указывают договор только его ID · так как получатель относит сведение к договору по одному этому признаку
- [NC-011#N4](../../../concepts/nc-011-contract-execution.md#N4) — сведения всех операторов передаются в общий обмен · так как у получателя сведения разных операторов сводятся вместе, и два договора с одинаковым ID стали бы одним

## Чего требование не решает

- Формат ID договора и кто его выдаёт — пробел 1 разбора [NC-011](../../../concepts/nc-011-contract-execution.md).
- ID лота и его связь с договором — пробел 5 разбора [NC-011](../../../concepts/nc-011-contract-execution.md), [Q-007](../../questions/Q-007-auction-id.md).

## Выполнение

Не установлено. Модель, контракт, RFC и ADR, которые выполняют требование, ссылаются на него сами. [Правила реестра](README.md).
