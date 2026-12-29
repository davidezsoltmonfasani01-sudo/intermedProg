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
 <c:when test="${empty user || ( (user.Ruolo != 'PZ' || user.ID_stato != 2) && user.Ruolo != 'MN' )}">
   <jsp:forward page="dispatch_home.jsp"/>
   <c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
  </c:when>
  
  <c:otherwise>
<%@ include file="layout_top.jspf" %>  


<sql:query var="rset_visite">
    SELECT
        Prenotazioni.ID_prenotazione,
        Prenotazioni.Data_prenotazione,
        Prenotazioni.Data_visita,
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

    FROM Prenotazioni, Stati

    WHERE Prenotazioni.ID_stato = Stati.ID_stato
    AND (
        ( ? = 'PZ' AND Prenotazioni.ID_pz = ? )
        OR
        ( ? = 'MN' AND Prenotazioni.ID_mn = ? )
    )
    <sql:param value="${user.Ruolo}"/>
    <sql:param value="${user.ID}"/>
    <sql:param value="${user.Ruolo}"/>
    <sql:param value="${user.ID}"/>
  	
  <c:if test="${ not empty param.scelta_stato}">
    AND Prenotazioni.ID_stato = ? <sql:param value="${param.scelta_stato}"/> </c:if>
  
  HAVING ( 
  <c:if test="${user.Ruolo == 'MN'}">
 LOWER(nome_paziente) LIKE LOWER(?) OR
 LOWER(cognome_paziente) LIKE LOWER(?) OR
 LOWER(CONCAT(nome_paziente, ' ', cognome_paziente)) LIKE LOWER(?) OR
 LOWER(CONCAT(cognome_paziente, ' ', nome_paziente)) LIKE LOWER(?) )
 <sql:param value="%${param.cerca}%"/>
 <sql:param value="%${param.cerca}%"/> 
 <sql:param value="%${param.cerca}%"/>
 <sql:param value="%${param.cerca}%"/> </c:if>
 <c:if test="${user.Ruolo == 'PZ'}">
 LOWER(nome_medico) LIKE LOWER(?) OR
 LOWER(cognome_medico) LIKE LOWER(?) OR
 LOWER(CONCAT(nome_medico, ' ', cognome_medico)) LIKE LOWER(?) OR
 LOWER(CONCAT(cognome_medico, ' ', nome_medico)) LIKE LOWER(?) )
 <sql:param value="%${param.cerca}%"/>
 <sql:param value="%${param.cerca}%"/> 
 <sql:param value="%${param.cerca}%"/>
 <sql:param value="%${param.cerca}%"/> </c:if>
 
 ORDER BY Prenotazioni.Data_visita DESC
</sql:query>
        <tr>
          
          <td align="center" bgcolor="#f1f5f4">
            
            <br><br>
            <h2>Le mie prenotazioni</h2>
             <br>

                <form action="lista_prenotazioni.jsp" method="get">

                    <input type="text"
                           name="cerca"
                           size="35"
                           placeholder="Cerca per nome e/o cognome"
                           value="${param.cerca}"
                           onchange="this.form.submit()">
                    <a href="lista_prenotazioni.jsp" class="submit-btn-small">Mostra tutti</a>
					<br><br>
                  <label>
                  <input type="radio" name="scelta_stato" value="4" ${param.scelta_stato == '4' ? 'checked' : ''} onchange="this.form.submit()">
                  Attiva
                </label>
                <label>
                  <input type="radio" name="scelta_stato" value="5" ${param.scelta_stato == '5' ? 'checked' : ''} onchange="this.form.submit()">
				 Annullata
                  </label>
                  <label>
                  <input type="radio" name="scelta_stato" value="6" ${param.scelta_stato == '6' ? 'checked' : ''} onchange="this.form.submit()">
                  Rifiutata
                </label>
                <label>
                  <input type="radio" name="scelta_stato" value="12" ${param.scelta_stato == '12' ? 'checked' : ''} onchange="this.form.submit()">
                  Attesa
                </label>
                <label>
                  <input type="radio" name="scelta_stato" value="15" ${param.scelta_stato == '15' ? 'checked' : ''} onchange="this.form.submit()">
                  Completata
                </label>
                </form>

                <br><br>
            
            
                <div class="big-scrollable-table">
                <table border="1" cellpadding="10">
                  <tr>
                    <th>Data Prenotazione</th>
                    <th>Data Visita</th>
                    <c:if test="${user.Ruolo == 'MN' }"> <th>Paziente</th> </c:if>
                    <c:if test="${user.Ruolo == 'PZ' }"> <th>Medico Nutrizionista</th> </c:if>
                    <th>Stato</th>
                    <th>Dettaglio</th>
                  </tr>
                  
                  <c:forEach var="visita" items="${rset_visite.rows}">
                    
                    <c:set var="classeRiga" value="" />
                      <c:if test="${visita.Stato == 'Prenotazione cancellata' || visita.Stato == 'Prenotazione rifiutata' || visita.Stato == 'Prenotazione annullata'}">
                          <c:set var="classeRiga" value="riga-terminata" />
                      </c:if>
                      <c:if test="${visita.Stato == 'Prenotazione attiva'}">
                          <c:set var="classeRiga" value="riga-attiva" />
                      </c:if>
                      <c:if test="${visita.Stato == 'Prenotazione in attesa'}">
                          <c:set var="classeRiga" value="riga-attesa" />
                      </c:if>

                      <tr class="${classeRiga}">
                      <td>${visita.Data_prenotazione}</td>
                      <td>${visita.Data_visita}</td>
<c:if test="${user.Ruolo == 'MN' }"> <td>${visita.nome_paziente}
                          ${visita.cognome_paziente}
                      </td> </c:if>
<c:if test="${user.Ruolo == 'PZ' }"> <td>${visita.nome_medico}
                          ${visita.cognome_medico}
                      </td> </c:if>
                      <td>${visita.Stato}</td>
                      <td> 
                        <a href="dettaglio_prenotazione.jsp?id_prenotazione=${visita.ID_prenotazione}">
                            <img src="GoTo.svg" alt="Vai" height="40" width="50">
                        </a>
                      </td>
                    </tr>
                  </c:forEach>
                  <c:if test="${rset_visite.rowCount == 0}">
                        <tr>
                            <td colspan="8">
                                <p>Non sono presenti prenotazioni</p>
                            </td>
                        </tr>
                    </c:if>
                </table>
                </div>
          <br><br>
       </td>
     </tr>
</c:otherwise>
</c:choose>
<%@ include file="layout_bottom.jspf" %>

      
      
        

        