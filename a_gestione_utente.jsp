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
  <c:when test="${empty user || user.Ruolo != 'DS'}">
    <jsp:forward page="login.jsp"/>
  </c:when>
  
  <c:when test="${empty param.id_utente || 
                (param.nuovo_stato != '1' &&
                param.nuovo_stato != '2')}">
    <c:set var="errmsg" scope="request">
      Richiesta non valida
    </c:set>
    <jsp:forward page="lista_utenti.jsp"/>
  </c:when>
  
  <c:otherwise>
    <sql:update var="righe_modificate">
		UPDATE Utenti
        SET ID_stato = ?
        WHERE ID = ?
      
       <sql:param value="${param.nuovo_stato}"/>
       <sql:param value="${param.id_utente}"/>
    </sql:update>
         
    <c:choose>
      <c:when test="${righe_modificate == 1}">
        <c:set var="msg" scope="request">
          Stato dell'account modificato correttamente
        </c:set>
      </c:when>
      <c:otherwise>
        <c:set var="errmsg" scope="request">
          Non e' stato possibile modificare lo stato dell'account
        </c:set>
      </c:otherwise>
    </c:choose>
      
    <jsp:forward page="info_utente.jsp">
            <jsp:param name="id_utente" value="${param.id_utente}"/>
    </jsp:forward>

   </c:otherwise>
 </c:choose>
         
    
      
         
   
    