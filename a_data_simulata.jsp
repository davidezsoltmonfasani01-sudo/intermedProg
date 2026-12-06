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
    <c:when test="${not empty param.dateTime_oggi}">
        <fmt:parseDate value="${param.dateTime_oggi}" pattern="yyyy-MM-dd'T'HH:mm" var="dataTemp" />
        <fmt:formatDate value="${dataTemp}" pattern="yyyy-MM-dd HH:mm:ss" var="dateTime_oggi" scope="session" />
        <jsp:forward page="data_simulata.jsp">
            <jsp:param name="d_msg" value="Data Aggiornata con successo"/>
        </jsp:forward >
    </c:when>
    <c:otherwise>
        <jsp:forward page="data_simulata.jsp">
            <jsp:param name="d_msg" value="Errore nell'isermento della data (data mancante)"/>
        </jsp:forward >
    </c:otherwise>
</c:choose>
