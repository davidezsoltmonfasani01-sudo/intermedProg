<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:if test="${user.Ruolo != 'PZ' || user.ID_stato != 2 && user.ID_stato != 3}">
  <c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
   		<jsp:forward page="dispatch_home.jsp"/>
</c:if>


<%@ include file="layout_top.jspf" %>

   
  <sql:query var="rset_mn">
      SELECT Utenti.ID, CF, Cognome, Nome, Data_Nascita
      FROM Utenti, Schede_Professionali
      WHERE Utenti.ID = ID_utente
      AND Ruolo='MN'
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

        <h2>Lista Medici Nutrizionisti Disponibili</h2>

        <p>Visualizza e cerca i Medici Nutrizionisti registrati</p>

        <br>

        <form action="lista_schede_professionali_mn.jsp" method="get">

          <input type="text"
                 name="cerca"
                 size="35"
                 placeholder="Cerca selezionando per cognome o nome "
                 value="${param.cerca}"
                 onchange="this.form.submit()">
          <a href="lista_schede_professionali_mn.jsp" class="submit-btn-small">Mostra tutti</a>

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

          <c:forEach items="${rset_mn.rows}" var="mn">

            <tr>

              <td>${mn.Cognome}</td>

              <td>${mn.Nome}</td>

              <td>${mn.Data_Nascita}</td>          

              <td>
                <a href="v_scheda_professionale_mn.jsp?id_mn=${mn.ID}">
                  <img src="GoTo.svg" alt="Vai" height="40" width="50">
                </a>
              </td>
            </tr>

          </c:forEach>

          <c:if test="${rset_mn.rowCount == 0}">
            <tr>
              <td colspan="4" align="center">
                Nessun Medico Nutrizionista trovato
              </td>
            </tr>
          </c:if>

        </table>
        </div>
        <br><br>

      </td>
    </tr>

<%@ include file="layout_bottom.jspf" %>

