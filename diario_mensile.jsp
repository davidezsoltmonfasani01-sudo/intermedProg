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

    <c:choose>
        <c:when test="${not empty param.ym && param.ym.length() == 7}">
            <c:set var="anno" value="${param.ym.substring(0, 4) + 0}" />
            <c:set var="mese" value="${param.ym.substring(5, 7) + 0}" />
        </c:when>
        <c:otherwise>
            <c:set var="anno" value="${oggiAnno}" />
            <c:set var="mese" value="${oggiMese}" />
        </c:otherwise>
    </c:choose>

    <%@ include file="diario_aderenza_n_mensile.jspf" %>

    <c:set var="mesePrec" value="${mese == 1 ? 12 : mese - 1}" />
    <c:set var="annoPrec" value="${mese == 1 ? anno - 1 : anno}" />
    <c:set var="meseSucc" value="${mese == 12 ? 1 : mese + 1}" />
    <c:set var="annoSucc" value="${mese == 12 ? anno + 1 : anno}" />

    <fmt:parseDate value="${annoPrec}-${mesePrec}-01" pattern="yyyy-M-dd" var="primoMesePrec"/>
    <fmt:formatDate value="${primoMesePrec}" pattern="MMMM" var="nomeMesePrec" />
    <fmt:formatDate value="${primoMesePrec}" pattern="yyyy-MM" var="ymPrec" />

    <fmt:parseDate value="${annoSucc}-${meseSucc}-01" pattern="yyyy-M-dd" var="primoMeseSucc"/>
    <fmt:formatDate value="${primoMeseSucc}" pattern="MMMM" var="nomeMeseSucc" />
    <fmt:formatDate value="${primoMeseSucc}" pattern="yyyy-MM" var="ymSucc" />

    <tr valign="top">
        <td align="center">

            <h1>
                Diario Alimentare di ${PZ.nome} ${PZ.cognome}
            </h1>



            <div class="cal-toolbar">
                <div class="cal-nav">
                    <a href="diario_mensile.jsp?ym=${ymPrec}${need_pz_id}" class="tab-btn">&laquo; ${nomeMesePrec}</a>
                    <h2>${date_mese}</h2>
                    <a href="diario_mensile.jsp?ym=${ymSucc}${need_pz_id}" class="tab-btn">${nomeMeseSucc} &raquo;</a>
                </div>

                <form action="diario_mensile.jsp" method="GET" class="cal-jump-form">
                    <input type="hidden" name="id_paziente" value="${PZ.id}">
                    <label for="selettore-mese">Vai a:</label>
                    <input type="month" id="selettore-mese" name="ym" value="${ymCorrente}" onchange="this.form.submit()">
                </form>

                <a href="diario_annuale.jsp?yyyy=${anno}${need_pz_id}" class="submit-btn-small">Vista Annuale ${anno}</a>
            </div>
            <c:set var="periodo" value="${date_mese}" />
            <c:set var="periodo_label" value="mese" />
            <%@ include file="diario_aderenza_n.jspf" %>
            <table class="tabella-calendario">
                <thead>
                    <tr>
                        <th>LUN</th>
                        <th>MAR</th>
                        <th>MER</th>
                        <th>GIO</th>
                        <th>VEN</th>
                        <th>SAB</th>
                        <th>DOM</th>
                    </tr>
                </thead>
                <tbody>
                    <c:set var="totCelle" value="${(giornoSettimana - 1) + ultimoDelMese}" />
                    <c:set var="numSettimane" value="${totCelle > 35 ? 6 : (totCelle > 28 ? 5 : 4)}" />

                    <c:forEach var="w" begin="0" end="${numSettimane - 1}">
                        <tr>
                            <c:forEach var="d" begin="1" end="7">
                                <c:set var="g" value="${(w * 7) + d - (giornoSettimana - 1)}" />
                                <fmt:formatNumber value="${g}" pattern="00" var="giornoFmt" />
                                <c:choose>
                                    <c:when test="${g < 1 || g > ultimoDelMese}">
                                        <td class="day-futuro"></td>
                                    </c:when>

                                    <c:otherwise>
                                        <c:set var="isFuturo" value="${(anno > oggiAnno) || (anno == oggiAnno && mese > oggiMese) || (anno == oggiAnno && mese == oggiMese && g > oggiGiorno)}" />
                                        <c:set var="isCompilabile" value="${g_completabili > 0 && g >= giornoStart && g <= giornoEnd}" />
                                        <c:set var="isOggi" value="${anno == oggiAnno && mese == oggiMese && g == oggiGiorno}" />

                                        <c:set var="pagTrovata" value="" />
                                        <c:if test="${isCompilabile}">
                                            <c:forEach var="pag" items="${pagine_mese.rows}">
                                                <fmt:formatDate value="${pag.Data_pagina}" pattern="d" var="gPag" />
                                                <c:if test="${gPag == g}">
                                                    <c:set var="pagTrovata" value="${pag}" />
                                                </c:if>
                                            </c:forEach>
                                        </c:if>

                                        <c:choose>
                                            <c:when test="${isFuturo || !isCompilabile}">
                                                <td class="day-futuro ${isOggi ? 'day-oggi' : ''}">
                                                    <div class="cal-day-header">
                                                        <span class="cal-day-num">${g}</span>
                                                    </div>
                                                </td>
                                            </c:when>

                                            <c:when test="${not empty pagTrovata && pagTrovata.ID_stato != 14}">
                                                <c:set var="targetKcal" value="${g >= giornoVisitaMese ? visita_nel_mese.rows[0].apporto_calorico : visita_pre_mese.rows[0].apporto_calorico}" />
                                                <c:set var="diff" value="${pagTrovata.kcal_giorno - targetKcal}" />
                                                <c:set var="absDiff" value="${diff < 0 ? -diff : diff}" />
                                                <c:set var="scostamento" value="${targetKcal > 0 ? (absDiff * 100 / targetKcal) : 0}" />
                                                <fmt:formatNumber value="${targetKcal > 0 ? (diff * 100 / targetKcal) : 0}" maxFractionDigits="0" var="deltaFmt" />

                                                <c:choose>
                                                    <c:when test="${scostamento <= 5}">
                                                        <c:set var="classeStato" value="day-verde" />
                                                        <c:set var="testoStato" value="In target" />
                                                    </c:when>
                                                    <c:when test="${scostamento <= 10}">
                                                        <c:set var="classeStato" value="day-giallo" />
                                                        <c:set var="testoStato" value="Discreto" />
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:set var="classeStato" value="day-rosso" />
                                                        <c:set var="testoStato" value="Fuori target" />
                                                    </c:otherwise>
                                                </c:choose>

                                                <td class="${classeStato} ${isOggi ? 'day-oggi' : ''}">
                                                    <a href="diario_pagina.jsp?page_date=${anno}-${meseFmt}-${giornoFmt}${need_pz_id}" class="cal-day-link">
                                                        <div class="cal-day-header">
                                                            <span class="cal-day-num">${g}</span>
                                                            <span class="cal-day-delta">${diff > 0 ? '+' : ''}${deltaFmt}%</span>
                                                        </div>
                                                        <div class="cal-day-status">${testoStato}</div>
                                                    </a>
                                                </td>

                                            </c:when>

                                            <c:when test="${not empty pagTrovata && pagTrovata.ID_stato == 14}">
                                                <td class="day-bozza ${isOggi ? 'day-oggi' : ''}">
                                                    <a href="diario_pagina.jsp?page_date=${anno}-${meseFmt}-${giornoFmt}${need_pz_id}" class="cal-day-link">
                                                        <div class="cal-day-header">
                                                            <span class="cal-day-num">${g}</span>
                                                        </div>
                                                        <div class="cal-day-status">In bozza</div>
                                                    </a>
                                                </td>
                                            </c:when>


                                            <c:otherwise>
                                                <td class="day-vuoto ${isOggi ? 'day-oggi' : ''}">

                                                    <a href="diario_pagina.jsp?page_date=${anno}-${meseFmt}-${giornoFmt}${need_pz_id}" class="cal-day-link">
                                                        <div class="cal-day-header">
                                                            <span class="cal-day-num">${g} ${isOggi ? '(Oggi)' : ''}</span>
                                                        </div>
                                                        <div class="cal-day-status">${isOggi ? 'In attesa' : 'Non compilato'}</div>
                                                    </a>
                                                </td>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>

        </td>
    </tr>
    <%@ include file="layout_bottom.jspf" %>