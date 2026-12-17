<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>


<c:if test="${empty user}">
    <jsp:forward page="login.jsp"/>
</c:if>
<c:if test="${empty param.id_pagina}">
    <jsp:forward page="diario_mensile.jsp"/>
</c:if>
<sql:query var ="d_page_info">
    SELECT pg.Data_pagina, pg.ID_pz, u.nome, u.cognome
    FROM Pagine_Diario pg
    INNER JOIN Utenti u ON u.ID = pg.ID_pz
    WHERE pg.ID_pagina=?
    <sql:param value="${param.id_pagina}"/>
</sql:query>
<c:if test="${d_page_info.rowCount == 0}"> <%-- magari meglio da un altra parte --%>
    <jsp:forward page="diario_mensile.jsp"/>
</c:if>
<c:set var="d_page_info" value="${d_page_info.rows[0]}"/>

<c:choose>
    <c:when test="${user.ruolo =='KC'}">
        <c:set var="ID_pz" value="${d_page_info.ID_pz}"/>
        <%-- controllo se e il KC ASSOCIATO --%>
        <%@ include file="check_kc.jspf" %>
        <c:set var="mittente" value="KC"/>
        <c:set var="destinatario" value="${d_page_info.ID_pz}"/>
    </c:when>
    <c:otherwise>
        <c:set var="mittente" value="PZ"/>
        <c:choose>
            <c:when test="${user.ruolo == 'PZ'}">
                <c:if test="${d_page_info.ID_pz != user.ID}">
                    <jsp:forward page="diario_mensile.jsp"/>
                </c:if>
                <sql:query var="destinatario">
                    SELECT a.ID_kc
                    FROM Associazioni_KC_PZ a
                    WHERE ID_pz = ?
                    AND data_fine is null
                    AND ID_stato = 2
                    <sql:param value="${user.ID}"/>
                </sql:query>
                <c:set var="destinatario" value="${destinatario.rows[0].ID_kc}"/>
            </c:when>
            <c:otherwise>
                <c:set var="ID_pz" value="${d_page_info.ID_pz}"/>
                <%@ include file="check_mn.jspf" %>
            </c:otherwise>
        </c:choose>
    </c:otherwise>
</c:choose>

<sql:query var="rset_page_date">
    SELECT p.Data_pagina, p.ID_pz
    FROM Pagine_Diario p
    WHERE p.id_pagina = ?
    <sql:param value="${param.id_pagina}"/>
</sql:query>


<%@ include file="layout_top.jspf" %>
<%-- Definisco chi e il mettende e il destinatario in base al ruolo e faccio le query di conseguenza --%>
<tr valign="top">
    <td align="center">
        <table>
            <tr>

                <td class="back">
                    <c:choose>
                        <c:when test="${user.ruolo == 'PZ'}">
                            <c:url var="backUrl" value="diario_pagina.jsp">
                                <c:param name="page_date" value="${rset_page_date.rows[0].Data_pagina}"/>
                            </c:url>
                        </c:when>
                        <c:otherwise>
                            <c:url var="backUrl" value="diario_pagina.jsp">
                                <c:param name="page_date" value="${rset_page_date.rows[0].Data_pagina}"/>
                                <c:param name="id_paziente" value="${rset_page_date.rows[0].ID_pz}"/>
                            </c:url>
                        </c:otherwise>
                    </c:choose>

                    <a href="${backUrl}">
                        <img class="img-btn" src="back.svg" title="Torna al diario" alt="indietro">
                    </a>
                </td>
                <td>
                    <h1>
                        Annotazioni del Diario Alimentare di ${d_page_info.nome} ${d_page_info.cognome} del:
                        <fmt:formatDate value="${d_page_info.Data_pagina}" pattern="dd MMMM yyyy"/>
                    </h1>
                </td>

            </tr>
        </table>
        <%@ include file="annotazioni_chat.jspf" %>
        <c:if test="${user.ruolo =='KC' || user.ruolo  =='PZ'}">
            <%@ include file="annotazioni_new.jspf" %>
        </c:if>
    </td>
</tr >
<%@ include file="layout_bottom.jspf" %>
