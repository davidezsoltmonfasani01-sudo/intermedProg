<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags"      prefix="upload" %>
<if test="not empty param.dateTime_oggi">
<%-- Possibili altri controlli (se nella review dobbiamo mettere obbligatorio che la data sia dopo la data che era prima) --%>
    <fmt:parseDate value="${param.dateTime_oggi}" pattern="yyyy-MM-dd HH:mm:ss" var="dateTime_oggi" scope="application" />
</if>