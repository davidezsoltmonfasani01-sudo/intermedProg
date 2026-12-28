<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>
<c:choose>
    <c:when test="${empty user || (user.Ruolo != 'PZ' && user.Ruolo != 'KC')}">
        <jsp:forward page="login.jsp"/>
    </c:when>

    <c:otherwise>
        <c:if test="${not empty param.id_alimento}">
            <sql:query var="rset_alimento">
                SELECT a.*, ap.ID_PZ, ap.id_stato, ap.data_modifica, ap.data_approvazione, ap.motivazione_rifiuto,
                       COUNT(p.id_alimento) AS tot_porzioni
                FROM Alimenti_Personalizzati ap
                INNER JOIN Alimenti a ON a.id = ap.ID_Alimento
                LEFT JOIN Porzioni p ON p.ID_alimento = a.id
                WHERE a.id = ?
                  AND a.personalizzato = 1
                GROUP BY a.id
                <sql:param value="${param.id_alimento}"Grassi (g) />
            </sql:query>
        </c:if>

        <c:set var="alimento" value="${rset_alimento.rows[0]}" />

        <%-- Controllo autorizzazione se l'alimento esiste --%>
        <c:if test="${not empty alimento}">
            <c:choose>
                <c:when test="${user.Ruolo == 'PZ' && alimento.ID_PZ != user.ID}">
                    <c:set var="errmsg" value="Non hai i permessi per visualizzare questo alimento." scope="request"/>
                    <jsp:forward page="dispatch_home.jsp"/>
                </c:when>
                <c:when test="${user.Ruolo == 'KC'}">
                    <c:set var="ID_pz" value="${alimento.ID_PZ}" />
                    <%@ include file="check_kc.jspf" %>
                </c:when>
            </c:choose>
        </c:if>

        <c:set var="macro_carb" value="${alimento.glucidi}" />
        <c:set var="macro_grassi" value="${alimento.lipidi}" />
        <c:set var="macro_proteine" value="${alimento.proteine}" />

        <%@ include file="layout_top.jspf" %>
        <tr>
            <td align="center">

                <c:choose>
                    <%-- CASO 1: Alimento non trovato o eliminato --%>
                    <c:when test="${empty param.id_alimento || empty alimento}">
                        <h1>Alimento non disponibile</h1>
                        <p>La scheda richiesta non e' piu' presente: potrebbe essere stata eliminata dal paziente.</p>
                        <br>
                        <a href="dispatch_home.jsp" class="tab-btn">Torna alla Home</a>
                    </c:when>

                    <%-- CASO 2: Scheda Alimento trovata --%>
                    <c:otherwise>
                        <h1>${fn:escapeXml(alimento.alimento)}</h1>

                        <%-- STATO --%>
                        <p>
                            <c:choose>
                                <c:when test="${alimento.id_stato == 18}">
                                    <b>Stato:</b> In attesa di KC (<fmt:formatDate value="${alimento.data_modifica}" pattern="dd/MM/yyyy HH:mm"/>)
                                </c:when>
                                <c:when test="${alimento.id_stato == 19}">
                                    <b>Stato:</b> Accettato dal KC il <fmt:formatDate value="${alimento.data_approvazione}" pattern="dd/MM/yyyy HH:mm"/>
                                </c:when>
                                <c:when test="${alimento.id_stato == 20}">
                                    <b>Stato:</b> Rifiutato dal KC il <fmt:formatDate value="${alimento.data_approvazione}" pattern="dd/MM/yyyy HH:mm"/>
                                    <br><b>Motivazione:</b> ${fn:escapeXml(alimento.motivazione_rifiuto)}
                                </c:when>
                            </c:choose>
                        </p>

                        <%@ include file="barra_macro.jspf" %>

                        <h5>Valori per 100 ${alimento.liquido ? 'ml' : 'g'}</h5>
                        <table class="header-table" style="width: 90%; max-width: 600px; margin: 0 auto 24px auto;">
                            <thead>
                                <tr>
                                    <th class="text-center">Energia (kcal)</th>
                                    <th class="text-center">Proteine (g)</th>
                                    <th class="text-center">Grassi (g)</th>
                                    <th class="text-center">Carboidrati (g)</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td class="text-center"><fmt:formatNumber value="${alimento.energia}" maxFractionDigits="0"/></td>
                                    <td class="text-center"><fmt:formatNumber value="${alimento.proteine}" minFractionDigits="2" maxFractionDigits="2"/></td>
                                    <td class="text-center"><fmt:formatNumber value="${alimento.lipidi}" minFractionDigits="2" maxFractionDigits="2"/></td>
                                    <td class="text-center"><fmt:formatNumber value="${alimento.glucidi}" minFractionDigits="2" maxFractionDigits="2"/></td>
                                </tr>
                            </tbody>
                        </table>

                        <%-- AZIONI KC --%>
                        <c:if test="${user.Ruolo == 'KC' && alimento.id_stato == 18}">
                            <form action="a_alimenti_pers.jsp" method="POST" style="display:inline-flex; align-items:center; gap:8px; margin: 8px 0;">
                                <input type="hidden" name="action" value="approve_alimento">
                                <input type="hidden" name="id_alimento" value="${alimento.id}">
                                <input type="submit" class="submit-btn-small" value="Convalida">
                            </form>

                            <br>

                            <form action="a_alimenti_pers.jsp" method="POST" style="display:inline-flex; align-items:center; gap:8px; margin: 8px 0;">
                                <input type="hidden" name="action" value="reject_alimento">
                                <input type="hidden" name="id_alimento" value="${alimento.id}">
                                <input type="text" name="motivazione_rifiuto" placeholder="Motivazione rifiuto" required>
                                <input type="submit" class="submit-btn-small" value="Rifiuta">
                            </form>
                        </c:if>

                        <%-- AZIONI PZ --%>
                        <c:if test="${user.Ruolo == 'PZ' && alimento.tot_porzioni == 0}">
                            <div style="display:inline-flex; align-items:center; gap:8px; margin: 8px 0;">
                                <a href="g_alimento_pers.jsp?id_da_sostituire=${alimento.id}" class="tab-btn">Elimina e modifica</a>
                                <form action="a_alimenti_pers.jsp" method="POST" style="margin: 0;">
                                    <input type="hidden" name="action" value="delete_alimento">
                                    <input type="hidden" name="id_alimento" value="${alimento.id}">
                                    <input type="submit" class="submit-btn-small" value="Elimina">
                                </form>
                            </div>
                        </c:if>

                    </c:otherwise>
                </c:choose>

            </td>
        </tr>
        <%@ include file="layout_bottom.jspf" %>
    </c:otherwise>
</c:choose>
