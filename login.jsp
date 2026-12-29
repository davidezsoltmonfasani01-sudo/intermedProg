<%@ page session="true" 
language="java" 
contentType="text/html; charset=UTF-8" 
import="java.sql.*" %> 
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags"      prefix="upload" %>
<%@ include file="layout_top.jspf" %>

<tr>
    <td align="center" bgcolor="#f1f5f4">
        <div class="scheda-wrapper" style="width: 90%; max-width: 440px; padding: 28px;">
            <div class="auth-header">
                <h2>Inserisci le tue credenziali</h2>
            </div>

            <form action="a_login.jsp" method="post" style="margin: 0;">
                <label for="form_usernam" class="auth-label">Username</label>
                <input type="text" id="form_usernam" name="form_username" class="auth-input" maxlength="16" required>

                <label for="form_password" class="auth-label">Password</label>
                <input type="password" id="form_password" name="form_password" class="auth-input" required>

                <input type="submit" value="Invia" class="submit-btn" style="width: 100%; margin-top: 6px;">

                <c:if test="${not empty errmsg}">
                    <p class="rmsg" style="margin: 14px 0 0 0;"><b>${errmsg}</b></p>
                </c:if>
            </form>

            <p style="margin: 20px 0 0 0; font-size: 14px;">
                Non hai un account? <a href="registrazione_pz.jsp"><b>Registrati</b></a>
            </p>
        </div>
    </td>
</tr>

<%@ include file="layout_bottom.jspf" %>
