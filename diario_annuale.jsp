<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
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
<fmt:formatDate value="${dateTime_oggi}" pattern="yyyy-MM" var="oggiYm" />
<c:set var="oggiAnno" value="${oggiAnno + 0}" />
<c:set var="oggiMese" value="${oggiMese + 0}" />
<c:set var="oggiGiorno" value="${oggiGiorno + 0}" />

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

<c:set var="tot_completabili" value="0" />
<c:set var="tot_compilati" value="0" />
<c:set var="tot_inTarget" value="0" />
<c:set var="tot_leggermenteOffTarget" value="0" />
<c:set var="tot_OffTarget" value="0" />
<c:set var="tot_bozze" value="0" />

<c:set var="cardsHtml">
    <c:forEach var="mese" begin="1" end="12">
        <c:if test="${mese % 4 == 1}">
            <tr>
        </c:if>

        <%@ include file="diario_aderenza_n_mensile.jspf" %>

        <c:set var="tot_completabili" value="${tot_completabili + g_completabili}" />
        <c:set var="tot_compilati" value="${tot_compilati + g_compilati}" />
        <c:set var="tot_inTarget" value="${tot_inTarget + g_inTarget}" />
        <c:set var="tot_leggermenteOffTarget" value="${tot_leggermenteOffTarget + g_leggermenteOffTarget}" />
        <c:set var="tot_OffTarget" value="${tot_OffTarget + g_OffTarget}" />
        <c:set var="tot_bozze" value="${tot_bozze + g_bozze}" />

        <fmt:formatDate value="${primoDelMese}" pattern="MMMM" var="nomeMeseCard" />
        <c:set var="isMeseFuturo" value="${(anno > oggiAnno) || (anno == oggiAnno && mese > oggiMese)}" />
        <c:set var="isMeseCorrente" value="${anno == oggiAnno && mese == oggiMese}" />
        <c:set var="g_nonCompilati" value="${g_completabili - g_compilati}" />

        <c:choose>
            <c:when test="${g_completabili > 0}">
                <fmt:formatNumber value="${100 * g_inTarget / g_completabili}" maxFractionDigits="1" pattern="0.#" var="percV" />
                <fmt:formatNumber value="${100 * (g_inTarget + g_leggermenteOffTarget) / g_completabili}" maxFractionDigits="1" pattern="0.#" var="percG" />
                <fmt:formatNumber value="${100 * (g_inTarget + g_leggermenteOffTarget + g_OffTarget) / g_completabili}" maxFractionDigits="1" pattern="0.#" var="percR" />
                <c:set var="percV" value="${fn:replace(percV, ',', '.')}" />
                <c:set var="percG" value="${fn:replace(percG, ',', '.')}" />
                <c:set var="percR" value="${fn:replace(percR, ',', '.')}" />
            </c:when>
            <c:otherwise>
                <c:set var="percV" value="0" />
                <c:set var="percG" value="0" />
                <c:set var="percR" value="0" />
            </c:otherwise>
        </c:choose>

        <td style="padding: 0; border: none; background: transparent;">
            <a href="diario_mensile.jsp?ym=${ymCorrente}${need_pz_id}" class="card month-card ${isMeseFuturo || g_completabili == 0 ? 'futuro' : ''}">
                <h3 style="text-transform: capitalize;">
                    ${nomeMeseCard} ${isMeseCorrente ? '(In corso)' : ''}
                </h3>

                <div class="donut-chart" style="--v: ${percV}%; --g: ${percG}%; --r: ${percR}%;">
                    <div class="donut-hole">
                        <span class="donut-perc">
                            <c:choose>
                                <c:when test="${g_completabili > 0}">${percCompletamento}%</c:when>
                                <c:otherwise>--</c:otherwise>
                            </c:choose>
                        </span>
                        <span class="donut-sub">
                            <c:choose>
                                <c:when test="${isMeseFuturo}">Futuro</c:when>
                                <c:when test="${g_completabili == 0}">N/D</c:when>
                                <c:when test="${isMeseCorrente}">Su ${g_completabili} gg</c:when>
                                <c:otherwise>Compilato</c:otherwise>
                            </c:choose>
                        </span>
                    </div>
                </div>

                <c:choose>
                    <c:when test="${g_completabili > 0}">
                        <div class="month-breakdown">
                            <span><span class="dot bg-sat-verde"></span> ${g_inTarget}</span>
                            <span><span class="dot bg-sat-giallo"></span> ${g_leggermenteOffTarget}</span>
                            <span><span class="dot bg-sat-rosso"></span> ${g_OffTarget}</span>
                            <span><span class="dot bg-sat-vuoto"></span> ${g_nonCompilati}</span>
                        </div>
                        <div class="month-footer-note">
                            ${g_compilati} / ${g_completabili} giorni ${isMeseCorrente ? 'trascorsi' : 'compilabili'}
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="month-breakdown">
                            <span>Nessun giorno compilabile</span>
                        </div>
                        <div class="month-footer-note">
                            ${isMeseFuturo ? 'In attesa' : 'Nessuna visita attiva'}
                        </div>
                    </c:otherwise>
                </c:choose>
            </a>
        </td>

        <c:if test="${mese % 4 == 0}">
            </tr>
        </c:if>
    </c:forEach>
</c:set>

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

            <c:set var="ymTarget"><c:choose><c:when test="${anno == oggiAnno}">${oggiYm}</c:when><c:otherwise>${anno}-01</c:otherwise></c:choose></c:set>
            <a href="diario_mensile.jsp?ym=${ymTarget}${need_pz_id}" class="submit-btn-small">Vista Mensile</a>
        </div>

        <c:set var="g_completabili" value="${tot_completabili}" />
        <c:set var="g_compilati" value="${tot_compilati}" />
        <c:set var="g_inTarget" value="${tot_inTarget}" />
        <c:set var="g_leggermenteOffTarget" value="${tot_leggermenteOffTarget}" />
        <c:set var="g_OffTarget" value="${tot_OffTarget}" />
        <c:set var="g_bozze" value="${tot_bozze}" />
        <fmt:formatNumber value="${g_completabili > 0 ? (100 * g_compilati / g_completabili) : 0}" maxFractionDigits="0" var="percCompletamento" />

        <c:set var="periodo" value="Anno ${anno}" />
        <c:set var="periodo_label" value="anno" />
        <%@ include file="diario_aderenza_n.jspf" %>

        <table class="tabella-calendario">
            <tbody>
                ${cardsHtml}
            </tbody>
        </table>

    </td>
</tr>
<%@ include file="layout_bottom.jspf" %>
