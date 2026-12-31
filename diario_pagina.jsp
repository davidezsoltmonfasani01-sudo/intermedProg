<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:if test="${empty user}">
    <jsp:forward page="login.jsp"/>
</c:if>

<fmt:formatDate value="${dateTime_oggi}" pattern="yyyy-MM-dd" var="oggi" />
<c:choose>
    <c:when test="${not empty param.page_date && param.page_date <= oggi}">
        <fmt:parseDate value="${param.page_date}" pattern="yyyy-MM-dd" var="page_date" />
    </c:when>
    <c:otherwise>
        <fmt:parseDate value="${oggi}" pattern="yyyy-MM-dd" var="page_date" />
    </c:otherwise>
</c:choose>

<%@ include file="diario_dispatch.jspf" %>

<sql:query var="d_info">
    SELECT *
    FROM Pagine_Diario pd
    WHERE ID_pz = ? AND Data_pagina = ?
    <sql:param value="${PZ.id}" />
    <sql:dateParam value="${page_date}" type="date" />
</sql:query>

<c:set var="pagina_completata" value="${not empty d_info.rows[0].Data_compilazione && d_info.rows[0].ID_stato == 13}" />

<sql:query var="d_visita">
    SELECT v.*, pr.Data_visita
    FROM Visite v
    INNER JOIN Prenotazioni pr ON pr.ID_prenotazione = v.ID_prenotazione
    WHERE pr.ID_pz = ?
      AND pr.Data_visita <= ?
      AND v.ID_stato = 8
    ORDER BY pr.Data_visita DESC
    LIMIT 1
    <sql:param value="${PZ.id}" />
    <sql:dateParam value="${page_date}" type="date" />
</sql:query>

<c:choose>
    <%-- 1. PAGINA DIARIO NON ANCORA CREATA --%>
    <c:when test="${d_info.rowCount == 0}">
        <c:choose>
            <c:when test="${d_visita.rowCount == 0}">
                <%@ include file="diario_header.jspf" %>
                <h3>La data selezionata non ha una visita associata con referto completato</h3>
                <c:if test="${user.ruolo == 'PZ'}">
                    <p>Se non hai ancora fatto visite prenotane una</p>
                    <a href="lista_schede_professionali_mn.jsp">Prenota</a>
                </c:if>
                </td>
                </tr>
            </c:when>

            <c:otherwise>
                <c:choose>
                    <c:when test="${user.ruolo == 'PZ'}">
                        <fmt:formatDate value="${page_date}" pattern="yyyy-MM-dd" var="data_per_forward" />
                        <jsp:forward page="a_diario_pagina.jsp">
                            <jsp:param name="action" value="create_page" />
                            <jsp:param name="page_date" value="${data_per_forward}" />
                            <jsp:param name="id_pz" value="${PZ.id}" />
                            <jsp:param name="id_visita" value="${d_visita.rows[0].ID_visita}" />
                        </jsp:forward>
                    </c:when>

                    <c:otherwise>
                        <%@ include file="diario_header.jspf" %>
                        <h3>Il paziente non ha ancora generato la pagina del diario associata a questa data</h3>
                        </td>
                        </tr>
                    </c:otherwise>
                </c:choose>
            </c:otherwise>
        </c:choose>
    </c:when>

    <%-- 2. PAGINA DIARIO ESISTENTE --%>
    <c:otherwise>
        <c:set var="d_visita" value="${d_visita.rows[0]}" />
        <c:set var="d_info" value="${d_info.rows[0]}" />
        <%@ include file="diario_header.jspf" %>

        <%-- BARRA SUPERIORE SEMPRE VISIBILE --%>
        <table class="header-table">
            <tr>
                <th>
                    <a href="v_referto.jsp?id_visita=${d_visita.ID_visita}&id_pz=${PZ.id}&id_pagina_d=${d_info.ID_pagina}">
                        <img class="img-btn" src="referto.png" title="Referto" alt="Referto">
                    </a>
                </th>
                <th>
                    <h3>Peso: <small><fmt:formatNumber value="${d_info.Peso_giornaliero}" maxFractionDigits="1" groupingUsed="false" /></small></h3>
                </th>
                <th>
                    <c:if test="${user.ruolo == 'PZ'}">
                        <form method="POST" action="a_diario_pagina.jsp">
                            <input type="hidden" name="id_pagina" value="${d_info.ID_pagina}">
                            <input type="hidden" name="action" value="set_weight">
                            <input type="number" name="peso" step="0.1" min="0" max="500" value="${not empty d_info.Peso_giornaliero ? d_info.Peso_giornaliero : d_visita.Peso}" required>
                            <input type="submit" value="aggiungi peso" class="submit-btn-small">
                        </form>
                    </c:if>
                </th>
                <th>
                    <h3>BMI :
                        <c:if test="${not empty d_info.Peso_giornaliero and not empty d_visita.Altezza and d_visita.Altezza > 0}">
                            <small>
                                <fmt:formatNumber value="${d_info.Peso_giornaliero / ((d_visita.Altezza / 100) * (d_visita.Altezza / 100))}" maxFractionDigits="1" groupingUsed="false" />
                            </small>
                        </c:if>
                    </h3>
                </th>
                <th>
                    <a href="annotazioni.jsp?id_pagina=${d_info.ID_pagina}">
                        <table>
                            <tr>
                                <sql:query var="n_annotazioni">
                                    SELECT count(a.ID_annotazione) as n_annotazioni
                                    FROM Annotazioni_Diario a
                                    WHERE a.ID_pagina = ?
                                    <sql:param value="${d_info.ID_pagina}" />
                                </sql:query>
                                <td>
                                    ${n_annotazioni.rows[0].n_annotazioni}
                                </td>
                                <td>
                                    <img class="img-btn" src="annotazioni.svg" title="Annotazioni" alt="Annotazioni">
                                </td>
                            </tr>
                        </table>
                    </a>
                </th>
                <th>
                    <c:if test="${not empty d_info.Data_compilazione}">
                        <em>Data compilazione : <fmt:formatDate value="${d_info.Data_compilazione}" pattern="dd/MM/yyyy HH:mm" /></em>
                    </c:if>
                    <c:if test="${user.ruolo == 'PZ'}">
                        <form action="a_diario_pagina.jsp" method="POST">
                            <input type="hidden" name="action" value="segna_completata">
                            <input type="hidden" name="id_pagina" value="${d_info.ID_pagina}">
                            <input type="checkbox"
                                   id="completata"
                                   ${pagina_completata ? 'checked disabled' : ''}
                                   class="submit-btn-small"
                                   onchange="this.form.submit()">
                            <label for="completata">
                                ${pagina_completata ? 'Pagina completata' : 'Segna come completata'}
                            </label>
                        </form>
                    </c:if>
                </th>
            </tr>
        </table>
        </td>
        </tr>

        <c:choose>
            <%-- Se non è PZ (es. KC/MN) e la pagina del diario (d_info) è ancora in bozza (14) --%>
            <c:when test="${user.ruolo != 'PZ' && d_info.ID_stato == 14}">
                <tr>
                    <td align="center">
                        <h3>Il paziente non ha ancora completato la pagina del diario associata a questa data</h3>
                    </td>
                </tr>
            </c:when>

            <%-- Pagina visibile e compilabile --%>
            <c:otherwise>
                <tr>
                    <td align="center">
                        <table class="legend-header-table colonne-8">
                            <thead>
                                <tr>
                                    <th></th>
                                    <th>
                                        <h2>Alimento</h2>
                                    </th>
                                    <th>
                                        <h2>Quantita'</h2>
                                        <p>(g)</p>
                                    </th>
                                    <th>
                                        <h2>Energia</h2>
                                        <p>(kcal)</p>
                                    </th>
                                    <th>
                                        <h2>Proteine</h2>
                                        <p>(g)</p>
                                    </th>
                                    <th>
                                        <h2>Grassi</h2>
                                        <p>(g)</p>
                                    </th>
                                    <th>
                                        <h2>Carboidrati</h2>
                                        <p>(g)</p>
                                    </th>
                                    <th>
                                        <h2>Acqua/Liquidi</h2>
                                        <p>(ml)</p>
                                    </th>
                                </tr>
                            </thead>
                        </table>

                        <c:set var="totale_Quantita" value="0" />
                        <c:set var="totale_Energia" value="0" />
                        <c:set var="totale_Proteine" value="0" />
                        <c:set var="totale_Grassi" value="0" />
                        <c:set var="totale_Carboidrati" value="0" />
                        <c:set var="totale_Liquidi" value="0" />

                        <sql:query var="lista_pasti">
                            SELECT * FROM Tipi_pasti ORDER BY ID_tipo_pasto ASC
                        </sql:query>

                        <c:forEach var="tp" items="${lista_pasti.rows}">
                            <c:set var="pasto" value="${tp.Nome_pasto}" />
                            <c:set var="id_pasto" value="${tp.ID_tipo_pasto}" />

                            <table class="header-table pasto-banner">
                                <thead>
                                    <tr>
                                        <c:if test="${user.ruolo == 'PZ'}">
                                            <th class="col-azione-pasto">
                                                <a href="lista_alimenti_diario.jsp?id_tipo_pasto=${id_pasto}&id_pagina=${d_info.ID_pagina}">
                                                    <img class="img-btn-small" src="add.svg" title="Aggiungi Porzione" alt="Aggiungi Porzione">
                                                </a>
                                            </th>
                                        </c:if>
                                        <th class="col-titolo-pasto">
                                            <h2>${pasto}</h2>
                                        </th>
                                    </tr>
                                </thead>
                            </table>

                            <sql:query var="composizione_pasto">
                                SELECT por.ID_porzione, por.Quantita, al.*
                                FROM Porzioni por
                                INNER JOIN Alimenti al ON al.id = por.ID_alimento
                                WHERE por.ID_Pagina = ? AND por.ID_tipo_pasto = ?
                                <sql:param value="${d_info.ID_pagina}" />
                                <sql:param value="${id_pasto}" />
                            </sql:query>

                            <c:set var="totale_Quantita_p" value="0" />
                            <c:set var="totale_Energia_p" value="0" />
                            <c:set var="totale_Proteine_p" value="0" />
                            <c:set var="totale_Grassi_p" value="0" />
                            <c:set var="totale_Carboidrati_p" value="0" />
                            <c:set var="totale_Liquidi_p" value="0" />

                            <div class="scrollable-table colonne-8 tabella-diario-fissa">
                                <table>
                                    <tbody>
                                        <c:forEach var="porzione" items="${composizione_pasto.rows}">
                                            <tr>
                                                <td class="text-center">
                                                    <c:if test="${user.ruolo == 'PZ'}">
                                                        <form method="POST" action="a_diario_pagina.jsp" style="margin:0;">
                                                            <input type="hidden" name="action" value="delete_porzione">
                                                            <input type="hidden" name="id_porzione" value="${porzione.ID_porzione}">
                                                            <input type="hidden" name="id_pagina" value="${d_info.ID_pagina}">
                                                            <button type="submit" class="btn-icona" title="Elimina Porzione">
                                                                <img class="img-trash" src="delete.svg" alt="Elimina">
                                                            </button>
                                                        </form>
                                                    </c:if>
                                                </td>
                                                <td>
                                                    ${porzione.alimento}
                                                </td>
                                                <td class="text-center">
                                                    <c:set var="Quantita_p" value="${porzione.Quantita}" />
                                                    <c:set var="totale_Quantita_p" value="${totale_Quantita_p + Quantita_p}" />
                                                    <fmt:formatNumber value="${Quantita_p}" maxFractionDigits="1" groupingUsed="false" />
                                                </td>
                                                <td class="text-center">
                                                    <c:set var="Energia_p" value="${porzione.energia * porzione.Quantita / 100}" />
                                                    <c:set var="totale_Energia_p" value="${totale_Energia_p + Energia_p}" />
                                                    <fmt:formatNumber value="${Energia_p}" maxFractionDigits="1" groupingUsed="false" />
                                                </td>
                                                <td class="text-center">
                                                    <c:set var="Proteine_p" value="${porzione.proteine * porzione.Quantita / 100}" />
                                                    <c:set var="totale_Proteine_p" value="${totale_Proteine_p + Proteine_p}" />
                                                    <fmt:formatNumber value="${Proteine_p}" maxFractionDigits="1" groupingUsed="false" />
                                                </td>
                                                <td class="text-center">
                                                    <c:set var="Grassi_p" value="${porzione.lipidi * porzione.Quantita / 100}" />
                                                    <c:set var="totale_Grassi_p" value="${totale_Grassi_p + Grassi_p}" />
                                                    <fmt:formatNumber value="${Grassi_p}" maxFractionDigits="1" groupingUsed="false" />
                                                </td>
                                                <td class="text-center">
                                                    <c:set var="Carboidrati_p" value="${porzione.glucidi * porzione.Quantita / 100}" />
                                                    <c:set var="totale_Carboidrati_p" value="${totale_Carboidrati_p + Carboidrati_p}" />
                                                    <fmt:formatNumber value="${Carboidrati_p}" maxFractionDigits="1" groupingUsed="false" />
                                                </td>
                                                <td class="text-center">
                                                    <c:choose>
                                                        <c:when test="${porzione.liquido == true}">
                                                            <c:set var="Liquidi_p" value="${porzione.Quantita}" />
                                                            <c:set var="totale_Liquidi_p" value="${totale_Liquidi_p + Liquidi_p}" />
                                                            <fmt:formatNumber value="${Liquidi_p}" maxFractionDigits="1" groupingUsed="false" />
                                                        </c:when>
                                                        <c:otherwise>
                                                            -
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>

                            <table class="footer-table colonne-8">
                                <tr class="totale_d">
                                    <td colspan="2"><strong>${pasto} Totale</strong></td>
                                    <td class="text-center"><strong><fmt:formatNumber value="${totale_Quantita_p}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                    <td class="text-center"><strong><fmt:formatNumber value="${totale_Energia_p}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                    <td class="text-center"><strong><fmt:formatNumber value="${totale_Proteine_p}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                    <td class="text-center"><strong><fmt:formatNumber value="${totale_Grassi_p}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                    <td class="text-center"><strong><fmt:formatNumber value="${totale_Carboidrati_p}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                    <td class="text-center"><strong><fmt:formatNumber value="${totale_Liquidi_p}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                </tr>
                                <c:if test="${id_pasto != 4}">
                                    <c:set var="percentuale" value="Percentuale_${pasto}" />
                                    <tr class="consigliato_d">
                                        <td colspan="2">${pasto} consigliato</td>
                                        <td class="text-center">-</td>
                                        <td class="text-center">
                                            <fmt:formatNumber value="${d_visita.Apporto_calorico * d_visita[percentuale] / 100}" maxFractionDigits="1" groupingUsed="false" />
                                        </td>
                                        <td class="text-center">
                                            <fmt:formatNumber value="${d_visita.Proteine * d_visita[percentuale] / 100}" maxFractionDigits="1" groupingUsed="false" />
                                        </td>
                                        <td class="text-center">
                                            <fmt:formatNumber value="${d_visita.Grassi * d_visita[percentuale] / 100}" maxFractionDigits="1" groupingUsed="false" />
                                        </td>
                                        <td class="text-center">
                                            <fmt:formatNumber value="${d_visita.Carboidrati * d_visita[percentuale] / 100}" maxFractionDigits="1" groupingUsed="false" />
                                        </td>
                                        <td class="text-center">
                                            <fmt:formatNumber value="${d_visita.Idratazione * d_visita[percentuale] / 100}" maxFractionDigits="1" groupingUsed="false" />
                                        </td>
                                    </tr>
                                </c:if>
                            </table>

                            <c:set var="totale_Quantita" value="${totale_Quantita + totale_Quantita_p}" />
                            <c:set var="totale_Energia" value="${totale_Energia + totale_Energia_p}" />
                            <c:set var="totale_Proteine" value="${totale_Proteine + totale_Proteine_p}" />
                            <c:set var="totale_Grassi" value="${totale_Grassi + totale_Grassi_p}" />
                            <c:set var="totale_Carboidrati" value="${totale_Carboidrati + totale_Carboidrati_p}" />
                            <c:set var="totale_Liquidi" value="${totale_Liquidi + totale_Liquidi_p}" />
                        </c:forEach>

                        <table class="header-table totale-banner">
                            <thead>
                                <tr>
                                    <th>
                                        <h2>Riepilogo Giornaliero</h2>
                                    </th>
                                </tr>
                            </thead>
                        </table>

                        <table class="footer-table colonne-8">
                            <tr class="totale_giornaliero_d">
                                <td colspan="2"><strong>Totale Giornaliero</strong></td>
                                <td class="text-center"><strong><fmt:formatNumber value="${totale_Quantita}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                <td class="text-center"><strong><fmt:formatNumber value="${totale_Energia}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                <td class="text-center"><strong><fmt:formatNumber value="${totale_Proteine}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                <td class="text-center"><strong><fmt:formatNumber value="${totale_Grassi}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                <td class="text-center"><strong><fmt:formatNumber value="${totale_Carboidrati}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                                <td class="text-center"><strong><fmt:formatNumber value="${totale_Liquidi}" maxFractionDigits="1" groupingUsed="false" /></strong></td>
                            </tr>
                            <tr class="consigliato_giornaliero_d">
                                <td colspan="2">Totale giornaliero consigliato</td>
                                <td class="text-center">-</td>
                                <td class="text-center"><fmt:formatNumber value="${d_visita.Apporto_calorico}" maxFractionDigits="1" groupingUsed="false" /></td>
                                <td class="text-center"><fmt:formatNumber value="${d_visita.Proteine}" maxFractionDigits="1" groupingUsed="false" /></td>
                                <td class="text-center"><fmt:formatNumber value="${d_visita.Grassi}" maxFractionDigits="1" groupingUsed="false" /></td>
                                <td class="text-center"><fmt:formatNumber value="${d_visita.Carboidrati}" maxFractionDigits="1" groupingUsed="false" /></td>
                                <td class="text-center"><fmt:formatNumber value="${d_visita.Idratazione}" maxFractionDigits="1" groupingUsed="false" /></td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </c:otherwise>
        </c:choose>
    </c:otherwise>
</c:choose>

<%@ include file="layout_bottom.jspf" %>
