-- ============================================================================
-- AGGIORNAMENTO E COMPLETAMENTO TABELLA `Tipi_Notifiche` (v2)
-- ============================================================================

-- 1. AGGIORNAMENTO DEI 5 TIPI GIA' ESISTENTI (ID 1..5)
UPDATE `Tipi_Notifiche`
SET 
    `Descrizione` = 'Nuovo referto',
    `Messaggio`   = 'E'' stato compilato un nuovo referto dietologico.',
    `Risorsa`     = 'Visite',
    `Pagina`      = 'v_referto.jsp'
WHERE `ID_tipo` = 1;

UPDATE `Tipi_Notifiche`
SET 
    `Descrizione` = 'Nuova prenotazione',
    `Messaggio`   = 'Un paziente ha prenotato una nuova visita.',
    `Risorsa`     = 'Prenotazioni',
    `Pagina`      = 'dettaglio_prenotazione.jsp'
WHERE `ID_tipo` = 2;

UPDATE `Tipi_Notifiche`
SET 
    `Descrizione` = 'Annullamento prenotazione',
    `Messaggio`   = 'E'' stata annullata una prenotazione.',
    `Risorsa`     = 'Prenotazioni',
    `Pagina`      = 'dettaglio_prenotazione.jsp'
WHERE `ID_tipo` = 3;

UPDATE `Tipi_Notifiche`
SET 
    `Descrizione` = 'Nuova annotazione',
    `Messaggio`   = 'E'' stata inserita una nuova annotazione sul diario.',
    `Risorsa`     = 'Pagine_Diario',
    `Pagina`      = 'annotazioni.jsp'
WHERE `ID_tipo` = 4;

UPDATE `Tipi_Notifiche`
SET 
    `Descrizione` = 'Modifica annotazione',
    `Messaggio`   = 'E'' stata modificata un''annotazione sul diario.',
    `Risorsa`     = 'Pagine_Diario',
    `Pagina`      = 'annotazioni.jsp'
WHERE `ID_tipo` = 5;

-- 2. INSERIMENTO DEI NUOVI TIPI RICHIESTI DALLA SPECIFICA (ID 6..9)
INSERT INTO `Tipi_Notifiche` (`ID_tipo`, `Descrizione`, `Messaggio`, `Risorsa`, `Pagina`) VALUES
(6, 'Nuova pagina diario',         'Un paziente ha compilato una nuova pagina del diario alimentare.', 'Pagine_Diario',      'diario_pagina.jsp'),
(7, 'Aggiornamento pagina diario', 'Un paziente ha aggiornato una pagina del diario alimentare.',   'Pagine_Diario',      'diario_pagina.jsp'),
(8, 'Nuovo paziente assegnato',    'Un nuovo paziente ti ha scelto come Kitchen Coach.',              'Associazioni_KC_PZ', 'info_paziente.jsp'),
(9, 'Revoca assistenza KC',        'Un paziente ha cambiato Kitchen Coach.',                          'Associazioni_KC_PZ', 'info_paziente.jsp');
