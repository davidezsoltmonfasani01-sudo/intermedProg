<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>

<c:if test="${empty user || (user.Ruolo != 'PZ' && user.Ruolo != 'KC')}">
    <c:set var="errmsg" value="Non hai i permessi per accedere a questa pagina." scope="request"/>
    <jsp:forward page="dispatch_home.jsp"/>
</c:if>

<c:choose>

    <%--RAMO KITCHEN COACH (KC) --%>
    <c:when test="${user.Ruolo == 'KC'}">
        <c:if test="${empty param.id_alimento || (param.action != 'approve_alimento' && param.action != 'reject_alimento')}">
            <c:set var="errmsg" value="Operazione non valida o parametri mancanti." scope="request"/>
            <jsp:forward page="dispatch_home.jsp"/>
        </c:if>

        <sql:query var="rset_alimento">
            SELECT ap.ID_PZ, a.*
            FROM Alimenti_Personalizzati ap
            INNER JOIN Alimenti a ON a.id = ap.ID_Alimento
            WHERE ap.ID_Alimento = ?
            AND a.personalizzato = 1
            AND ap.id_stato = 18
            <sql:param value="${param.id_alimento}"/>
        </sql:query>


        <c:if test="${empty rset_alimento.rows}">
            <c:set var="errmsg" value="Alimento non trovato, gia' valutato" scope="request"/>
            <jsp:forward page="dispatch_home.jsp"/>
        </c:if>

        <c:set var="ID_pz" value="${rset_alimento.rows[0].ID_PZ}"/>
        <%@ include file="check_kc.jspf" %>

        <c:choose>
            <%-- CONVALIDA ALIMENTO --%>
            <c:when test="${param.action == 'approve_alimento'}">
                <sql:update>
                    UPDATE Alimenti_Personalizzati
                    SET id_stato = 19,
                    data_approvazione = ?
                    WHERE ID_Alimento = ?
                    AND id_stato = 18
                    <sql:dateParam value="${dateTime_oggi}" type="timestamp" />
                    <sql:param value="${param.id_alimento}"/>
                </sql:update>

                <c:set var="notif_destinatario" value="${ID_pz}" scope="request" />
                <c:set var="notif_tipo" value="13" scope="request" />
                <c:set var="notif_risorsa" value="${param.id_alimento}" scope="request" />
                <%@ include file="notifiche_genera.jspf" %>
                <c:set var="okmsg" value="Alimento convalidato con successo." scope="request"/>
                <jsp:forward page="v_scheda_alimento.jsp">
                    <jsp:param name="id_alimento" value="${param.id_alimento}"/>
                </jsp:forward>
            </c:when>

            <%-- RIFIUTA ALIMENTO --%>
            <c:when test="${param.action == 'reject_alimento'}">
                <c:choose>
                    <c:when test="${empty param.motivazione_rifiuto}">
                        <c:set var="errmsg" value="E necessaria una motivazione per rifiutare l'alimento." scope="request"/>
                        <jsp:forward page="v_scheda_alimento.jsp">
                            <jsp:param name="id_alimento" value="${param.id_alimento}"/>
                        </jsp:forward>
                    </c:when>

                    <c:otherwise>
                        <sql:update>
                            UPDATE Alimenti_Personalizzati
                            SET id_stato = 20,
                            data_approvazione = ?,
                            motivazione_rifiuto = ?
                            WHERE ID_Alimento = ?
                            AND id_stato = 18
                            <sql:dateParam value="${dateTime_oggi}" type="timestamp" />
                            <sql:param value="${param.motivazione_rifiuto}"/>
                            <sql:param value="${param.id_alimento}"/>
                        </sql:update>

                        <c:set var="notif_destinatario" value="${ID_pz}" scope="request" />
                        <c:set var="notif_tipo" value="14" scope="request" />
                        <c:set var="notif_risorsa" value="${param.id_alimento}" scope="request" />
                        <%@ include file="notifiche_genera.jspf" %>
                        <c:set var="okmsg" value="Alimento rifiutato con successo." scope="request"/>
                        <jsp:forward page="v_scheda_alimento.jsp">
                            <jsp:param name="id_alimento" value="${param.id_alimento}"/>
                        </jsp:forward>
                    </c:otherwise>
                </c:choose>
            </c:when>
        </c:choose>
    </c:when>
    <%-- RAMO PAZIENTE (PZ) --%>
    <c:when test="${user.Ruolo == 'PZ'}">
        <c:choose>
            <%--  CREAZIONE NUOVO ALIMENTO (CON EVENTUALE SOSTITUZIONE) --%>
            <c:when test="${param.action == 'new_alimento'}">
                <c:set var="p" value="${empty param.proteine ? 0.0 : param.proteine}" />
                <c:set var="g" value="${empty param.lipidi ? 0.0 : param.lipidi}" />
                <c:set var="c" value="${empty param.glucidi ? 0.0 : param.glucidi}" />
                <c:set var="kcal" value="${empty param.energia ? -1.0 : param.energia}" />

                <c:choose>
                    <c:when test="${empty param.alimento || empty param.liquido || kcal < 0.0 || p < 0.0 || g < 0.0 || c < 0.0}">
                        <c:set var="errmsg" value="Compila il nome e inserisci valori numerici validi (maggiori o uguali a 0)." scope="request"/>
                        <jsp:forward page="g_alimento_pers.jsp">
                            <jsp:param name="id_tipo_pasto" value="${param.id_tipo_pasto}"/>
                            <jsp:param name="id_pagina" value="${param.id_pagina}"/>
                            <jsp:param name="id_elimina" value="${param.id_elimina}"/>
                            <jsp:param name="alimento" value="${param.alimento}"/>
                            <jsp:param name="energia" value="${param.energia}"/>
                            <jsp:param name="proteine" value="${param.proteine}"/>
                            <jsp:param name="lipidi" value="${param.lipidi}"/>
                            <jsp:param name="glucidi" value="${param.glucidi}"/>
                            <jsp:param name="liquido" value="${param.liquido}"/>
                        </jsp:forward>
                    </c:when>

                    <c:when test="${(p + g + c) > 100.0}">
                        <c:set var="errmsg" value="La somma di proteine, grassi e carboidrati non puo' superare i 100 g." scope="request"/>
                        <jsp:forward page="g_alimento_pers.jsp">
                            <jsp:param name="id_tipo_pasto" value="${param.id_tipo_pasto}"/>
                            <jsp:param name="id_pagina" value="${param.id_pagina}"/>
                            <jsp:param name="id_elimina" value="${param.id_elimina}"/>
                            <jsp:param name="alimento" value="${param.alimento}"/>
                            <jsp:param name="energia" value="${param.energia}"/>
                            <jsp:param name="proteine" value="${param.proteine}"/>
                            <jsp:param name="lipidi" value="${param.lipidi}"/>
                            <jsp:param name="glucidi" value="${param.glucidi}"/>
                            <jsp:param name="liquido" value="${param.liquido}"/>
                        </jsp:forward>
                    </c:when>

                    <c:otherwise>
                        <sql:transaction>
                            <sql:update>
                                INSERT INTO Alimenti (alimento, energia, proteine, lipidi, glucidi, liquido, personalizzato)
                                VALUES (?, ?, ?, ?, ?, ?, 1)
                                <sql:param value="${param.alimento}"/>
                                <sql:param value="${kcal}"/>
                                <sql:param value="${p}"/>
                                <sql:param value="${g}"/>
                                <sql:param value="${c}"/>
                                <sql:param value="${param.liquido == '1' ? 1 : 0}"/>
                            </sql:update>

                            <sql:query var="last_id">
                                SELECT LAST_INSERT_ID() AS nuovo_id
                            </sql:query>
                            <c:set var="nuovo_id_alimento" value="${last_id.rows[0].nuovo_id}" />

                            <sql:update>
                                INSERT INTO Alimenti_Personalizzati (ID_Alimento, ID_PZ, id_stato, data_creazione, data_approvazione)
                                VALUES (?, ?, 18, ?, NULL)
                                <sql:param value="${nuovo_id_alimento}"/>
                                <sql:param value="${user.ID}"/>
                                <sql:dateParam value="${dateTime_oggi}" type="timestamp" />
                            </sql:update>

                            <c:if test="${not empty param.id_elimina}">
                                <sql:query var="rset_del_check">
                                    SELECT COUNT(p.id_alimento) AS tot_porzioni
                                    FROM Alimenti_Personalizzati ap
                                    INNER JOIN Alimenti a ON a.id = ap.ID_Alimento
                                    LEFT JOIN Porzioni p ON p.ID_alimento = a.id
                                    WHERE ap.ID_Alimento = ?
                                    AND a.personalizzato = 1
                                    AND ap.ID_PZ = ?
                                    GROUP BY a.id
                                    <sql:param value="${param.id_elimina}"/>
                                    <sql:param value="${user.ID}"/>
                                </sql:query>

                                <c:choose>
                                    <c:when test="${not empty rset_del_check.rows && rset_del_check.rows[0].tot_porzioni == 0}">
                                        <sql:update>
                                            DELETE FROM Alimenti_Personalizzati
                                            WHERE ID_Alimento = ? AND ID_PZ = ?
                                            <sql:param value="${param.id_elimina}"/>
                                            <sql:param value="${user.ID}"/>
                                        </sql:update>

                                        <sql:update>
                                            DELETE FROM Alimenti
                                            WHERE id = ? AND personalizzato = 1
                                            <sql:param value="${param.id_elimina}"/>
                                        </sql:update>
                                    </c:when>
                                    <c:otherwise>
                                        <c:set var="errmsg" value="Nuovo alimento salvato, ma impossibile eliminare il precedente perche' presente nel Diario Alimentare." scope="request"/>
                                    </c:otherwise>
                                </c:choose>

                            </c:if>
                        </sql:transaction>

                        <%@ include file="current_kc.jspf" %>
                        <c:set var="notif_destinatario" value="${current_ID_KC}" scope="request" />
                        <c:set var="notif_tipo" value="12" scope="request" />
                        <c:set var="notif_risorsa" value="${nuovo_id_alimento}" scope="request" />
                        <%@ include file="notifiche_genera.jspf" %>
                        <c:set var="okmsg" value="Alimento personalizzato inserito e inviato al Kitchen Coach per la convalida." scope="request"/>
                        <jsp:forward page="v_scheda_alimento.jsp">
                            <jsp:param name="id_alimento" value="${nuovo_id_alimento}"/>
                            <jsp:param name="id_tipo_pasto" value="${param.id_tipo_pasto}"/>
                            <jsp:param name="id_pagina" value="${param.id_pagina}"/>
                        </jsp:forward>
                    </c:otherwise>
                </c:choose>
            </c:when>

            <%--  ELIMINAZIONE DIRETTA DA SCHEDA ALIMENTO --%>
            <c:when test="${param.action == 'delete_alimento'}">
                <c:if test="${empty param.id_alimento}">
                    <c:set var="errmsg" value="ID alimento mancante." scope="request"/>
                    <jsp:forward page="dispatch_home.jsp"/>
                </c:if>

                <sql:query var="rset_check_del">
                    SELECT COUNT(p.id_alimento) AS tot_porzioni
                    FROM Alimenti_Personalizzati ap
                    INNER JOIN Alimenti a ON a.id = ap.ID_Alimento
                    LEFT JOIN Porzioni p ON p.ID_alimento = a.id
                    WHERE ap.ID_Alimento = ?
                    AND a.personalizzato = 1
                    AND ap.ID_PZ = ?
                    GROUP BY a.id
                    <sql:param value="${param.id_alimento}"/>
                    <sql:param value="${user.ID}"/>
                </sql:query>

                <c:choose>
                    <c:when test="${empty rset_check_del.rows}">
                        <c:set var="errmsg" value="Alimento non trovato o non autorizzato." scope="request"/>
                        <jsp:forward page="dispatch_home.jsp"/>
                    </c:when>

                    <c:when test="${rset_check_del.rows[0].tot_porzioni > 0}">
                        <c:set var="errmsg" value="Impossibile eliminare: l'alimento e' gia' referenziato nel tuo Diario Alimentare." scope="request"/>
                        <jsp:forward page="v_scheda_alimento.jsp">
                            <jsp:param name="id_alimento" value="${param.id_alimento}"/>
                        </jsp:forward>
                    </c:when>

                    <c:otherwise>
                        <sql:transaction>
                            <sql:update>
                                DELETE FROM Alimenti_Personalizzati
                                WHERE ID_Alimento = ? AND ID_PZ = ?
                                <sql:param value="${param.id_alimento}"/>
                                <sql:param value="${user.ID}"/>
                            </sql:update>

                            <sql:update>
                                DELETE FROM Alimenti
                                WHERE id = ? AND personalizzato = 1
                                <sql:param value="${param.id_alimento}"/>
                            </sql:update>
                        </sql:transaction>

                        <c:set var="okmsg" value="Alimento eliminato correttamente." scope="request"/>
                        <jsp:forward page="dispatch_home.jsp"/>
                    </c:otherwise>
                </c:choose>
            </c:when>

            <c:otherwise>
                <c:set var="errmsg" value="Operazione non consentita." scope="request"/>
                <jsp:forward page="dispatch_home.jsp"/>
            </c:otherwise>
        </c:choose>
    </c:when>
    <c:otherwise>
        <c:set var="errmsg" value="Operazione non consentita." scope="request"/>
        <jsp:forward page="dispatch_home.jsp"/>
    </c:otherwise>
</c:choose>
