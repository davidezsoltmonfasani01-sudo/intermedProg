<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>


 <c:if test="${empty user || user.Ruolo != 'DS'}">
   		<c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
   		<jsp:forward page="dispatch_home.jsp"/>
    </c:if> 
  
  
<%@ include file="layout_top.jspf" %>

<sql:query var="associazioni">
    SELECT Associazioni_KC_PZ.ID_associazione, ID_pz, ID_kc, Stati.Stato, Data_inizio,
        (SELECT Nome
         FROM Utenti
         WHERE ID = ID_pz) AS nome_paziente,

        (SELECT Cognome
         FROM Utenti
         WHERE ID = ID_pz) AS cognome_paziente,

        (SELECT Nome
         FROM Utenti
         WHERE ID = ID_kc) AS nome_kc,

        (SELECT Cognome
         FROM Utenti
         WHERE ID = ID_kc) AS cognome_kc

    FROM Associazioni_KC_PZ, Stati
    WHERE Associazioni_KC_PZ.ID_stato = Stati.ID_stato

    <c:if test="${not empty param.stato}">
        AND Stato = ?
        <sql:param value="${param.stato}" />
    </c:if>

    <c:if test="${not empty param.cerca}">
        <c:set var="filtro" value="%${fn:trim(param.cerca)}%" />
        HAVING (
            LOWER(nome_paziente) LIKE LOWER(?) OR
            LOWER(cognome_paziente) LIKE LOWER(?) OR
            LOWER(CONCAT(nome_paziente, ' ', cognome_paziente)) LIKE LOWER(?) OR
            LOWER(CONCAT(cognome_paziente, ' ', nome_paziente)) LIKE LOWER(?) OR
            LOWER(nome_kc) LIKE LOWER(?) OR
            LOWER(cognome_kc) LIKE LOWER(?) OR
            LOWER(CONCAT(nome_kc, ' ', cognome_kc)) LIKE LOWER(?) OR
            LOWER(CONCAT(cognome_kc, ' ', nome_kc)) LIKE LOWER(?)
        )
        <sql:param value="${filtro}" />
        <sql:param value="${filtro}" />
        <sql:param value="${filtro}" />
        <sql:param value="${filtro}" />
        <sql:param value="${filtro}" />
        <sql:param value="${filtro}" />
        <sql:param value="${filtro}" />
        <sql:param value="${filtro}" />
    </c:if>

    ORDER BY Associazioni_KC_PZ.ID_associazione DESC
</sql:query>



<tr>
    <td align="center" bgcolor="#f1f5f4">

        <br><br>

        <h2>Lista associazioni Paziente - Kitchen Coach</h2>

        <p>Visualizza e cerca tutte le associazioni, attive e concluse</p>
        <br>

        <form action="lista_associazioni.jsp" method="get">

            <input type="text" name="cerca" size="35"
                placeholder="Cerca per nome e/o cognome" value="${param.cerca}"  onchange="this.form.submit()">
          <label>
            <input type="radio" name="stato" value="Attivo" ${param.stato == 'Attivo' ? 'checked' : ''} onchange="this.form.submit()">
            Attive
          </label>
          <label>
            <input type="radio" name="stato" value="Associazione terminata" ${param.stato == 'Associazione terminata' ? 'checked' : ''} onchange="this.form.submit()">
            Terminate
          </label>

            <a href="lista_associazioni.jsp" class="submit-btn-small">Mostra tutti</a>

        </form>

        <br><br>
		<div class="big-scrollable-table">
        <table border="1" align="center" cellpadding="8">

            <tr>
                <th>Paziente</th>
                <th>Kitchen Coach</th>
                <th>Data Associazione </th>
                <th>Stato</th>
                <th>Dettagli</th>
            </tr>

            <c:forEach items="${associazioni.rows}" var="associazione">
                
              
              <c:set var="classeRiga" value="" />
                      <c:if test="${associazione.Stato == 'Associazione terminata'}">
                          <c:set var="classeRiga" value="riga-terminata"  />
                      </c:if>
                      <c:if test="${associazione.Stato == 'Attivo'}">
                        <c:set var="classeRiga" value="riga-attiva"  />
                      </c:if>
                      

                      <tr class="${classeRiga}">

                    <td>${associazione.nome_paziente} ${associazione.cognome_paziente}</td>

                    <td>${associazione.nome_kc} ${associazione.cognome_kc}</td>
                        
                    <td> <fmt:formatDate value="${associazione.Data_inizio}" pattern="dd MMM yyyy" timeZone="Europe/Rome"/>  </td>

                    <td> ${associazione.Stato}</td>

                    <td>
                        <a href="info_associazione.jsp?id_associazione=${associazione.ID_associazione}">
                        <img src="GoTo.svg" alt="Vai" height="40" width="50">  
                        </a>
                    </td>

                </tr>

            </c:forEach>

            <c:if test="${associazioni.rowCount == 0}">
                <tr>
                    <td colspan="4" align="center">
                        Nessuna associazione trovata
                    </td>
                </tr>
            </c:if>

        </table>
      </div>
        <br><br>

    </td>
</tr>

<%@ include file="layout_bottom.jspf" %>