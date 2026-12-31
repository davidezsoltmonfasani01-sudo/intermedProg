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
        <c:set var="val_nome" value="${param.alimento}" />
        <c:set var="val_energia" value="${param.energia}" />
        <c:set var="val_proteine" value="${param.proteine}" />
        <c:set var="val_lipidi" value="${param.lipidi}" />
        <c:set var="val_glucidi" value="${param.glucidi}" />
        <c:set var="val_liquido" value="${param.liquido == '1' ? '1' : '0'}" />
        <c:set var="id_elimina" value="${param.id_elimina}" />

        <c:if test="${not empty param.id_da_sostituire}">
            <sql:query var="rset_check">
                SELECT a.*, COUNT(p.id_alimento) AS tot_porzioni
                FROM Alimenti_Personalizzati ap
                INNER JOIN Alimenti a ON a.id = ap.id_alimento
                LEFT JOIN Porzioni p ON p.ID_alimento = a.id
                WHERE ap.id_alimento = ?
                AND a.personalizzato = 1
                AND ap.ID_pz = ?
                GROUP BY a.id
                <sql:param value="${param.id_da_sostituire}" />
                <sql:param value="${user.ID}" />
            </sql:query>

            <c:choose>
                <c:when test="${empty rset_check.rows}">
                    <c:set var="errmsg" value="L'alimento non esiste, non Ã¨ personalizzato, oppure appartiene a un altro paziente." scope="request"/>
                    <jsp:forward page="v_scheda_alimento.jsp">
                        <jsp:param name="id_alimento" value="${param.id_da_sostituire}" />
                    </jsp:forward>
                </c:when>

                <c:otherwise>
                    <c:set var="alimento" value="${rset_check.rows[0]}"/>
                    <c:set var="val_nome" value="${alimento.alimento}" />
                    <c:set var="val_energia" value="${alimento.energia}" />
                    <c:set var="val_proteine" value="${alimento.proteine}" />
                    <c:set var="val_lipidi" value="${alimento.lipidi}" />
                    <c:set var="val_glucidi" value="${alimento.glucidi}" />
                    <c:set var="val_liquido" value="${alimento.liquido ? '1' : '0'}" />

                    <c:choose>
                        <c:when test="${alimento.tot_porzioni > 0}">
                            <c:set var="errmsg" value="L'alimento Ã¨ giÃ  usato nel diario e non puÃ² essere eliminato: puoi comunque crearne uno nuovo partendo da questi valori." scope="request"/>
                            <c:set var="id_elimina" value="" />
                        </c:when>
                        <c:otherwise>
                            <c:set var="id_elimina" value="${param.id_da_sostituire}" />
                        </c:otherwise>
                    </c:choose>
                </c:otherwise>
            </c:choose>
        </c:if>

        <c:set var="macro_carb" value="${val_glucidi}" />
        <c:set var="macro_grassi" value="${val_lipidi}" />
        <c:set var="macro_proteine" value="${val_proteine}" />
        <fmt:setLocale value="en_US" />

        <c:set var="p" value="${empty val_proteine ? 0.0 : val_proteine}" />
        <c:set var="g" value="${empty val_lipidi ? 0.0 : val_lipidi}" />
        <c:set var="c" value="${empty val_glucidi ? 0.0 : val_glucidi}" />

        <c:set var="raw_max_p" value="${100.0 - g - c < 0.0 ? 0.0 : 100.0 - g - c}" />
        <c:set var="raw_max_g" value="${100.0 - p - c < 0.0 ? 0.0 : 100.0 - p - c}" />
        <c:set var="raw_max_c" value="${100.0 - p - g < 0.0 ? 0.0 : 100.0 - p - g}" />


        <fmt:formatNumber value="${raw_max_p}" groupingUsed="false" maxFractionDigits="2" var="max_p" />
        <fmt:formatNumber value="${raw_max_g}" groupingUsed="false" maxFractionDigits="2" var="max_g" />
        <fmt:formatNumber value="${raw_max_c}" groupingUsed="false" maxFractionDigits="2" var="max_c" />

        <%@ include file="layout_top.jspf" %>
        <tr>
            <td align="center">
                <div class="scheda-wrapper">
                    <c:choose>
                        <c:when test="${not empty param.id_tipo_pasto && not empty param.id_pagina}">
                            <c:url var="backUrl" value="lista_alimenti_diario.jsp">
                                <c:param name="id_tipo_pasto" value="${param.id_tipo_pasto}"/>
                                <c:param name="id_pagina" value="${param.id_pagina}"/>
                            </c:url>
                        </c:when>
                        <c:otherwise>
                            <c:url var="backUrl" value="lista_alimenti.jsp"/>
                        </c:otherwise>
                    </c:choose>

                    <div class="page-header-wback">
                        <a href="${backUrl}">
                            <img class="img-btn" src="back.svg" title="Torna alla lista" alt="Indietro">
                        </a>
                        <h1>Nuovo Alimento Personalizzato</h1>
                        <span style="width: 24px;"></span>

                    </div>
                    <form action="g_alimento_pers.jsp" method="POST">
                        <input type="hidden" name="id_elimina" value="${id_elimina}">
                        <input type="hidden" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                        <input type="hidden" name="id_pagina" value="${param.id_pagina}">

                        <h3>
                            <input type="text" name="alimento" class="input-titolo" value="${fn:escapeXml(val_nome)}" placeholder="Nome Alimento" onchange="this.form.submit()">
                        </h3>


                        <%@ include file="barra_macro.jspf" %>

                        <h5>Valori per 100 ${val_liquido == '1' ? 'ml' : 'g'}</h5>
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
                                        <input type="number" name="energia" class="input-tabella" step="1" min="0" placeholder="0" value="${val_energia}" onchange="this.form.submit()">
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
                                        <input type="checkbox" id="liquido" name="liquido" value="1" ${val_liquido == '1' ? 'checked' : ''} onchange="this.form.submit()">
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </form>
                    <form action="a_alimenti_pers.jsp" method="POST" class="btn-group">
                        <input type="hidden" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                        <input type="hidden" name="id_pagina" value="${param.id_pagina}">
                        <input type="hidden" name="action" value="new_alimento">
                        <input type="hidden" name="id_elimina" value="${id_elimina}">
                        <input type="hidden" name="alimento" value="${val_nome}">
                        <input type="hidden" name="energia" value="${val_energia}">
                        <input type="hidden" name="proteine" value="${val_proteine}">
                        <input type="hidden" name="lipidi" value="${val_lipidi}">
                        <input type="hidden" name="glucidi" value="${val_glucidi}">
                        <input type="hidden" name="liquido" value="${val_liquido}">
                        <input type="submit" class="submit-btn" value="Conferma">
                    </form>
                </div>
            </td>
        </tr>
        <%@ include file="layout_bottom.jspf" %>
    </c:otherwise>
</c:choose>
