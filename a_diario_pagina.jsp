<%@ page session="true"
    language="java"
    contentType="text/html; charset=UTF-8"
    import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:choose>

    <%-- 1. CREA PAGINA DIARIO --%>
    <c:when test="${param.action == 'create_page' && not empty param.id_pz && not empty param.page_date && not empty param.id_visita}">
        <sql:update>
            INSERT INTO Pagine_Diario (ID_pz, ID_visita, Data_pagina, ID_stato)
            VALUES (?, ?, ?, 14)
            <sql:param value="${param.id_pz}" />
            <sql:param value="${param.id_visita}" />
            <sql:param value="${param.page_date}" />
        </sql:update>
        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${param.page_date}" />
        </jsp:forward>
    </c:when>

    <%-- 2. SEGNA COMPLETATA (IRREVERSIBILE + NOTIFICA ID_tipo = 8 AL KC) --%>
    <c:when test="${param.action == 'segna_completata' && not empty param.id_pagina}">
        <sql:update var="righe">
            UPDATE Pagine_Diario
            SET Data_compilazione = ?,
                ID_stato = 13
            WHERE ID_pagina = ?
              AND ID_stato = 14
            <sql:dateParam value="${sessionScope.dateTime_oggi}" type="timestamp" />
            <sql:param value="${param.id_pagina}" />
        </sql:update>

        <sql:query var="page_info">
            SELECT p.Data_pagina, p.ID_pz, a.ID_kc
            FROM Pagine_Diario p
            LEFT JOIN Associazioni_KC_PZ a ON a.ID_pz = p.ID_pz AND a.Data_fine IS NULL
            WHERE p.ID_pagina = ?
            <sql:param value="${param.id_pagina}"/>
        </sql:query>

        <%-- Se l'UPDATE ha effettivamente completato la pagina e c'e' un KC attivo--%>
        <c:if test="${righe == 1 && not empty page_info.rows[0].ID_kc}">
            <c:set var="notif_destinatario" value="${page_info.rows[0].ID_kc}" scope="request" />
            <c:set var="notif_tipo" value="8" scope="request" />
            <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
            <%@ include file="notifiche_genera.jspf" %>
        </c:if>

        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${page_info.rows[0].Data_pagina}" />
        </jsp:forward>
    </c:when>

    <%-- 3. IMPOSTA PESO GIORNALIERO (+ NOTIFICA SE GIA' COMPLETATA) --%>
    <c:when test="${param.action == 'set_weight' && not empty param.id_pagina && not empty param.peso}">
        <sql:update var="righe">
            UPDATE Pagine_Diario
            SET Peso_giornaliero = ?
            WHERE ID_pagina = ?
            <sql:param value="${param.peso}" />
            <sql:param value="${param.id_pagina}" />
        </sql:update>

        <sql:query var="page_info">
            SELECT p.Data_pagina, p.ID_stato, a.ID_kc
            FROM Pagine_Diario p
            LEFT JOIN Associazioni_KC_PZ a ON a.ID_pz = p.ID_pz AND a.Data_fine IS NULL
            WHERE p.ID_pagina = ?
            <sql:param value="${param.id_pagina}"/>
        </sql:query>

        <c:if test="${righe == 1 && page_info.rows[0].ID_stato == 13 && not empty page_info.rows[0].ID_kc}">
            <c:set var="notif_destinatario" value="${page_info.rows[0].ID_kc}" scope="request" />
            <c:set var="notif_tipo" value="9" scope="request" />
            <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
            <%@ include file="notifiche_genera.jspf" %>
        </c:if>

        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${page_info.rows[0].Data_pagina}" />
        </jsp:forward>
    </c:when>

    <%-- 4. INSERISCI PORZIONE (+ NOTIFICA SE GIA' COMPLETATA) --%>
    <c:when test="${param.action == 'insert_porzione' && not empty param.id_tipo_pasto && not empty param.id_pagina && not empty param.id_alimento && not empty param.quantita}">
        <sql:update var="righe">
            INSERT INTO Porzioni (ID_alimento, ID_tipo_pasto, Quantita, ID_Pagina)
            VALUES (?, ?, ?, ?)
            <sql:param value="${param.id_alimento}"/>
            <sql:param value="${param.id_tipo_pasto}"/>
            <sql:param value="${param.quantita}"/>
            <sql:param value="${param.id_pagina}"/>
        </sql:update>

        <sql:query var="page_info">
            SELECT p.Data_pagina, p.ID_stato, a.ID_kc
            FROM Pagine_Diario p
            LEFT JOIN Associazioni_KC_PZ a ON a.ID_pz = p.ID_pz AND a.Data_fine IS NULL
            WHERE p.ID_pagina = ?
            <sql:param value="${param.id_pagina}"/>
        </sql:query>

        <c:if test="${righe == 1 && page_info.rows[0].ID_stato == 13 && not empty page_info.rows[0].ID_kc}">
            <c:set var="notif_destinatario" value="${page_info.rows[0].ID_kc}" scope="request" />
            <c:set var="notif_tipo" value="9" scope="request" />
            <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
            <%@ include file="notifiche_genera.jspf" %>
        </c:if>

        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${page_info.rows[0].Data_pagina}" />
        </jsp:forward>
    </c:when>

    <c:otherwise>
        <jsp:forward page="diario_mensile.jsp?seiscemo=True"/>
    </c:otherwise>

</c:choose>
