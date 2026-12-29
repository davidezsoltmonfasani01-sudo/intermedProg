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
    <c:when test="${user.Ruolo != 'DS' }">
        <jsp:forward page="dispatch_home.jsp"/>
      	<c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
    </c:when>
    <c:when test="${empty param.id_utente}">
        <jsp:forward page="lista_utenti.jsp"/>
    </c:when>

    <c:otherwise>
	<%@ include file="layout_top.jspf" %>


        <sql:query var="rset_utente">
            SELECT Utenti.ID, CF, Cognome, Nome, Data_Nascita, Ruolo, Username, Stati.Stato
            FROM Utenti , Stati
            WHERE Utenti.ID_stato = Stati.ID_stato
            AND Utenti.ID = ?
            <sql:param value="${param.id_utente}"/>
        </sql:query>

        <tr>
            <td align="center" bgcolor="#f1f5f4">

                <br><br>

                <c:choose>

                    <c:when test="${rset_utente.rowCount == 1}">
                        <c:set var="utente" value="${rset_utente.rows[0]}"/>

                        
                        <table width="650" border="0" cellpadding="0" cellspacing="0" bgcolor="#ffffff">
                            
                            
                            <tr bgcolor="#2e6f65">
                                <td align="center">
                                    <br>
                                    <span style="color: white;" ><h3>${utente.Nome} ${utente.Cognome}</h3></span>
                                    <span style="color:#d1e5e1;"><i><c:choose>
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
                                </c:choose></i></span>
                                    <br><br>
                                </td>
                            </tr>

                            
                            <tr>
                                <td>
                                    <table width="100%" border="0" cellpadding="15" cellspacing="0">
                                        <tr>
                                            <td>
                                                
                                                
                                                <fieldset>
                                                    <legend><b><span style="color:#2e6f65;">Dati Anagrafici</span></b></legend>
                                                    <br>
                                                    <table width="100%" border="0" cellpadding="6" cellspacing="2">
                                                        <tr bgcolor="#f8faf9">
                                                            <td width="45%"><b>Codice Fiscale:</b></td>
                                                            <td><code>${utente.CF}</code></td>
                                                        </tr>
                                                        <tr>
                                                            <td><b>Data di Nascita:</b></td>
                                                            <td>
                                                                <fmt:formatDate value="${utente.Data_Nascita}" pattern="dd/MM/yyyy"/>
                                                            </td>
                                                        </tr>
                                                        <tr bgcolor="#f8faf9">
                                                            <td><b>Username:</b></td>
                                                            <td>
                                                                ${utente.Username}
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td><b>Stato Account:</b></td>
                                                            <td>
                                                                ${utente.Stato}
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>

                                                <br>

                                               <c:if test="${utente.Ruolo == 'KC' || utente.Ruolo == 'MN'}">
                                               <sql:query var="rset_scheda">
                                                  SELECT Presentazione, data_certificazione, numero_albo
                                                  FROM Schede_Professionali
                                                  WHERE ID_utente = ?
                                                  <sql:param value="${param.id_utente}"/>
                                                </sql:query>
                                                 <c:set var="scheda" value="${rset_scheda.rows[0]}"/>
                                                 
                                                 
                                                 
                                                 <fieldset>
                                                    <legend><b><span style="color:#2e6f65;">Scheda Professionale</span></b></legend>
                                                    <table width="100%" border="0" cellpadding="10" cellspacing="0">
                                                    <tr bgcolor="#f8faf9">
                                                            <td width="45%"><b>Conseguimento Certificato:</b></td>
                                                            <td><fmt:formatDate value="${scheda.data_certificazione}" pattern="dd/MM/yyyy"/></td>
                                                        </tr>
                                                        
                                    				 <c:if test="${utente.Ruolo == 'MN'}"> 
                                                      <tr>  
                                                       <td><b>Numero Albo:</b></td>
                                                            <td>
                                                                ${scheda.numero_albo}
                                                            </td>
                                      					 </tr> 
                                                      </c:if>
                                                      	
                                                      <tr>  
                                                       <td colspan="2" ><b>Messaggio di Presentazione:</b></td>
                                                            
                                      					</tr>	
                                                      	<tr>
                                                            <td colspan="2" align="center">
                                                                        ${scheda.Presentazione}
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                              </c:if>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                          <tr>
                            <td align="center">
                              <br>
                        <table border="0">
                            <tr>
                                    <c:choose>
                                        <c:when test="${(utente.Stato == 'Attivo' || utente.Stato == 'senza kc') && utente.Ruolo != 'DS'}">
                                            <td>
                                                <form action="a_gestione_utente.jsp" method="post">
                                                   <input type="hidden" name="id_utente" value="${utente.ID}">
                                                   <input type="hidden" name="nuovo_stato" value="16">
                                                   <input type="submit" value="Sospendi Account" class="submit-btn" style="background-color:#e0a800;">
                                                </form>
                                            </td>
                                        </c:when>
                                      <c:when test="${utente.Stato == 'Sospeso' || utente.Stato == 'Attesa'}">
                                        <td>
                                                <form action="a_gestione_utente.jsp" method="post">
                                                   <input type="hidden" name="id_utente" value="${utente.ID}">
                                                   <input type="hidden" name="nuovo_stato" value="2">
                                                   <input type="submit" value="Attiva Account" class="submit-btn" >
                                                </form>
                                            </td>
                                       </c:when>
                                  </c:choose>
                                  <c:if test="${utente.Ruolo != 'DS' }">
                                  <td>
                                                <form action="a_gestione_utente.jsp" method="post"  onsubmit="return confirm('Vuoi eliminare definitivamente questo account?');">
                                                   <input type="hidden" name="id_utente" value="${utente.ID}">
                                                   <input type="hidden" name="nuovo_stato" value="17">
                                                   <input type="submit" value="Elimina Account" class="submit-btn" style="background-color:#8B0000;">
                                                </form>
                                            </td>
                              	  </c:if>                                                                                                               
                                  </tr>
                          </table>
                          	<br>
                        <p><b>${errmsg}</b></p>
                        <p><b>${msg}</b></p>
                            </td>
                          </tr>
                        <br>
                            <tr bgcolor="#e6efed">
                                <td align="center">
                                    <br>
                                    <a href="lista_utenti.jsp">
                                        <b> Torna alla lista degli utenti</b>
                                    </a>
                                    <br><br>
                                </td>
                            </tr>

                        </table>

                    </c:when>

                    <c:otherwise>

                      <span style="color:#b03a2e;" ><b>Attenzione: Utente non trovato.</b></span>                 
                      <br>
                      <a href="lista_utenti.jsp">
                        <b> Torna alla lista degli utenti </b> </a>          
                    </c:otherwise>
                </c:choose>

                <br><br>

            </td>
        </tr>

    </c:otherwise>

</c:choose>

<%@ include file="layout_bottom.jspf" %>
