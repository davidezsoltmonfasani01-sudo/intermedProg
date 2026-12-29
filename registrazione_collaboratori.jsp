<%@ page session="true" 
language="java" 
contentType="text/html; charset=UTF-8" 
import="java.sql.*" %> 
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:if test="${user.Ruolo != 'DS'}">
    <jsp:forward page="index.jsp"/>
</c:if>

<%@ include file="layout_top.jspf" %>

<tr>
    <td align="center" bgcolor="#f1f5f4">
        <div class="scheda-wrapper" style="width: 90%; max-width: 480px; padding: 28px;">
            <div class="auth-header">
                <h2>Crea l'account del collaboratore</h2>
                <p>Inserisci le credenziali del collaboratore per registrarlo</p>
            </div>

            <form action="a_registrazione_collaboratori.jsp" method="post" style="margin: 0;">
                <label for="ruolo" class="auth-label">Ruolo</label>
                <select id="ruolo" name="ruolo" class="auth-input" required>
                    <option value="" selected disabled hidden>Seleziona un ruolo</option>
                    <option value="KC">Kitchen Coach</option>
                    <option value="MN">Medico Nutrizionista</option>
                </select>

                <%@ include file="registrazione.jspf" %>

                <c:if test="${not empty errmsg}">
                    <p class="rmsg" style="margin: 14px 0 0 0;"><b>${errmsg}</b></p>
                </c:if>
            </form>
        </div>
    </td>
</tr>

<%@ include file="layout_bottom.jspf" %>
