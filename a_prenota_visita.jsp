<%@ page session="true" 
language="java" 
contentType="text/html; charset=UTF-8" 
import="java.sql.*" %> 
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags"      prefix="upload" %>
<c:choose>
    <c:when test="${empty user || user.Ruolo != 'PZ' || user.ID_stato != 2}">
        <jsp:forward page="dispatch_home.jsp"/>
           <c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
    </c:when>

    <c:when test="${empty param.id_mn || empty param.data_visita}">
        <c:set var="errmsg" scope="request">Devi inserire tutti i dati richiesti</c:set>
        <jsp:forward page="prenota_visita.jsp">
            <jsp:param name="id_mn" value="${param.id_mn}"/>
        </jsp:forward>
    </c:when>

    <c:otherwise>
       
        <fmt:parseDate value="${param.data_visita}" pattern="yyyy-MM-dd'T'HH:mm" var="dataVisitaParsed" />

        <sql:query var="rset_mn">
            SELECT U.ID
            FROM Utenti U
            JOIN Schede_Professionali S ON U.ID = S.ID_utente
            WHERE U.ID = ?
              AND U.Ruolo = 'MN'
              AND U.ID_stato = 2
            <sql:param value="${param.id_mn}"/>
        </sql:query>

        <c:choose>
            <c:when test="${rset_mn.rowCount != 1}">
                <c:set var="errmsg" scope="request">Medico non trovato o non disponibile</c:set>
                <jsp:forward page="prenota_visita.jsp">
                    <jsp:param name="id_mn" value="${param.id_mn}"/>
                </jsp:forward>
            </c:when>

            <c:when test="${empty dataVisitaParsed}">
                <c:set var="errmsg" scope="request">La data inserita non e' valida</c:set>
                <jsp:forward page="prenota_visita.jsp">
                    <jsp:param name="id_mn" value="${param.id_mn}"/>
                </jsp:forward>
            </c:when>

            
            <c:when test="${dataVisitaParsed.time < dateTime_oggi.time}">
                <c:set var="errmsg" scope="request">La data della visita non puo' essere precedente alla data odierna</c:set>
                <jsp:forward page="prenota_visita.jsp">
                    <jsp:param name="id_mn" value="${param.id_mn}"/>
                </jsp:forward>
            </c:when>

            <c:otherwise>
                <%-- Controlla: 1) nessuna prenotazione attiva; 2) almeno 30 gg dall'ultima refertazione --%>
                <sql:query var="rset_controllo">
                    SELECT
                        (SELECT COUNT(*) 
                         FROM Prenotazioni 
                         WHERE ID_pz = ? AND ID_stato IN (4, 12)) AS prenotazioni_attive,
                        (SELECT COUNT(*) 
                         FROM Visite V
                         JOIN Prenotazioni P ON V.ID_prenotazione = P.ID_prenotazione
                         WHERE P.ID_pz = ? 
                           AND V.ID_stato = 8 
                           AND V.Data_Firma IS NOT NULL
                           AND DATEDIFF(?, V.Data_Firma) < 30) AS meno_di_30_gg
                    <sql:param value="${user.ID}"/>
                    <sql:param value="${user.ID}"/>
                    <sql:dateParam value="${dataVisitaParsed}" type="timestamp"/>
                </sql:query>

                <c:choose>
                    <c:when test="${rset_controllo.rows[0].prenotazioni_attive > 0}">
                        <c:set var="errmsg" scope="request">Hai gia' una prenotazione attiva in corso</c:set>
                        <jsp:forward page="prenota_visita.jsp">
                            <jsp:param name="id_mn" value="${param.id_mn}"/>
                        </jsp:forward>
                    </c:when>

                    <c:when test="${rset_controllo.rows[0].meno_di_30_gg > 0}">
                        <c:set var="errmsg" scope="request">Non sono ancora trascorsi 30 giorni dalla refertazione della visita precedente</c:set>
                        <jsp:forward page="prenota_visita.jsp">
                            <jsp:param name="id_mn" value="${param.id_mn}"/>
                        </jsp:forward>
                    </c:when>

                    <c:otherwise>
                        <sql:update var="righe_inserite">
                            INSERT INTO Prenotazioni (ID_pz, ID_mn, Data_prenotazione, Data_visita, ID_stato)
                            VALUES (?, ?, ?, ?, 12)
                            <sql:param value="${user.ID}"/>
                            <sql:param value="${param.id_mn}"/>
                            <sql:dateParam value="${dateTime_oggi}" type="timestamp"/>
                            <sql:dateParam value="${dataVisitaParsed}" type="timestamp"/>
                        </sql:update>

                        <c:choose>
                            <c:when test="${righe_inserite == 1}">
                                <sql:query var="rset_LastId">
                                    SELECT MAX(ID_prenotazione) AS id 
                                    FROM Prenotazioni 
                                    WHERE ID_pz = ? AND ID_mn = ?
                                    <sql:param value="${user.ID}"/>
                                    <sql:param value="${param.id_mn}"/>
                                </sql:query>

                                <%-- Genera notifica al Medico Nutrizionista (ID_tipo = 2) --%>
                                <c:set var="notif_destinatario" value="${param.id_mn}" scope="request" />
                                <c:set var="notif_tipo" value="2" scope="request" />
                                <c:set var="notif_risorsa" value="${rset_LastId.rows[0].id}" scope="request" />
                                <%@ include file="notifiche_genera.jspf" %>

                                <c:set var="msg" scope="request">Prenotazione effettuata correttamente</c:set>
                            </c:when>
                            <c:otherwise>
                                <c:set var="errmsg" scope="request">Errore durante l'inserimento della prenotazione.</c:set>
                            </c:otherwise>
                        </c:choose>

                        <jsp:forward page="lista_prenotazioni.jsp"/>
                    </c:otherwise>
                </c:choose>
            </c:otherwise>
        </c:choose>
    </c:otherwise>
</c:choose>
