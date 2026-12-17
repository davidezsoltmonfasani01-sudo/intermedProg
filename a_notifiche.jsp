<%@ page session="true" 
language="java" 
contentType="text/html; charset=UTF-8" 
import="java.sql.*" %> 
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags"      prefix="upload" %>

<c:set var="action" value="${param.action}" />
<c:set var="all_action" value="${param.all_action}" />
<c:set var="id_notifica" value="${param.id_notifica}" />
<c:set var="vAll" value="${param.vAll}" scope="request" />

<c:choose>

    <%-- 1. APERTURA NOTIFICA (SEGNA COME LETTA + REDIRECT CON PARAMETRI DINAMICI) --%>
    <c:when test="${action == 'GoTo' && not empty id_notifica}">
        
        <sql:update>
            UPDATE Notifiche SET ID_stato = 10 WHERE ID_notifica = ?
            <sql:param value="${id_notifica}" />
        </sql:update>

        <sql:query var="notificaInfo">
            SELECT n.ID_risorsa, t.Pagina
            FROM Notifiche n
            JOIN Tipi_Notifiche t ON n.ID_tipo = t.ID_tipo
            WHERE n.ID_notifica = ?
            <sql:param value="${id_notifica}" />
        </sql:query>

        <c:choose>
            <c:when test="${not empty notificaInfo.rows}">
                <c:set var="row" value="${notificaInfo.rows[0]}" />
                <c:set var="id_risorsa" value="${row.ID_risorsa}" />
                <c:set var="pagina_dest" value="${row.Pagina}" />

                <c:choose>
                    <%-- INFO PAZIENTE (KC) -> ?id_paziente=...&id_associazione=... --%>
                    <c:when test="${pagina_dest == 'info_paziente.jsp'}">
                        <sql:query var="qAssoc">
                            SELECT ID_pz FROM Associazioni_KC_PZ WHERE ID_associazione = ?
                            <sql:param value="${id_risorsa}" />
                        </sql:query>
                        <c:redirect url="${pagina_dest}">
                            <c:param name="id_paziente" value="${qAssoc.rows[0].ID_pz}" />
                            <c:param name="id_associazione" value="${id_risorsa}" />
                        </c:redirect>
                    </c:when>

                    <%-- DIARIO ALIMENTARE -> ?page_date=... (+ &id_paziente=... se non è PZ) --%>
                    <c:when test="${pagina_dest == 'diario_pagina.jsp'}">
                        <sql:query var="rset_Diario">
                            SELECT Data_pagina, ID_pz FROM Pagine_Diario WHERE ID_pagina = ?
                            <sql:param value="${id_risorsa}" />
                        </sql:query>
                        <c:redirect url="${pagina_dest}">
                            <c:param name="page_date" value="${rset_Diario.rows[0].Data_pagina}" />
                            <c:if test="${user.ruolo != 'PZ'}">
                                <c:param name="id_paziente" value="${rset_Diario.rows[0].ID_pz}" />
                            </c:if>
                        </c:redirect>
                    </c:when>

                    <%-- ANNOTAZIONI -> ?id_pagina=... --%>
                    <c:when test="${pagina_dest == 'annotazioni.jsp'}">
                        <c:redirect url="${pagina_dest}">
                            <c:param name="id_pagina" value="${id_risorsa}" />
                        </c:redirect>
                    </c:when>

                    <%-- REFERTO DIETOLOGICO -> ?id_visita=...&id_pz=... --%>
                    <c:when test="${pagina_dest == 'v_referto.jsp'}">
                        <sql:query var="rset_Visita">
                            SELECT p.ID_pz 
                            FROM Visite v 
                            JOIN Prenotazioni p ON v.ID_prenotazione = p.ID_prenotazione 
                            WHERE v.ID_visita = ?
                            <sql:param value="${id_risorsa}" />
                        </sql:query>
                        <c:redirect url="${pagina_dest}">
                            <c:param name="id_visita" value="${id_risorsa}" />
                            <c:param name="id_pz" value="${rset_Visita.rows[0].ID_pz}" />
                        </c:redirect>
                    </c:when>

                    <%-- PRENOTAZIONE -> ?id_prenotazione=... --%>
                    <c:when test="${pagina_dest == 'dettaglio_prenotazione.jsp'}">
                        <c:redirect url="${pagina_dest}">
                            <c:param name="id_prenotazione" value="${id_risorsa}" />
                        </c:redirect>
                    </c:when>

                    <%-- ALIMENTO PERSONALIZZATO -> ?id_alimento=...&id_pz=... --%>
                    <c:when test="${pagina_dest == 'scheda_alimento.jsp'}">
                        <sql:query var="rset_alimentoP">
                            SELECT ap.ID_pz 
                            FROM Alimenti_Personalizzati ap 
                            WHERE ap.ID_alimento = ?
                            <sql:param value="${id_risorsa}" />
                        </sql:query>
                        <c:redirect url="${pagina_dest}">
                            <c:param name="id_alimento" value="${id_risorsa}" />
                            <c:param name="id_pz" value="${rset_alimentoP.rows[0].ID_pz}" />
                        </c:redirect>
                    </c:when>

                    <%-- ALTRE PAGINE --%>
                    <c:otherwise>
                        <c:redirect url="${pagina_dest}">
                            <c:param name="id" value="${id_risorsa}" />
                        </c:redirect>
                    </c:otherwise>
                </c:choose>
            </c:when>

            <c:otherwise>
                <jsp:forward page="notifiche.jsp" />
            </c:otherwise>
        </c:choose>
    </c:when>

    <%-- 2. SEGNA SINGOLA NOTIFICA COME LETTA --%>
    <c:when test="${action == 's_read' && not empty id_notifica}">
        <sql:update>
            UPDATE Notifiche SET ID_stato = 10 WHERE ID_notifica = ?
            <sql:param value="${id_notifica}" />
        </sql:update>
        <jsp:forward page="notifiche.jsp" />
    </c:when>

    <%-- 3. ELIMINA SINGOLA NOTIFICA --%>
    <c:when test="${action == 'delete' && not empty id_notifica}">
        <sql:update>
            DELETE FROM Notifiche WHERE ID_notifica = ?
            <sql:param value="${id_notifica}" />
        </sql:update>
        <jsp:forward page="notifiche.jsp" />
    </c:when>

    <%-- 4. ELIMINA TUTTE LE NOTIFICHE DELL'UTENTE --%>
    <c:when test="${all_action == 'all_delete' && not empty user.ID}">
        <sql:update>
            DELETE FROM Notifiche WHERE ID_utente = ?
            <sql:param value="${user.ID}" />
        </sql:update>
        <jsp:forward page="notifiche.jsp" />
    </c:when>

    <%-- 5. SEGNA TUTTE COME LETTE --%>
    <c:when test="${all_action == 'all_s_as_view' && not empty user.ID}">
        <sql:update>
            UPDATE Notifiche SET ID_stato = 10 
            WHERE ID_utente = ? AND ID_stato = 11
            <sql:param value="${user.ID}" />
        </sql:update>
        <jsp:forward page="notifiche.jsp" />
    </c:when>

    <%-- 6. DEFAULT / CAMBIO FILTRO --%>
    <c:otherwise>
        <jsp:forward page="notifiche.jsp" />
    </c:otherwise>

</c:choose>
