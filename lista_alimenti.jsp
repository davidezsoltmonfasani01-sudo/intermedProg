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
        <c:set var="errmsg" value="Accesso negato." scope="request"/>
        <jsp:forward page="dispatch_home.jsp"/>
    </c:when>

    <c:otherwise>
        <%-- 1. Verifica se arrivo dal diario per inserire una porzione --%>
        <c:set var="is_diario" value="${false}" />
        <c:if test="${user.Ruolo == 'PZ' && not empty param.id_tipo_pasto && not empty param.id_pagina}">
            <sql:query var="check_pasto">
                SELECT p.ID_pagina
                FROM Pagine_Diario p
                INNER JOIN Tipi_pasti tp ON tp.ID_tipo_pasto = ?
                WHERE p.ID_pagina = ?
                AND p.ID_pz = ?
                <sql:param value="${param.id_tipo_pasto}"/>
                <sql:param value="${param.id_pagina}"/>
                <sql:param value="${user.ID}"/>
            </sql:query>
            <c:if test="${not empty check_pasto.rows}">
                <c:set var="is_diario" value="${true}" />
            </c:if>
        </c:if>

        <%-- 2. Controllo associazione se KC con id_pz --%>
        <c:if test="${user.Ruolo == 'KC' && not empty param.id_pz}">
            <c:set var="ID_pz" value="${param.id_pz}" />
            <%@ include file="check_kc.jspf" %>
        </c:if>

        <%-- 3. Ordinamento --%>
        <c:choose>
            <c:when test="${param.ordina == 'energia' || param.ordina == 'proteine' || param.ordina == 'lipidi' || param.ordina == 'glucidi' || param.ordina == 'liquido' || param.ordina == 'alimento'}">
                <c:set var="colonnaOrdine" value="a.${param.ordina}" />
            </c:when>
            <c:otherwise>
                <c:set var="colonnaOrdine" value="a.alimento" />
            </c:otherwise>
        </c:choose>

        <c:set var="versoOrdine" value="${param.sort == 'DESC' ? 'DESC' : 'ASC'}" />

        <%-- 4. Query alimenti --%>
        <sql:query var="set_alimenti">
            SELECT a.*, ap.ID_stato, s.Stato 
            FROM Alimenti a
            LEFT JOIN Alimenti_Personalizzati ap ON a.id = ap.ID_Alimento
            LEFT JOIN Stati s ON ap.ID_stato = s.ID_stato
            WHERE a.alimento LIKE ?
            <sql:param value="%${param.cerca}%"/>

            <c:if test="${param.onlyliquid == '1'}">
                AND a.liquido = 1
            </c:if>
            <c:choose>
                <c:when test="${is_diario}">
                    <c:choose>
                        <c:when test="${param.onlypers == '1'}">
                            AND (a.personalizzato = 1 AND ap.ID_pz = ? AND ap.ID_stato = 19 AND ap.data_approvazione IS NOT NULL)
                        </c:when>
                        <c:otherwise>
                            AND (
                            a.personalizzato = 0
                            OR (a.personalizzato = 1 AND ap.ID_pz = ? AND ap.ID_stato = 19 AND ap.data_approvazione IS NOT NULL)
                            )
                        </c:otherwise>
                    </c:choose>
                    <sql:param value="${user.ID}"/>
                </c:when>


                <c:when test="${user.Ruolo == 'PZ'}">
                    <c:choose>
                        <c:when test="${param.onlypers == '1'}">
                            AND (a.personalizzato = 1 AND ap.ID_pz = ?)
                            <sql:param value="${user.ID}"/>
                        </c:when>
                        <c:otherwise>
                            AND (a.personalizzato = 0 OR (a.personalizzato = 1 AND ap.ID_pz = ?))
                            <sql:param value="${user.ID}"/>
                        </c:otherwise>
                    </c:choose>
                </c:when>

                <c:when test="${user.Ruolo == 'KC' && not empty param.id_pz}">
                    AND (a.personalizzato = 1 AND ap.ID_pz = ?)
                    <sql:param value="${param.id_pz}"/>
                </c:when>

                <c:otherwise>
                    AND a.personalizzato = 0
                </c:otherwise>
            </c:choose>

            ORDER BY ${colonnaOrdine} ${versoOrdine}
        </sql:query>

        <%@ include file="layout_top.jspf" %>
        <tr>
            <td align="center">
                <div class="scheda-wrapper">

                    <div class="page-header">
                        <h1>
                            <c:choose>
                                <c:when test="${user.Ruolo == 'KC' && not empty param.id_pz}">Alimenti Personalizzati Paziente</c:when>
                                    <c:otherwise>Lista Alimenti</c:otherwise>
                                    </c:choose>
                                </h1>
                            </div>

                            <c:if test="${user.Ruolo == 'PZ'}">
                                <div style="margin-bottom: 16px;">
                                    <a href="g_alimento_pers.jsp" class="submit-btn-small">+ Nuovo alimento personalizzato</a>
                                </div>
                            </c:if>

                            <form action="lista_alimenti.jsp" method="get" style="display:inline-flex; align-items:center; gap:10px; flex-wrap:wrap; justify-content: center;">
                                <c:if test="${is_diario}">
                                    <input type="hidden" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                                    <input type="hidden" name="id_pagina" value="${param.id_pagina}">
                                </c:if>
                                <c:if test="${user.Ruolo == 'KC' && not empty param.id_pz}">
                                    <input type="hidden" name="id_pz" value="${param.id_pz}">
                                </c:if>

                                <input type="text"
                                name="cerca"
                                size="30"
                                placeholder="Cerca nome alimento"
                                value="${fn:escapeXml(param.cerca)}"
                                onchange="this.form.submit()">

                                <label>
                                    <input type="checkbox" name="onlyliquid" value="1" ${param.onlyliquid == '1' ? 'checked' : ''} onchange="this.form.submit()">
                                    Solo liquidi
                                </label>

                                <c:if test="${user.Ruolo == 'PZ'}">
                                    <label>
                                        <input type="checkbox" name="onlypers" value="1" ${param.onlypers == '1' ? 'checked' : ''} onchange="this.form.submit()">
                                        Solo personalizzati
                                    </label>
                                </c:if>

                                <select name="ordina" onchange="this.form.submit()">
                                    <option value="alimento" ${param.ordina == 'alimento' || empty param.ordina ? 'selected' : ''}>--Alimento--</option>
                                    <option value="energia" ${param.ordina == 'energia' ? 'selected' : ''}>--Energia--</option>
                                    <option value="proteine" ${param.ordina == 'proteine' ? 'selected' : ''}>--Proteine--</option>
                                    <option value="lipidi" ${param.ordina == 'lipidi' ? 'selected' : ''}>--Grassi--</option>
                                    <option value="glucidi" ${param.ordina == 'glucidi' ? 'selected' : ''}>--Carboidrati--</option>
                                    <option value="liquido" ${param.ordina == 'liquido' ? 'selected' : ''}>--Liquido--</option>
                                </select>

                                <button type="submit" name="sort" value="${versoOrdine == 'ASC' ? 'DESC' : 'ASC'}" class="img-btn">
                                    <img src="${versoOrdine == 'ASC' ? 'up.svg' : 'down.svg'}" alt="Ordina">
                                </button>

                                <c:choose>
                                    <c:when test="${is_diario}">
                                        <a href="lista_alimenti.jsp?id_tipo_pasto=${param.id_tipo_pasto}&id_pagina=${param.id_pagina}" class="submit-btn-small">Reset</a>
                                    </c:when>
                                    <c:when test="${user.Ruolo == 'KC' && not empty param.id_pz}">
                                        <a href="lista_alimenti.jsp?id_pz=${param.id_pz}" class="submit-btn-small">Reset</a>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="lista_alimenti.jsp" class="submit-btn-small">Reset</a>
                                    </c:otherwise>
                                </c:choose>
                            </form>

                            <br><br>

                            <div class="big-scrollable-table" style="width: 100%; margin: 0 auto;">
                                <table>
                                    <thead>
                                        <tr>
                                            <th>Alimento</th>
                                            <th>Energia</th>
                                            <th>Proteine (g)</th>
                                            <th>Grassi (g)</th>
                                            <th>Carboidrati (g)</th>
                                            <th class="text-center">Liquido (SI/NO)</th>
                                            <th class="text-center">${is_diario ? 'Inserisci' : 'Scheda'}</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="alimento" items="${set_alimenti.rows}">
                                            <c:set var="classeRiga" value="" />
                                            <c:if test="${!is_diario && alimento.personalizzato}">
                                                <c:choose>
                                                    <c:when test="${alimento.ID_stato == 19}"><c:set var="classeRiga" value="riga-attiva" /></c:when>
                                                        <c:when test="${alimento.ID_stato == 18}"><c:set var="classeRiga" value="riga-attesa" /></c:when>
                                                            <c:when test="${alimento.ID_stato == 20}"><c:set var="classeRiga" value="riga-terminata" /></c:when>
                                                            </c:choose>
                                                        </c:if>

                                                        <tr class="${classeRiga}">
                                                            <td>
                                                                ${fn:escapeXml(alimento.alimento)}
                                                                <c:if test="${alimento.personalizzato}">
                                                                    <c:choose>
                                                                        <c:when test="${alimento.ID_stato == 19}"><c:set var="classePillola" value="day-verde" /></c:when>
                                                                            <c:when test="${alimento.ID_stato == 18}"><c:set var="classePillola" value="day-giallo" /></c:when>
                                                                                <c:when test="${alimento.ID_stato == 20}"><c:set var="classePillola" value="day-rosso" /></c:when>
                                                                                    <c:otherwise><c:set var="classePillola" value="badge-pers" /></c:otherwise>
                                                                                    </c:choose>

                                                                                    <span class="${classePillola}" style="display: inline-block; padding: 2px 10px; border-radius: 12px; font-size: 12px; font-weight: bold; margin-left: 6px; cursor: default;">
                                                                                        ${fn:escapeXml(alimento.Stato)}
                                                                                    </span>
                                                                                </c:if>
                                                                            </td>

                                                                            <td>${alimento.energia}</td>
                                                                            <td>${alimento.proteine}</td>
                                                                            <td>${alimento.lipidi}</td>
                                                                            <td>${alimento.glucidi}</td>
                                                                            <td class="text-center">${alimento.liquido ? 'SI' : 'NO'}</td>
                                                                            <td class="text-center">
                                                                                <c:choose>
                                                                                    <c:when test="${is_diario}">
                                                                                        <a href="compilazione_porzione.jsp?id_tipo_pasto=${param.id_tipo_pasto}&id_pagina=${param.id_pagina}&id_alimento=${alimento.id}">
                                                                                            <img src="GoTo.svg" alt="Inserisci" class="img-btn">
                                                                                        </a>
                                                                                    </c:when>
                                                                                    <c:otherwise>
                                                                                        <a href="v_scheda_alimento.jsp?id_alimento=${alimento.id}">
                                                                                            <img src="GoTo.svg" alt="Scheda" class="img-btn">
                                                                                        </a>
                                                                                    </c:otherwise>
                                                                                </c:choose>
                                                                            </td>
                                                                        </tr>
                                                                    </c:forEach>
                                                                </tbody>
                                                            </table>
                                                        </div>

                                                    </div>
                                                </td>
                                            </tr>
                                            <%@ include file="layout_bottom.jspf" %>
                                        </c:otherwise>
                                    </c:choose>
