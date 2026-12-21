<%@ page session="true" language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://it.unipv.bmilab.uploadtags" prefix="upload" %>




<c:if test="${empty user || user.ID_stato != 2 || user.Ruolo == 'DS'}">
    <jsp:forward page="login.jsp"/>
</c:if>
<%@ include file="layout_top.jspf" %>

<tr>
                <td colspan="2">
                    <main class="feed">
                        <header class="feed-intro">
                            <h2>Fotobook Personale</h2>
                            <p>Carica qui le tue foto da condividere</p>
                        </header>
                        
                        <form action="a_gestione_foto.jsp?action=upload" method="post" enctype="multipart/form-data">
                        <section class="share-box" aria-labelledby="share-title">
                            <h3 class="share-title" id="share-title">Condividi una foto</h3>
                            <div class="share-fields">
                                <label class="share-field" for="photo-file">
                                    Scegli una foto
                                    <input  type="file" name="form_foto"  class="submit-btn" required>
                                </label>
                                <label class="share-field" for="photo-caption">
                                    Didascalia
                                    <textarea name="didascalia" rows="2"
                                        placeholder="Scrivi qualcosa sulla tua foto..."></textarea>
                                </label>
                                <input type="hidden" name="user_id" value="${user.ID}" >
                                <input type="hidden" name="action" value="upload" >
                                <input  class="submit-btn" type="submit" value="Pubblica foto" >
                            </div>
                        </section>
                        </form>

                        <sql:query var="rset_foto">
                            SELECT ID_foto, Percorso_file, Didascalia, Data_caricamento
                            FROM Foto_Fotobook, Utenti
                            WHERE Utenti.ID=ID_utente
                            AND Utenti.ID = ?
                            ORDER BY Data_caricamento DESC
                            <sql:param value="${user.ID}"/>
                        </sql:query>
                        
                        <c:choose>
                        <c:when test="${rset_foto.rowCount > 0}">
                       	<section class="post-list" aria-label="Foto condivise dall' utente">
                        <c:forEach var="foto" items="${rset_foto.rows}">
                        
                            <article class="post-card">
                                <img class="post-image" src="${foto.Percorso_file}"
                                    alt="Foto caricata dall'utente">
                                <form action="a_gestione_foto.jsp" method="post" onsubmit="return confirm('Vuoi eliminare definitivamente questo post?');">
                                    <input type="hidden" name="foto_id" value="${foto.ID_foto}">
                                    <div class="post-details">
                                    <p class="post-date"><fmt:formatDate value="${foto.Data_caricamento}" pattern="d MMMM yyyy" /></p>
                                    <p class="post-caption">${foto.Didascalia}</p>
                                    <input class="delete-button" type="submit" name="action" value="elimina" alt="Elimina foto">
                                </div>
                              </form>
                            </article>
                            </c:forEach>
                          </section>
                        </c:when>
                            <c:otherwise>
                                <p>Non hai ancora caricato foto nel tuo fotobook.</p>
                            </c:otherwise>
                      </c:choose>

                            
                        
                    </main>
                </td>
            </tr>







<%@ include file="layout_bottom.jspf" %>
