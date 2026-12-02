<%--
  Created by IntelliJ IDEA.
  User: tokiniaina_judicael
  Date: 3/5/25
  Time: 2:43 PM
  To change this template use File | Settings | File Templates.
--%>
<%--
    Document   : page-fiche-simple
    Created on : 9 mars 2023, 10:08:42
    Author     : BICI
--%>
<%@ page import="personnel.Personnel" %>
<%@ page import="user.*" %>
<%@ page import="bean.*" %>
<%@ page import="utilitaire.*" %>
<%@ page import="affichage.*" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Types" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%!
    // protège l'affichage (évite que du texte saisi casse la page)
    static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
  try {
    Personnel t = new Personnel();
    t.setNomTable("Personnel");
    PageConsulte pc = new PageConsulte(t, request, (user.UserEJB) session.getValue("u"));
    String id = pc.getBase().getTuppleID();
    pc.setTitre("Fiche Personnel");
    pc.getChampByName("telephone").setLibelle("T&eacute;l&eacute;phone");
    String lien = (String) session.getValue("lien");
    String pageModif = "personnel/personnel-modif.jsp";
    String urlFiche = lien + "?but=personnel/personnel-fiche.jsp&id=" + id;

    // ========== 1) TRAITEMENT du formulaire "Changer de poste" ==========
    String message = null;
    boolean ok = false;
    if ("1".equals(request.getParameter("changerPoste")) && "POST".equalsIgnoreCase(request.getMethod())) {
        Connection c = null;
        try {
            c = new UtilDB().GetConn();
            c.setAutoCommit(false);                       // tout ou rien

            String nouveau = request.getParameter("nouveauPoste");
            if (nouveau != null && nouveau.trim().isEmpty()) nouveau = null;

            // poste actuel lu EN BASE (on ne fait pas confiance au formulaire)
            String ancien = null;
            try (PreparedStatement ps = c.prepareStatement("SELECT IDPOSTE FROM PERSONNEL WHERE ID = ?")) {
                ps.setString(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) throw new Exception("Personnel introuvable");
                    ancien = rs.getString(1);
                }
            }
            if (ancien != null && ancien.trim().isEmpty()) ancien = null;

            if ((ancien == null && nouveau == null) || (ancien != null && ancien.equals(nouveau)))
                throw new Exception("Aucun changement : le personnel est déjà dans cette situation");

            String dateStr = request.getParameter("dateChangement");
            java.sql.Date daty = (dateStr == null || dateStr.trim().isEmpty())
                    ? new java.sql.Date(System.currentTimeMillis()) : java.sql.Date.valueOf(dateStr);

            // a) l'historique
            try (PreparedStatement ps = c.prepareStatement(
                    "INSERT INTO PERSONNELPOSTEHISTO (ID, IDPERSONNEL, IDPOSTEANCIEN, IDPOSTENOUVEAU, DATY, REMARQUE) "
                  + "VALUES ('PPH' || LPAD(nextval('seq_personnelpostehisto')::text, 6, '0'), ?, ?, ?, ?, ?)")) {
                ps.setString(1, id);
                if (ancien == null) ps.setNull(2, Types.VARCHAR); else ps.setString(2, ancien);
                if (nouveau == null) ps.setNull(3, Types.VARCHAR); else ps.setString(3, nouveau);
                ps.setDate(4, daty);
                ps.setString(5, request.getParameter("motif"));
                ps.executeUpdate();
            }
            // b) le poste actuel (vide => inactif)
            try (PreparedStatement ps = c.prepareStatement("UPDATE PERSONNEL SET IDPOSTE = ? WHERE ID = ?")) {
                if (nouveau == null) ps.setNull(1, Types.VARCHAR); else ps.setString(1, nouveau);
                ps.setString(2, id);
                ps.executeUpdate();
            }
            c.commit();
            ok = true;
        } catch (Exception ex) {
            if (c != null) c.rollback();
            message = ex.getMessage();
        } finally {
            if (c != null) c.close();
        }
    }
    if (ok) {   // on recharge la fiche en GET (évite de renvoyer le formulaire si on actualise)
%>
<script language="JavaScript"> document.location.replace("<%= urlFiche %>"); </script>
<%
    }

    // ========== 2) LECTURE : poste actuel, liste des postes, historique ==========
    String idPosteActuel = null, libPosteActuel = null;
    List<String[]> postes = new ArrayList<String[]>();
    List<String[]> histo = new ArrayList<String[]>();
    Connection cl = null;
    try {
        cl = new UtilDB().GetConn();
        try (PreparedStatement ps = cl.prepareStatement(
                "SELECT p.IDPOSTE, po.VAL FROM PERSONNEL p LEFT JOIN POSTE po ON po.ID = p.IDPOSTE WHERE p.ID = ?")) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) { idPosteActuel = rs.getString(1); libPosteActuel = rs.getString(2); }
            }
        }
        try (PreparedStatement ps = cl.prepareStatement("SELECT ID, VAL FROM POSTE ORDER BY VAL");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) postes.add(new String[]{rs.getString(1), rs.getString(2)});
        }
        try (PreparedStatement ps = cl.prepareStatement(
                "SELECT h.DATY, h.IDPOSTEANCIEN, anc.VAL, h.IDPOSTENOUVEAU, nou.VAL, h.REMARQUE "
              + "FROM PERSONNELPOSTEHISTO h "
              + "LEFT JOIN POSTE anc ON anc.ID = h.IDPOSTEANCIEN "
              + "LEFT JOIN POSTE nou ON nou.ID = h.IDPOSTENOUVEAU "
              + "WHERE h.IDPERSONNEL = ? ORDER BY h.DATY DESC, h.ID DESC")) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                java.text.SimpleDateFormat fmt = new java.text.SimpleDateFormat("dd/MM/yyyy");
                while (rs.next()) {
                    String idAnc = rs.getString(2), libAnc = rs.getString(3);
                    String idNou = rs.getString(4), libNou = rs.getString(5);
                    String type = (idAnc == null) ? "Affectation"
                                : (idNou == null) ? "Fin de poste (inactif)" : "Changement de poste";
                    histo.add(new String[]{
                        rs.getDate(1) == null ? "" : fmt.format(rs.getDate(1)),
                        type, libAnc == null ? "-" : libAnc, libNou == null ? "-" : libNou,
                        rs.getString(6) });
                }
            }
        }
    } finally {
        if (cl != null) cl.close();
    }
    boolean actif = idPosteActuel != null && !idPosteActuel.trim().isEmpty();
    String today = new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date());
%>
<div class="content-wrapper">
  <h1 class="box-title">
    <a href="<%= lien + "?but=personnel/personnel-liste.jsp" %>"><i class="fa fa-arrow-circle-left"></i></a>
    <%= pc.getTitre() %>
    <span class="label <%= actif ? "label-success" : "label-danger" %>"><%= actif ? "Actif" : "Inactif" %></span>
  </h1>
  <div class="row">
    <div class="col-md-12">
      <div class="box-fiche">
        <div class="box">
          <div class="box-body">
            <% out.println(pc.getHtml()); %>
            <p><b>Poste actuel :</b> <%= actif ? esc(libPosteActuel != null ? libPosteActuel : idPosteActuel) : "aucun (personnel inactif)" %></p>
            <br/>
            <div class="box-footer">
              <a class="btn btn-secondary pull-right" href="<%= lien + "?but=" + pageModif + "&id=" + id %>"
                 style="margin-right: 10px">Modifier</a>
              <a class="btn btn-primary pull-right" href="#changer-poste" style="margin-right: 10px">Changer de poste</a>
            </div>
            <br/>
          </div>
        </div>
      </div>

      <% if (message != null) { %>
      <div class="alert alert-danger"><%= esc(message) %></div>
      <% } %>

      <!-- CHANGER DE POSTE -->
      <div class="box" id="changer-poste">
        <div class="box-header with-border"><h3 class="box-title">Changer de poste</h3></div>
        <div class="box-body">
          <form action="<%= urlFiche %>" method="post">
            <input type="hidden" name="changerPoste" value="1">
            <div class="row">
              <div class="col-md-4">
                <label>Nouveau poste</label>
                <select name="nouveauPoste" class="form-control">
                  <option value="">- Aucun poste (le personnel devient inactif) -</option>
                  <% for (String[] p : postes) { %>
                  <option value="<%= esc(p[0]) %>" <%= p[0].equals(idPosteActuel) ? "selected" : "" %>><%= esc(p[1]) %></option>
                  <% } %>
                </select>
              </div>
              <div class="col-md-3">
                <label>Date du changement</label>
                <input type="date" name="dateChangement" class="form-control" value="<%= today %>">
              </div>
              <div class="col-md-5">
                <label>Motif</label>
                <input type="text" name="motif" class="form-control" maxlength="500">
              </div>
            </div>
            <br/>
            <button type="submit" class="btn btn-primary pull-right">Valider le changement</button>
            <br/><br/>
          </form>
        </div>
      </div>

      <!-- HISTORIQUE -->
      <div class="box">
        <div class="box-header with-border"><h3 class="box-title">Historique des postes</h3></div>
        <div class="box-body">
          <% if (histo.isEmpty()) { %>
          <div style="text-align: center;"><h4>Aucun mouvement enregistr&eacute;</h4></div>
          <% } else { %>
          <table class="table table-bordered table-striped">
            <thead><tr><th>Date</th><th>Mouvement</th><th>Ancien poste</th><th>Nouveau poste</th><th>Motif</th></tr></thead>
            <tbody>
            <% for (String[] h : histo) { %>
              <tr><td><%= esc(h[0]) %></td><td><%= esc(h[1]) %></td><td><%= esc(h[2]) %></td>
                  <td><%= esc(h[3]) %></td><td><%= esc(h[4]) %></td></tr>
            <% } %>
            </tbody>
          </table>
          <% } %>
        </div>
      </div>
    </div>
  </div>
</div>
<%
  } catch (Exception e) {
    e.printStackTrace();
  } %>
