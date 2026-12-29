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
    <c:when test="${ user.Ruolo != 'PZ' || user.ID_stato != 2 && user.ID_stato != 3}">
      <c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
   		<jsp:forward page="dispatch_home.jsp"/>
      </c:when>
  	<c:when test="${not empty param.id_kc and not empty user.ID}">

        <sql:query var="Controllo_kc">
            SELECT ID_kc, data_inizio
            FROM Associazioni_KC_PZ
            WHERE ID_pz = ?
            AND data_fine IS NULL
            AND ID_stato = 2
            <sql:param value="${user.ID}"/>
        </sql:query>

        <c:choose>
            <c:when test="${(Controllo_kc.rowCount > 0) && (Controllo_kc.rows[0].ID_kc == param.id_kc)}">
                <c:set var="errmsg" value="Il Kitchen Coach selezionato e' quello attuale." scope="request"/>
                <jsp:forward page="kc_associato.jsp"/>
            </c:when>


            <c:when test="${Controllo_kc.rowCount > 0}">
                <sql:query var="nome_kc">
                    SELECT Nome, Cognome
                    FROM Utenti
                    WHERE ID = ?
                    <sql:param value="${param.id_kc}"/>
                </sql:query>
                <c:set var="errmsg" value="Hai gia' un Kitchen Coach associato. Per associare ${nome_kc.rows[0].Nome} ${nome_kc.rows[0].Cognome},
                devi prima disassociare quello attuale." scope="request"/>
                <c:set var="Id_kc_nuovo" value="${param.id_kc}" scope="request"/>
                <jsp:forward page="kc_associato.jsp"/>
            </c:when>

            <c:otherwise>
                <sql:update var="associazione">
                    INSERT INTO Associazioni_KC_PZ (ID_pz, ID_kc, data_inizio, data_fine, ID_stato, motivazione)
                    VALUES (?, ?, ?, NULL, 2, NULL)
                    <sql:param value="${user.ID}"/>
                    <sql:param value="${param.id_kc}"/>
                    <sql:param value="${dateTime_oggi}"/>
                </sql:update>
                <sql:update var="righe_modificate">
                    UPDATE Utenti
                    SET ID_stato = 2
                    WHERE ID = ?
                    <sql:param value="${user.ID}"/>
                </sql:update>
                <sql:query var="rset_associazione">
                    SELECT ID_associazione, ID_pz, ID_kc
                    FROM Associazioni_KC_PZ
                    WHERE ID_pz = ?
                    AND data_fine IS NULL
                    AND ID_stato = 2
                    <sql:param value="${user.ID}"/>
                </sql:query>

                <c:set var="associazione" value="${rset_associazione.rows[0]}" />
                <c:set var="notif_destinatario" value="${associazione.ID_kc}" scope="request" />
                <c:set var="notif_tipo" value="10" scope="request" />
                <c:set var="notif_risorsa" value="${associazione.ID_associazione}" scope="request" />
                <%@ include file="notifiche_genera.jspf" %>
                <c:set target="${user}" property="ID_stato" value="${2}"/>
                <c:set target="${user}" property="Stato" value="Attivo"/>
                <jsp:forward page="kc_associato.jsp"/>
            </c:otherwise>
        </c:choose>

    </c:when>
    <c:otherwise>
        <jsp:forward page="lista_schede_professionali_kc.jsp"/>
    </c:otherwise>
</c:choose>

