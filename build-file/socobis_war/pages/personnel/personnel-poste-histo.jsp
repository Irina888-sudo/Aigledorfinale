<%@page import="affichage.PageRecherche"%>
<%@page import="personnel.PersonnelPosteHistoLib"%>
<%
    try {
        PersonnelPosteHistoLib h = new PersonnelPosteHistoLib();      // vue personnelpostehistolib
        String listeCrt[] = {};
        String listeInt[] = {};
        String libEntete[] = {"daty", "typeMouvement", "idPosteAncienLib", "idPosteNouveauLib", "remarque"};
        PageRecherche pr = new PageRecherche(h, request, listeCrt, listeInt, 3, libEntete, libEntete.length);
        pr.setUtilisateur((user.UserEJB) session.getValue("u"));
        pr.setLien((String) session.getValue("lien"));
        String idPerso = request.getParameter("id");
        if (idPerso != null) {
            pr.setAWhere(" and idpersonnel='" + idPerso.replace("'", "''") + "'");   // même méthode que compte-magasin.jsp
        }
        pr.setNpp(1000);
        pr.creerObjetPage(libEntete, null);
        pr.getTableau().setLibelleAffiche(new String[]{"Date", "Mouvement", "Ancien poste", "Nouveau poste", "Motif"});
%>
<div class="box-body">
    <%
        if (pr.getTableau().getHtml() != null) {
            out.println(pr.getTableau().getHtml());
        } else {
    %>
    <div style="text-align: center;"><h4>Aucun mouvement enregistr&eacute;</h4></div>
    <% } %>
</div>
<%
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
