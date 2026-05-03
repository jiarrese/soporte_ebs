// Decompiled by Jad v1.5.8g. Copyright 2001 Pavel Kouznetsov.
// Jad home page: http://www.kpdus.com/jad.html
// Decompiler options: packimports(3) 
// Source File Name:   XxWOSearchResultsCOEx.java

package xbol.oracle.apps.eam.workorder.webui;

import oracle.apps.eam.toolbelt.webui.Util;
import oracle.apps.eam.workorder.webui.WOSearchResultsCO;
import oracle.apps.fnd.framework.OAApplicationModule;
import oracle.apps.fnd.framework.OAViewObject;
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
        } else
        if(whereClause == null)
        {
            WOSearchCtrlVO.setWhereClause("code <> :2");
            WOSearchCtrlVO.setWhereClauseParam(1, "1");
            WOSearchCtrlVO.executeQuery();
        }
    }

    public XxWOSearchResultsCOEx()
    {
    }
}
