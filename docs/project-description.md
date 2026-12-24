# Bash Shell Script Database Management System (DBMS)

The project aims to develop a DBMS that will enable users to store and retrieve data from the hard disk.

## Features

The application will be a CLI menu-based app that provides the user with the following menu items.

### Main Menu

- Create Database
- List Databases
- Connect to Database
- Drop Database

### Database Menu

When the user connects to a specific database, a new screen will appear with this menu:

- Create Table
- List Tables
- Drop Table
- Insert into Table
- Select from Table
- Delete from Table
- Update Row

## Hints

- Each database will be stored as a directory in the same location as the current script file.
- Don't use absolute paths in your scripts.
- The tables are stored in files, which can be in CSV, JSON, or XML format.
- You can divide the table information into two parts, metadata and raw data, stored either in separate files or in the same file.
- When creating a table, its metadata will be: table name, number of columns, and names of columns.
- It is assumed that the first column is the primary key, which is used for deleting rows.
- Selected rows should be displayed on the screen/terminal in an acceptable, well-formatted way.
- Keep track of the data type (digits or strings) of each column and validate user input based on it.

## Bonus

- Make the app accept SQL code instead of the menu-based interface above.
- Make a GUI for the application, in addition to the current CLI view.
