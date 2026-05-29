// Decompiled by Jad v1.5.8g. Copyright 2001 Pavel Kouznetsov.
// Jad home page: http://www.kpdus.com/jad.html
// Decompiler options: packimports(3) 
// Source File Name:   XxCreateUpdateWOCOEx.java

package xbol.oracle.apps.eam.workorder.webui;

import oracle.apps.eam.workorder.webui.CreateUpdateWOCO;
import oracle.apps.fnd.framework.webui.OAPageContext;
import oracle.apps.fnd.framework.webui.beans.OAWebBean;
import oracle.apps.fnd.framework.webui.beans.message.OAMessageChoiceBean;
import oracle.apps.fnd.framework.webui.beans.message.OAMessageStyledTextBean;

public class XxCreateUpdateWOCOEx extends CreateUpdateWOCO
{

    public void processRequest(OAPageContext pageContext, OAWebBean webBean)
    {
        super.processRequest(pageContext, webBean);
        if(pageContext.getParameter("UpdateWO") != null)
        {
            OAMessageStyledTextBean workOrderBean = (OAMessageStyledTextBean)webBean.findChildRecursive("WipEntityNameDisp");
            if(workOrderBean != null)
            {
                String workOrder = workOrderBean.getValue(pageContext).toString();
                if(isNumeric(workOrder))
                {
                    OAMessageChoiceBean workOrderTypeBean = (OAMessageChoiceBean)webBean.findChildRecursive("WorkOrderType");
                    OAMessageChoiceBean statusTypeBean = (OAMessageChoiceBean)webBean.findChildRecursive("Status");
                    if(statusTypeBean != null)
                    {
                        String status = statusTypeBean.getValue(pageContext).toString();
                        if(workOrderTypeBean != null && status.equals("1"))
                            workOrderTypeBean.setValue(pageContext, "30");
                    }
                }
            }
        }
    }

    public static boolean isNumeric(String str)
    {
        return str.matches("-?\\d+(\\.\\d+)?");
    }

    public XxCreateUpdateWOCOEx()
    {
    }
}
