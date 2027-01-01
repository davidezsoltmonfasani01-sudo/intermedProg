<%@ page session="true" language="java" 
         contentType="text/html; charset=UTF-8" import="java.sql.*" %> 
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags"      prefix="upload" %>

<c:if test="${empty user || (user.Ruolo != 'MN' && user.Ruolo != 'KC') || user.ID_stato != 2}" >
  <c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
   		<jsp:forward page="dispatch_home.jsp"/>
  </c:if>
  
  
<c:if test="${empty param.data_certificazione ||
              (user.Ruolo == 'MN' && empty param.numero_albo) ||
              empty param.messaggio_presentazione}">
  <c:set var="errmsg" scope="request">Tutti i campi sono obbligatori</c:set>
  <jsp:forward page="compilazione_scheda_professionale.jsp"/>
</c:if>


<sql:query var="rset_controllo_scheda_professionale">
SELECT ID_utente
  FROM Schede_Professionali
 WHERE ID_utente = ?
 <sql:param value="${user.ID}"/>
</sql:query>

<c:choose>

<c:when test="${rset_controllo_scheda_professionale.rowCount == 0}">
<sql:update var="riga_scheda_professionale">
INSERT INTO Schede_Professionali (ID_utente, Presentazione, data_certificazione, numero_albo)
VALUES (?, ?, ?, ?)
  <sql:param value="${user.ID}"/>
  <sql:param value="${param.messaggio_presentazione}"/>
  <sql:param value="${param.data_certificazione}"/>
  <c:choose> <c:when test="${user.Ruolo == 'MN'}">
    <sql:param value="${param.numero_albo}"/> </c:when>
    <c:otherwise> <sql:param value="${null}"/> </c:otherwise>
  </c:choose>
  
  
</sql:update>

<c:set var="confmsg" value="Scheda Professionale compilata correttamente" scope="request"/>
<jsp:forward page="compilazione_scheda_professionale.jsp"/>
</c:when>

<c:otherwise>
<sql:update var="riga_scheda_professionale">
UPDATE Schede_Professionali
SET Presentazione = ?, data_certificazione = ?, numero_albo = ?
WHERE ID_utente = ?
  <sql:param value="${param.messaggio_presentazione}"/>
  <sql:param value="${param.data_certificazione}"/>
  
  <c:choose> <c:when test="${user.Ruolo == 'MN'}">
    <sql:param value="${param.numero_albo}"/> </c:when>
    <c:otherwise> <sql:param value="${null}"/> </c:otherwise>
  </c:choose>
  
 
  <sql:param value="${user.ID}"/>
</sql:update>

<c:set var="confmsg" value="Scheda Professionale aggiornata correttamente" scope="request" />
<jsp:forward page="compilazione_scheda_professionale.jsp"/>
</c:otherwise>
</c:choose>