<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<%@ include file="layout_top.jspf" %>

<c:choose>

    <c:when test="${empty user || user.Ruolo != 'PZ'}">
        <jsp:forward page="login.jsp"/>
    </c:when>

    <c:otherwise>
        <c:if test="${empty param.id_tipo_pasto || empty param.id_pagina || empty param.id_alimento}">
            <jsp:forward page="pagina_diario.jsp"/>
        </c:if>

        <sql:query var="info_pasto">
            SELECT Nome_pasto FROM Tipi_pasti WHERE ID_tipo_pasto = ?
            <sql:param value="${param.id_tipo_pasto}"/>
        </sql:query>


        <sql:query var="data_pagina">
            SELECT p.Data_pagina
            FROM Pagine_Diario p
            WHERE p.id_pagina = ?
            <sql:param value="${param.id_pagina}"/>
        </sql:query>
        <fmt:parseDate value="${data_pagina.rows[0].Data_pagina}" pattern="yyyy-MM-dd" var="page_date" />

        <sql:query var="alimento">
            SELECT *
            FROM Alimenti
            WHERE id = ?
            <sql:param value="${param.id_alimento}"/>
        </sql:query>
        <c:set var="alimento" value="${alimento.rows[0]}"/>


        <c:set var="qta" value="${empty param.quantita ? 100 : param.quantita}" />
        <c:set var="macro_carb" value="${alimento.glucidi}" />
        <c:set var="macro_grassi" value="${alimento.lipidi}" />
        <c:set var="macro_proteine" value="${alimento.proteine}" />

        <tr>
            <td align="center">

                <h1>Inserimento porzione</h1>
                <h4>${info_pasto.rows[0].Nome_pasto} del <fmt:formatDate value="${page_date}" pattern="dd/MM/yyyy" /></h4>


                <br>
                <h3>${alimento.alimento}</h3>


                <%@ include file="barra_macro.jspf" %>

                <h5>Valori per 100 ${alimento.liquido ? 'ml' : 'g'}</h5>
                <table class="header-table" style="width: 90%; max-width: 600px; margin: 0 auto 24px auto;">
                    <thead>
                        <tr>
                            <th class="text-center">Energia (kcal)</th>
                            <th class="text-center">Proteine (g)</th>
                            <th class="text-center">Grassi (g)</th>
                            <th class="text-center">Carb. (g)</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td class="text-center">
                                <fmt:formatNumber value="${alimento.energia}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" />
                            </td>
                            <td class="text-center">
                                <fmt:formatNumber value="${alimento.proteine}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" />
                            </td>
                            <td class="text-center">
                                <fmt:formatNumber value="${alimento.lipidi}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" />
                            </td>
                            <td class="text-center">
                                <fmt:formatNumber value="${alimento.glucidi}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" />
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" class="text-center">
                                <form action="compilazione_porzione.jsp" method="GET" style="margin: 8px 0;">
                                    <input type="hidden" id="id_tipo_pasto" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                                    <input type="hidden" id="id_pagina" name="id_pagina" value="${param.id_pagina}">
                                    <input type="hidden" id="id_alimento" name="id_alimento" value="${param.id_alimento}">
                                    <label>
                                        <strong>Quantita'(${alimento.liquido ? 'ml' : 'g'}):</strong>
                                        <input type="number" name="quantita" step="0.1" min="0" max="500000" value="${qta}" required onchange="this.form.submit()">
                                    </label>
                                    <a href="compilazione_porzione.jsp?pasto=${param.pasto}&id_pagina=${param.id_pagina}&id_alimento=${param.id_alimento}" class="tab-btn">Reset</a>
                                </form>
                            </td>
                        </tr>
                    </tbody>
                </table>

                <h5>Valori per <fmt:formatNumber value="${qta}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" /> ${alimento.liquido ? 'ml' : 'g'}</h5>
                <table class="header-table" style="width: 90%; max-width: 600px; margin: 0 auto 24px auto;">
                    <thead>
                        <tr>
                            <th class="text-center">Energia (kcal)</th>
                            <th class="text-center">Proteine (g)</th>
                            <th class="text-center">Grassi (g)</th>
                            <th class="text-center">Carb. (g)</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td class="text-center">
                                <fmt:formatNumber value="${alimento.energia * qta / 100}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" />
                            </td>
                            <td class="text-center">
                                <fmt:formatNumber value="${alimento.proteine * qta / 100}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" />
                            </td>
                            <td class="text-center">
                                <fmt:formatNumber value="${alimento.lipidi * qta / 100}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" />
                            </td>
                            <td class="text-center">
                                <fmt:formatNumber value="${alimento.glucidi * qta / 100}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" />
                            </td>
                        </tr>
                    </tbody>
                </table>
                
                <form action="a_diario_pagina.jsp" method="POST" style="display:inline-flex; align-items:center; gap:8px; flex-wrap:wrap; margin: 8px 0;">
                    <input type="hidden" id="action" name="action" value="insert_porzione">
                    <input type="hidden" id="id_tipo_pasto" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                    <input type="hidden" id="id_pagina" name="id_pagina" value="${param.id_pagina}">
                    <input type="hidden" id="id_alimento" name="id_alimento" value="${param.id_alimento}">
                    <input type="hidden" id="quantita" name="quantita" value="${qta}">
                    <input type="submit" class="submit-btn-small" value="Conferma">
                </form>


            </td>
        </tr>
        <%@ include file="layout_bottom.jspf" %>
    </c:otherwise>
</c:choose>
