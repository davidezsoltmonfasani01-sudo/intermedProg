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

    <c:when test="${empty user || user.Ruolo != 'PZ' || user.Ruolo != 'MN' || user.ID_stato != 2}">
        <jsp:forward page="dispatch_home.jsp"/>
        <c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
    </c:when>

    <c:when test="${empty param.id_prenotazione}">
        <jsp:forward page="lista_prenotazioni.jsp"/>
    </c:when>

    <%-- 1. ACCETTA PRENOTAZIONE (MN) --%>
    <c:when test="${user.Ruolo == 'MN' && param.azione == 'accetta'}">
        <sql:update var="righe">
            UPDATE Prenotazioni
            SET ID_stato = 4
            WHERE ID_prenotazione = ?
              AND ID_mn = ?
              AND ID_stato = 12
            <sql:param value="${param.id_prenotazione}"/>
            <sql:param value="${user.ID}"/>
        </sql:update>

        <c:if test="${righe == 1}">
            <sql:query var="rset_prenotazione">
                SELECT ID_prenotazione, ID_pz
                FROM Prenotazioni
                WHERE ID_prenotazione = ?
                <sql:param value="${param.id_prenotazione}"/>
            </sql:query>
            <c:set var="prenotazione" value="${rset_prenotazione.rows[0]}" />
            <c:set var="notif_destinatario" value="${prenotazione.ID_pz}" scope="request" />
            <c:set var="notif_tipo" value="4" scope="request" />
            <c:set var="notif_risorsa" value="${prenotazione.ID_prenotazione}" scope="request" />
            <%@ include file="notifiche_genera.jspf" %>
        </c:if>

        <jsp:forward page="dettaglio_prenotazione.jsp">
            <jsp:param name="id_prenotazione" value="${param.id_prenotazione}"/>
        </jsp:forward>
    </c:when>

    <%-- 2. RIFIUTA PRENOTAZIONE (MN) --%>
    <c:when test="${user.Ruolo == 'MN' && param.azione == 'rifiuta'}">
        <sql:update var="righe">
            UPDATE Prenotazioni
            SET ID_stato = 6
            WHERE ID_prenotazione = ?
              AND ID_mn = ?
              AND ID_stato = 12
            <sql:param value="${param.id_prenotazione}"/>
            <sql:param value="${user.ID}"/>
        </sql:update>

        <c:if test="${righe == 1}">
            <sql:query var="rset_prenotazione">
                SELECT ID_prenotazione, ID_pz
                FROM Prenotazioni
                WHERE ID_prenotazione = ?
                <sql:param value="${param.id_prenotazione}"/>
            </sql:query>
            <c:set var="prenotazione" value="${rset_prenotazione.rows[0]}" />
            <c:set var="notif_destinatario" value="${prenotazione.ID_pz}" scope="request" />
            <c:set var="notif_tipo" value="5" scope="request" />
            <c:set var="notif_risorsa" value="${prenotazione.ID_prenotazione}" scope="request" />
            <%@ include file="notifiche_genera.jspf" %>
        </c:if>

        <jsp:forward page="dettaglio_prenotazione.jsp">
            <jsp:param name="id_prenotazione" value="${param.id_prenotazione}"/>
        </jsp:forward>
    </c:when>

    <%-- 3. EFFETTUATA (MN) --%>
    <c:when test="${user.Ruolo == 'MN' && param.azione == 'effettuata'}">
        <sql:update var="prenotazione_aggiornata">
            UPDATE Prenotazioni
            SET ID_stato = 15
            WHERE ID_prenotazione = ?
              AND ID_mn = ?
              AND ID_stato = 4
            <sql:param value="${param.id_prenotazione}"/>
            <sql:param value="${user.ID}"/>
        </sql:update>

        <c:if test="${prenotazione_aggiornata == 1}">
            <sql:update>
                INSERT INTO Visite (ID_prenotazione, ID_stato) VALUES (?, 7)
                <sql:param value="${param.id_prenotazione}"/>
            </sql:update>
        </c:if>

        <jsp:forward page="dettaglio_prenotazione.jsp">
            <jsp:param name="id_prenotazione" value="${param.id_prenotazione}"/>
        </jsp:forward>
    </c:when>

    <%-- 4. ANNULLA PRENOTAZIONE (MN O PZ) --%>
    <c:when test="${param.azione == 'annulla'}">
        <sql:update var="righe">
            UPDATE Prenotazioni
            SET ID_stato = 5
            WHERE ID_prenotazione = ?
              AND (ID_pz = ? OR ID_mn = ?)
              AND ID_stato IN (4, 12)
            <sql:param value="${param.id_prenotazione}"/>
            <sql:param value="${user.ID}"/>
            <sql:param value="${user.ID}"/>
        </sql:update>

        <c:if test="${righe == 1}">
            <sql:query var="rset_prenotazione">
                SELECT ID_prenotazione, ID_pz, ID_mn
                FROM Prenotazioni
                WHERE ID_prenotazione = ?
                <sql:param value="${param.id_prenotazione}"/>
            </sql:query>
            <c:set var="prenotazione" value="${rset_prenotazione.rows[0]}" />
            <c:set var="notif_destinatario" 
                   value="${user.Ruolo == 'MN' ? prenotazione.ID_pz : prenotazione.ID_mn}" 
                   scope="request" />
            <c:set var="notif_tipo" value="3" scope="request" />
            <c:set var="notif_risorsa" value="${prenotazione.ID_prenotazione}" scope="request" />
            <%@ include file="notifiche_genera.jspf" %>
        </c:if>

        <jsp:forward page="dettaglio_prenotazione.jsp">
            <jsp:param name="id_prenotazione" value="${param.id_prenotazione}"/>
        </jsp:forward>
    </c:when>

    <c:otherwise>
        <jsp:forward page="lista_prenotazioni.jsp"/>
    </c:otherwise>

</c:choose>
