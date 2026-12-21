<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>
<fmt:requestEncoding value="UTF-8" />

<c:choose>

    <c:when test="${param.azione == 'nuova'}">
        <c:if test="${not empty param.nuovo_testo}">

            <c:choose>
                <c:when test="${user.ruolo == 'KC'}">
                    <%@ include file="check_kc.jspf" %>
                    <c:set var="notif_destinatario" value="${associazione_KC_PZ.rows[0].ID_pz} "  scope="request"/>
                </c:when>
                <c:when test="${user.ruolo == 'PZ'}">
                    <sql:query var="rset_destinatario">
                        SELECT ID_kc
                        FROM Associazioni_KC_PZ
                        WHERE ID_pz = ?
                        AND data_fine IS NULL
                        AND ID_stato = 2
                        <sql:param value="${user.ID}" />
                    </sql:query>
                    <c:set var="notif_destinatario" value="${rset_destinatario.rows[0].ID_kc}" scope="request" />
                </c:when>
                <c:otherwise>
                    <Jsp:forward page="dispatch_home.jsp"/>
                </c:otherwise>
            </c:choose>
            <sql:update>
                INSERT INTO Annotazioni_Diario (ID_pagina, ID_Scrittore, Testo, Data_Creazione)
                VALUES (?, ?, ?, ?)
                <sql:param value="${param.id_pagina}" />
                <sql:param value="${param.id_scrittore}" />
                <sql:param value="${param.nuovo_testo}" />
                <sql:param value="${dateTime_oggi}" />
            </sql:update>
            <c:set var="notif_tipo" value="6" scope="request" />
            <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
            <%@ include file="notifiche_genera.jspf" %>
        </c:if>
    </c:when>


    <c:when test="${param.azione == 'salva'}">
        <c:if test="${not empty param.nuovo_testo}">
            <c:choose>
                <c:when test="${user.ruolo == 'KC'}">
                    <%@ include file="check_kc.jspf" %>
                    <c:set var="notif_destinatario" value="${associazione_KC_PZ.rows[0].ID_pz} "  scope="request"/>
                </c:when>
                <c:when test="${user.ruolo == 'PZ'}">
                    <sql:query var="rset_destinatario">
                        SELECT ID_kc
                        FROM Associazioni_KC_PZ
                        WHERE ID_pz = ?
                        AND data_fine IS NULL
                        AND ID_stato = 2
                        <sql:param value="${user.ID}" />
                    </sql:query>
                    <c:set var="notif_destinatario" value="${rset_destinatario.rows[0].ID_kc}" scope="request" />
                </c:when>
                <c:otherwise>
                    <Jsp:forward page="dispatch_home.jsp"/>
                </c:otherwise>
            </c:choose>
            <sql:update>
                UPDATE Annotazioni_Diario
                SET Testo = ?, Data_ultima_modifica = ?
                WHERE ID_annotazione = ?
                <sql:param value="${param.nuovo_testo}" />
                <sql:param value="${dateTime_oggi}" />
                <sql:param value="${param.id_annotazione}" />
            </sql:update>
           <c:set var="notif_tipo" value="7" scope="request" />
            <c:set var="notif_risorsa" value="${param.id_pagina}" scope="request" />
            <%@ include file="notifiche_genera.jspf" %>
        </c:if>
    </c:when>
</c:choose>


<c:redirect url="annotazioni.jsp">
    <c:param name="id_pagina" value="${param.id_pagina}" />
</c:redirect>
