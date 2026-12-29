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
    <c:when test="${param.action == 'create_page' && param.id_pz == user.ID && not empty param.page_date && not empty param.id_visita}">
        <sql:update>
            INSERT INTO Pagine_Diario (ID_pz, ID_visita, Data_pagina, ID_stato)
            VALUES (?, ?, ?, 14)
            <sql:param value="${user.ID}" />
            <sql:param value="${param.id_visita}" />
            <sql:param value="${param.page_date}" />
        </sql:update>
        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${param.page_date}" />
        </jsp:forward>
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
                    <jsp:forward page="diario_pagina.jsp">
                        <jsp:param name="page_date" value="${pagina.Data_pagina}" />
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
