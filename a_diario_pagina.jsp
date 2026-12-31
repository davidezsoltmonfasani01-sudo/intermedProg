<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>


<c:if test="${empty user || user.Ruolo != 'PZ'}">
    <c:set var="errmsg" value="Accesso negato." scope="request"/>
    <jsp:forward page="dispatch_home.jsp"/>
</c:if>

<c:choose>

    <%-- CREA PAGINA DIARIO --%>
    <c:when test="${param.action == 'create_page'}">
        <c:choose>
            <c:when test="${param.id_pz != user.ID || empty param.page_date}">
                <c:set var="errmsg" value="Parametri mancanti o non validi per creare la pagina del diario." scope="request"/>
                <jsp:forward page="diario_mensile.jsp"/>
            </c:when>

            <c:otherwise>
                <%-- Controllo 1: Verifica che la data non sia futura --%>
                <fmt:formatDate value="${sessionScope.dateTime_oggi}" pattern="yyyy-MM-dd" var="oggiStr" />
                <c:if test="${param.page_date > oggiStr}">
                    <c:set var="errmsg" value="Non puoi creare pagine del diario per date future." scope="request"/>
                    <jsp:forward page="diario_mensile.jsp"/>
                </c:if>

                <%-- Controllo 2: Recupera la visita competente per questa data e paziente --%>
                <sql:query var="visita_competente">
                    SELECT v.ID_visita
                    FROM Visite v
                    INNER JOIN Prenotazioni pr ON pr.ID_prenotazione = v.ID_prenotazione
                    WHERE pr.ID_pz = ?
                    AND v.id_stato = 8
                    AND pr.Data_visita <= ?
                    ORDER BY pr.Data_visita DESC
                    LIMIT 1
                    <sql:param value="${user.ID}" />
                    <sql:param value="${param.page_date}" />
                </sql:query>

                <c:if test="${empty visita_competente.rows}">
                    <c:set var="errmsg" value="Nessuna visita valida trovata per questa data." scope="request"/>
                    <jsp:forward page="diario_mensile.jsp"/>
                </c:if>

                <%-- Controllo 3: Evita duplicati se la pagina esiste gia' --%>
                <sql:query var="check_esistente">
                    SELECT ID_pagina
                    FROM Pagine_Diario
                    WHERE ID_pz = ?
                    AND Data_pagina = ?
                    <sql:param value="${user.ID}" />
                    <sql:param value="${param.page_date}" />
                </sql:query>

                <c:choose>
                    <c:when test="${not empty check_esistente.rows}">
                        <c:set var="errmsg" value="Esiste gia' una pagina del diario per questa data." scope="request"/>
                    </c:when>

                    <c:otherwise>
                        <sql:update var="righe">
                            INSERT INTO Pagine_Diario (ID_pz, ID_visita, Data_pagina, ID_stato)
                            VALUES (?, ?, ?, 14)
                            <sql:param value="${user.ID}" />
                            <sql:param value="${visita_competente.rows[0].ID_visita}" />
                            <sql:param value="${param.page_date}" />
                        </sql:update>

                        <c:if test="${righe == 1}">
                            <c:set var="okmsg" value="Pagina del diario creata con successo." scope="request"/>
                        </c:if>
                    </c:otherwise>
                </c:choose>

                <jsp:forward page="diario_pagina.jsp">
                    <jsp:param name="page_date" value="${param.page_date}" />
                </jsp:forward>
            </c:otherwise>
        </c:choose>
    </c:when>



    <%-- AZIONI SU PAGINA ESISTENTE --%>
    <c:otherwise>
        <c:if test="${empty param.id_pagina}">
            <c:set var="errmsg" value="Parametri mancanti." scope="request"/>
            <jsp:forward page="diario_mensile.jsp"/>
        </c:if>

        <%-- Controllo su proprietà pagina e recupero dati --%>
        <sql:query var="check_pagina">
            SELECT p.Data_pagina, p.ID_stato, a.ID_kc
            FROM Pagine_Diario p
            LEFT JOIN Associazioni_KC_PZ a ON a.ID_pz = p.ID_pz AND a.Data_fine IS NULL
            WHERE p.ID_pagina = ?
            AND p.ID_pz = ?
            <sql:param value="${param.id_pagina}"/>
            <sql:param value="${user.ID}"/>
        </sql:query>

        <c:if test="${empty check_pagina.rows}">
            <c:set var="errmsg" value="Pagina diario non valida o non autorizzata." scope="request"/>
            <jsp:forward page="diario_mensile.jsp"/>
        </c:if>

        <c:set var="pagina" value="${check_pagina.rows[0]}" />

        <c:choose>
            <c:when test="${param.action == 'delete_porzione'}">
                <c:choose>
                    <c:when test="${empty param.id_porzione}">
                        <c:set var="errmsg" value="Porzione non specificata." scope="request"/>
                    </c:when>

                    <c:otherwise>
                        <sql:update var="righe">
                            DELETE FROM Porzioni
                            WHERE ID_porzione = ?
                            AND ID_Pagina = ?
                            <sql:param value="${param.id_porzione}" />
                            <sql:param value="${param.id_pagina}" />
                        </sql:update>

                        <c:choose>
                            <c:when test="${righe == 1}">
                                <c:set var="okmsg" value="Porzione eliminata correttamente." scope="request"/>
                                <c:if test="${pagina.ID_stato == 13 && not empty pagina.ID_kc}">
                                    <c:set var="notif_destinatario" value="${pagina.ID_kc}" scope="request" />
                                    <c:set var="notif_tipo" value="9" scope="request" />
                                    <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
                                    <%@ include file="notifiche_genera.jspf" %>
                                </c:if>
                            </c:when>
                            <c:otherwise>
                                <c:set var="errmsg" value="Impossibile eliminare: porzione non trovata o non appartenente a questa pagina." scope="request"/>
                            </c:otherwise>
                        </c:choose>
                    </c:otherwise>
                </c:choose>
            </c:when>

            <c:when test="${param.action == 'segna_completata'}">
                <sql:update var="righe">
                    UPDATE Pagine_Diario
                    SET Data_compilazione = ?, ID_stato = 13
                    WHERE ID_pagina = ? AND ID_pz = ? AND ID_stato = 14
                    <sql:dateParam value="${sessionScope.dateTime_oggi}" type="timestamp" />
                    <sql:param value="${param.id_pagina}" />
                    <sql:param value="${user.ID}" />
                </sql:update>

                <c:if test="${righe == 1 && not empty pagina.ID_kc}">
                    <c:set var="notif_destinatario" value="${pagina.ID_kc}" scope="request" />
                    <c:set var="notif_tipo" value="8" scope="request" />
                    <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
                    <%@ include file="notifiche_genera.jspf" %>
                </c:if>
            </c:when>


            <c:when test="${param.action == 'set_weight' && not empty param.peso}">
                <sql:update var="righe">
                    UPDATE Pagine_Diario
                    SET Peso_giornaliero = ?
                    WHERE ID_pagina = ? AND ID_pz = ?
                    <sql:param value="${param.peso}" />
                    <sql:param value="${param.id_pagina}" />
                    <sql:param value="${user.ID}" />
                </sql:update>

                <c:if test="${righe == 1 && pagina.ID_stato == 13 && not empty pagina.ID_kc}">
                    <c:set var="notif_destinatario" value="${pagina.ID_kc}" scope="request" />
                    <c:set var="notif_tipo" value="9" scope="request" />
                    <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
                    <%@ include file="notifiche_genera.jspf" %>
                </c:if>
            </c:when>


            <c:when test="${param.action == 'insert_porzione' && not empty param.id_tipo_pasto && not empty param.id_alimento && not empty param.quantita}">
                <sql:query var="check_alimento">
                    SELECT a.id
                    FROM Alimenti a
                    LEFT JOIN Alimenti_Personalizzati ap ON a.id = ap.id_alimento
                    WHERE a.id = ?
                    AND (
                    a.personalizzato = 0
                    OR (a.personalizzato = 1 AND ap.ID_pz = ? AND ap.ID_stato = 19 AND ap.data_approvazione IS NOT NULL)
                    )
                    <sql:param value="${param.id_alimento}"/>
                    <sql:param value="${user.ID}"/>
                </sql:query>
                <c:if test="${empty check_alimento.rows}">
                    <c:set var="errmsg" value="Alimento non utilizzabile nel diario." scope="request"/>
                    <jsp:forward page="lista_alimenti_diario.jsp">
                        <jsp:param name="id_tipo_pasto" value="${param.id_tipo_pasto}" />
                        <jsp:param name="id_pagina" value="${param.id_pagina}" />
                    </jsp:forward>
                </c:if>


                <sql:update var="righe">
                    INSERT INTO Porzioni (ID_alimento, ID_tipo_pasto, Quantita, ID_Pagina)
                    VALUES (?, ?, ?, ?)
                    <sql:param value="${param.id_alimento}"/>
                    <sql:param value="${param.id_tipo_pasto}"/>
                    <sql:param value="${param.quantita}"/>
                    <sql:param value="${param.id_pagina}"/>
                </sql:update>

                <c:if test="${righe == 1 && pagina.ID_stato == 13 && not empty pagina.ID_kc}">
                    <c:set var="notif_destinatario" value="${pagina.ID_kc}" scope="request" />
                    <c:set var="notif_tipo" value="9" scope="request" />
                    <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
                    <%@ include file="notifiche_genera.jspf" %>
                </c:if>
            </c:when>

            <c:otherwise>
                <c:set var="errmsg" value="Azione non valida o parametri mancanti." scope="request"/>
                <jsp:forward page="diario_mensile.jsp"/>
            </c:otherwise>
        </c:choose>
        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${pagina.Data_pagina}" />
        </jsp:forward>
    </c:otherwise>
</c:choose>
