<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:if test="${user.Ruolo != 'PZ' || user.ID_stato != 2 && user.ID_stato !=3 }">
  <c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
   		<jsp:forward page="dispatch_home.jsp"/>
</c:if>


<%@ include file="layout_top.jspf" %>

  
  
  <sql:query var="rset_kc">
      SELECT Utenti.ID, CF, Cognome, Nome, Data_Nascita
      FROM Utenti, Schede_Professionali
      WHERE Utenti.ID = ID_utente
      AND Ruolo='KC'
      AND ID_stato = 2
      AND (LOWER(CONCAT(Nome, ' ', Cognome)) LIKE LOWER(?) OR
      LOWER(Cognome) LIKE LOWER(?) OR
     LOWER(Nome) LIKE LOWER(?) )
      ORDER BY Cognome, Nome

      <sql:param value="%${param.cerca}%"/>
      <sql:param value="%${param.cerca}%"/>
      <sql:param value="%${param.cerca}%"/>
</sql:query>

    <tr>
      <td align="center" bgcolor="#f1f5f4">

        <br><br>

        <h2>Lista Kitchen Coach Disponibili</h2>

        <p>Visualizza e cerca i Kitchen Coach registrati</p>

        <c:if test="${user.ID_stato == 3}">
          <b>Seleziona un Kitchen Coach per sbloccare le altre funzionalita'</b>
        </c:if>
        <br><br>
		
        <form action="lista_schede_professionali_kc.jsp" method="get">

          <input type="text"
                 name="cerca"
                 size="35"
                 placeholder="Cerca per nome e/o cognome"
                 value="${param.cerca}"
                 onchange="this.form.submit()">
          <a href="lista_schede_professionali_kc.jsp" class="submit-btn-small">Mostra tutti</a>

        </form>

        <br><br>
		<div class="scrollable-table">
        <table border="1" align="center" cellpadding="8">

          <tr bgcolor="#dce8e5">
            <th>Cognome</th>
            <th>Nome</th>
            <th>Data di nascita</th>
            <th>Dettagli</th>
          </tr>

          <c:forEach items="${rset_kc.rows}" var="kc">

            <tr>

              <td>${kc.Cognome}</td>

              <td>${kc.Nome}</td>

              <td>${kc.Data_Nascita}</td>          

              <td>
                <a href="v_scheda_professionale_kc.jsp?ID_kc=${kc.ID}">
                  <img src="GoTo.svg" alt="Vai" height="40" width="50">
                </a>
              </td>
            </tr>

          </c:forEach>

          <c:if test="${rset_kc.rowCount == 0}">
            <tr>
              <td colspan="4" align="center">
                Nessun Kitchen Coach trovato
              </td>
            </tr>
          </c:if>

        </table>
        </div>
        <br><br>

      </td>
    </tr>

<%@ include file="layout_bottom.jspf" %>

