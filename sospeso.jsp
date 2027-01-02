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
    <c:when test="${empty user || user.ID_stato != 16}">
        <jsp:forward page="dispatch_home.jsp"/>
    </c:when>

    <c:otherwise>
        <%@ include file="layout_top.jspf" %>

        <tr>
            <td align="center" bgcolor="#f1f5f4">
                <br><br>

                <table width="650" border="0" cellpadding="0" cellspacing="0" bgcolor="#ffffff">
                    <tr bgcolor="#d39e00">
                        <td align="center" style="padding: 20px;">
                            <h2 style="color: white; margin: 0;">Account Momentaneamente Sospeso</h2>
                            <p style="color: #f5d6d6; margin: 6px 0 0 0;">
                                L'accesso alle funzionalita' del portale e' temporaneamente limitato
                            </p>
                        </td>
                    </tr>

                    <tr>
                        <td style="padding: 25px;">
                            <p style="font-size: 16px; color: #2c3e50;">
                                Gentile <b><c:out value="${user.Nome} ${user.Cognome}"/></b>,
                            </p>

                            <p style="color: #34495e; line-height: 1.6;">
                                Ti informiamo che il tuo profilo (<b><c:out value="${user.Username}"/></b>) e' stato
                                momentaneamente sospeso dalla <b>Direzione Sanitaria</b>.
                            </p>

                            <fieldset style="border: 1px solid #d5e2df; background-color: #f8faf9; padding: 15px; margin: 20px 0;">
                                <legend><b><span style="color: #2e6f65;">Cosa comporta la sospensione</span></b></legend>
                                <ul style="color: #34495e; line-height: 1.6; margin: 8px 0;">
                                    <li>Non e' possibile prenotare nuove visite, compilare referti o gestire associazioni.</li>
                                    <li>I tuoi dati anagrafici e lo storico delle attivita' precedenti restano conservati in sicurezza.</li>
                                    <li>L'account potra' essere riattivato in qualsiasi momento dalla Direzione Sanitaria.</li>
                                </ul>
                            </fieldset>

                            <p style="color: #34495e; line-height: 1.6;">
                                Per ricevere chiarimenti o richiedere la riattivazione del profilo, contatta la
                                <b>Direzione Sanitaria</b> del Centro Dietologico.
                            </p>

                            <br>

                            
                        </td>
                    </tr>
                </table>

                <br><br>
            </td>
        </tr>

        <%@ include file="layout_bottom.jspf" %>
    </c:otherwise>
</c:choose>

  
  
  

  
