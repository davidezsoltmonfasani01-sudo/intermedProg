<%@ page session="true" 
language="java" 
contentType="text/html; charset=UTF-8" 
import="java.sql.*" %> 
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags"      prefix="upload" %>
  
<%@ include file="layout_top.jspf" %>
  
<c:choose>
 <c:when test="${empty user}">
   <jsp:forward page="login.jsp"/>
  </c:when>
  
  <c:otherwise>
    


<sql:query var="rset_visite">
    SELECT Visite.ID_visita,
        Prenotazioni.ID_pz,
        Prenotazioni.Data_visita,
        Visite.ID_stato,
        Stati.Stato,

        (SELECT Nome
         FROM Utenti
         WHERE ID = Prenotazioni.ID_pz) AS nome_paziente,

        (SELECT Cognome
         FROM Utenti
         WHERE ID = Prenotazioni.ID_pz) AS cognome_paziente,

        (SELECT Nome
         FROM Utenti
         WHERE ID = Prenotazioni.ID_mn) AS nome_medico,

        (SELECT Cognome
         FROM Utenti
         WHERE ID = Prenotazioni.ID_mn) AS cognome_medico

    FROM Visite, Prenotazioni, Stati

    WHERE Visite.ID_stato = Stati.ID_stato
    AND (Visite.ID_stato = 7 OR Visite.ID_stato = 8)
    AND Visite.ID_prenotazione = Prenotazioni.ID_prenotazione
    AND (
        ( ? = 'PZ' AND Prenotazioni.ID_pz = ? )
        OR
        ( (? = 'MN' OR ? = 'KC' ) AND Prenotazioni.ID_pz = ? )
    )

    ORDER BY Prenotazioni.Data_visita DESC

    <sql:param value="${user.Ruolo}"/>
    <sql:param value="${user.ID}"/>
    <sql:param value="${user.Ruolo}"/>
    <sql:param value="${user.Ruolo}"/>
    <sql:param value="${param.id_pz}"/>
</sql:query>
        <tr>
          <td align="center" bgcolor="#f1f5f4">
            
            <br><br>
            <h2>Visite Effettuate</h2>
            <br>
            <c:choose>
              <c:when test="${rset_visite.rowCount > 0}">
                <c:if test="${user.Ruolo == 'MN' || user.Ruolo == 'KC'}">
                  <h4>${rset_visite.rows[0].nome_paziente} ${rset_visite.rows[0].cognome_paziente}</h4>
                </c:if>
                <div class="big-scrollable-table">
                <table border="1" cellpadding="10">
                  <tr>
                    <th>Data Visita</th>
                    <th>Medico</th>
                    <th>Stato</th>
                    <th>Referto</th>
                  </tr>
                  
                  <c:forEach var="visita" items="${rset_visite.rows}">
                    
                    <tr>
                      <td>${visita.Data_visita}</td>
                      <td>${visita.nome_medico}
                          ${visita.cognome_medico}
                      </td>
                      <td>${visita.Stato}</td>
                      <td>
                        <c:choose>
                          <c:when test="${visita.ID_stato == 8}">
                            <a href="v_referto.jsp?id_visita=${visita.ID_visita}&amp;id_pz=${visita.ID_pz}">
                            <img class="img-btn" src="file.svg"  title="Visualizza Referto" alt="Visualizza"></a>
                          </c:when>
                          <c:otherwise>Referto non disponibile</c:otherwise>
                        </c:choose>
                      </td>
                    </tr>
                  </c:forEach>
                </table>
                </div>
              </c:when>
              
              <c:otherwise>
                <p>Non sono presenti visite</p>
              </c:otherwise>
            </c:choose>
          <br><br>
       </td>
     </tr>

   </c:otherwise>
</c:choose>

<%@ include file="layout_bottom.jspf" %>
                   
      
      
        

        