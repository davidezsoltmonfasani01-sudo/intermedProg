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
        <div class="scheda-wrapper" style="width: 90%; max-width: 480px; padding: 28px;">
            <div class="auth-header">
                <h2>Crea il tuo account</h2>
                <p>Inserisci le tue credenziali per registrarti</p>
            </div>

            <form action="a_registrazione_pz.jsp" method="post" style="margin: 0;">
                <%@ include file="registrazione.jspf" %>

                <c:if test="${not empty errmsg}">
                    <p class="rmsg" style="margin: 14px 0 0 0;"><b>${errmsg}</b></p>
                </c:if>
            </form>

            <p style="margin: 20px 0 6px 0; font-size: 14px;">
                Hai gia' un account? <a href="login.jsp"><b>Accedi</b></a>
            </p>
            <p style="margin: 0; font-size: 14px;">
                <a href="index.jsp">Torna alla Homepage</a>
            </p>
        </div>
    </td>
</tr>

<%@ include file="layout_bottom.jspf" %>
