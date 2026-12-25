# Library database in PostgreSQL

SQL scripts for a small library: members, books, loans and fines. They show how a database can protect its own data.

![Script output](screenshot.png)

## What it covers

| Script | Topic |
|---|---|
| `01_schema_and_data.sql` | Tables, keys and made-up sample data |
| `02_views.sql` | Views, and a materialized view of members who borrowed in 2023 |
| `03_transactions.sql` | Undoing a change with `ROLLBACK`, saving it with `COMMIT` |
| `04_constraints.sql` | Refusing duplicate emails, wrong years, large fines and badly formatted phone numbers |
| `05_index_and_roles.sql` | An index, and roles that can read only what they need |

## Technologies

SQL and PostgreSQL. You need [PostgreSQL](https://www.postgresql.org/download/) with its `psql` command-line tool.

## Run it

Use an empty practice database, because the first script deletes tables with the same names.

```
createdb library_demo
psql -d library_demo -f 01_schema_and_data.sql
```

Run the other scripts the same way, in order. The last one creates three roles, so your user needs permission to do that.

Checked with PostgreSQL 19 through PGlite, not with a full server.

## Background

This grew out of a databases lab at Bishop's University that was submitted as a group. I did the technical work on the exercises used here: views, transactions, constraints, a custom type, an index and roles.

For this version, the table definitions and sample data were written from scratch, and automatic checks replaced the manual ones. I made this revision with help from an AI assistant.

## Known limitations

- The sample data is tiny, so it cannot show the index making searches faster.
- There is no application on top of the database.
