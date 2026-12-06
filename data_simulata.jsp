<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags"      prefix="upload" %>

<div style=" align-items: center;">
    <c:choose>
        <c:when test="${not empty dateTime_oggi}">
            <p style="color: green;">Datetime simulato attuale: ${dateTime_oggi}</p>
        </c:when>
        <c:otherwise>
            <p style="color: green;">Datetime  simulato non ancora inserita</p>
        </c:otherwise>
    </c:choose>
    <p style="color: red;">${param.d_msg}</p>
    <form action="a_data_simulata.jsp" method="POST">
        <input type="datetime-local" name="dateTime_oggi" required>
        <input type="submit" value="Salva">
    </form>
</div>
