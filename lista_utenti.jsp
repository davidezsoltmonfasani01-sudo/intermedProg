<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>



<c:choose>

    <c:when test="${empty user || user.Ruolo != 'DS'}">
        <jsp:forward page="dispatch_home.jsp"/>
    </c:when>

    <c:otherwise>
    <%@ include file="layout_top.jspf" %>
	<c:choose>
            <c:when test="${param.Ricerca == 'nome_cognome' ||  param.Ricerca == 'CF' || param.Ricerca == 'username'}">
                <c:set var="Parametro" value="${param.Ricerca}" />
            </c:when>
            <c:otherwise>
                <c:set var="Parametro" value="nome_cognome" />
            </c:otherwise>
        </c:choose>

        <sql:query var="rset_utenti">
            SELECT ID, CF, Cognome, Nome, Data_Nascita,
                   Username, Ruolo, Utenti.ID_stato, Stati.Stato
            FROM Utenti, Stati 
            WHERE Utenti.ID_stato = Stati.ID_stato
            <c:choose>
          	
            <c:when test="${ Parametro == 'nome_cognome'}"> AND (LOWER(Cognome) LIKE LOWER(?) OR LOWER(Nome) LIKE LOWER(?) OR  
  				LOWER(CONCAT(Nome, ' ', Cognome)) LIKE LOWER(?) )
              <sql:param value="%${param.cerca}%"/>
              <sql:param value="%${param.cerca}%"/> 
              <sql:param value="%${param.cerca}%"/></c:when>
            
            <c:when test="${ Parametro == 'CF'}"> AND LOWER(CF) LIKE LOWER(?) <sql:param value="%${param.cerca}%"/></c:when>
           
            <c:when test="${ Parametro == 'username'}"> AND LOWER(username) LIKE LOWER(?) <sql:param value="%${param.cerca}%"/></c:when>
          </c:choose>
          <c:if test="${not empty param.scelta_ruolo}"> AND Ruolo = ? <sql:param value="${param.scelta_ruolo}"/> </c:if>
            ORDER BY Cognome, Nome

            
            
        </sql:query>

        <tr>
            <td align="center" bgcolor="#f1f5f4">

                <br><br>

                <h2>Gestione utenti</h2>

                <p>Visualizza e cerca gli utenti registrati</p>

                <br>

                <form action="lista_utenti.jsp" method="get">

                    <input type="text"
                           name="cerca"
                           size="35"
                           placeholder="Cerca per CF, nome, cognome o username"
                           value="${param.cerca}"
                           onchange="this.form.submit()">

                    <select name="Ricerca" onchange="this.form.submit()">
                        <option value="nome_cognome" ${Parametro == 'nome_cognome' ? 'selected' : ''}>Nome e/o Cognome</option>
                      	<option value="username" ${Parametro == 'username' ? 'selected' : ''}>Username</option>
                      	<option value="CF" ${Parametro == 'CF' ? 'selected' : ''}>Codice Fiscale</option>
                    </select>

                    <a href="lista_utenti.jsp" class="submit-btn-small">Mostra tutti</a>
					<br>
                  <label>
                  <input type="radio" name="scelta_ruolo" value="PZ" ${param.scelta_ruolo == 'PZ' ? 'checked' : ''} onchange="this.form.submit()">
                  Paziente
                </label>
                <label>
                  <input type="radio" name="scelta_ruolo" value="KC" ${param.scelta_ruolo == 'KC' ? 'checked' : ''} onchange="this.form.submit()">
                  Kitchen Coach
                </label>
                  <label>
                  <input type="radio" name="scelta_ruolo" value="MN" ${param.scelta_ruolo == 'MN' ? 'checked' : ''} onchange="this.form.submit()">
                  Medico Nutrizionista
                </label>
                <label>
                  <input type="radio" name="scelta_ruolo" value="DS" ${param.scelta_ruolo == 'DS' ? 'checked' : ''} onchange="this.form.submit()">
                  Direzione Sanitaria
                </label>
                </form>

                <br><br>
				<div class="big-scrollable-table">
                <table border="1" align="center" cellpadding="8">

                    <tr bgcolor="#dce8e5">
                        <th>CF</th>
                        <th>Cognome</th>
                        <th>Nome</th>
                        <th>Data di nascita</th>
                        <th>Username</th>
                        <th>Ruolo</th>
                        <th>Stato</th>
                        <th>Dettagli</th>
                    </tr>

                    <c:forEach items="${rset_utenti.rows}" var="utente">

                        <tr>
                            <td>${utente.CF}</td>

                            <td>${utente.Cognome}</td>

                            <td>${utente.Nome}</td>

                            <td>${utente.Data_Nascita}</td>          

                            <td>${utente.Username}</td>

                            <td><c:choose>
                                  <c:when test="${utente.Ruolo == 'PZ'}">
                                    Paziente
                                  </c:when>
                                  <c:when test="${utente.Ruolo == 'DS'}">
                                    Direzione Sanitaria
                                  </c:when>
                                  <c:when test="${utente.Ruolo == 'KC'}">
                                    Kitchen Coach
                                  </c:when>
                                  <c:when test="${utente.Ruolo == 'MN'}">
                                    Medico Nutrizionista
                                  </c:when>
                                </c:choose></td>

                            <td>${utente.Stato}</td>

                            <td>
                                <a href="info_utente.jsp?id_utente=${utente.ID}">
                                    <img src="GoTo.svg" alt="Vai" height="40" width="50">
                                </a>
                            </td>
                        </tr>

                    </c:forEach>

                    <c:if test="${rset_utenti.rowCount == 0}">
                        <tr>
                            <td colspan="8">
                                Nessun utente trovato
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

