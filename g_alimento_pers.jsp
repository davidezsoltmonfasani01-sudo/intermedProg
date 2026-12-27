<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:choose>
    <c:when test="${empty user || user.Ruolo != 'PZ'}">
        <jsp:forward page="login.jsp"/>
    </c:when>
    <c:otherwise>
        <c:if test="${not empty param.id_alimento}">
            <sql:query var="res_alimento">
                SELECT a.*
                FROM Alimenti a
                INNER JOIN Alimenti_Personalizzati ap ON a.id = ap.id_alimento
                WHERE a.id = ?
                AND a.personalizzato = 1
                AND ap.id_pz = ?
                <sql:param value="${param.id_alimento}"/>
                <sql:param value="${user.ID}"/>
            </sql:query>

            <c:if test="${empty res_alimento.rows}">
                <c:set var="errmsg" scope="request">Alimento personalizzato non trovato o non autorizzato.</c:set>
                    <jsp:forward page="dispatch_home.jsp"/>
                </c:if>
                <c:set var="alimento" value="${res_alimento.rows[0]}"/>

            </c:if>
            <c:set var="val_nome" value="${empty param.submitted ? alimento.alimento : param.alimento}" />
            <c:set var="val_energia" value="${empty param.submitted ? alimento.energia : param.energia}" />
            <c:set var="val_proteine" value="${empty param.submitted ? alimento.proteine : param.proteine}" />
            <c:set var="val_lipidi" value="${empty param.submitted ? alimento.lipidi : param.lipidi}" />
            <c:set var="val_glucidi" value="${empty param.submitted ? alimento.glucidi : param.glucidi}" />
            <c:set var="val_liquido" value="${empty param.submitted ? (alimento.liquido ? '1' : '0') : (param.liquido == '1' ? '1' : '0')}" />

            <c:set var="macro_carb" value="${val_glucidi}" />
            <c:set var="macro_grassi" value="${val_lipidi}" />
            <c:set var="macro_proteine" value="${val_proteine}" />
            <fmt:setLocale value="en_US" />

            <c:set var="p" value="${empty val_proteine ? 0 : val_proteine}" />
            <c:set var="g" value="${empty val_lipidi ? 0 : val_lipidi}" />
            <c:set var="c" value="${empty val_glucidi ? 0 : val_glucidi}" />

            <c:set var="raw_max_p" value="${100 - g - c < 0 ? 0 : 100 - g - c}" />
            <c:set var="raw_max_g" value="${100 - p - c < 0 ? 0 : 100 - p - c}" />
            <c:set var="raw_max_c" value="${100 - p - g < 0 ? 0 : 100 - p - g}" />

            <fmt:formatNumber value="${raw_max_p}" groupingUsed="false" maxFractionDigits="2" var="max_p" />
            <fmt:formatNumber value="${raw_max_g}" groupingUsed="false" maxFractionDigits="2" var="max_g" />
            <fmt:formatNumber value="${raw_max_c}" groupingUsed="false" maxFractionDigits="2" var="max_c" />




            <%@ include file="layout_top.jspf" %>
            <tr>
                <td align="center">

                    <h1>Compilazione Alimento Personalizzato</h1>
                    <br>
                    <form action="g_alimento_pers.jsp" method="GET">
                        <input type="hidden" name="submitted" value="true">
                        <input type="hidden" name="id_alimento" value="${param.id_alimento}">

                        <h3><input type="text" name="alimento" value="${val_nome}" placeholder="Nome Alimento" onchange="this.form.submit()"></h3>


                        <%@ include file="barra_macro.jspf" %>

                        <h5>Valori per 100 ${val_liquido ? 'ml' : 'g'}</h5>
                        <table class="header-table" style="width: 90%; max-width: 600px; margin: 0 auto 24px auto;">
                            <thead>
                                <tr>
                                    <th class="text-center">Energia (kcal)</th>
                                    <th class="text-center">Proteine (g)</th>
                                    <th class="text-center">Grassi (g)</th>
                                    <th class="text-center">Carboidrati (g)</th>
                                    <th class="text-center">Liquido</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td class="text-center">
                                        <input type="number" name="energia" class="input-tabella" step="0.01" min="0" placeholder="0.00" value="${val_energia}" onchange="this.form.submit()">
                                    </td>
                                    <td class="text-center">
                                        <input type="number" name="proteine" class="input-tabella" step="0.01" min="0" max="${max_p}" placeholder="0.00" value="${val_proteine}" onchange="this.form.submit()">
                                    </td>
                                    <td class="text-center">
                                        <input type="number" name="lipidi" class="input-tabella" step="0.01" min="0" max="${max_g}" placeholder="0.00" value="${val_lipidi}" onchange="this.form.submit()">
                                    </td>
                                    <td class="text-center">
                                        <input type="number" name="glucidi" class="input-tabella" step="0.01" min="0" max="${max_c}" placeholder="0.00" value="${val_glucidi}" onchange="this.form.submit()">
                                    </td>
                                    <td class="text-center">
                                        <label for="liquido"><small>(Si/No)</small></label>
                                        <input type="checkbox" id="liquido" name="liquido" value="1" ${val_liquido == '1' ? 'checked' : ''} onchange="this.form.submit()">
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </form>
                </td>
            </tr>
            <tr>
                <td colspan="4" class="text-center">
                    <form action="a_alimenti_pers.jsp" method="POST" style="display:inline-flex; align-items:center; gap:8px; flex-wrap:wrap; margin: 8px 0;">
                        <input type="hidden" name="action" value="${empty param.id_alimento ? 'new_alimento' : 'edit_alimento'}">
                        <input type="hidden" name="id_alimento" value="${param.id_alimento}">
                        <input type="hidden" name="alimento" value="${fn:escapeXml(val_nome)}">
                        <input type="hidden" name="energia" value="${val_energia}">
                        <input type="hidden" name="proteine" value="${val_proteine}">
                        <input type="hidden" name="lipidi" value="${val_lipidi}">
                        <input type="hidden" name="glucidi" value="${val_glucidi}">
                        <input type="hidden" name="liquido" value="${val_liquido}">
                        <input type="submit" class="submit-btn-small" value="Conferma">
                    </form>
                </td>
            </tr>
            <%@ include file="layout_bottom.jspf" %>
        </c:otherwise>
    </c:choose>
