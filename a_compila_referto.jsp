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

    <c:when test="${empty user || user.Ruolo != 'MN'}">
        <jsp:forward page="login.jsp"/>
    </c:when>

    <c:when test="${empty param.id_prenotazione}">
        <jsp:forward page="lista_prenotazioni.jsp"/>
    </c:when>

    <c:otherwise>

        <sql:query var="rset_prenotazione">
            SELECT ID_prenotazione
            FROM Prenotazioni
            WHERE ID_prenotazione = ?
            AND ID_mn = ?
            AND ID_stato = 15

            <sql:param value="${param.id_prenotazione}"/>
            <sql:param value="${user.ID}"/>
        </sql:query>

        <sql:query var="rset_visita">
            SELECT ID_visita
            FROM Visite
            WHERE ID_prenotazione = ?
            AND ID_stato = 7

            <sql:param value="${param.id_prenotazione}"/>
        </sql:query>

        <sql:query var="rset_referto">
            SELECT ID_visita
            FROM Visite
            WHERE ID_prenotazione = ?
            AND ID_stato = 8

            <sql:param value="${param.id_prenotazione}"/>
        </sql:query>





        <sql:update var="visita_aggiornata">
            UPDATE Visite V
            JOIN Prenotazioni P ON P.ID_prenotazione = V.ID_prenotazione
            SET V.ID_stato = 8,
            V.Altezza = ?,
            V.Peso = ?,
            V.Apporto_calorico = ?,
            V.Grassi = ?,
            V.note = ?,
            V.Circonferenza_vita = NULLIF(?, ''),
            V.Anamnesi_prossima = NULLIF(?, ''),
            V.Anamnesi_alimentare = NULLIF(?, ''),
            V.Valutazione_esami_recenti = NULLIF(?, ''),
            V.Diagnosi = NULLIF(?, ''),
            V.Obiettivi = NULLIF(?, ''),
            V.Metabolismo_basale = NULLIF(?, ''),
            V.Proteine = NULLIF(?, ''),
            V.Carboidrati = NULLIF(?, ''),
            V.Idratazione = NULLIF(?, ''),
            V.Schema_alimentare = NULLIF(?, ''),
            V.Percentuale_Colazione = NULLIF(?, ''),
            V.Percentuale_Pranzo = NULLIF(?, ''),
            V.Percentuale_Cena = NULLIF(?, ''),
            V.Fabbisogno_energetico = NULLIF(?, ''),
            V.Data_firma = ?
            WHERE V.ID_prenotazione = ?
            AND P.ID_mn = ?
            AND P.ID_stato = 15
            AND V.ID_stato = 7

            <sql:param value="${param.altezza}"/>
            <sql:param value="${param.peso}"/>
            <sql:param value="${param.apporto_calorico}"/>
            <sql:param value="${param.grassi}"/>
            <sql:param value="${param.note}"/>
            <sql:param value="${param.circonferenza_vita}"/>
            <sql:param value="${param.anamnesi_prossima}"/>
            <sql:param value="${param.anamnesi_alimentare}"/>
            <sql:param value="${param.valutazione_esami_recenti}"/>
            <sql:param value="${param.diagnosi}"/>
            <sql:param value="${param.obiettivi}"/>
            <sql:param value="${param.metabolismo_basale}"/>
            <sql:param value="${param.proteine}"/>
            <sql:param value="${param.carboidrati}"/>
            <sql:param value="${param.idratazione}"/>
            <sql:param value="${param.schema_alimentare}"/>
            <sql:param value="${param.percentuale_colazione}"/>
            <sql:param value="${param.percentuale_pranzo}"/>
            <sql:param value="${param.percentuale_cena}"/>
            <sql:param value="${param.fabbisogno_energetico}"/>
            <sql:param value="${dateTime_oggi}"/>
            <sql:param value="${param.id_prenotazione}"/>
            <sql:param value="${user.ID}"/>
        </sql:update>

        <c:choose>
            <c:when test="${visita_aggiornata == 1}">

                <%-- 1. Recupera il Paziente (PZ) e il suo Kitchen Coach (KC) attualmente attivo --%>
                <sql:query var="rset_destinatari">
                    SELECT P.ID_pz, A.ID_kc
                    FROM Prenotazioni P
                    LEFT JOIN Associazioni_KC_PZ A
                    ON A.ID_pz = P.ID_pz AND A.Data_fine IS NULL
                    WHERE P.ID_prenotazione = ?
                    <sql:param value="${param.id_prenotazione}"/>
                </sql:query>

                <c:if test="${not empty rset_destinatari.rows}">
                    <c:set var="id_pz_dest" value="${rset_destinatari.rows[0].ID_pz}" />
                    <c:set var="id_kc_dest" value="${rset_destinatari.rows[0].ID_kc}" />
                    <c:set var="id_visita_creata" value="${rset_visita.rows[0].ID_visita}" />

                    <%-- 2. Notifica al PAZIENTE (ID_tipo = 1: Nuovo referto) --%>
                    <c:set var="notif_destinatario" value="${id_pz_dest}" scope="request" />
                    <c:set var="notif_tipo" value="1" scope="request" />
                    <c:set var="notif_risorsa" value="${id_visita_creata}" scope="request" />
                    <c:set var="notif_data" value="${dateTime_oggi}" scope="request" />
                    <%@ include file="genera_notifica.jspf" %>

                    <%-- 3. Notifica al KITCHEN COACH attivo, se presente (ID_tipo = 1: Nuovo referto) --%>
                    <c:if test="${not empty id_kc_dest}">
                        <c:set var="notif_destinatario" value="${id_kc_dest}" scope="request" />
                        <%@ include file="genera_notifica.jspf" %>
                    </c:if>
                </c:if>

                <jsp:forward page="dettaglio_prenotazione.jsp">
                    <jsp:param name="id_prenotazione" value="${param.id_prenotazione}"/>
                </jsp:forward>

            </c:when>
            <c:otherwise>
                <h3>Non e' stato possibile salvare il referto</h3>
                <a href="compila_referto.jsp?id_prenotazione=${param.id_prenotazione}">
                    Torna al referto
                </a>
            </c:otherwise>
        </c:choose>

    </c:otherwise>

</c:choose>
