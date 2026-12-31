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
    <c:when test="${empty user || user.Ruolo != 'PZ'}">
        <c:set var="errmsg" value="Accesso negato." scope="request"/>
        <jsp:forward page="dispatch_home.jsp"/>
    </c:when>

    <c:otherwise>
        <c:if test="${empty param.id_tipo_pasto || empty param.id_pagina}">
            <c:set var="errmsg" value="Parametri mancanti per selezionare l'alimento." scope="request"/>
            <jsp:forward page="diario_mensile.jsp"/>
        </c:if>

        <sql:query var="check_pasto">
            SELECT p.Data_pagina, tp.Nome_pasto
            FROM Pagine_Diario p
            INNER JOIN Tipi_pasti tp ON tp.ID_tipo_pasto = ?
            WHERE p.ID_pagina = ?
            AND p.ID_pz = ?
            <sql:param value="${param.id_tipo_pasto}"/>
            <sql:param value="${param.id_pagina}"/>
            <sql:param value="${user.ID}"/>
        </sql:query>

        <c:if test="${empty check_pasto.rows}">
            <c:set var="errmsg" value="Pagina diario non valida o non autorizzata." scope="request"/>
            <jsp:forward page="diario_mensile.jsp"/>
        </c:if>

        <fmt:parseDate value="${check_pasto.rows[0].Data_pagina}" pattern="yyyy-MM-dd" var="page_date" />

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
            SELECT a.*
            FROM Alimenti a
            LEFT JOIN Alimenti_Personalizzati ap ON a.id = ap.ID_Alimento
            WHERE a.alimento LIKE ?
            <sql:param value="%${param.cerca}%"/>

            <c:if test="${param.onlyliquid == '1'}">
                AND a.liquido = 1
            </c:if>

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

            ORDER BY ${colonnaOrdine} ${versoOrdine}
        </sql:query>

        <%@ include file="layout_top.jspf" %>
        <tr>
            <td align="center">
                <div class="scheda-wrapper">

                    <div class="page-header">
                        <h1>Seleziona Alimento</h1>
                        <h4>${check_pasto.rows[0].Nome_pasto} del <fmt:formatDate value="${page_date}" pattern="dd/MM/yyyy" /></h4>
                    </div>
                    <div style="margin-bottom: 16px;">
                        <a href="g_alimento_pers.jsp?id_tipo_pasto=${param.id_tipo_pasto}&id_pagina=${param.id_pagina}" class="submit-btn-small">
                            + Nuovo alimento personalizzato
                        </a>
                    </div>


                    <form action="lista_alimenti_diario.jsp" method="get" style="display:inline-flex; align-items:center; gap:10px; flex-wrap:wrap; justify-content: center;">
                        <input type="hidden" name="id_tipo_pasto" value="${param.id_tipo_pasto}">
                        <input type="hidden" name="id_pagina" value="${param.id_pagina}">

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

                        <label>
                            <input type="checkbox" name="onlypers" value="1" ${param.onlypers == '1' ? 'checked' : ''} onchange="this.form.submit()">
                            Solo personalizzati
                        </label>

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

                        <a href="lista_alimenti_diario.jsp?id_tipo_pasto=${param.id_tipo_pasto}&id_pagina=${param.id_pagina}" class="submit-btn-small">Reset</a>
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
                                    <th class="text-center">Inserisci</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="alimento" items="${set_alimenti.rows}">
                                    <tr class="${alimento.personalizzato ? 'riga-attesa' : ''}">
                                        <td>
                                            ${fn:escapeXml(alimento.alimento)}
                                            <c:if test="${alimento.personalizzato}">
                                                <span class="pill-stato">Personalizzato</span>
                                            </c:if>
                                        </td>
                                        <td>${alimento.energia}</td>
                                        <td>${alimento.proteine}</td>
                                        <td>${alimento.lipidi}</td>
                                        <td>${alimento.glucidi}</td>
                                        <td class="text-center">${alimento.liquido ? 'SI' : 'NO'}</td>
                                        <td class="text-center">
                                            <a href="compilazione_porzione.jsp?id_tipo_pasto=${param.id_tipo_pasto}&id_pagina=${param.id_pagina}&id_alimento=${alimento.id}">
                                                <img src="GoTo.svg" alt="Inserisci" class="img-btn">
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
