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
    <c:when test="${empty param.id_paziente}">
        <jsp:forward page="lista_associazioni.jsp"/>
    </c:when>
  	
    

    <c:otherwise>
    <c:if test="${user.Ruolo == 'MN' }">
      <c:set var="ID_pz" value="${param.id_paziente}" />
        <%@ include file="check_mn.jspf" %>
    </c:if>  
      
    
	<%@ include file="layout_top.jspf" %>
        
        <sql:query var="rset_ass">
            SELECT ID_kc, Data_inizio
            FROM Associazioni_KC_PZ 
            WHERE ID_pz = ? AND ID_stato = 2 AND Data_fine is null
            <sql:param value="${param.id_paziente}"/>
          <c:if test="${user.Ruolo == 'KC'}">
                AND ID_kc = ? 
            	AND ID_associazione = ?
                <sql:param value="${user.ID}"/>
            	<sql:param value="${param.id_associazione}"/>
            </c:if>
        </sql:query>

        <sql:query var="rset_pz">
            SELECT ID, CF, Cognome, Nome, Data_Nascita
            FROM Utenti 
            WHERE ID = ?
            <sql:param value="${param.id_paziente}"/>
        </sql:query>
        
        <c:if test="${user.Ruolo == 'MN'}">
           <sql:query var="rset_kc">
            SELECT Cognome, Nome
            FROM Utenti 
            WHERE ID = ?
            <sql:param value="${rset_ass.rows[0].ID_kc}"/>
        </sql:query>
        </c:if>
        
        
        <tr>
            <td colspan="2" align="center" bgcolor="#f1f5f4">

                <br><br>

                <c:choose>

                    <c:when test="${rset_pz.rowCount == 1 && (rset_ass.rowCount == 1 || user.Ruolo == 'KC' ) }">
                        <c:set var="pz" value="${rset_pz.rows[0]}"/>
                        

                      <table width="650" border="0" cellpadding="0" cellspacing="0" bgcolor="#ffffff">

                        <tr bgcolor="#2e6f65">
                          <td class="back no-print" valign="top" style="padding-right: 16px; padding-top: 10px;">
                            <table width="100%" border="0" cellpadding="0" cellspacing="0">
                              <tr>
                                
                                <td width="25%" align="left" valign="middle">
                                  <c:choose>
                                    <c:when test="${user.Ruolo == 'KC'}">
                                      <a href="lista_pazienti.jsp" style="color: white; text-decoration: none; font-weight: bold; font-size: 16px;">
                                        <img class="img-btn" src="back.svg" title="Torna indietro" alt="indietro" style="filter: brightness(0) invert(1);">
                                      </a>
                                    </c:when>
                                    <c:when test="${user.Ruolo == 'MN' && not empty param.id_prenotazione}">
                                      <a href="dettaglio_prenotazione.jsp?id_prenotazione=${param.id_prenotazione}" style="color: white; text-decoration: none; font-weight: bold; font-size: 16px;">
                                        <img class="img-btn" src="back.svg" title="Torna indietro" alt="indietro" style="filter: brightness(0) invert(1);">
                                      </a>
                                    </c:when>
                                    <c:when test="${user.Ruolo == 'MN' && empty param.id_prenotazione}">
                                      <!-- questa riga la prendo direttamente dal controllo che il medico sia attivo ad inizio pagina -->
                                      <a href="dettaglio_prenotazione.jsp?id_prenotazione=${rset_prenotazioni_attive.rows[0].ID_prenotazione}" style="color: white; text-decoration: none; font-weight: bold; font-size: 16px;">
                                        <img class="img-btn" src="back.svg" title="Torna indietro" alt="indietro" style="filter: brightness(0) invert(1);">
                                      </a>
                                    </c:when>
                                  </c:choose>
                                </td>

                                
                                <td width="50%" align="center" valign="middle">
                                  <span style="color: white;"><h3 style="margin: 0;">Informazioni sul Paziente</h3></span>
                                </td>

                                
                                <td width="25%">&nbsp;</td>
                              </tr>
                            </table>
                          </td>
                        </tr>



                            
                            <tr>
                                <td>
                                    <table width="100%" border="0" cellpadding="15" cellspacing="0">
                                        <tr>
                                            <td>
                                                
                                                
                                                <fieldset id="bob">
                                                    <legend><b><span style="color:#2e6f65;">Scheda Anagrafica </span></b></legend>
                                                    <br>
                                                    <table width="100%" border="0" cellpadding="6" cellspacing="2">
                                                        <tr bgcolor="#f8faf9">
                                                            <td width="45%"><b>Codice Fiscale:</b></td>
                                                            <td><code>${pz.CF}</code></td>
                                                        </tr>
                                                        <tr>
                                                            <td><b>Nome e Cognome:</b></td>
                                                            <td>${pz.Nome} ${pz.Cognome}</td>
                                                        </tr>
                                                        <tr bgcolor="#f8faf9">
                                                            <td><b>Data di Nascita:</b></td>
                                                            <td><fmt:formatDate value="${pz.Data_Nascita}" pattern="dd/MM/yyyy" />
                                                            </td>
                                                        </tr>
                                                    <c:choose>
                                                      <c:when test="${rset_ass.rowCount == 1 }">
                                                      	<tr>
                                                            <td><b>Data Associazione:</b></td>
                                                          <td><fmt:parseDate value="${rset_ass.rows[0].Data_inizio}" pattern="yyyy-MM-dd HH:mm:ss.S" var="dataInizioParsed" />
                                                            <fmt:formatDate value="${dataInizioParsed}" pattern="dd/MM/yyyy" />
                                                          </td>
                                                        </tr>
                                                      <c:if test="${user.Ruolo == 'MN'}">  
                                                      <tr bgcolor="#f8faf9">
                                                            <td><b>Kitchen Coach Associato:</b></td>
                                                            <td>${rset_kc.rows[0].Nome} ${rset_kc.rows[0].Cognome} 
                                                            </td>
                                                      </tr> </c:if>
                                                    </table>
                                                </fieldset>

                                                <br>
                                              <div  style="text-align: center; width: 100%; margin-top: 15px;">
    <a href="diario_mensile.jsp?id_paziente=${pz.ID}" 
       style="display: inline-block; background-color: #2e6f65; color: white; padding: 10px 18px; text-decoration: none; border-radius: 4px; font-weight: bold; margin: 5px;">
        Diario Alimentare
    </a>
	<c:if test="${user.Ruolo == 'MN'}">
    <a href="lista_visite.jsp?id_pz=${pz.ID}&amp;id_prenotazione=${param.id_prenotazione}" 
       style="display: inline-block; background-color: #2e6f65; color: white; padding: 10px 18px; text-decoration: none; border-radius: 4px; font-weight: bold; margin: 5px;">
        Visite con Referti
    </a>
    </c:if>
    <c:if test="${user.Ruolo == 'KC'}">
    <a href="lista_visite.jsp?id_pz=${pz.ID}&amp;id_associazione=${param.id_associazione}" 
       style="display: inline-block; background-color: #2e6f65; color: white; padding: 10px 18px; text-decoration: none; border-radius: 4px; font-weight: bold; margin: 5px;">
        Visite con Referti
    </a>
    </c:if>
											</div>
                                        <br> <br>
      				<c:set var="ID_utente" value="${pz.ID}" />
      				<c:set var="fotoTarget" value="info_paziente.jsp" />
      				<c:set var="nomeParametroId" value="id_paziente" />
      				<c:set var="valoreId" value="${param.id_paziente}" />
      				<c:set var="fotoUtenteId" value="${pz.ID}" />
      				<c:if test="${not empty param.id_associazione}">
      					<c:set var="fotoParametroExtra" value="id_associazione" />
      					<c:set var="fotoValoreExtra" value="${param.id_associazione}" />
      				</c:if>
                    <c:if test="${not empty param.id_prenotazione}">
      					<c:set var="fotoParametroExtra_2" value="id_prenotazione" />
      					<c:set var="fotoValoreExtra_2" value="${param.id_prenotazione}" />
      				</c:if>                                 
      				<%@ include file="foto_dinamiche.jspf" %>
                                        </c:when>
                                        <c:when test="${rset_ass.rowCount == 0 && user.Ruolo == 'KC' }">
                                        <sql:query var="rset_ass_fine">
                                          SELECT ID_kc, Data_inizio, Data_fine, Motivazione
                                          FROM Associazioni_KC_PZ 
                                          WHERE ID_pz = ? 
                                            AND ID_kc = ? 
                                            AND ID_associazione = ?
                                            <sql:param value="${param.id_paziente}"/>
                                          	<sql:param value="${user.ID}"/>
                                            <sql:param value="${param.id_associazione}"/>
                                         
                                          </sql:query>         
                                          <tr>
                                            <td><b>Data Associazione:</b></td>
                                            <td><fmt:parseDate value="${rset_ass_fine.rows[0].Data_inizio}" pattern="yyyy-MM-dd HH:mm:ss.S" var="data2InizioParsed" />
                                              <fmt:formatDate value="${data2InizioParsed}" pattern="dd/MM/yyyy" />
                                            </td>
                                          </tr>   
                                          <tr bgcolor="#f8faf9">
                                            <td ><b>Data Termine Associazione:</b></td>
                                            <td><fmt:parseDate value="${rset_ass_fine.rows[0].Data_fine}" pattern="yyyy-MM-dd HH:mm:ss.S" var="dataFineParsed" />
                                              <fmt:formatDate value="${dataFineParsed}" pattern="dd/MM/yyyy" />
                                            </td>
                                          </tr>
                                          </table>
                                          </fieldset>
										  <fieldset>
                                                    <legend><b><span style="color:#8B0000;">Motivazione di Termine Associazione</span></b></legend>
                                                    <table width="100%" border="0" cellpadding="10" cellspacing="0">
                                                        <tr>
                                                            <td align="center">
                                                                ${rset_ass_fine.rows[0].Motivazione}
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                              
                                      </c:when>    
                                      </c:choose>          
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
					
                    </c:when>

                    <c:otherwise>
					
                      <span style="color:#b03a2e;" ><b>Attenzione: Paziente non trovato.</b></span>                 
                      <br>
                      <a href="lista_pazienti.jsp">
                        <b> Torna alla lista dei pazienti</b> </a>          
                    </c:otherwise>
                </c:choose>

                <br><br>

            </td>
        </tr>

    </c:otherwise>

</c:choose>

<%@ include file="layout_bottom.jspf" %>
