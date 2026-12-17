package xbol.oracle.apps.eam.workorder.webui;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import oracle.apps.eam.toolbelt.webui.Util;
import oracle.apps.eam.workorder.webui.WOSearchResultsCO;
import oracle.apps.fnd.framework.OAViewObject;
import oracle.apps.fnd.framework.server.OADBTransaction;
import oracle.apps.fnd.framework.webui.OAPageContext;
import oracle.apps.fnd.framework.webui.beans.OAWebBean;

public class XxWOSearchResultsCOEx extends WOSearchResultsCO
{
    public void processRequest(OAPageContext pageContext, OAWebBean webBean)
    {
        super.processRequest(pageContext, webBean);
        OAViewObject WOSearchCtrlVO = (OAViewObject)pageContext.getApplicationModule(webBean).findViewObject("WOSearchCtrlVO");
        String whereClause = WOSearchCtrlVO.getWhereClause();
        if(Util.setWODetailsMode(pageContext, null, null, null) == 0)
        {
            webBean.findChildRecursive("column11").setRendered(false);
            webBean.findChildRecursive("createWO").setRendered(false);
            if(whereClause == null)
            {
                WOSearchCtrlVO.setWhereClause("code <> :2");
                WOSearchCtrlVO.setWhereClauseParam(1, "1");
                WOSearchCtrlVO.executeQuery();
            }
        }
        else if(whereClause == null)
        {
            WOSearchCtrlVO.setWhereClause("code <> :2");
            WOSearchCtrlVO.setWhereClauseParam(1, "1");
            WOSearchCtrlVO.executeQuery();
        }
    }

    public void processFormRequest(OAPageContext pageContext, OAWebBean webBean)
    {
        String proveedorNombre = pageContext.getParameter("ProveedorNombreMT");
        String proveedorId = null;
        if(proveedorNombre != null && !proveedorNombre.trim().isEmpty())
            proveedorId = getVendorIdByName(pageContext, webBean, proveedorNombre.trim());

        super.processFormRequest(pageContext, webBean);

        if(proveedorId != null && !proveedorId.trim().isEmpty())
        {
            OAViewObject woVO = (OAViewObject)pageContext.getApplicationModule(webBean).findViewObject("WorkOrderResultsVO");
            if(woVO != null)
            {
                String existingWhere = woVO.getWhereClause();
                String subq = "wip_entity_id IN (SELECT wip_entity_id FROM wip_discrete_jobs WHERE attribute3 = '" + proveedorId.trim() + "')";
                if(existingWhere != null && existingWhere.trim().length() > 0)
                    woVO.setWhereClause(existingWhere + " AND " + subq);
                else
                    woVO.setWhereClause(subq);
                woVO.executeQuery();
            }
        }
    }

    private String getVendorIdByName(OAPageContext pageContext, OAWebBean webBean, String vendorName)
    {
        String vendorId = null;
        try
        {
            OADBTransaction tx = pageContext.getApplicationModule(webBean).getOADBTransaction();
            Connection conn = tx.getJdbcConnection();
            String sql = "SELECT vendor_id FROM po_vendors WHERE upper(vendor_name) = upper(?) AND enabled_flag = 'Y' AND rownum = 1";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, vendorName);
            ResultSet rs = stmt.executeQuery();
            if(rs.next())
                vendorId = rs.getString("vendor_id");
            rs.close();
            stmt.close();
        }
        catch(Exception e) { }
        return vendorId;
    }
}
