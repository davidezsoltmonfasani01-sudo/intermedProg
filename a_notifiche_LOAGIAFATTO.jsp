<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:set var="action" value="${param.action}" />
<c:set var="all_action" value="${param.all_action}" />
<c:set var="ID_notifica" value="${param.ID_notifica}" />
<c:set var="vAll" value="${param.vAll}" scope="request" />

<html>
<body style="font-family: monospace; padding: 20px;">
    <h3>DEBUG a_notifiche.jsp</h3>
    <p>
        <b>action:</b> [${action}] | 
        <b>all_action:</b> [${all_action}] | 
        <b>ID_notifica:</b> [${ID_notifica}] | 
        <b>user.ID:</b> [${user.ID}] | 
        <b>user.ruolo:</b> [${user.ruolo}]
    </p>
    <hr>

    <c:choose>

        <%-- 1. APERTURA NOTIFICA --%>
        <c:when test="${action == 'GoTo' && not empty ID_notifica}">
            <p style="color: green;"><b>[RAMO 1]</b> Entrato in: action == 'GoTo'</p>

            <sql:update>
                UPDATE Notifiche SET ID_stato = 10 WHERE ID_notifica = ?
                <sql:param value="${ID_notifica}" />
            </sql:update>
            <p>-> UPDATE stato = 10 eseguito per ID_notifica = ${ID_notifica}</p>

            <sql:query var="notificaInfo">
                SELECT n.ID_risorsa, t.Pagina
                FROM Notifiche n
                JOIN Tipi_Notifiche t ON n.ID_tipo = t.ID_tipo
                WHERE n.ID_notifica = ?
                <sql:param value="${ID_notifica}" />
            </sql:query>

            <c:choose>
                <c:when test="${not empty notificaInfo.rows}">
                    <c:set var="row" value="${notificaInfo.rows[0]}" />
                    <c:set var="id_risorsa" value="${row.ID_risorsa}" />
                    <c:set var="pagina_dest" value="${row.Pagina}" />

                    <p>-> Trovata notifica: <b>ID_risorsa</b> = [${id_risorsa}], <b>Pagina</b> = [${pagina_dest}]</p>

                    <c:choose>
                        <c:when test="${pagina_dest == 'info_paziente.jsp'}">
                            <sql:query var="qAssoc">
                                SELECT ID_pz FROM Associazioni_KC_PZ WHERE ID_associazione = ?
                                <sql:param value="${id_risorsa}" />
                            </sql:query>
                            <p style="color: blue;"><b>[SOTTO-RAMO A]</b> info_paziente.jsp -> ID_pz = [${qAssoc.rows[0].ID_pz}], id_associazione = [${id_risorsa}]</p>
                        </c:when>

                        <c:when test="${pagina_dest == 'diario_pagina.jsp'}">
                            <sql:query var="rset_Diario">
                                SELECT Data_pagina, ID_pz FROM Pagine_Diario WHERE ID_pagina = ?
                                <sql:param value="${id_risorsa}" />
                            </sql:query>
                            <p style="color: blue;"><b>[SOTTO-RAMO B]</b> diario_pagina.jsp -> page_date = [${rset_Diario.rows[0].Data_pagina}], id_paziente = [${rset_Diario.rows[0].ID_pz}] (aggiunto solo se ruolo != PZ)</p>
                        </c:when>

                        <c:when test="${pagina_dest == 'annotazioni.jsp'}">
                            <p style="color: blue;"><b>[SOTTO-RAMO C]</b> annotazioni.jsp -> id_pagina = [${id_risorsa}]</p>
                        </c:when>

                        <c:when test="${pagina_dest == 'v_referto.jsp'}">
                            <sql:query var="rset_Visita">
                                SELECT p.ID_pz 
                                FROM Visite v 
                                JOIN Prenotazioni p ON v.ID_prenotazione = p.ID_prenotazione 
                                WHERE v.ID_visita = ?
                                <sql:param value="${id_risorsa}" />
                            </sql:query>
                            <p style="color: blue;"><b>[SOTTO-RAMO D]</b> v_referto.jsp -> id_visita = [${id_risorsa}], id_pz = [${rset_Visita.rows[0].ID_pz}]</p>
                        </c:when>

                        <c:when test="${pagina_dest == 'dettaglio_prenotazione.jsp'}">
                            <p style="color: blue;"><b>[SOTTO-RAMO E]</b> dettaglio_prenotazione.jsp -> id_prenotazione = [${id_risorsa}]</p>
                        </c:when>

                        <c:when test="${pagina_dest == 'scheda_alimento.jsp'}">
                            <sql:query var="rset_alimentoP">
                                SELECT ap.ID_pz 
                                FROM Alimenti_Personalizzati ap 
                                WHERE ap.ID_alimento = ?
                                <sql:param value="${id_risorsa}" />
                            </sql:query>
                            <p style="color: blue;"><b>[SOTTO-RAMO F]</b> scheda_alimento.jsp -> id_alimento = [${id_risorsa}], id_pz = [${rset_alimentoP.rows[0].ID_pz}]</p>
                        </c:when>

                        <c:otherwise>
                            <p style="color: orange;"><b>[SOTTO-RAMO OTHERWISE]</b> Redirect generico a [${pagina_dest}] con id = [${id_risorsa}]</p>
                        </c:otherwise>
                    </c:choose>
                </c:when>

                <c:otherwise>
                    <p style="color: red;"><b>[ERRORE]</b> Nessuna riga trovata nella JOIN tra Notifiche e Tipi_Notifiche per ID_notifica = [${ID_notifica}]</p>
                </c:otherwise>
            </c:choose>
        </c:when>

        <%-- 2. SEGNA SINGOLA NOTIFICA COME LETTA --%>
        <c:when test="${action == 's_read' && not empty ID_notifica}">
            <p style="color: green;"><b>[RAMO 2]</b> Entrato in: action == 's_read'</p>
        </c:when>

        <%-- 3. ELIMINA SINGOLA NOTIFICA --%>
        <c:when test="${action == 'delete' && not empty ID_notifica}">
            <p style="color: green;"><b>[RAMO 3]</b> Entrato in: action == 'delete'</p>
        </c:when>

        <%-- 4. ELIMINA TUTTE --%>
        <c:when test="${all_action == 'all_delete' && not empty user.ID}">
            <p style="color: green;"><b>[RAMO 4]</b> Entrato in: all_action == 'all_delete'</p>
        </c:when>

        <%-- 5. SEGNA TUTTE COME LETTE --%>
        <c:when test="${all_action == 'all_s_as_view' && not empty user.ID}">
            <p style="color: green;"><b>[RAMO 5]</b> Entrato in: all_action == 'all_s_as_view'</p>
        </c:when>

        <%-- 6. DEFAULT / CAMBIO FILTRO --%>
        <c:otherwise>
            <p style="color: red;"><b>[RAMO 6 - OTHERWISE]</b> Nessuna condizione verificata (Forward a notifiche.jsp)</p>
        </c:otherwise>

    </c:choose>

    <br>
    <a href="notifiche.jsp">Torna a notifiche.jsp</a>
</body>
</html>
