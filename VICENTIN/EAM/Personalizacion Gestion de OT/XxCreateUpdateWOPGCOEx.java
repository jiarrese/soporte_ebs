// Decompiled by Jad v1.5.8g. Copyright 2001 Pavel Kouznetsov.
// Jad home page: http://www.kpdus.com/jad.html
// Decompiler options: packimports(3) 
// Source File Name:   XxCreateUpdateWOPGCOEx.java

package xbol.oracle.apps.eam.workorder.webui;

import java.io.*;
import java.sql.*;
import oracle.apps.eam.workorder.server.WOCreateUpdateAMImpl;
import oracle.apps.eam.workorder.server.WOCreateUpdateVOImpl;
import oracle.apps.eam.workorder.webui.CreateUpdateWOPGCO;
import oracle.apps.fnd.framework.OAException;
import oracle.apps.fnd.framework.server.OADBTransaction;
import oracle.apps.fnd.framework.webui.OAPageContext;
import oracle.apps.fnd.framework.webui.beans.OAWebBean;
import oracle.apps.fnd.framework.webui.beans.form.OAFormValueBean;
import oracle.apps.fnd.framework.webui.beans.message.OAMessageStyledTextBean;
import oracle.jbo.Row;

public class XxCreateUpdateWOPGCOEx extends CreateUpdateWOPGCO
{

    public void processRequest(OAPageContext pageContext, OAWebBean webBean)
    {
        super.processRequest(pageContext, webBean);
        String reqId = pageContext.getParameter("ReqId");
        String updateWO = pageContext.getParameter("UpdateWO");
        String createWO = pageContext.getParameter("CreateWO");
        String eamAssetNumber = pageContext.getParameter("EamAssetNumber");
        String instanceId = pageContext.getParameter("instanceId");
        // Limpiar fechas por defecto en creacion nueva
        if(createWO != null && !createWO.trim().isEmpty() &&
           updateWO == null && reqId == null)
        {
            WOCreateUpdateAMImpl am2 = (WOCreateUpdateAMImpl)pageContext.getApplicationModule(webBean);
            Row reqRow2 = initializeReqVO(am2);
            if(reqRow2 != null)
            {
                reqRow2.setAttribute("ScheduledStartDate", null);
                reqRow2.setAttribute("ScheduledCompletionDate", null);
            }
        }
        if(reqId != null && !reqId.trim().isEmpty() || updateWO != null && !updateWO.trim().isEmpty())
        {
            WOCreateUpdateAMImpl am = (WOCreateUpdateAMImpl)pageContext.getApplicationModule(webBean);
            Row reqRow = initializeReqVO(am);
            String parentAssetNumber = null;
            if(reqId != null && !reqId.trim().isEmpty())
            {
                parentAssetNumber = getParentAssetNumberWR(am, reqId);
                reqRow.setAttribute("Attribute2", parentAssetNumber);
            } else
            {
                Object attribute2 = reqRow.getAttribute("Attribute2");
                if(attribute2 != null)
                    parentAssetNumber = attribute2.toString();
            }
            updateParentBeans(webBean, parentAssetNumber);
        } else
        if(createWO != null && !createWO.trim().isEmpty() && eamAssetNumber != null && !eamAssetNumber.trim().isEmpty())
        {
            WOCreateUpdateAMImpl am = (WOCreateUpdateAMImpl)pageContext.getApplicationModule(webBean);
            Row reqRow = initializeReqVO(am);
            reqRow.setAttribute("ScheduledStartDate", null);
            reqRow.setAttribute("ScheduledCompletionDate", null);
            String parentAssetNumber = getParentAssetNumber(am, eamAssetNumber);
            reqRow.setAttribute("Attribute2", parentAssetNumber);
            updateParentBeans(webBean, parentAssetNumber);
        } else
        if(createWO != null && !createWO.trim().isEmpty() && instanceId != null && !instanceId.trim().isEmpty())
        {
            WOCreateUpdateAMImpl am = (WOCreateUpdateAMImpl)pageContext.getApplicationModule(webBean);
            Row reqRow = initializeReqVO(am);
            reqRow.setAttribute("ScheduledStartDate", null);
            reqRow.setAttribute("ScheduledCompletionDate", null);
            String parentAssetNumber = getParentAssetNumberInstId(am, instanceId);
            reqRow.setAttribute("Attribute2", parentAssetNumber);
            updateParentBeans(webBean, parentAssetNumber);
        }
    }

    public void processFormRequest(OAPageContext pageContext, OAWebBean webBean)
    {
        if(pageContext.getParameter("Apply") != null || pageContext.getParameter("Save") != null)
        {
            OAFormValueBean parentAssetNumberFV = (OAFormValueBean)webBean.findChildRecursive("XxParentAssetNumberFV");
            if(parentAssetNumberFV != null)
            {
                WOCreateUpdateAMImpl am = (WOCreateUpdateAMImpl)pageContext.getApplicationModule(webBean);
                WOCreateUpdateVOImpl woVO = (WOCreateUpdateVOImpl)am.findViewObject("WOCreateUpdateVO");
                Row reqRow = woVO.getCurrentRow();
                if(reqRow == null && woVO.isPreparedForExecution())
                    reqRow = woVO.first();
                try
                {
                    String parentAssetNumberFVString = parentAssetNumberFV.getValue(pageContext).toString();
                    reqRow.setAttribute("Attribute2", parentAssetNumberFVString);
                }
                catch(Exception e) { }
            }
        }
        super.processFormRequest(pageContext, webBean);
    }

    public void updateParentBeans(OAWebBean webBean, String parentAssetNumber)
    {
        OAFormValueBean parentAssetNumberFV = (OAFormValueBean)webBean.findChildRecursive("XxParentAssetNumberFV");
        if(parentAssetNumberFV != null)
            parentAssetNumberFV.setValue(parentAssetNumber);
        OAMessageStyledTextBean XxParentAssetNumber = (OAMessageStyledTextBean)webBean.findChildRecursive("XxParentAssetNumber");
        if(XxParentAssetNumber != null)
            XxParentAssetNumber.setText(parentAssetNumber);
    }

    public Row initializeReqVO(WOCreateUpdateAMImpl am)
    {
        WOCreateUpdateVOImpl woVO = (WOCreateUpdateVOImpl)am.findViewObject("WOCreateUpdateVO");
        Row reqRow = woVO.getCurrentRow();
        if(reqRow == null && woVO.isPreparedForExecution())
            reqRow = woVO.first();
        return reqRow;
    }

    public String getParentAssetNumberWR(WOCreateUpdateAMImpl am, String reqId)
    {
        String parentAssetNumber = null;
        try
        {
            OADBTransaction tx = am.getOADBTransaction();
            Connection pConnection = tx.getJdbcConnection();
            String query = (new StringBuilder()).append("select replace(attribute4, chr(13), '')   PARENT_ASSET_NUMBER \n  from wip_eam_work_requests        wewr \n where work_request_id              = '").append(reqId).append("' \n").toString();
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

    public String getParentAssetNumber(WOCreateUpdateAMImpl am, String eamAssetNumber)
    {
        String parentAssetNumber = null;
        try
        {
            OADBTransaction tx = am.getOADBTransaction();
            Connection pConnection = tx.getJdbcConnection();
            String query = (new StringBuilder()).append("select replace(cii_parent.instance_number, chr(13), '')   PARENT_ASSET_NUMBER \n  from csi_item_instances           cii \n      ,mtl_serial_numbers           msn \n      ,mtl_object_genealogy         mog \n      ,mtl_serial_numbers           msn_parent \n      ,csi_item_instances           cii_parent \n where cii.instance_number          = '").append(eamAssetNumber).append("'          \n").append("   and cii.inventory_item_id        = msn.inventory_item_id             \n").append("   and cii.serial_number            = msn.serial_number                 \n").append("   and msn.gen_object_id            = mog.object_id                (+)  \n").append("   and mog.parent_object_id         = msn_parent.gen_object_id     (+)  \n").append("   and mog.genealogy_type (+)       = 5                                 \n").append("   and sysdate >= nvl (mog.start_date_active(+), sysdate)               \n").append("   and sysdate <= nvl (mog.end_date_active(+), sysdate)                 \n").append("   and msn_parent.inventory_item_id = cii_parent.inventory_item_id (+)  \n").append("   and msn_parent.serial_number     = cii_parent.serial_number     (+)  \n").toString();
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

    public String getParentAssetNumberInstId(WOCreateUpdateAMImpl am, String instanceId)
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

    public XxCreateUpdateWOPGCOEx()
    {
    }
}