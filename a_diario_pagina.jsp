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
    <c:when test="${param.action == 'create_page' && not empty param.id_pz  && not empty param.page_date && not empty param.id_visita}">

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
    <c:when test="${param.action == 'segna_completata' &&  not empty param.id_pagina && not empty param.completata}">
        <sql:query var="page_date">
            SELECT p.Data_pagina
            FROM Pagine_Diario p
            WHERE p.id_pagina = ?
            <sql:param value="${param.id_pagina}"/>
        </sql:query>
        <c:choose>
            <c:when test="${param.completata == '1'}">
                <sql:update>
                    UPDATE Pagine_Diario
                    SET Data_compilazione = ?,
                    ID_stato = 13
                    WHERE ID_pagina = ?
                    <sql:dateParam value="${sessionScope.dateTime_oggi}" type="timestamp" />
                    <sql:param value="${param.id_pagina}" />
                </sql:update>
            </c:when>
            <c:otherwise>
                <sql:update>
                    UPDATE Pagine_Diario
                    SET Data_compilazione = NULL,
                    ID_stato = 14
                    WHERE ID_pagina = ?
                    <sql:param value="${param.id_pagina}" />
                </sql:update>
            </c:otherwise>

        </c:choose>
        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${page_date.rows[0].Data_pagina}" />
        </jsp:forward>
    </c:when>
    <c:when test="${param.action == 'set_weight' && not empty param.id_pagina && not empty param.peso}">

        <sql:update>
            UPDATE Pagine_Diario
            SET Peso_giornaliero = ?
            WHERE ID_pagina = ?
            <sql:param value="${param.peso}" />
            <sql:param value="${param.id_pagina}" />
        </sql:update>

        <sql:query var="page_date">
            SELECT p.Data_pagina
            FROM Pagine_Diario p
            WHERE p.id_pagina = ?
            <sql:param value="${param.id_pagina}"/>
        </sql:query>
        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${page_date.rows[0].Data_pagina}" />
        </jsp:forward>
    </c:when>
    <c:when test="${param.action == 'insert_porzione' && not empty param.id_tipo_pasto && not empty param.id_pagina && not empty param.id_alimento && not empty param.quantita}">
        <sql:update>
            INSERT INTO Porzioni (ID_alimento, ID_tipo_pasto, Quantita, ID_Pagina) VALUES (?, ?, ?, ?)
            <sql:param value="${param.id_alimento}"/>
            <sql:param value="${param.id_tipo_pasto}"/>
            <sql:param value="${param.quantita}"/>
            <sql:param value="${param.id_pagina}"/>
        </sql:update>

        <sql:query var="page_date">
            SELECT p.Data_pagina
            FROM Pagine_Diario p
            WHERE p.id_pagina = ?
            <sql:param value="${param.id_pagina}"/>
        </sql:query>
        <jsp:forward page="diario_pagina.jsp">
            <jsp:param name="page_date" value="${page_date.rows[0].Data_pagina}" />
        </jsp:forward>
    </c:when>
    <c:otherwise>
        <jsp:forward page="diario_mensile.jsp?seiscemo=True"/>
    </c:otherwise>
</c:choose>
