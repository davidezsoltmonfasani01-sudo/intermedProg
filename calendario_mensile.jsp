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
    <c:when  test="${user.ruolo == 'PZ'}">
        <c:set var="PZ" value="${user}" />
        <%@ include file="pagina_diario_contenuto.jspf" %>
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

<c:choose>
    <c:when test="${not empty param.yyyy && not empty param.m}">
        <c:set var="anno" value="${param.yyyy}" />
        <c:set var="mese" value="${param.m}" />
    </c:when>
    <c:otherwise>
        <fmt:formatDate value="${dateTime_oggi}" pattern="yyyy" var="anno" />
        <fmt:formatDate value="${dateTime_oggi}" pattern="M" var="mese" />
    </c:otherwise>
</c:choose>

<fmt:parseDate value="${anno}-${mese}-01 12:00:00" pattern="yyyy-M-dd" var="primoDelMese"/>
<fmt:formatDate value="${primoDelMese}" pattern="u" var="giornoSettimana" />
<fmt:formatDate value="${primoDelMese}" pattern="MMMM yyyy" var="date_mese" />

<c:set var="mesePrec" value="${mese == 1 ? 12 : mese - 1}" />
<c:set var="annoPrec" value="${mese == 1 ? anno - 1 : anno}" />
<c:set var="meseSucc" value="${mese == 12 ? 1 : mese + 1}" />
<c:set var="annoSucc" value="${mese == 12 ? anno + 1 : anno}" />

<c:choose>
    <c:when test="${mese == 11 || mese == 4 || mese == 6 || mese == 9}">
        <c:set var="ultimoGiorno" value="30" />
    </c:when>
    <c:when test="${mese == 2}">
        <c:set var="bisestile" value="${(anno % 4 == 0 && anno % 100 != 0) || (anno % 400 == 0)}" />
        <c:set var="ultimoGiorno" value="${bisestile ? 29 : 28}" />
    </c:when>
    <c:otherwise>
        <c:set var="ultimoGiorno" value="31" />
    </c:otherwise>
</c:choose>

<tr valign="top">
    <td align="center">
        <h1>
            Diario Alimentare di ${PZ.nome} ${PZ.cognome} del: ${date_mese}
        </h1>
        <div class="month-summary-box">
            <div class="summary-top-row">
                <strong>Aderenza Nutrizionale - ${date_mese}</strong>
                <span class="summary-total-badge">Completamento: ${pcompl}% (5/5 gg compilabili)</span>
            </div>

            <!-- Barra orizzontale con colori saturi -->
            <div class="horizontal-stacked-bar">
                <div class="bg-sat-verde"  style="width: 60%;" title="In target: 3 gg"></div>
                <div class="bg-sat-giallo" style="width: 20%;" title="Discreto: 1 gg"></div>
                <div class="bg-sat-rosso"  style="width: 20%;" title="Fuori target: 1 gg"></div>
                <div class="bg-sat-vuoto"  style="width: 0%;"  title="Non compilato: 0 gg"></div>
            </div>

            <!-- Leggendina compatta subito sotto -->
            <div class="summary-legend-row">
                <div class="summary-legend-item">
                    <i class="dot" style="background:#176b63;"></i> In target (&le;5%): <strong>3 gg</strong> <span>(60%)</span>
                </div>
                <div class="summary-legend-item">
                    <i class="dot" style="background:#eab308;"></i> Discreto (5-10%): <strong>1 gg</strong> <span>(20%)</span>
                </div>
                <div class="summary-legend-item">
                    <i class="dot" style="background:#dc2626;"></i> Fuori (&gt;10%): <strong>1 gg</strong> <span>(20%)</span>
                </div>
                <div class="summary-legend-item">
                    <i class="dot" style="background:#cbd5e1;"></i> Non compilato: <strong>0 gg</strong> <span>(0%)</span>
                </div>
            </div>
        </div>