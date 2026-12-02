<%--
  Created by IntelliJ IDEA.
  User: tokiniaina_judicael
  Date: 3/5/25
  Time: 2:28 PM
  To change this template use File | Settings | File Templates.
--%>

<%@page import="affichage.PageRecherche"%>
<%@page import="personnel.Personnel"%>
<%@page import="utilitaire.UtilDB"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>

<% try{
    Personnel t = new Personnel();
    t.setNomTable("Personnel");
    String listeCrt[] = {"id","nom","telephone","adresse","remarque","compte"};
    String listeInt[] = {};
    String libEntete[] = {"id","nom","telephone","adresse","remarque","compte"};
    PageRecherche pr = new PageRecherche(t, request, listeCrt, listeInt, 3, libEntete, libEntete.length);
    pr.setTitre("Liste Personnel");
    pr.getFormu().getChamp("telephone").setLibelle("T&eacute;l&eacute;phone");
    pr.setUtilisateur((user.UserEJB) session.getValue("u"));
    pr.setLien((String) session.getValue("lien"));
    pr.setApres("personnel/personnel-liste.jsp");

    // NOUVEAU : filtre Statut (actif = a un poste, inactif = sans poste)
    String statut = request.getParameter("statut");
    if ("actif".equals(statut)) {
        pr.setAWhere(" and IDPOSTE is not null");
    } else if ("inactif".equals(statut)) {
        pr.setAWhere(" and IDPOSTE is null");
    }

    // compteurs
    int nbActifs = 0, nbInactifs = 0;
    Connection cc = null;
    try {
        cc = new UtilDB().GetConn();
        try (PreparedStatement ps = cc.prepareStatement("SELECT COUNT(IDPOSTE), COUNT(*) FROM PERSONNEL");
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) { nbActifs = rs.getInt(1); nbInactifs = rs.getInt(2) - nbActifs; }
        }
    } finally {
        if (cc != null) cc.close();
    }

    String[] colSomme = null;
    pr.creerObjetPage(libEntete, colSomme);
    //Definition des lienTableau et des colonnes de lien

    String lienTableau[] = {pr.getLien() + "?but=personnel/personnel-fiche.jsp"};
    String colonneLien[] = {"id"};
    pr.getTableau().setLien(lienTableau);
    pr.getTableau().setColonneLien(colonneLien);

    //Definition des libelles à afficher
    String libEnteteAffiche[] = {"ID","nom","t&eacute;l&eacute;phone","adresse","remarque","compte"};
    pr.getTableau().setLibelleAffiche(libEnteteAffiche);
    String base = pr.getLien() + "?but=personnel/personnel-liste.jsp";
%>

<div class="content-wrapper">
    <section class="content-header">
        <h1><%= pr.getTitre() %></h1>
    </section>
    <section class="content">

        <a href="module.jsp?but=personnel/personnel-saisie.jsp" class="card col-md-4"> + Nouveau personnel</a>

        <!-- NOUVEAU : filtre par statut -->
        <div class="btn-group" style="margin-bottom: 10px">
            <a class="btn <%= statut == null ? "btn-primary" : "btn-default" %>" href="<%= base %>">Tous (<%= nbActifs + nbInactifs %>)</a>
            <a class="btn <%= "actif".equals(statut) ? "btn-success" : "btn-default" %>" href="<%= base %>&statut=actif">Actifs (<%= nbActifs %>)</a>
            <a class="btn <%= "inactif".equals(statut) ? "btn-danger" : "btn-default" %>" href="<%= base %>&statut=inactif">Inactifs (<%= nbInactifs %>)</a>
        </div>
        <form action="<%=pr.getLien()%>?but=<%= pr.getApres() %>" method="post">
            <%
                out.println(pr.getFormu().getHtmlEnsemble());
            %>
        </form>
        <%
            out.println(pr.getTableauRecap().getHtml());%>
        <br>
        <%
            out.println(pr.getTableau().getHtml());
            out.println(pr.getBasPage());
        %>
    </section>
</div>
<%
    }catch(Exception e){

        e.printStackTrace();
    }
%>
