<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:if test="${empty user || (user.Ruolo != 'MN' && user.Ruolo != 'KC') || user.ID_stato != 2}">
  <c:set var="errmsg" value="Accesso negato: non hai i permessi per accedere alla risorsa" scope="request"/>
   		<jsp:forward page="dispatch_home.jsp"/>
</c:if>  

<sql:query var="modifica_scheda">
            SELECT numero_albo, Presentazione, data_certificazione
            FROM  Schede_Professionali
            WHERE Schede_Professionali.ID_utente = ?
            <sql:param value="${user.ID}"/>
        </sql:query>
 <c:set var="scheda" value="${modifica_scheda.rows[0]}" /> 
<%@ include file="layout_top.jspf" %>


    <tr>
        <td align="center" bgcolor="#f1f5f4">
            <br><br>
            <form action="a_compilazione_scheda_professionale.jsp" method="post">
                <table width="650" border="0" cellpadding="0" cellspacing="0" bgcolor="#ffffff">
                    <tr>
                        <td align="center" bgcolor="#2e6f65">
                            <table width="100%" border="0" cellpadding="16" cellspacing="0">
                                <tr>
                                    <td align="center">
                                        <span style="color: white;" ><h2>Scheda Professionale</h2></span>
                                        <span style="color:#d1e5e1;"><p>Inserisci le tue informazioni professionali</p></span>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td align="center">
                            <table width="70%" border="0" cellpadding="12" cellspacing="0">
                                <tr>

                                    <td>
                                        <b>Data Conseguimento Certificazione</b>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <input type="date" id="data_certificazione"
                                            name="data_certificazione" required value="${scheda.data_certificazione}">
                                    </td>
                                </tr>
                                <c:if test="${user.Ruolo == 'MN' }">
                              	<tr>
                                    <td>
                                        <b>Numero Albo</b>
                                    </td>
                                </tr>
                              
                                <tr>
                                    <td>
                                        <input type="text" id="numero_albo" name="numero_albo"
                                            size="30" required value="${scheda.numero_albo}">
                                    </td>
                                </tr>
                                </c:if>
                                <tr>
                                    <td>
                                        <b>Messaggio Di Presentazione</b>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <textarea id="messaggio_presentazione"
                                            name="messaggio_presentazione" rows="7" cols="60"
                                                  required >${scheda.Presentazione}</textarea>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center">
                                    <c:choose> 
                                      <c:when test="${empty scheda}">
                                      	<input type="submit" value="Salva Scheda Professionale"
                                            class="submit-btn">
                                      </c:when>
                                      <c:otherwise>
                                        <input type="submit" value="Modifica Scheda Professionale"
                                            class="submit-btn">
                                      </c:otherwise> </c:choose>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </form>
            <br><br>
        </td>
    </tr>

<%@ include file="layout_bottom.jspf" %>
