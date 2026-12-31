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
        <c:if test="${user.Ruolo == 'KC' && not empty param.id_pz}">
            <c:set var="ID_pz" value="${param.id_pz}" />
            <%@ include file="check_kc.jspf" %>
        </c:if>

        <c:choose>
            <c:when test="${param.ordina == 'energia' || param.ordina == 'proteine' || param.ordina == 'lipidi' || param.ordina == 'glucidi' || param.ordina == 'liquido' || param.ordina == 'alimento'}">
                <c:set var="colonnaOrdine" value="a.${param.ordina}" />
            </c:when>
            <c:otherwise>
                <c:set var="colonnaOrdine" value="a.alimento" />
            </c:otherwise>
        </c:choose>

        <c:set var="versoOrdine" value="${param.sort == 'DESC' ? 'DESC' : 'ASC'}" />

        <sql:query var="set_alimenti">
            SELECT a.*, ap.ID_stato, ap.ID_pz, s.Stato
            FROM Alimenti a
            LEFT JOIN Alimenti_Personalizzati ap ON a.id = ap.ID_Alimento
            LEFT JOIN Stati s ON ap.ID_stato = s.ID_stato
            WHERE a.alimento LIKE ?
            <sql:param value="%${param.cerca}%"/>

            <c:if test="${param.onlyliquid == '1'}">
                AND a.liquido = 1
            </c:if>

            <c:choose>
                <c:when test="${user.Ruolo == 'PZ'}">
                    <c:choose>
                        <c:when test="${param.onlypers == '1'}">
                            AND (a.personalizzato = 1 AND ap.ID_pz = ?)
                        </c:when>
                        <c:otherwise>
                            AND (a.personalizzato = 0 OR (a.personalizzato = 1 AND ap.ID_pz = ?))
                        </c:otherwise>
                    </c:choose>
                    <sql:param value="${user.ID}"/>
                </c:when>

                <c:when test="${user.Ruolo == 'KC' && not empty param.id_pz}">
                    AND (a.personalizzato = 1 AND ap.ID_pz = ?)
                    <sql:param value="${param.id_pz}"/>
                </c:when>

                <c:otherwise>
                    <c:choose>
                        <c:when test="${param.onlypers == '1'}">
                            AND (
                            a.personalizzato = 1
                            AND ap.ID_pz IN (
                            SELECT ID_pz FROM Associazioni_KC_PZ
                            WHERE ID_kc = ? AND id_stato = 2 AND Data_fine IS NULL
                            )
                            )
                        </c:when>
                        <c:otherwise>
                            AND (
                            a.personalizzato = 0
                            OR (
                            a.personalizzato = 1
                            AND ap.ID_pz IN (
                            SELECT ID_pz FROM Associazioni_KC_PZ
                            WHERE ID_kc = ? AND id_stato = 2 AND Data_fine IS NULL
                            )
                            )
                            )
                        </c:otherwise>
                    </c:choose>
                    <sql:param value="${user.ID}"/>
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

                                <c:if test="${empty param.id_pz}">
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
                                            <th class="text-center">Scheda</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="alimento" items="${set_alimenti.rows}">
                                            <c:set var="classeRiga" value="" />
                                            <c:if test="${alimento.personalizzato}">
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
                                                                    <span class="pill-stato">
                                                                        <b>Stato:</b> ${fn:escapeXml(alimento.Stato)}
                                                                    </span>

                                                                    <c:if test="${user.Ruolo == 'KC'}">
                                                                        <sql:query var="info_pz">
                                                                            SELECT u.Nome, u.Cognome, akp.ID_associazione
                                                                            FROM Utenti u
                                                                            INNER JOIN Associazioni_KC_PZ akp ON u.ID = akp.ID_pz
                                                                            WHERE u.ID = ?
                                                                            AND akp.ID_kc = ?
                                                                            AND akp.Data_fine IS NULL
                                                                            <sql:param value="${alimento.ID_pz}"/>
                                                                            <sql:param value="${user.ID}"/>
                                                                        </sql:query>
                                                                        <c:set var="pz" value="${info_pz.rows[0]}" />

                                                                        <a href="info_paziente.jsp?id_paziente=${alimento.ID_pz}&id_associazione=${pz.ID_associazione}"
                                                                        class="pill-stato"
                                                                        style="text-decoration: none;">
                                                                        <b>Paziente:</b> ${fn:escapeXml(pz.Cognome)} ${fn:escapeXml(pz.Nome)}
                                                                    </a>
                                                                </c:if>
                                                            </c:if>
                                                        </td>
                                                        <td>${alimento.energia}</td>
                                                        <td>${alimento.proteine}</td>
                                                        <td>${alimento.lipidi}</td>
                                                        <td>${alimento.glucidi}</td>
                                                        <td class="text-center">${alimento.liquido ? 'SI' : 'NO'}</td>
                                                        <td class="text-center">
                                                            <a href="v_scheda_alimento.jsp?id_alimento=${alimento.id}">
                                                                <img src="GoTo.svg" alt="Scheda" class="img-btn">
                                                            </a>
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
