<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>



<c:choose>

    <c:when test="${empty user || user.Ruolo != 'PZ'}">
        <c:set var="errmsg" value="Accesso negato" scope="request"/>
        <jsp:forward page="dispatch_home.jsp"/>
    </c:when>

    <c:otherwise>
        <c:if test="${empty param.id_tipo_pasto || empty param.id_pagina || empty param.id_alimento}">
            <c:set var="errmsg" value="Parametri mancanti per compilare la porzione" scope="request"/>
            <jsp:forward page="diario_pagina.jsp"/>
        </c:if>

        <sql:query var="info_pasto">
            SELECT Nome_pasto FROM Tipi_pasti WHERE ID_tipo_pasto = ?
            <sql:param value="${param.id_tipo_pasto}"/>
        </sql:query>


        <sql:query var="data_pagina">
            SELECT p.Data_pagina
            FROM Pagine_Diario p
            WHERE p.id_pagina = ?
            and p.ID_pz = ?
            <sql:param value="${param.id_pagina}"/>
            <sql:param value="${user.ID}"/>
        </sql:query>
        <c:if test="${empty data_pagina.rows}">
            <c:set var="errmsg" value="Parametri errati per compilare la porzione, pagina indicata inesistente o non di tuo possesso" scope="request"/>
            <jsp:forward page="diario_pagina.jsp"/>
        </c:if>
        <fmt:parseDate value="${data_pagina.rows[0].Data_pagina}" pattern="yyyy-MM-dd" var="page_date" />

        <sql:query var="check_alimento">
            SELECT a.*
            FROM Alimenti a
            LEFT JOIN Alimenti_Personalizzati ap ON a.id = ap.id_alimento
            WHERE a.id = ?
            AND (
            a.personalizzato = 0
            OR (a.personalizzato = 1 AND ap.ID_pz = ? AND ap.ID_stato = 19 AND ap.data_approvazione IS NOT NULL)
            )
            <sql:param value="${param.id_alimento}"/>
            <sql:param value="${user.ID}"/>
        </sql:query>

        <c:if test="${empty check_alimento.rows}">
            <c:set var="errmsg" value="Alimento non trovato o non utilizzabile." scope="request"/>
            <jsp:forward page="lista_alimenti_diario.jsp">
                <jsp:param name="id_tipo_pasto" value="${param.id_tipo_pasto}"/>
                <jsp:param name="id_pagina" value="${param.id_pagina}"/>
            </jsp:forward>
        </c:if>
        <c:set var="alimento" value="${check_alimento.rows[0]}"/>

        <c:set var="qta" value="${empty param.quantita ? 100 : param.quantita}" />


        <%@ include file="layout_top.jspf" %>
        <tr>
            <td align="center">
                <div class="scheda-wrapper">

                    <c:url var="backUrl" value="lista_alimenti_diario.jsp">
                        <c:param name="id_tipo_pasto" value="${param.id_tipo_pasto}"/>
                        <c:param name="id_pagina" value="${param.id_pagina}"/>
                    </c:url>

                    <div class="page-header-wback">
                        <a href="${backUrl}">
                            <img class="img-btn" src="back.svg" title="Torna alla lista" alt="Indietro">
                        </a>
                        <div>
                            <h1>Inserimento porzione</h1>
                            <h4>${info_pasto.rows[0].Nome_pasto} del <fmt:formatDate value="${page_date}" pattern="dd/MM/yyyy" /></h4>
                        </div>
                        <span style="width: 24px;"></span>
                    </div>

                    <h2>
                        ${fn:escapeXml(alimento.alimento)}
                        <c:if test="${alimento.personalizzato}">
                            <span class="badge-pers">Personalizzato</span>
                        </c:if>
                    </h2>


                    <%@ include file="alimento_info.jspf" %>

                    <form action="compilazione_porzione.jsp" method="GET" style="margin: 8px 0;">
                        <input type="hidden" id="id_tipo_pasto" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                        <input type="hidden" id="id_pagina" name="id_pagina" value="${param.id_pagina}">
                        <input type="hidden" id="id_alimento" name="id_alimento" value="${param.id_alimento}">
                        <label>
                            <strong>Quantita':</strong>
                            <input type="number" name="quantita" class="input-tabella" step="0.1" min="0" max="500000" value="${qta}" required onchange="this.form.submit()">
                            <strong>(${alimento.liquido ? 'ml' : 'g'})</strong>
                        </label>
                    </form>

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

                    <div class="btn-group">
                        <form action="a_diario_pagina.jsp" method="POST" style="margin: 0;">

                            <input type="hidden" id="action" name="action" value="insert_porzione">
                            <input type="hidden" id="id_tipo_pasto" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                            <input type="hidden" id="id_pagina" name="id_pagina" value="${param.id_pagina}">
                            <input type="hidden" id="id_alimento" name="id_alimento" value="${param.id_alimento}">
                            <input type="hidden" id="quantita" name="quantita" value="${qta}">
                            <input type="submit" class="submit-btn" value="Conferma">
                        </form>
                    </div>

                </div>
            </td>
        </tr>
        <%@ include file="layout_bottom.jspf" %>

    </c:otherwise>
</c:choose>
