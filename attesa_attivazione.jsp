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
   
    <c:when test="${empty user || user.Ruolo != 'PZ' || user.ID_stato != 1}">
        <jsp:forward page="dispatch_home.jsp"/>
    </c:when>

    <c:otherwise>
        <%@ include file="layout_top.jspf" %>

        <tr>
            <td align="center" bgcolor="#f1f5f4">
                <br><br>

                <table width="650" border="0" cellpadding="0" cellspacing="0" bgcolor="#ffffff">
                    <tr bgcolor="#2e6f65">
                        <td align="center" style="padding: 20px;">
                            <h2 style="color: white; margin: 0;">Account in Attesa di Attivazione</h2>
                            <p style="color: #d1e5e1; margin: 6px 0 0 0;">
                                La tua richiesta di registrazione e' stata ricevuta
                            </p>
                        </td>
                    </tr>

                    <tr>
                        <td style="padding: 25px;">
                            <p style="font-size: 16px; color: #2c3e50;">
                                Benvenuto/a <b><c:out value="${user.Nome} ${user.Cognome}"/></b>,
                            </p>

                            <p style="color: #34495e; line-height: 1.6;">
                                La tua registrazione con username <b><c:out value="${user.Username}"/></b> e' stata presa in carico
                                ed e' attualmente in fase di verifica da parte della <b>Direzione Sanitaria</b>.
                            </p>

                            <fieldset style="border: 1px solid #d5e2df; background-color: #f8faf9; padding: 15px; margin: 20px 0;">
                                <legend><b><span style="color: #2e6f65;">Prossimi passaggi</span></b></legend>
                                <ul style="color: #34495e; line-height: 1.6; margin: 8px 0;">
                                    <li>Un operatore della Direzione Sanitaria verifichera' i tuoi dati anagrafici.</li>
                                    <li>Non appena l'account verra' attivato, potrai scegliere il tuo <b>Kitchen Coach</b> e prenotare visite con i <b>Medici Nutrizionisti</b>.</li>
                                    <li>Riprova ad accedere piu' tardi per verificare lo stato della tua attivazione.</li>
                                </ul>
                            </fieldset>

                            
                        </td>
                    </tr>
                </table>

                <br><br>
            </td>
        </tr>

        <%@ include file="layout_bottom.jspf" %>
    </c:otherwise>
</c:choose>

  