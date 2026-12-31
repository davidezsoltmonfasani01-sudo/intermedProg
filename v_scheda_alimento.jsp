<%@ page session="true"
language="java"
contentType="text/html; charset=UTF-8"
import="java.sql.*" %>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:if test="${empty user || (user.Ruolo != 'PZ' && user.Ruolo != 'KC')}">
    <jsp:forward page="dispatch_home.jsp"/>
</c:if>
<c:choose>
    <c:when test="${not empty param.id_alimento}">
        <sql:query var="rset_alimento">
            SELECT a.*
            FROM Alimenti a
            WHERE a.id = ?
            <sql:param value="${param.id_alimento}"/>
        </sql:query>
        <c:if test="${empty rset_alimento.rows}">
            <c:set var="errmsg" value="Alimento non presente${user.Ruolo == 'KC' ? '. Potrebbe essere stato eliminato dal paziente.' : '.'}" scope="request"/>
            <jsp:forward page="lista_alimenti.jsp"/>
        </c:if>
        <c:set var="alimento" value="${rset_alimento.rows[0]}" />
        <!--Recupero attributi extra se alimento personalizzato-->
        <c:if test="${alimento.personalizzato}">
            <sql:query var="rset_alimento_pers">
                SELECT ap.*
                FROM Alimenti_Personalizzati ap
                WHERE ap.id_alimento = ?
                <sql:param value="${param.id_alimento}"/>
            </sql:query>

            <c:if test="${empty rset_alimento_pers.rows}">
                <c:set var="errmsg" value="Alimento personalizzato non presente" scope="request"/>
                <jsp:forward page="lista_alimenti.jsp"/>
            </c:if>

            <c:choose>
                <c:when test="${user.Ruolo=='PZ'}">
                    <c:if test="${rset_alimento_pers.rows[0].ID_pz != user.ID}">
                        <c:set var="errmsg" value="Non hai permessi per visualizzare questo alimento" scope="request"/>
                        <jsp:forward page="lista_alimenti.jsp"/>
                    </c:if>
                </c:when>
                <c:otherwise>
                    <c:set var="ID_pz" value="${rset_alimento_pers.rows[0].ID_pz}"/>
                    <%@ include file="check_kc.jspf" %>
                </c:otherwise>
            </c:choose>

            <c:if test="${empty rset_alimento_pers.rows}">
                <c:set var="errmsg" value="Alimento personalizzato non presente" scope="request"/>
                <jsp:forward page="lista_alimenti.jsp"/>
            </c:if>
            <c:set var="ap" value="${rset_alimento_pers.rows[0]}" />
            <c:set target="${alimento}" property="ID_stato" value="${ap.ID_stato}" />
            <c:set target="${alimento}" property="data_approvazione" value="${ap.data_approvazione}" />
            <c:set target="${alimento}" property="data_creazione" value="${ap.data_creazione}" />
            <c:set target="${alimento}" property="motivazione_rifiuto" value="${ap.motivazione_rifiuto}"/>
        </c:if>
    </c:when>
    <c:otherwise>
        <c:set var="errmsg" value="Parametri mancanti" scope="request"/>
        <jsp:forward page="lista_alimenti.jsp"/>
    </c:otherwise>
</c:choose>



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
                <h1 style="color: #176b63; margin: 0 auto;">Scheda alimentare</h1>
                <span style="width: 24px;"></span>
            </div>

            <h2>
                ${fn:escapeXml(alimento.alimento)}
                <c:if test="${alimento.personalizzato}">
                    <span class="badge-pers">Personalizzato</span>
                </c:if>
            </h2>
            <c:if test="${alimento.personalizzato}">
                <sql:query var="rset_stato">
                    SELECT stato
                    FROM Stati
                    WHERE ID_stato= ?
                    <sql:param value="${alimento.ID_stato}"/>
                </sql:query>
                <%-- STATO --%>
                <p>
                    <c:choose>
                        <c:when test="${alimento.ID_stato == 18}">
                            <b>Stato:</b>${rset_stato.rows[0].stato} data creazione:(<fmt:formatDate value="${alimento.data_creazione}" pattern="dd/MM/yyyy HH:mm"/>)
                        </c:when>
                        <c:when test="${alimento.ID_stato == 19 || alimento.ID_stato == 20}">
                            <b>Stato:</b>${rset_stato.rows[0].stato} <fmt:formatDate value="${alimento.data_approvazione}" pattern="dd/MM/yyyy HH:mm"/>
                        </c:when>
                    </c:choose>
                </p>
            </c:if>
            <%@ include file="alimento_info.jspf" %>

            <%-- AZIONI KC --%>
            <c:if test="${user.Ruolo == 'KC' && alimento.personalizzato && alimento.ID_stato == 18}">
                <div style="width: 90%; max-width: 600px; margin: 16px auto;">
                    <form id="form-rifiuta" action="a_alimenti_pers.jsp" method="POST" style="margin: 0;">
                        <input type="hidden" name="action" value="reject_alimento">
                        <input type="hidden" name="id_alimento" value="${alimento.id}">
                        <textarea name="motivazione_rifiuto" class="new-area" placeholder="Motivazione rifiuto (obbligatoria se rifiuti)" rows="3"  style="width: 100%;" required></textarea>
                    </form>

                    <div class="btn-group">
                        <form action="a_alimenti_pers.jsp" method="POST" style="margin: 0;">
                            <input type="hidden" name="action" value="approve_alimento">
                            <input type="hidden" name="id_alimento" value="${alimento.id}">
                            <input type="submit" class="submit-btn" value="Convalida">
                        </form>

                        <input type="submit" form="form-rifiuta" class="submit-btn-delete" value="Rifiuta">
                    </div>
                </div>
            </c:if>


            <%-- AZIONI PZ --%>
            <c:if test="${user.Ruolo == 'PZ' }">

                <div class="btn-group">
                    <form action="g_alimento_pers.jsp" method="POST" style="margin: 0;">
                        <input type="hidden" name="alimento" value="${alimento.alimento}">
                        <input type="hidden" name="energia" value="${alimento.energia}">
                        <input type="hidden" name="proteine" value="${alimento.proteine}">
                        <input type="hidden" name="lipidi" value="${alimento.lipidi}">
                        <input type="hidden" name="glucidi" value="${alimento.glucidi}">
                        <input type="hidden" name="liquido" value="${alimento.liquido ? '1' : '0'}">
                        <input type="submit" class="submit-btn" value="Duplica e Personalizza">
                    </form>
                    <c:if test="${alimento.personalizzato}">
                        <sql:query var="rset_porzioni">
                            SELECT count(*) as n_porzioni
                            FROM Porzioni
                            WHERE id_alimento= ?
                            <sql:param value="${alimento.id}"/>
                        </sql:query>
                        <c:if test="${rset_porzioni.rows[0].n_porzioni == 0}">
                            <form action="g_alimento_pers.jsp" method="POST" style="margin: 0;">
                                <input type="hidden" name="id_da_sostituire" value="${alimento.id}">
                                <input type="submit" class="submit-btn-delete" value="Duplica e Elimina">
                            </form>
                            <form action="a_alimenti_pers.jsp" method="POST" style="margin: 0;">
                                <input type="hidden" name="action" value="delete_alimento">
                                <input type="hidden" name="id_alimento" value="${alimento.id}">
                                <input type="submit" class="submit-btn-delete" value="Elimina">
                            </form>
                        </c:if>
                    </c:if>
                </div>
            </c:if>
        </div>
    </td>
</tr>
<%@ include file="layout_bottom.jspf" %>
