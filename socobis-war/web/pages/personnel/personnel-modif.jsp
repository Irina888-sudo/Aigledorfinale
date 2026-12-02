<%-- 
    Document   : client-modif
    Created on : 22 mars 2024, 14:50:40
    Author     : SAFIDY
--%>


<%@page import="personnel.Personnel"%>
<%@ page import="user.*"%>
<%@ page import="bean.*"%>
<%@ page import="utilitaire.*"%>
<%@ page import="affichage.*"%>
<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>

<%
    Personnel  t = new Personnel();
      String  mapping = "personnel.Personnel",
            nomtable = "Personnel",
            apres = "personnel/personnel-fiche.jsp",
            titre = "Modification Personnel";
    PageUpdate pu = new PageUpdate(t, request, (user.UserEJB) session.getValue("u"));
    pu.setLien((String) session.getValue("lien"));
    pu.setTitre(titre);
    pu.getFormu().getChamp("telephone").setLibelle("T&eacute;l&eacute;phone");
    String lien = (String) session.getValue("lien");
    String id=pu.getBase().getTuppleID();

    pu.getFormu().getChamp("id").setAutre("readonly");
    pu.preparerDataFormu();

    // NOUVEAU : poste actuel (information seulement : il se change depuis la fiche, pour garder l'historique)
    String libPoste = null;
    boolean actif = false;
    Connection cp = null;
    try {
        cp = new UtilDB().GetConn();
        try (PreparedStatement ps = cp.prepareStatement(
                "SELECT p.IDPOSTE, po.VAL FROM PERSONNEL p LEFT JOIN POSTE po ON po.ID = p.IDPOSTE WHERE p.ID = ?")) {
            ps.setString(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && rs.getString(1) != null && !rs.getString(1).trim().isEmpty()) {
                    actif = true;
                    libPoste = rs.getString(2) != null ? rs.getString(2) : rs.getString(1);
                }
            }
        }
    } finally {
        if (cp != null) cp.close();
    }
%>
<div class="content-wrapper">
    <div class="row">
        <div class="col-md-3"></div>
        <div class="col-md-6">
            <div class="box-fiche">
                <div class="box">
                    <div class="box-title with-border">
                    <h1 class="box-title"><a href="<%= lien + "?but=personnel/personnel-fiche.jsp&id=" + id %>"><i class="fa fa-arrow-circle-left"></i></a><%=pu.getTitre()%></h1>
                    </div>

                    <!-- NOUVEAU : rappel du poste + lien vers le changement de poste -->
                    <div class="alert alert-info" style="margin: 10px">
                        Poste actuel : <b><%= actif ? libPoste.replace("<", "&lt;") : "aucun (inactif)" %></b>
                        <span class="label <%= actif ? "label-success" : "label-danger" %>"><%= actif ? "Actif" : "Inactif" %></span>
                        <a class="pull-right" href="<%= lien + "?but=personnel/personnel-fiche.jsp&id=" + id + "#changer-poste" %>">Changer de poste</a>
                    </div>

                    <form action="<%= lien %>?but=apresTarif.jsp&id=<%out.print(request.getParameter("id"));%>" method="post">
                        <%
                            out.println(pu.getFormu().getHtmlInsert());
                        %>
                        <div class="row">
                            <div class="col-md-11">
                                <button class="btn btn-primary pull-right" name="Submit2" type="submit">Valider</button>
                            </div>
                            <br><br> 
                        </div>
                        <input name="acte" type="hidden" id="acte" value="update">
                        <input name="bute" type="hidden" id="bute" value="<%=apres%>">
                        <input name="classe" type="hidden" id="classe" value="<%=mapping%>">
                        <input name="rajoutLien" type="hidden" id="rajoutLien" value="id-<%out.print(request.getParameter("id"));%>" >
                        <input name="nomtable" type="hidden" id="nomtable" value="<%=nomtable%>">
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
