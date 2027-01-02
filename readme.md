# Bash Shell Script DBMS

A command-line, menu-based database management system written in Bash. It stores data on the hard disk: each database is a directory, and each table is kept in files inside it.

Users can create, list, connect to and drop databases. Inside a database, they can create, list and drop tables, and insert, select, update and delete rows.

## Folder Structure

```text
DBMS/
├── main.sh
├── database.sh
├── table/
│   ├── create.sh
│   ├── drop.sh
│   ├── insert.sh
│   ├── select.sh
│   ├── update.sh
│   └── delete.sh
├── lib/
│   ├── common.sh
│   └── validation.sh
└── Databases/
    ├── DB1/
    │   ├── Students/
    │   │   ├── metadata
    │   │   └── data.csv
    │   └── Courses/
    │       ├── metadata
    │       └── data.csv
    └── DB2/
        └── Employees/
            ├── metadata
            └── data.csv
```

## Metadata Format

Each table directory holds two files.

`metadata` describes the table:

```text
table=Students
columns=3
names=id,name,age
types=int,string,int
```

`data.csv` holds the rows, with no header row:

```text
1,Ali,21
2,Mona,22
```

The column names, types and row fields all follow the same order.

### Rules

- The first column is always the primary key, and its values must be unique and non empty.
- There are two data types: `int` (digits only) and `string`.
- Leading zeros are removed from `int` values, so `007` is stored as `7`.
- Any column except the primary key can be left empty.
- Values and column names can't contain commas.
- Table and column names start with a letter and contain only letters, digits and underscores.
