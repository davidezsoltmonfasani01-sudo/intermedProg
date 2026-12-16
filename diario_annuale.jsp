<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>
<%@ include file="layout_top.jspf" %>
<c:if test="${empty user}">
    <jsp:forward page="login.jsp"/>
</c:if>

<c:choose>
    <c:when test="${user.ruolo == 'PZ'}">
        <c:set var="PZ" value="${user}" />
    </c:when>
    <c:otherwise>
        <c:if test="${empty param.id_paziente}">
            <jsp:forward page="dispatch_home.jsp"/>
        </c:if>
        <sql:query var="paziente">
            SELECT U.ID, U.CF, U.Nome, U.Cognome, U.Data_nascita, U.Username, U.Ruolo, U.ID_stato, S.Stato
            FROM Utenti U
            INNER JOIN Stati S ON U.ID_stato = S.ID_stato
            WHERE UPPER(U.ID) = ?
            <sql:param value="${param.id_paziente}"/>
        </sql:query>
        <c:set var="PZ" value="${paziente.rows[0]}" />
    </c:otherwise>
</c:choose>
<c:set var="need_pz_id"><c:if test="${user.ruolo != 'PZ'}">&id_paziente=${PZ.id}</c:if></c:set>



    <fmt:formatDate value="${dateTime_oggi}" pattern="yyyy" var="oggiAnno" />
    <fmt:formatDate value="${dateTime_oggi}" pattern="M" var="oggiMese" />
    <fmt:formatDate value="${dateTime_oggi}" pattern="d" var="oggiGiorno" />

    <c:set var="oggiAnno" value="${oggiAnno + 0}" />

    <c:choose>
        <c:when test="${not empty param.yyyy && param.yyyy >= 1900}">
            <c:set var="anno" value="${param.yyyy + 0}" />
        </c:when>
        <c:when test="${not empty param.y && param.y >= 1900}">
            <c:set var="anno" value="${param.y + 0}" />
        </c:when>
        <c:otherwise>
            <c:set var="anno" value="${oggiAnno}" />
        </c:otherwise>
    </c:choose>
    <c:set var="annoPrec" value="${anno - 1}" />
    <c:set var="annoSucc" value="${anno + 1}" />

    <%-- Date limite dell'anno (1° Gennaio -> 31 Dicembre) --%>
    <fmt:parseDate value="${anno}-01-01" pattern="yyyy-MM-dd" var="primoDellAnno"/>
    <fmt:parseDate value="${anno}-12-31" pattern="yyyy-MM-dd" var="ultimoDellAnno"/>

    <%-- Giorno dell'anno di oggi (es. 1..365/366) e totale giorni dell'anno selezionato --%>
    <fmt:formatDate value="${dateTime_oggi}" pattern="D" var="oggiDoy" />
    <fmt:formatDate value="${ultimoDellAnno}" pattern="D" var="ultimoAnnoDoy" />
    <c:set var="oggiDoy" value="${oggiDoy + 0}" />
    <c:set var="ultimoAnnoDoy" value="${ultimoAnnoDoy + 0}" />

    <c:set var="g_completabili" value="0" />
    <c:set var="g_compilati" value="0" />
    <c:set var="g_inTarget" value="0" />
    <c:set var="g_leggermenteOffTarget" value="0" />
    <c:set var="g_OffTarget" value="0" />
    <c:set var="g_bozze" value="0" />

    <c:choose>
        <c:when test="${anno > oggiAnno}">
            <c:set var="g_completabili" value="0"/>
        </c:when>

        <c:otherwise>
            <%-- 1. Ultima visita fatta negli anni precedenti --%>
            <sql:query var="visita_pre_anno">
                SELECT v.*, pr.Data_visita
                FROM Visite v
                INNER JOIN Prenotazioni pr ON pr.ID_prenotazione = v.ID_prenotazione
                WHERE pr.ID_pz = ?
                AND v.id_stato = 8
                AND pr.Data_visita < ?
                ORDER BY pr.Data_visita DESC
                LIMIT 1
                <sql:param value="${PZ.id}" />
                <sql:dateParam value="${primoDellAnno}" type="date" />
            </sql:query>

            <%-- 2. Tutte le visite svolte nell'anno (anche più di una, ordinate cronologicamente) --%>
            <sql:query var="visite_nell_anno">
                SELECT v.*, pr.Data_visita
                FROM Visite v
                INNER JOIN Prenotazioni pr ON pr.ID_prenotazione = v.ID_prenotazione
                WHERE pr.ID_pz = ?
                AND v.id_stato = 8
                AND pr.Data_visita BETWEEN ? AND ?
                ORDER BY pr.Data_visita ASC
                <sql:param value="${PZ.id}" />
                <sql:dateParam value="${primoDellAnno}" type="date" />
                <sql:dateParam value="${ultimoDellAnno}" type="date" />
            </sql:query>

            <%-- 3. Tutte le pagine del diario compilate nell'anno --%>
            <sql:query var="pagine_anno">
                SELECT pd.ID_pagina,
                pd.Data_pagina,
                pd.ID_stato,
                CASE
                WHEN SUM(al.Energia * por.Quantita / 100) IS NULL THEN 0
                ELSE SUM(al.Energia * por.Quantita / 100)
                END AS kcal_giorno
                FROM Pagine_Diario pd
                LEFT JOIN Porzioni por ON por.ID_Pagina = pd.ID_pagina
                LEFT JOIN Alimenti al ON al.id = por.ID_alimento
                WHERE pd.ID_pz = ?
                AND pd.Data_pagina BETWEEN ? AND ?
                GROUP BY pd.ID_pagina, pd.Data_pagina, pd.ID_stato
                ORDER BY pd.Data_pagina ASC
                <sql:param value="${PZ.id}" />
                <sql:dateParam value="${primoDellAnno}" type="date" />
                <sql:dateParam value="${ultimoDellAnno}" type="date" />
            </sql:query>

            <c:if test="${visita_pre_anno.rowCount > 0 || visite_nell_anno.rowCount > 0}">

                <%-- Inizio periodo completabile nell'anno (in giorno dell'anno 1..366) --%>
                <c:choose>
                    <c:when test="${visita_pre_anno.rowCount > 0}">
                        <c:set var="doyStart" value="1" />
                    </c:when>
                    <c:otherwise>
                        <fmt:formatDate value="${visite_nell_anno.rows[0].Data_visita}" pattern="D" var="doyStart" />
                        <c:set var="doyStart" value="${doyStart + 0}" />
                    </c:otherwise>
                </c:choose>

                <%-- Fine periodo completabile nell'anno --%>
                <c:choose>
                    <c:when test="${anno == oggiAnno}">
                        <c:set var="doyEnd" value="${oggiDoy}" />
                    </c:when>
                    <c:otherwise>
                        <c:set var="doyEnd" value="${ultimoAnnoDoy}" />
                    </c:otherwise>
                </c:choose>

                <c:if test="${doyStart <= doyEnd}">
                    <c:set var="g_completabili" value="${doyEnd - doyStart + 1}" />

                    <c:forEach var="pag" items="${pagine_anno.rows}">
                        <fmt:formatDate value="${pag.Data_pagina}" pattern="D" var="doyPag" />
                        <c:set var="doyPag" value="${doyPag + 0}" />

                        <c:if test="${doyPag >= doyStart && doyPag <= doyEnd}">
                            <c:choose>
                                <c:when test="${pag.ID_stato != 14}">
                                    <c:set var="g_compilati" value="${g_compilati + 1}" />

                                    <%-- Trova il target calorico valido in quella data (partendo dall'ultima visita pre-anno e aggiornandolo ad ogni visita dell'anno <= data pagina) --%>
                                    <c:set var="targetKcal" value="${visita_pre_anno.rowCount > 0 ? visita_pre_anno.rows[0].apporto_calorico : 0}" />
                                    <c:forEach var="vis" items="${visite_nell_anno.rows}">
                                        <fmt:formatDate value="${vis.Data_visita}" pattern="D" var="doyVis" />
                                        <c:set var="doyVis" value="${doyVis + 0}" />
                                        <c:if test="${doyPag >= doyVis}">
                                            <c:set var="targetKcal" value="${vis.apporto_calorico}" />
                                        </c:if>
                                    </c:forEach>

                                    <c:if test="${targetKcal > 0}">
                                        <c:set var="diff" value="${pag.kcal_giorno - targetKcal}" />
                                        <c:set var="absDiff" value="${diff < 0 ? -diff : diff}" />
                                        <c:set var="scostamento" value="${absDiff * 100 / targetKcal}" />

                                        <c:choose>
                                            <c:when test="${scostamento <= 5}">
                                                <c:set var="g_inTarget" value="${g_inTarget + 1}" />
                                            </c:when>
                                            <c:when test="${scostamento <= 10}">
                                                <c:set var="g_leggermenteOffTarget" value="${g_leggermenteOffTarget + 1}" />
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="g_OffTarget" value="${g_OffTarget + 1}" />
                                            </c:otherwise>
                                        </c:choose>
                                    </c:if>
                                </c:when>

                                <c:otherwise>
                                    <c:set var="g_bozze" value="${g_bozze + 1}" />
                                </c:otherwise>
                            </c:choose>
                        </c:if>
                    </c:forEach>
                </c:if>

            </c:if>
        </c:otherwise>
    </c:choose>

    <fmt:formatNumber value="${g_completabili > 0 ? (100 * g_compilati / g_completabili) : 0}" maxFractionDigits="0" var="percCompletamento" />





    <tr valign="top">
        <td align="center">

            <h1>
                Diario Alimentare di ${PZ.nome} ${PZ.cognome}
            </h1>
            <div class="cal-toolbar">
                <div class="cal-nav">
                    <a href="diario_annuale.jsp?yyyy=${annoPrec}${need_pz_id}" class="tab-btn">&laquo; ${annoPrec}</a>
                    <h2>Anno ${anno}</h2>
                    <c:choose>
                        <c:when test="${annoSucc <= oggiAnno}">
                            <a href="diario_annuale.jsp?yyyy=${annoSucc}${need_pz_id}" class="tab-btn">${annoSucc} &raquo;</a>
                        </c:when>
                        <c:otherwise>
                            <span class="tab-btn" style="opacity: 0.4; pointer-events: none;">${annoSucc} &raquo;</span>
                        </c:otherwise>
                    </c:choose>
                </div>

                <form action="diario_annuale.jsp" method="GET" class="cal-jump-form">
                    <c:if test="${user.ruolo != 'PZ'}">
                        <input type="hidden" name="id_paziente" value="${PZ.id}">
                    </c:if>
                    <label for="selettore-anno">Vai a:</label>
                    <input type="number" id="selettore-anno" name="yyyy" value="${anno}" min="2000" max="${oggiAnno}" style="width: 80px;" onchange="this.form.submit()">
                </form>

                <a href="diario_mensile.jsp?ym=${anno == oggiAnno ? oggiYm : anno += '-01'}${need_pz_id}" class="submit-btn-small">Vista Mensile (mese attuale)</a>
            </div>
            <c:set var="periodo" value="${anno}" />
            <c:set var="periodo_label" value="anno" />
            <%@ include file="diario_aderenza_n.jspf" %>

        </td>
    </tr>
    <%@ include file="layout_bottom.jspf" %>