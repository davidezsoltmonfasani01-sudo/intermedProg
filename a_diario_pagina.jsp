<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags"      prefix="upload" %>
<div style="background: #fffae6; border: 2px solid #e6b800; padding: 15px; margin: 10px; font-family: monospace;">
    <h3>DEBUG PARAMETRI ARRIVATI A a_diario_pagina.jsp:</h3>
    <ul>
        <c:forEach var="p" items="${paramValues}">
            <li><strong>${p.key}</strong> = 
                <c:forEach var="val" items="${p.value}">[${val}] </c:forEach>
            </li>
        </c:forEach>
    </ul>
    <p><strong>Numero parametri:</strong> ${fn:length(param)}</p>
</div>


<c:choose>
    <c:when test="${param.action == 'create_page' && not empty param.id_pz  && not empty param.page_date && not empty param.id_visita}">
        
        <sql:update>
            INSERT INTO Pagine_Diario (ID_pz, ID_visita, Data_pagina, ID_stato)
            VALUES (?, ?, ?, 14)
            <sql:param value="${param.id_pz}" />
            <sql:param value="${param.id_visita}" />
            <sql:param value="${param.page_date}" />
        </sql:update>
        <c:redirect url="diario_pagina.jsp">
            <c:param name="page_date" value="${param.page_date}" />
        </c:redirect>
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
        <jsp:forward page="pagina_diario.jsp">
            <jsp:param name="page_date" value="${page_date.rows[0].Data_pagina}" />
        </jsp:forward>
    </c:when>

    <c:otherwise>
        <jsp:forward page="diario_pagina.jsp?seiscemo=True"/>

    </c:otherwise>
</c:choose>
