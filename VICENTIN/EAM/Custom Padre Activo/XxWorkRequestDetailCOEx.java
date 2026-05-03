// Decompiled by Jad v1.5.8g. Copyright 2001 Pavel Kouznetsov.
// Jad home page: http://www.kpdus.com/jad.html
// Decompiler options: packimports(3) 
// Source File Name:   XxWorkRequestDetailCOEx.java

package xbol.oracle.apps.eam.workrequest.webui;

import java.io.*;
import java.sql.*;
import oracle.apps.eam.workrequest.server.RequestDetailsVOImpl;
import oracle.apps.eam.workrequest.server.WorkRequestDetailAMImpl;
import oracle.apps.eam.workrequest.webui.WorkRequestDetailCO;
import oracle.apps.fnd.framework.OAException;
import oracle.apps.fnd.framework.server.OADBTransaction;
import oracle.apps.fnd.framework.webui.OAPageContext;
import oracle.apps.fnd.framework.webui.beans.OAWebBean;
import oracle.apps.fnd.framework.webui.beans.form.OAFormValueBean;
import oracle.apps.fnd.framework.webui.beans.message.OAMessageStyledTextBean;
import oracle.jbo.Row;

public class XxWorkRequestDetailCOEx extends WorkRequestDetailCO
{

    public void processRequest(OAPageContext pageContext, OAWebBean webBean)
    {
        super.processRequest(pageContext, webBean);
        String instanceId = pageContext.getParameter("instanceId");
        String eamWrRequestId = pageContext.getParameter("EamWrRequestId");
        if(instanceId != null && !instanceId.trim().isEmpty() || eamWrRequestId != null && !eamWrRequestId.trim().isEmpty())
        {
            WorkRequestDetailAMImpl am = (WorkRequestDetailAMImpl)pageContext.getApplicationModule(webBean);
            RequestDetailsVOImpl reqDetVO = (RequestDetailsVOImpl)am.findViewObject("RequestDetailsVO");
            Row reqRow = reqDetVO.getCurrentRow();
            if(reqRow == null && reqDetVO.isPreparedForExecution())
                reqRow = reqDetVO.first();
            String parentAssetNumber = null;
            if(instanceId != null && !instanceId.trim().isEmpty())
            {
                parentAssetNumber = getParentAssetNumber(am, instanceId);
                reqRow.setAttribute("Attribute4", parentAssetNumber);
            } else
            {
                //parentAssetNumber = reqRow.getAttribute("Attribute4").toString();
                Object attr4 = reqRow.getAttribute("Attribute4");
                parentAssetNumber = (attr4 != null) ? attr4.toString() : null;
            }
            OAFormValueBean parentAssetNumberFV = (OAFormValueBean)webBean.findChildRecursive("XxParentAssetNumberFV");
            if(parentAssetNumberFV != null)
                parentAssetNumberFV.setValue(parentAssetNumber);
            OAMessageStyledTextBean XxParentAssetNumber = (OAMessageStyledTextBean)webBean.findChildRecursive("XxParentAssetNumber");
            if(XxParentAssetNumber != null)
                XxParentAssetNumber.setText(parentAssetNumber);
        }
    }

    public void processFormRequest(OAPageContext pageContext, OAWebBean webBean)
    {
        if(pageContext.getParameter("FndApply") != null || pageContext.getParameter("FndSave") != null)
        {
            OAFormValueBean parentAssetNumberFV = (OAFormValueBean)webBean.findChildRecursive("XxParentAssetNumberFV");
            if(parentAssetNumberFV != null)
            {
                WorkRequestDetailAMImpl am = (WorkRequestDetailAMImpl)pageContext.getApplicationModule(webBean);
                RequestDetailsVOImpl reqDetVO = (RequestDetailsVOImpl)am.findViewObject("RequestDetailsVO");
                Row reqRow = reqDetVO.getCurrentRow();
                if(reqRow == null && reqDetVO.isPreparedForExecution())
                    reqRow = reqDetVO.first();
                try
                {
                    String parentAssetNumberFVString = parentAssetNumberFV.getValue(pageContext).toString();
                    reqRow.setAttribute("Attribute4", parentAssetNumberFVString);
                }
                catch(Exception e)
                {
                    reqRow.setAttribute("Attribute4", "");
                }
            }
        }
        super.processFormRequest(pageContext, webBean);
    }

    public String getParentAssetNumber(WorkRequestDetailAMImpl am, String instanceId)
    {
        String parentAssetNumber = null;
        try
        {
            OADBTransaction tx = am.getOADBTransaction();
            Connection pConnection = tx.getJdbcConnection();
            String query = (new StringBuilder()).append("select replace(cii_parent.instance_number, chr(13), '')   PARENT_ASSET_NUMBER \n  from csi_item_instances           cii \n      ,mtl_serial_numbers           msn \n      ,mtl_object_genealogy         mog \n      ,mtl_serial_numbers           msn_parent \n      ,csi_item_instances           cii_parent \n where cii.instance_id              = '").append(instanceId).append("'              \n").append("   and cii.inventory_item_id        = msn.inventory_item_id             \n").append("   and cii.serial_number            = msn.serial_number                 \n").append("   and msn.gen_object_id            = mog.object_id                (+)  \n").append("   and mog.parent_object_id         = msn_parent.gen_object_id     (+)  \n").append("   and mog.genealogy_type (+)       = 5                                 \n").append("   and sysdate >= nvl (mog.start_date_active(+), sysdate)               \n").append("   and sysdate <= nvl (mog.end_date_active(+), sysdate)                 \n").append("   and msn_parent.inventory_item_id = cii_parent.inventory_item_id (+)  \n").append("   and msn_parent.serial_number     = cii_parent.serial_number     (+)  \n").toString();
            PreparedStatement stmt = pConnection.prepareStatement(query);
            ResultSet resultset = stmt.executeQuery();
            if(resultset.next())
                parentAssetNumber = resultset.getString("PARENT_ASSET_NUMBER");
            else
                resultset.close();
        }
        catch(Exception e)
        {
            OAException oe = new OAException(e.getMessage());
            throw oe;
        }
        return parentAssetNumber;
    }

    public static void debug(String msg)
    {
        try
        {
            File file = new File("/tmp/mvesce/debug.txt");
            if(!file.exists())
                try
                {
                    file.createNewFile();
                }
                catch(IOException e) { }
            FileOutputStream fos = new FileOutputStream(file, true);
            msg = (new StringBuilder()).append(msg).append("\n").toString();
            fos.write(msg.getBytes());
            fos.flush();
            fos.close();
        }
        catch(IOException ioe)
        {
            System.out.println((new StringBuilder()).append("IOException : ").append(ioe).toString());
        }
    }

    public XxWorkRequestDetailCOEx()
    {
    }
}
