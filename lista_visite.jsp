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
 <c:when test="${empty user || user.ID_stato != 2 || user.Ruolo == 'DS'}">
   <jsp:forward page="dispatch_home.jsp"/>
  </c:when>
  
  <c:otherwise>
<c:set var="ID_pz" value="${param.id_pz}" />
<c:if test="${ user.Ruolo == 'MN' }">
  <%@ include file="check_mn.jspf" %>
    </c:if>
<c:if test="${ user.Ruolo == 'KC' }">
  <%@ include file="check_kc.jspf" %>
</c:if>

<sql:query var="rset_visite">
    SELECT Visite.ID_visita,
        Prenotazioni.ID_pz,
  		Prenotazioni.ID_prenotazione,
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

<%@ include file="layout_top.jspf" %>
                <tr>
          <td align="center" bgcolor="#f1f5f4">
            
            <br><br>
            
            <div style="display: flex; align-items: center; justify-content: center; gap: 15px;">
              <c:if test="${user.Ruolo != 'PZ' }">
              <c:if test="${user.Ruolo =='MN'}">
              <a href="info_paziente.jsp?id_paziente=${param.id_pz}&amp;id_prenotazione=${param.id_prenotazione}" title="Torna indietro">
                <img src="back.svg" alt="Indietro" style="width: 28px; height: 28px; vertical-align: middle;">
              </a>
              </c:if>
              <c:if test="${user.Ruolo =='KC'}">
              <a href="info_paziente.jsp?id_paziente=${param.id_pz}&amp;id_associazione=${param.id_associazione}" title="Torna indietro">
                <img src="back.svg" alt="Indietro" style="width: 28px; height: 28px; vertical-align: middle;">
              </a>
              </c:if>
              </c:if>
              <h2 style="margin: 0;">Visite Effettuate</h2>
            </div>

            <br>

            <c:choose>
              <c:when test="${rset_visite.rowCount > 0}">
                <c:if test="${user.Ruolo == 'MN' || user.Ruolo == 'KC'}">
                  <h3>${rset_visite.rows[0].nome_paziente} ${rset_visite.rows[0].cognome_paziente}</h3>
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
                            <a href="v_referto.jsp?id_visita=${visita.ID_visita}&amp;id_pz=${visita.ID_pz}&amp;Freccia=1">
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
                   
      
      
        

        