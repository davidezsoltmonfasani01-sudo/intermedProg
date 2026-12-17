-- ============================================================================
-- QUERY PER ESTRARRE LA STRUTTURA COMPLETA DELLE 13 TABELLE DEL DATABASE
-- ============================================================================

-- ----------------------------------------------------------------------------
-- OPZIONE 1: SE USI SQLITE (es. phpLiteAdmin, DB Browser, SQLite Online)
-- Esegui questa singola query per ottenere tutti i CREATE TABLE in una volta:
-- ----------------------------------------------------------------------------
SELECT name, sql FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%';

-- (In alternativa, se vuoi il dettaglio colonne e chiavi esterne in SQLite):
PRAGMA table_info(Alimenti);
PRAGMA foreign_key_list(Alimenti);
PRAGMA table_info(Annotazioni_Diario);
PRAGMA foreign_key_list(Annotazioni_Diario);
PRAGMA table_info(Associazioni_KC_PZ);
PRAGMA foreign_key_list(Associazioni_KC_PZ);
PRAGMA table_info(Notifiche);
PRAGMA foreign_key_list(Notifiche);
PRAGMA table_info(Pagine_Diario);
PRAGMA foreign_key_list(Pagine_Diario);
PRAGMA table_info(Porzioni);
PRAGMA foreign_key_list(Porzioni);
PRAGMA table_info(Prenotazioni);
PRAGMA foreign_key_list(Prenotazioni);
PRAGMA table_info(Schede_Professionali);
PRAGMA foreign_key_list(Schede_Professionali);
PRAGMA table_info(Stati);
PRAGMA foreign_key_list(Stati);
PRAGMA table_info(Tipi_Notifiche);
PRAGMA foreign_key_list(Tipi_Notifiche);
PRAGMA table_info(Tipi_pasti);
PRAGMA foreign_key_list(Tipi_pasti);
PRAGMA table_info(Utenti);
PRAGMA foreign_key_list(Utenti);
PRAGMA table_info(Visite);
PRAGMA foreign_key_list(Visite);

-- ----------------------------------------------------------------------------
-- OPZIONE 2: SE USI MYSQL / MARIADB (es. phpMyAdmin, Altervista, XAMPP)
-- Esegui queste query per ottenere il codice CREATE TABLE di ogni tabella:
-- ----------------------------------------------------------------------------
SHOW CREATE TABLE Alimenti;
SHOW CREATE TABLE Annotazioni_Diario;
SHOW CREATE TABLE Associazioni_KC_PZ;
SHOW CREATE TABLE Notifiche;
SHOW CREATE TABLE Pagine_Diario;
SHOW CREATE TABLE Porzioni;
SHOW CREATE TABLE Prenotazioni;
SHOW CREATE TABLE Schede_Professionali;
SHOW CREATE TABLE Stati;
SHOW CREATE TABLE Tipi_Notifiche;
SHOW CREATE TABLE Tipi_pasti;
SHOW CREATE TABLE Utenti;
SHOW CREATE TABLE Visite;

-- (In alternativa, per vedere solo colonne, tipi e chiavi in MySQL/MariaDB):
DESCRIBE Alimenti;
DESCRIBE Annotazioni_Diario;
DESCRIBE Associazioni_KC_PZ;
DESCRIBE Notifiche;
DESCRIBE Pagine_Diario;
DESCRIBE Porzioni;
DESCRIBE Prenotazioni;
DESCRIBE Schede_Professionali;
DESCRIBE Stati;
DESCRIBE Tipi_Notifiche;
DESCRIBE Tipi_pasti;
DESCRIBE Utenti;
DESCRIBE Visite;
