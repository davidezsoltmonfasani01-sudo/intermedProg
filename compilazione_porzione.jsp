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

        <c:set var="kcal_carb" value="${(empty alimento.glucidi ? 0 : alimento.glucidi) * 4}"/>
        <c:set var="kcal_grassi" value="${(empty alimento.lipidi ? 0 : alimento.lipidi) * 9}"/>
        <c:set var="kcal_proteine" value="${(empty alimento.proteine ? 0 : alimento.proteine) * 4}"/>
        <c:set var="kcal_tot_macro" value="${kcal_carb + kcal_grassi + kcal_proteine}"/>

        <fmt:setLocale value="en_US" />

        <c:choose>
            <c:when test="${kcal_tot_macro > 0}">
                <c:set var="per_carb" value="${kcal_carb * 100 / kcal_tot_macro}"/>
                <c:set var="per_grassi" value="${kcal_grassi * 100 / kcal_tot_macro}"/>
                <c:set var="per_proteine" value="${kcal_proteine * 100 / kcal_tot_macro}"/>
            </c:when>
            <c:otherwise>
                <c:set var="per_carb" value="0"/>
                <c:set var="per_grassi" value="0"/>
                <c:set var="per_proteine" value="0"/>
            </c:otherwise>
        </c:choose>

        <fmt:formatNumber value="${per_carb}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" var="carb_fmt" />
        <fmt:formatNumber value="${per_grassi}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" var="grassi_fmt" />
        <fmt:formatNumber value="${per_proteine}" groupingUsed="false" maxFractionDigits="1" minFractionDigits="1" var="proteine_fmt" />

        <c:set var="qta" value="${empty param.quantita ? 100 : param.quantita}" />

        <tr>
            <td align="center">

                <h1>Inserimento porzione</h1>
                <h4>${info_pasto.rows[0].Nome_pasto} del <fmt:formatDate value="${page_date}" pattern="dd/MM/yyyy" /></h4>


                <br>
                <h3>${alimento.alimento}</h3>

                <div style="width: 90%; max-width: 600px; margin: 12px auto 20px auto;">
                    <div class="legenda-pb">
                        <div class="legenda-pb-item txt-carb"><span class="dot bg-carb"></span> Carb. (${carb_fmt}%)</div>
                        <div class="legenda-pb-item txt-grassi"><span class="dot bg-grassi"></span> Grassi (${grassi_fmt}%)</div>
                        <div class="legenda-pb-item txt-proteine"><span class="dot bg-proteine"></span> Proteine (${proteine_fmt}%)</div>
                    </div>

                    <div class="progress-bar">
                        <c:if test="${kcal_tot_macro > 0}">
                            <c:if test="${per_carb > 0}">
                                <div class="bg-carb" style="width: ${carb_fmt}%;"></div>
                            </c:if>
                            <c:if test="${per_grassi > 0}">
                                <div class="bg-grassi" style="width: ${grassi_fmt}%;"></div>
                            </c:if>
                            <c:if test="${per_proteine > 0}">
                                <div class="bg-proteine" style="width: ${proteine_fmt}%;"></div>
                            </c:if>
                        </c:if>
                    </div>
                </div>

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
                        <tr>
                            <td colspan="4" class="text-center">
                                <form action="a_pagina_diario.jsp" method="POST" style="display:inline-flex; align-items:center; gap:8px; flex-wrap:wrap; margin: 8px 0;">
                                    <input type="hidden" id="action" name="action" value="insert_porzione">
                                    <input type="hidden" id="id_tipo_pasto" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                                    <input type="hidden" id="id_pagina" name="id_pagina" value="${param.id_pagina}">
                                    <input type="hidden" id="id_alimento" name="id_alimento" value="${param.id_alimento}">
                                    <input type="hidden" id="quantita" name="quantita" value="${qta}">
                                    <input type="submit" class="submit-btn-small" value="Conferma">
                                </form>
                            </td>
                        </tr>
                    </tbody>
                </table>

            </td>
        </tr>
        <%@ include file="layout_bottom.jspf" %>
    </c:otherwise>
</c:choose>
