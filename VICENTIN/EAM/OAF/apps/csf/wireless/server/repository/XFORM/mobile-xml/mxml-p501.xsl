 <!-- $Header: mxml-p501.xsl 120.0.12010000.1 2009/07/24 13:23:48 htank noship $-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:p2g="http://www.oracle.com/XSL/Transform/java/oracle.panama.core.xform.XSLJava" exclude-result-prefixes="p2g">



   


<xsl:output indent="no" method="html" encoding="shift_jis"/>


<xsl:variable name="deviceclass">
  <xsl:choose>
    <xsl:when test="//_DeviceCategory">
      <xsl:value-of select="//_DeviceCategory"/>
    </xsl:when>
    <xsl:otherwise>
      <xsl:value-of select="'microbrowser'"/>
    </xsl:otherwise>
  </xsl:choose>
</xsl:variable>


<xsl:variable name="submitString">
  <xsl:value-of select="p2g:getLocalizedMessage('stylesheet.submit')"/>
</xsl:variable>


<xsl:variable name="backgroundColor" select="'#FFFFFF'"/>




<xsl:template match="/">
  <xsl:apply-templates select="//SimpleResult"/>
</xsl:template>




<xsl:template match="SimpleResult[not(@modality) or  @modality!='audio']">
  <html>
    <head>
      
      <xsl:variable name="titleVar">
        <xsl:value-of select="SimpleContainer[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]/SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]"/>  
      </xsl:variable>
      <xsl:if test="boolean(normalize-space($titleVar))">
        <title>
          <xsl:value-of select="$titleVar"/>
        </title>
      </xsl:if>
      
      <xsl:call-template name="renderRedirectMeta"/>
      <xsl:call-template name="renderCacheMeta"/>
      
      <xsl:for-each select="SimpleMeta[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:apply-templates select="." mode="render"/>
      </xsl:for-each>
    </head>
    <body>
      <xsl:attribute name="bgcolor">
        <xsl:value-of select="$backgroundColor"/>
      </xsl:attribute>
      
      <xsl:call-template name="recurseDownWithCheck"/>
    </body>
  </html>
</xsl:template>


<xsl:template name="renderRedirectMeta">
  <xsl:choose>
  <xsl:when test="SimpleTimer[not(@modality) or @modality!='audio'][@timer and (not(@deviceclass) or contains(@deviceclass,$deviceclass))]">
       <xsl:for-each select="SimpleTimer[not(@modality) or @modality!='audio'][@timer and (not(@deviceclass) or contains(@deviceclass,$deviceclass))]">
         <xsl:sort select="@timer" data-type="number" order="ascending"/>
         <xsl:if test="position() = 1">
            <xsl:variable name="theTarget">
               <xsl:call-template name="checkTarget"/>
            </xsl:variable>
            <meta content="{ceiling(@timer * 0.001)};url={$theTarget}" http-equiv="refresh"/> 
         </xsl:if>
       </xsl:for-each>         
  </xsl:when>
  
  <xsl:otherwise>
    <xsl:for-each select="SimpleContainer[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleTimer[(not(@modality) or @modality!='audio') and @timer ][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
      <xsl:sort select="@timer" data-type="number" order="ascending"/> 
      <xsl:if test="position() = 1">
        <xsl:variable name="theTarget">
           <xsl:call-template name="checkTarget"/>
        </xsl:variable>
        <meta content="{ceiling(@timer * 0.1)};url={$theTarget}" http-equiv="refresh"/> 
      </xsl:if>
    </xsl:for-each>
  </xsl:otherwise>
  </xsl:choose>
</xsl:template>



<xsl:template name="renderCacheMeta">
  <xsl:choose>
    <xsl:when test="count(SimpleCache[@ttl][not(@deviceclass) or contains(@deviceclass,$deviceclass)]) > 0">
      <xsl:for-each select="SimpleCache[@ttl][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:sort select="@ttl" data-type="number" order="ascending"/>
        <xsl:if test="position() = 1 and (@policy='private' or @policy='both')">
          <meta http-equiv="Pragma" content="no-cache"/>
          <meta http-equiv="Cache-Control" content="max-age={@ttl * 0.001}"/>
        </xsl:if>
      </xsl:for-each>
    </xsl:when>
    <xsl:otherwise>
      <meta http-equiv="Pragma" content="no-cache"/>
      <meta http-equiv="Cache-Control" content="no-cache"/>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>


<xsl:template match="SimpleMeta" mode="render">
<xsl:if test="not(@deviceclass) or contains(@deviceclass,$deviceclass)">
    <meta content="{@content}">
      <xsl:copy-of select="@http-equiv"/>
      <xsl:copy-of select="@name"/>
    </meta>
</xsl:if>
</xsl:template>
    


<xsl:template match="SimpleHeader">
  <xsl:if test="SimpleHref">
    <div align="right">
      <xsl:attribute name="nowrap">true</xsl:attribute>
      <xsl:for-each select="SimpleHref[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:if test="position() != 1">|</xsl:if>
        <xsl:apply-templates select="."/>
      </xsl:for-each>
    </div>
  </xsl:if>
  <xsl:if test="SimpleTextItem[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
    <div align="right">
      <xsl:attribute name="nowrap">true</xsl:attribute>
      <xsl:apply-templates select="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
    </div>
  </xsl:if>
  <div>
    <xsl:apply-templates select="SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]" mode="render"/>
  </div>
</xsl:template>




<xsl:template match="SimpleFooter">
    <xsl:call-template name="recurseDown">
      <xsl:with-param name="needText">true</xsl:with-param>
    </xsl:call-template>
</xsl:template>


<xsl:template match="SimpleFooter[@target]">
    <form>
      <xsl:call-template name="actionParameterHelper"/>
      <xsl:call-template name="recurseDown">
        <xsl:with-param name="needText">true</xsl:with-param>
      </xsl:call-template>
    </form>
</xsl:template>




<xsl:template match="*[@modality='audio']|audio" priority="3.0"/>

<xsl:template match="SimpleCache|SimpleMeta" priority="3.0"/>

<xsl:template match="SimpleCatch|SimpleDTMF|SimpleGrammar|SimpleHelp|SimpleScript|SimpleProperty|SimpleReprompt" priority="3.0"/>


<xsl:template match="SimpleAttr" priority="3.0"/>


<xsl:template match="SimpleAudio|SimpleSpeech">
  <xsl:if test="not(@deviceclass) or contains(@deviceclass,$deviceclass)">
    <xsl:value-of select="text()"/>
  </xsl:if>
</xsl:template>




<xsl:template match="SimpleContainer">
  <A>
    <xsl:attribute name="name">
      <xsl:variable name="idVar">
        <xsl:call-template name="find_name"/>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($idVar)) and not(contains($idVar, ' '))">
          <xsl:value-of select="$idVar"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="concat('_', position())"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
  </A>
  <xsl:call-template name="renderSimpleTitleOnly"/>
  <xsl:call-template name="recurseDown">
    <xsl:with-param name="needText">true</xsl:with-param>
  </xsl:call-template>
  <xsl:apply-templates select="SimpleHref[(not(@modality) or @modality!='audio') and @type]" mode="render"/>
  <xsl:if test="count(following-sibling::SimpleContainer[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]) > 0">
    <xsl:variable name="screenRows">
      <xsl:choose>
        <xsl:when test="boolean(//_ScreenRows)">
          <xsl:value-of select="//_ScreenRows"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:text>24</xsl:text>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:call-template name="insert_BR">
      <xsl:with-param name="N" select="$screenRows"/>
    </xsl:call-template>
  </xsl:if>
</xsl:template>


<xsl:template match="SimpleContainer/SimpleHref[(not(@modality) or  @modality!='audio') and @type]"/>




<xsl:template match="SimpleText">
  <xsl:call-template name="renderCardLevelTitle"/>
  <xsl:call-template name="recurseDownWithCheck"/>
  <xsl:call-template name="renderAction">
    <xsl:with-param name="insideForm">false</xsl:with-param>
  </xsl:call-template>
</xsl:template>


<xsl:template match="SimpleText/SimpleTitle|SimpleText/Action"/>




<xsl:template match="SimpleTextItem">
  <div>
    <xsl:call-template name="halign"/>
    <xsl:call-template name="SimpleTextItemInline"/>
  </div>
</xsl:template>


<xsl:template match="SimpleTextField/SimpleTextItem|SimpleDisplay/SimpleTextItem|SimpleMenuItem/SimpleTextItem|SimpleMenuItemField/SimpleTextItem|SimpleTable//SimpleTextItem|SimpleTextItem/SimpleTextItem|SimpleFormOption/SimpleTextItem|SimpleHref/SimpleTextItem|SimpleTitle/SimpleTextItem" name="SimpleTextItemInline">
  
  <xsl:variable name="idVar">
    <xsl:call-template name="find_name"/>
  </xsl:variable>
  <xsl:if test="(string-length($idVar) != 0)">
    <xsl:value-of select="$idVar"/>
    <xsl:text>: </xsl:text>
  </xsl:if>

  <xsl:call-template name="SimpleTextItemCommon"/>
</xsl:template>

<xsl:template name="SimpleTextItemCommon">
  <xsl:param name="renderTitle">true</xsl:param>
  
  <xsl:choose>
    
    <xsl:when test="@font or @color or @size">      
      <font>
        <xsl:copy-of select="@size"/>
        <xsl:copy-of select="@color"/>
        <xsl:if test="@font">
          <xsl:attribute name="face">
            <xsl:value-of select="@font"/>
          </xsl:attribute>
        </xsl:if>
        <xsl:call-template name="SimpleTextItemCommonRender">
          <xsl:with-param name="renderTitle" select="$renderTitle"/>
        </xsl:call-template>
      </font>
    </xsl:when>
    <xsl:otherwise>
    
      <xsl:call-template name="SimpleTextItemCommonRender">
        <xsl:with-param name="renderTitle" select="$renderTitle"/>
      </xsl:call-template>      
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>

<xsl:template name="SimpleTextItemCommonRender">
  <xsl:param name="renderTitle"/>
  <xsl:choose>
    <xsl:when test="boolean(@softbreak) and @softbreak='true'">
      <xsl:value-of select="p2g:handleSoftBreak(text(),//_ScreenColumns,'__LT__BR/>',0)"/>
    </xsl:when>
    <xsl:otherwise>
      <xsl:if test="$renderTitle='true'">
        <xsl:call-template name="renderSimpleTitleOnly"/>
      </xsl:if>
      <xsl:call-template name="recurseDown">
        <xsl:with-param name="needText">true</xsl:with-param>
      </xsl:call-template>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>


<xsl:template match="SimpleText[@layout='tabular']/SimpleTextItem|SimpleForm[@layout='tabular']/SimpleTextItem" name="SimpleTextItemTabular">
  <div>
    <xsl:choose>
      <xsl:when test="SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
          <xsl:apply-templates select="SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]" mode="render"/>
        <xsl:text disable-output-escaping="yes">__AMP__nbsp;</xsl:text>
          <xsl:call-template name="SimpleTextItemCommon">
            <xsl:with-param name="renderTitle">false</xsl:with-param>
          </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
          <xsl:call-template name="SimpleTextItemCommon">
            <xsl:with-param name="renderTitle">false</xsl:with-param>
          </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </div>
</xsl:template>


<xsl:template match="SimpleText[@layout='tabular']/SimpleTextItem/SimpleTitle"/>



<xsl:template match="SimpleFormItem/SimpleHelp|SimpleFormSelect/SimpleHelp" mode="render">
  <br/>
  <xsl:call-template name="SimpleTextItemCommon">
    <xsl:with-param name="renderTitle">false</xsl:with-param>
  </xsl:call-template>
</xsl:template>



<xsl:template match="SimpleSpan">
  <xsl:call-template name="SimpleTextItemCommon">
    <xsl:with-param name="renderTitle">false</xsl:with-param>
  </xsl:call-template>
</xsl:template>



<xsl:template match="SimpleForm/SimpleTextField" priority="2.0">
  <xsl:choose>
    <xsl:when test="parent::SimpleForm[@layout='tabular']">
      <xsl:call-template name="SimpleTextItemTabular"/>
    </xsl:when>
    <xsl:otherwise>
      <div>
        <xsl:call-template name="SimpleTextItemCommon"/>
      </div>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>


<xsl:template match="SimpleTextField"/>



<xsl:template match="SimpleForm">
  <xsl:call-template name="renderCardLevelTitle">
    <xsl:with-param name="needCheckTitle">false</xsl:with-param>
  </xsl:call-template>
  <form>
    <xsl:call-template name="actionParameterHelper"/>
    <xsl:call-template name="processTabularHelper">
      <xsl:with-param name="curPos">1</xsl:with-param>
      <xsl:with-param name="bgColor">
        <xsl:choose>
          <xsl:when test="@layout='tabular'">
            <xsl:value-of select="@bgcolor"/>
          </xsl:when>
          <xsl:when test="//SimpleResult/@bgcolor">
            <xsl:value-of select="//SimpleResult/@bgcolor"/>
          </xsl:when>
          <xsl:otherwise>#FFFFFF</xsl:otherwise>
        </xsl:choose>
      </xsl:with-param>
    </xsl:call-template>
    <xsl:call-template name="renderAction">
      <xsl:with-param name="insideForm">true</xsl:with-param>
    </xsl:call-template>
  </form>
  <xsl:apply-templates select="Action[@target]|SimpleAction[@target][not(@deviceclass) or contains(@deviceclass,$deviceclass)]" mode="render"/>
 </xsl:template>


<xsl:template name="actionParameterHelper">
  <xsl:variable name="correctTarget">
    <xsl:call-template name="checkTarget"/>
  </xsl:variable>

  <xsl:variable name="newTarget"> 
  <xsl:choose>
      <xsl:when test="contains($correctTarget, '?')">
        <xsl:value-of select="substring-before($correctTarget, '?')"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$correctTarget"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:variable>
  <xsl:attribute name="action">
    <xsl:value-of select="$newTarget"/>
  </xsl:attribute>
  <xsl:attribute name="method">
    <xsl:choose>
      <xsl:when test="@method"><xsl:value-of select="@method"/></xsl:when>
      <xsl:otherwise>get</xsl:otherwise>
    </xsl:choose>
  </xsl:attribute>
  <xsl:call-template name="split">
    <xsl:with-param name="targetString" select="$correctTarget"/>
  </xsl:call-template>
</xsl:template>


<xsl:template name="processTabularHelper">
  <xsl:param name="curPos"/>
  <xsl:param name="bgColor"/>
  <xsl:variable name="curElement" select="*[position() = $curPos]"/>
  
  <xsl:choose>

    
    <xsl:when test="$curElement[@deviceclass and not(contains(@deviceclass,$deviceclass))]">
      <xsl:call-template name="processTabularHelper">
        <xsl:with-param name="curPos">
          <xsl:value-of select="$curPos + 1"/>
        </xsl:with-param>
        <xsl:with-param name="bgColor" select="$bgColor"/>
      </xsl:call-template>
    </xsl:when> 

    
    <xsl:otherwise>
      <xsl:choose>

        
        <xsl:when test="local-name($curElement)='SimpleActionForm' or local-name($curElement)='SimpleRuler' or local-name($curElement)='SimpleBreak' or (local-name($curElement) = 'SimpleAction' and (boolean($curElement/@static_target) or boolean($curElement/@target))) or (local-name($curElement)='SimpleBind' and boolean($curElement//SimpleGo) and not($curElement[parent::SimpleMenu] and $curElement//SimpleMItem))">
          <xsl:apply-templates select="$curElement[not(@modality) or @modality!='audio']"/>
	  <xsl:if test="count(*) > $curPos">
            <xsl:call-template name="processTabularHelper">
              <xsl:with-param name="curPos">
                <xsl:value-of select="$curPos + 1"/>
              </xsl:with-param>
              <xsl:with-param name="bgColor" select="$bgColor"/>
            </xsl:call-template>
	  </xsl:if>
        </xsl:when>

        <xsl:otherwise>
          
          <xsl:variable name="nextPos">
            <xsl:choose>
              
              <xsl:when test="local-name($curElement)='SimpleMenuItem' and (count($curElement/SimpleMenuItemField) > 0)">
                <xsl:for-each select="*[position()>$curPos][local-name(.)='SimpleTextItem' or local-name(.)='SimpleActionForm' or local-name(.)='SimpleRuler' or local-name(.)='SimpleBreak' or (local-name(.) = 'SimpleAction' and (boolean(@static_target) or boolean(@target))) or (local-name(.)='SimpleMenuItem' and (count(./SimpleMenuItemField) = 0)) or (local-name(.)='SimpleBind' and boolean(.//SimpleGo) and not(parent::SimpleMenu and .//SimpleMItem))][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
                  <xsl:value-of select="1 + count(preceding-sibling::*)"/>
                </xsl:for-each>
              </xsl:when> 
              
              <xsl:otherwise>
                <xsl:for-each select="*[position()>$curPos][local-name(.)='SimpleActionForm' or local-name(.)='SimpleRuler' or local-name(.)='SimpleBreak' or (local-name(.) = 'SimpleAction' and (boolean(@static_target) or boolean(@target))) or (local-name(.)='SimpleMenuItem' and (count(./SimpleMenuItemField) > 0)) or (local-name(.)='SimpleBind' and boolean(.//SimpleGo) and not(parent::SimpleMenu and .//SimpleMItem))][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
                  <xsl:value-of select="1 + count(preceding-sibling::*)"/>
                </xsl:for-each>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:variable>

          
            <xsl:choose>
              <xsl:when test="boolean(normalize-space($nextPos))">
                <xsl:for-each select="*[position() >= $curPos and position() &lt; $nextPos][not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
                  <xsl:apply-templates select="."/>
                </xsl:for-each>
              </xsl:when>
              <xsl:otherwise>
                <xsl:for-each select="*[position() >= $curPos][not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
                  <xsl:apply-templates select="."/>
                </xsl:for-each>
              </xsl:otherwise>
            </xsl:choose>

          
          <xsl:if test="boolean(normalize-space($nextPos))">
            <xsl:call-template name="processTabularHelper">
              <xsl:with-param name="curPos" select="$nextPos"/>
              <xsl:with-param name="bgColor" select="$bgColor"/>
            </xsl:call-template>
          </xsl:if>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>


<xsl:template match="SimpleForm/SimpleTitle|SimpleForm/Action" priority="2.0"/>




<xsl:template match="SimpleForm/SimpleFormItem">
<xsl:choose>
  <xsl:when test="parent::SimpleForm[@layout='tabular']">
    
  <div align="left">
    <xsl:call-template name="renderGenericTitleHelper"/>
    <xsl:text disable-output-escaping="yes">__AMP__nbsp;</xsl:text>
    <xsl:call-template name="renderSimpleFormItemHelper"/>
    <xsl:call-template name="recurseDownWithCheck"/>
    <xsl:apply-templates select="SimpleHelp[not(@deviceclass) or contains(@deviceclass,$deviceclass)]" mode="render"/>
  </div>
  </xsl:when>
  <xsl:otherwise>
    
  <div>
    <xsl:call-template name="SimpleFormItemPlain"/>
  </div>
  </xsl:otherwise>
</xsl:choose>
</xsl:template>


<xsl:template match="SimpleFormItem/SimpleTitle|SimpleFormItem/dollar"/>


<xsl:template match="SimpleAction/SimpleFormItem" name="SimpleFormItemPlain">
  <xsl:call-template name="renderGenericTitleHelper"/>
  <xsl:call-template name="renderSimpleFormItemHelper"/>
  <xsl:call-template name="recurseDownWithCheck"/>
  <xsl:apply-templates select="SimpleHelp[not(@deviceclass) or contains(@deviceclass,$deviceclass)]" mode="render"/>
</xsl:template>


<xsl:template name="renderSimpleFormItemHelper">
  <xsl:variable name="idVar">
    <xsl:call-template name="find_name"/>
  </xsl:variable>
  <xsl:variable name="valueVar">
    <xsl:call-template name="find_value"/>
  </xsl:variable>

  <xsl:choose>
    <xsl:when test="@displaymode='textarea' or @type='textarea'">
      <textarea name="{$idVar}">
	<xsl:copy-of select="@rows"/>
	<xsl:copy-of select="@cols"/>
        <xsl:value-of select="$valueVar"/>
      </textarea>
    </xsl:when>
    <xsl:otherwise>
      <input name="{$idVar}" value="{$valueVar}">
        <xsl:copy-of select="@size"/>
        <xsl:copy-of select="@maxLength"/>
        <xsl:attribute name="type">
          <xsl:choose>
            <xsl:when test="@displaymode='text' or @type='text'">
              <xsl:value-of select="'text'"/>
            </xsl:when>
            <xsl:when test="@displaymode='hidden' or @type='hidden'">
              <xsl:value-of select="'hidden'"/>
            </xsl:when>
            <xsl:when test="@displaymode='noecho' or @type='password'">
              <xsl:text>password</xsl:text>
            </xsl:when>
            <xsl:otherwise>text</xsl:otherwise>
          </xsl:choose>
        </xsl:attribute>
      </input>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>



<xsl:template match="SimpleForm/SimpleFormSelect">
  <xsl:choose>
    <xsl:when test="@displaymode='checkbox' or @type='radio' or @type='checkbox'">

      <xsl:choose>
        <xsl:when test="parent::SimpleForm[@layout='tabular']">
  <div>
    <xsl:call-template name="renderGenericTitleHelper"/>
    <xsl:call-template name="recurseDownWithCheck"/>
    <xsl:apply-templates select="SimpleHelp[not(@deviceclass) or contains(@deviceclass,$deviceclass)]" mode="render"/>
  </div>
	</xsl:when>
	<xsl:otherwise>
  <div>
    <xsl:call-template name="halign"/>
    <xsl:call-template name="renderGenericTitleHelper"/>
  </div>
  <div>
    <xsl:call-template name="recurseDownWithCheck"/>
    <xsl:apply-templates select="SimpleHelp[not(@deviceclass) or contains(@deviceclass,$deviceclass)]" mode="render"/>
  </div>
	</xsl:otherwise>
      </xsl:choose>
    </xsl:when>
    <xsl:otherwise>

  <div>
    <xsl:call-template name="renderGenericTitleHelper"/>
    <xsl:call-template name="SimpleFormSelectPlain"/>
  </div>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>


<xsl:template match="SimpleAction/SimpleFormSelect">
  <xsl:call-template name="renderGenericTitleHelper"/>
  <xsl:call-template name="SimpleFormSelectPlain"/>
</xsl:template>


<xsl:template name="SimpleFormSelectPlain">
  <xsl:variable name="idVar">
    <xsl:call-template name="find_name"/>
  </xsl:variable>

  <select name="{$idVar}">
    <xsl:if test="@multiple='true'">
      <xsl:attribute name="multiple">
        <xsl:value-of select="''"/>
      </xsl:attribute>
      <xsl:attribute name="size">
        <xsl:choose>
          <xsl:when test="@size">
            <xsl:value-of select="@size"/>
          </xsl:when>
          <xsl:otherwise>1</xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
    </xsl:if>
    <xsl:apply-templates select="SimpleOptGroup[not(@deviceclass) or contains(@deviceclass,$deviceclass)] |                                   SimpleFormOption[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>

  </select>
  <xsl:apply-templates select="SimpleAction[not(@deviceclass) or contains(@deviceclass,$deviceclass)] |                                SimpleBind[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
  <xsl:apply-templates select="SimpleHelp[not(@deviceclass) or contains(@deviceclass,$deviceclass)]" mode="render"/>
</xsl:template>


<xsl:template match="SimpleFormSelect/SimpleTitle|SimpleFormSelect/dollar"/>


<xsl:template match="SimpleFormSelect[child::SimpleAction[@target or @static_target]]" priority="-2.0">
  <form>
    <xsl:for-each select="SimpleAction[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
      <xsl:call-template name="actionParameterHelper"/>
    </xsl:for-each>
    
    <xsl:call-template name="renderGenericTitleHelper"/>
    <xsl:choose>
      <xsl:when test=" @displaymode='checkbox' or @type='radio' or @type='checkbox'">
        <xsl:call-template name="recurseDownWithCheck">
          <xsl:with-param name="needSimpleAction">false</xsl:with-param>
        </xsl:call-template>
        <xsl:apply-templates select="SimpleAction[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="SimpleFormSelectPlain"/>
      </xsl:otherwise>
    </xsl:choose>
  </form>
</xsl:template>





<xsl:template match="SimpleFormSelect[@displaymode='checkbox' or @type='radio' or @type='checkbox']/SimpleFormOption">
  <input name="{../@name}" value="{@value}">
    <xsl:attribute name="type">
      <xsl:choose>
        <xsl:when test="../@displaymode='checkbox'">
          <xsl:choose>
             <xsl:when test="../@multiple='true'">checkbox</xsl:when>
             <xsl:otherwise>radio</xsl:otherwise>
          </xsl:choose>
        </xsl:when>
        <xsl:otherwise>
           <xsl:value-of select="../@type"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
    <xsl:if test="boolean(@selected) and @selected='true'">
      <xsl:attribute name="CHECKED">
        <xsl:value-of select="@selected"/>
      </xsl:attribute>
    </xsl:if>

    <xsl:choose>
      <xsl:when test="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:call-template name="recurseDown"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="text()"/>
      </xsl:otherwise>
    </xsl:choose>
  </input>
</xsl:template>


<xsl:template match="SimpleFormSelect[@displaymode='checkbox' or @type='radio' or @type='checkbox']/SimpleOptGroup/SimpleFormOption" priority="2.0">
  <input name="{../../@name}" value="{@value}">
    <xsl:attribute name="type">
      <xsl:choose>
        <xsl:when test="../../@displaymode='checkbox'">
          <xsl:choose>
             <xsl:when test="../../@multiple='true'">checkbox</xsl:when>
             <xsl:otherwise>radio</xsl:otherwise>
          </xsl:choose>
        </xsl:when>
        <xsl:otherwise>
           <xsl:value-of select="../../@type"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
    <xsl:if test="boolean(@selected) and @selected='true'">
      <xsl:attribute name="CHECKED">
        <xsl:value-of select="@selected"/>
      </xsl:attribute>
    </xsl:if>

    <xsl:value-of select="../@label"/>
    <xsl:text disable-output-escaping="yes">:</xsl:text>
    <xsl:choose>
      <xsl:when test="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:call-template name="recurseDown"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="text()"/>
      </xsl:otherwise>
    </xsl:choose>
  </input>
</xsl:template>


<xsl:template match="SimpleFormOption" name="SimpleFormOptionHelper">
  <option value="{@value}">
    <xsl:if test="boolean(@selected) and @selected='true'">
      <xsl:attribute name="selected">
        <xsl:value-of select="@selected"/>
      </xsl:attribute>
    </xsl:if>
    <xsl:choose>
      <xsl:when test="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:for-each select="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
          <xsl:value-of select="."/>
	</xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="text()"/>
      </xsl:otherwise>
    </xsl:choose>
  </option>
</xsl:template>


<xsl:template match="SimpleOptGroup/SimpleFormOption">
  <option value="{@value}">
    <xsl:if test="boolean(@selected) and @selected='true'">
      <xsl:attribute name="selected">
        <xsl:value-of select="@selected"/>
      </xsl:attribute>
    </xsl:if>
    <xsl:value-of select="../@label"/>
    <xsl:text disable-output-escaping="yes">:</xsl:text>
    <xsl:choose>
      <xsl:when test="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:for-each select="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
          <xsl:value-of select="."/>
	</xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="text()"/>
      </xsl:otherwise>
    </xsl:choose>
  </option>
</xsl:template>



<xsl:template match="SimpleBind">

<xsl:if test="child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleGo[not(@deviceclass) or contains(@deviceclass,$deviceclass)] or                child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimplePrev[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleGo[not(@deviceclass) or contains(@deviceclass,$deviceclass)] or                 child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
  
  <xsl:if test="child::SimpleDisplay[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
    
    <xsl:choose>
      
      <xsl:when test="child::SimpleMatch[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        
        <xsl:variable name="submitTask">
          <xsl:choose>
            <xsl:when test="child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">true</xsl:when>
            <xsl:otherwise>false</xsl:otherwise>
          </xsl:choose>
        </xsl:variable>

        <xsl:variable name="bindDescendentExists">
          <xsl:call-template name="findBindDescendent"/>
        </xsl:variable>
        <xsl:if test="contains($bindDescendentExists,'false')">

        <xsl:choose>	  
          <xsl:when test="parent::SimpleMenu">
	    <xsl:call-template name="renderMenuBind"/>
	  </xsl:when>
	  <xsl:when test="not(parent::SimpleForm) and not(parent::SimpleFormItem) and not(parent::SimpleFormSelect)">
	    <xsl:call-template name="renderBlockLevelBind"/>
          </xsl:when>
	  <xsl:when test="parent::SimpleForm and $submitTask='true'">
	    <xsl:call-template name="renderFormBind"/>
          </xsl:when>
	  <xsl:when test="(parent::SimpleFormItem or parent::SimpleFormSelect) and $submitTask='true'">
	    <xsl:call-template name="renderSubFormBind"/>
	  </xsl:when>
	  <xsl:otherwise/>
	</xsl:choose>

	</xsl:if>
      </xsl:when>
      
      <xsl:when test="parent::SimpleMenu and child::SimpleMatch[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleMItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
	<xsl:call-template name="renderMenuItemBind"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:if>
</xsl:if>
</xsl:template>

<xsl:template name="renderBlockLevelBind">
  
  <xsl:variable name="theTarget">
    <xsl:for-each select="(child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]//SimpleGo[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)])[1]">
      <xsl:call-template name="checkTarget"/>
    </xsl:for-each>
  </xsl:variable>

  <xsl:choose>
    <xsl:when test="starts-with($theTarget,'mailto:') or starts-with($theTarget, 'callto:')">
      <xsl:call-template name="renderBindAsLink">  
        <xsl:with-param name="theTarget" select="$theTarget"/>
      </xsl:call-template>
    </xsl:when>
    <xsl:otherwise>
      <form>
        <xsl:for-each select="(child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]//SimpleGo[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)])[1]">
          <xsl:call-template name="actionParameterHelper"/>
        </xsl:for-each>              
        <input>
          <xsl:choose>
            
            <xsl:when test="child::SimpleDisplay[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleImage[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
              <xsl:call-template name="renderBindAsImage"/>
	    </xsl:when>
            
            <xsl:otherwise>       
	      <xsl:call-template name="renderBindAsButton"/>
            </xsl:otherwise>
          </xsl:choose>            
        </input>
      </form>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>

<xsl:template name="renderFormBind">
  <xsl:call-template name="renderBindAsFormElement"/>
</xsl:template>

<xsl:template name="renderSubFormBind">
  <xsl:call-template name="renderBindAsFormElement"/>
</xsl:template>

<xsl:template name="renderMenuBind">
  <xsl:call-template name="renderBlockLevelBind"/>
</xsl:template>

<xsl:template name="renderMenuItemBind">
  
  <xsl:variable name="theTarget">
    <xsl:for-each select="(child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]//SimpleGo[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)])[1]">
      <xsl:call-template name="checkTarget"/>
    </xsl:for-each>
  </xsl:variable>
  
  <div><xsl:call-template name="renderBindAsMenuItem">
         <xsl:with-param name="theTarget" select="$theTarget"/>
       </xsl:call-template></div>
</xsl:template>

<xsl:template name="renderBindAsMenuItem">
  <xsl:param name="theTarget"/>
  <xsl:call-template name="renderBindAsLink">
    <xsl:with-param name="theTarget" select="$theTarget"/>
  </xsl:call-template>
</xsl:template>

<xsl:template name="renderBindAsLink">
  <xsl:param name="theTarget"/>
  <a>	
    <xsl:call-template name="renderTargetAttribute">
      <xsl:with-param name="theTarget" select="$theTarget"/>
    </xsl:call-template>

    <xsl:for-each select="child::SimpleDisplay[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
      <xsl:apply-templates select="."/>
    </xsl:for-each>
  </a>
</xsl:template>

<xsl:template name="renderBindAsFormElement">
  <input>
    <xsl:attribute name="name">
      <xsl:for-each select="child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
        <xsl:choose>
          <xsl:when test="@name"><xsl:value-of select="@name"/></xsl:when>
          <xsl:otherwise><xsl:text>PAsubmit</xsl:text></xsl:otherwise>
	</xsl:choose>
      </xsl:for-each>
    </xsl:attribute>

    <xsl:choose>
      
      <xsl:when test="child::SimpleDisplay[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleImage[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:call-template name="renderBindAsImage"/>
      </xsl:when>
      
      <xsl:otherwise>       
        <xsl:call-template name="renderBindAsButton"/>
      </xsl:otherwise>
    </xsl:choose>            
  </input>
</xsl:template>

<xsl:template name="renderBindAsImage">
  <xsl:call-template name="renderBindButtonName"/>

  <xsl:for-each select="child::SimpleDisplay[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleImage[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
    <xsl:call-template name="findImageExtension"/>
    <xsl:choose>
      <xsl:when test="@imagematched='false'">
        <xsl:attribute name="type">
          <xsl:value-of select="'submit'"/>
        </xsl:attribute>
        <xsl:attribute name="value">
          <xsl:value-of select="@alt"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="type">
          <xsl:text>image</xsl:text>
        </xsl:attribute>
        <xsl:call-template name="imageHelper"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:for-each>
</xsl:template>

<xsl:template name="renderBindAsButton">
  <xsl:attribute name="type">
    <xsl:value-of select="'submit'"/>
  </xsl:attribute>
  <xsl:call-template name="renderBindButtonName"/>
  <xsl:attribute name="value">
    <xsl:for-each select="child::SimpleDisplay[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
      <xsl:value-of select="."/> 
    </xsl:for-each>
  </xsl:attribute>    
</xsl:template>

<xsl:template name="renderBindButtonName">
  <xsl:for-each select="child::SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
    <xsl:if test="@name">
      <xsl:copy-of select="@name"/>
    </xsl:if>
  </xsl:for-each>
</xsl:template>



<xsl:template match="SimpleAction">
    <xsl:variable name="actionDescendentExists">
      <xsl:call-template name="findActionDescendent"/>
    </xsl:variable>

    
    <xsl:variable name="target">
      <xsl:call-template name="checkTarget"/>
    </xsl:variable>

    <xsl:if test="$actionDescendentExists = 'false'">
      <xsl:choose>
        <xsl:when test="$target != ''">
          <xsl:choose>
            
            <xsl:when test="starts-with($target,'callto:') or starts-with($target,'mailto:')">
              <xsl:call-template name="SimpleHrefHelper"/>
	    </xsl:when>

            
            <xsl:when test="parent::SimpleFormItem or parent::SimpleFormSelect">
              <xsl:call-template name="SimpleActionHelper"/>
	    </xsl:when>
            
            <xsl:otherwise>
              <xsl:call-template name="renderGenericActionButton"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:when> 

        
        <xsl:when test="parent::SimpleForm or parent::SimpleMenu">
          <xsl:call-template name="renderTabularSimpleAction"/>
        </xsl:when>

        
        <xsl:otherwise>
          <xsl:call-template name="SimpleActionHelper"/>
        </xsl:otherwise>        
      </xsl:choose>
    </xsl:if>
  </xsl:template>



<xsl:template name="renderGenericActionButton">
  <form>
    <xsl:call-template name="actionParameterHelper"/>
    <xsl:call-template name="SimpleActionHelper"/>
  </form>
</xsl:template>


<xsl:template match="SimpleForm/SimpleAction[@target]|SimpleForm/Action[@target]" priority="2.5"/>


<xsl:template match="SimpleAction[@number]" mode="render">
  <xsl:value-of select="@label"/>(<xsl:value-of select="@number"/>)
</xsl:template>


<xsl:template name="SimpleActionHelper">
  <xsl:if test="not( @type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or @type='error' or @type='cancel' or @type='exit' or @type='help' ) ">
    <xsl:apply-templates select="SimpleTitle[not(@modality) or @modality!='audio']" mode="render"/>
    <xsl:call-template name="recurseDown">
      <xsl:with-param name="needText">true</xsl:with-param>
    </xsl:call-template>
    <input>
      <xsl:attribute name="name">
        <xsl:choose>
          <xsl:when test="@id">
            <xsl:value-of select="@id"/>
          </xsl:when>
          <xsl:when test="@name">
            <xsl:value-of select="@name"/>
          </xsl:when>
          <xsl:otherwise>PAsubmit</xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:choose>
      
      <xsl:when test="@src">
        <xsl:call-template name="findImageExtension"/>
        <xsl:choose>
          <xsl:when test="@imagematched='false'">
	    <xsl:attribute name="type">
              <xsl:text>submit</xsl:text>
            </xsl:attribute>
	    <xsl:attribute name="value">
	      <xsl:value-of select="@alt"/>
	    </xsl:attribute>
	  </xsl:when>
	  <xsl:otherwise>
            <xsl:attribute name="type">
              <xsl:text>image</xsl:text>
            </xsl:attribute>
            <xsl:call-template name="imageHelper"/>
	  </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      
      <xsl:otherwise>       
        <xsl:call-template name="renderType"/>
        <xsl:attribute name="value">
          <xsl:value-of select="@label"/>
        </xsl:attribute>    
      </xsl:otherwise>
    </xsl:choose>            
    </input>
  </xsl:if>
</xsl:template>



<xsl:template name="renderTabularSimpleAction">
  <xsl:if test="local-name(preceding-sibling::*[not(@modality) or @modality != 'audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]) != 'SimpleAction'">
    <div>
      <xsl:choose>
        <xsl:when test="local-name(following-sibling::*[1]) = 'SimpleAction'">
          <xsl:call-template name="renderConsecutiveSimpleAction"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:call-template name="SimpleActionHelper"/>
        </xsl:otherwise>
      </xsl:choose>
    </div>
  </xsl:if>
</xsl:template>

<xsl:template name="renderConsecutiveSimpleAction">
  <xsl:call-template name="SimpleActionHelper"/>

  
  <xsl:if test="local-name(following-sibling::*[not(@modality) or @modality != 'audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]) = 'SimpleAction'">
    <xsl:for-each select="following-sibling::*[not(@modality) or @modality != 'audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
      <xsl:call-template name="renderSpace"/>
      <xsl:call-template name="renderConsecutiveSimpleAction"/>
    </xsl:for-each>
  </xsl:if>
</xsl:template>


<xsl:template name="renderType">
  <xsl:attribute name="type">
    <xsl:choose>
      <xsl:when test="@type='RESET'"><xsl:value-of select="@type"/></xsl:when>
      <xsl:otherwise>submit</xsl:otherwise>
    </xsl:choose>
  </xsl:attribute>
</xsl:template>



<xsl:template match="SimpleMenu">
  <xsl:call-template name="renderCardLevelTitle"/>
  <xsl:call-template name="recurseDownWithCheck"/>
</xsl:template>


<xsl:template match="SimpleMenuItem/SimpleMenu">
  <xsl:apply-templates select="*"/>
</xsl:template>


<xsl:template match="SimpleMenu/Action|SimpleMenu/SimpleTitle|SimpleMenu/*[@modality='audio']"/>



<xsl:template match="SimpleMenuItem">
  <xsl:variable name="correctTarget">
    <xsl:call-template name="checkTarget"/>
  </xsl:variable>

  <div>
    <xsl:choose>
      <xsl:when test="count(./SimpleMenuItemField[not(@deviceclass) or contains(@deviceclass,$deviceclass)]) = 0">
        <a>
          <xsl:call-template name="renderTargetAttribute">
	    <xsl:with-param name="theTarget" select="$correctTarget"/>
	  </xsl:call-template>
	  <xsl:call-template name="renderAccessButton"/>
          <xsl:call-template name="renderSimpleTitleOnly"/>
          <xsl:call-template name="recurseDown">
            <xsl:with-param name="needText">true</xsl:with-param>
          </xsl:call-template>
        </a>
      </xsl:when>
      <xsl:otherwise>
        <xsl:if test="text()">
          <xsl:value-of select="text()"/>
        </xsl:if>
        <xsl:call-template name="recurseDown">
          <xsl:with-param name="needText">true</xsl:with-param>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>            
  </div>
</xsl:template>




<xsl:template match="SimpleMenuItem[@image]">
  <div>
    <a>
      <xsl:attribute name="href">
        <xsl:call-template name="checkTarget"/>
      </xsl:attribute>  
      <img src="{@image}.gif" border="0"/>
      <xsl:call-template name="renderGenericTitleHelper"/>
      <xsl:call-template name="recurseDownWithCheck"/>
    </a>
  </div>
</xsl:template>


<xsl:template match="SimpleMenuItem[child::SimpleMenu]">
  <div>
    <a>
      <xsl:attribute name="href">
        <xsl:call-template name="checkTarget"/>
      </xsl:attribute>  
      <xsl:call-template name="renderSimpleTitleOnly"/>
    </a>
    <xsl:call-template name="recurseDownWithCheck"/>
  </div>
</xsl:template>





<xsl:template match="SimpleMenuItem/SimpleMenuItemField">
  <xsl:variable name="correctTarget">
    <xsl:for-each select="parent::SimpleMenuItem[1]">
      <xsl:call-template name="checkTarget"/>
    </xsl:for-each>
  </xsl:variable>

  <a>
    <xsl:call-template name="renderTargetAttribute">
      <xsl:with-param name="theTarget" select="$correctTarget"/>
    </xsl:call-template>

    <xsl:for-each select="parent::SimpleMenuItem[1]">
      <xsl:call-template name="renderAccessButton"/>
    </xsl:for-each>

    <xsl:call-template name="renderGenericTitleHelper"/>
    <xsl:call-template name="recurseDownWithCheck"/>
  </a>
  <xsl:text disable-output-escaping="yes">__AMP__nbsp;</xsl:text>
</xsl:template>




<xsl:template match="SimpleTable">
  <xsl:call-template name="renderCardLevelTitle"/>
  <xsl:call-template name="recurseDownWithCheck"/>
</xsl:template>



<xsl:template match="SimpleTableHeader">
  <div>
    <xsl:call-template name="halign"/>
    <xsl:for-each select="./SimpleCol[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
      <div>
        <xsl:call-template name="recurseDown">
          <xsl:with-param name="needText">true</xsl:with-param>
        </xsl:call-template>
      </div>
    </xsl:for-each>
  </div>
</xsl:template>



<xsl:template match="SimpleTableBody">
  <xsl:for-each select="./SimpleRow[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
        <xsl:apply-templates select="."/>
  </xsl:for-each>
</xsl:template>



<xsl:template match="SimpleRow">
  <div>
    <xsl:call-template name="halign"/>
    <xsl:for-each select="./SimpleCol[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
      <xsl:if test="position() != 1">
        <xsl:text disable-output-escaping="yes">__AMP__nbsp;</xsl:text>
      </xsl:if>
      <xsl:call-template name="recurseDown">
        <xsl:with-param name="needText">true</xsl:with-param>
      </xsl:call-template>
    </xsl:for-each>
  </div>
</xsl:template>




<xsl:template match="SimpleImage">
  <xsl:call-template name="findImageExtension"/>

  <xsl:choose>
    <xsl:when test="@imagematched='false'">
      <xsl:value-of select="@alt"/>
    </xsl:when>
    <xsl:otherwise>

    
    <xsl:choose>
      <xsl:when test="boolean(@src) and boolean(@target)">
        <a>
          <xsl:call-template name="renderTargetAttribute">
	    <xsl:with-param name="theTarget" select="@target"/>
	  </xsl:call-template>
          <img>
            <xsl:call-template name="imageHelper"/>
          </img>
        </a>
      </xsl:when>
      <xsl:otherwise>
        <img>
          <xsl:call-template name="imageHelper"/>
        </img>
      </xsl:otherwise>
    </xsl:choose>     
    
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>

<xsl:template name="findImageExtension">
  
  <xsl:variable name="temp">
     <xsl:value-of select="p2g:processImage(.,'gif')"/>
  </xsl:variable>
  
</xsl:template>


<xsl:template name="imageHelper">

  <xsl:copy-of select="@src"/>
  <xsl:copy-of select="@alt"/>
  <xsl:copy-of select="@hspace"/>
  <xsl:copy-of select="@vspace"/>
  <xsl:copy-of select="@border"/>
  <xsl:copy-of select="@width"/>
  <xsl:copy-of select="@height"/>
    
  <xsl:call-template name="recurseDown">
     <xsl:with-param name="needText">true</xsl:with-param>
  </xsl:call-template>
</xsl:template>




<xsl:template match="SimpleText/Action[@target]|SimpleMenu/Action[@target]|SimpleForm/Action[@target]" mode="render">
  <xsl:if test="not( @type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or @type='error' or @type='cancel' or @type='exit' or @type='help' ) ">
    <div>
      <xsl:choose>
        <xsl:when test="@target and starts-with(@target, 'callto:')"/>
        <xsl:when test="@target and starts-with(@target, 'mailto:')">
          <a href="{@target}">
            <xsl:call-template name="recurseDown">
              <xsl:with-param name="needText">true</xsl:with-param>
            </xsl:call-template>
          </a>
        </xsl:when>
        <xsl:otherwise>
          <form>
            <xsl:call-template name="actionParameterHelper"/>
            <input type="submit" value="{@label}">
               <xsl:attribute name="name">
                 <xsl:choose>
                   <xsl:when test="@name">
                     <xsl:value-of select="@name"/>
                   </xsl:when>
                   <xsl:otherwise>PAsubmit</xsl:otherwise>
                 </xsl:choose>
               </xsl:attribute>
            </input>
          </form>
        </xsl:otherwise>
      </xsl:choose>
    </div>
  </xsl:if>
</xsl:template>


<xsl:template match="SimpleForm/Action" mode="render">
  <xsl:if test="not( @type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or @type='error' or @type='cancel' or @type='exit' or @type='help' ) ">
    <div>
      <input type="submit" value="{@label}">
        <xsl:attribute name="name">
          <xsl:choose>
            <xsl:when test="@name">
              <xsl:value-of select="@name"/>
            </xsl:when>
            <xsl:otherwise>PAsubmit</xsl:otherwise>
          </xsl:choose>
        </xsl:attribute>
      </input>
    </div>
  </xsl:if>
</xsl:template>


<xsl:template match="Action[@number]" mode="render">
  <div>
    <xsl:value-of select="@label"/>(<xsl:value-of select="@number"/>)
  </div>
</xsl:template>


<xsl:template name="renderAction">
  <xsl:param name="insideForm">false</xsl:param>
  <xsl:choose>
    <xsl:when test="$insideForm ='true'">
      
      <xsl:if test="(count(Action[not(@modality) or @modality!='audio'][not(@target)]) > 0) or               (count(SimpleFormItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleAction[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]) +         count(SimpleFormSelect[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleAction[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]) +         count(SimpleAction[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][not(@target) and not(@static_target)]) +                       count(SimpleBind[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleMatch[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)]] and child::SimpleDisplay[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]]]/SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)]) +                      count(SimpleFormItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleBind[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleMatch[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)]] and child::SimpleDisplay[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]]]/SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)]) +        count(SimpleFormSelect[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleBind[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleMatch[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)]] and child::SimpleDisplay[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]]]/SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)]) = 0)">
          <div>
	    <xsl:if test="count(Action[not(@modality) or @modality!='audio'][not(@target)]) > 0">
              <xsl:apply-templates select="Action[not(@modality) or @modality!='audio'][not(@target)]" mode="render"/>
	    </xsl:if>
            <xsl:if test="(count(SimpleFormItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleAction[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]) +               count(SimpleFormSelect[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleAction[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]) +               count(SimpleAction[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][not(@target) and not(@static_target)]) +               count(SimpleBind[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleMatch[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)]] and child::SimpleDisplay[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]]]/SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)]) +              count(SimpleFormItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleBind[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleMatch[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)]] and child::SimpleDisplay[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]]]/SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)]) +              count(SimpleFormSelect[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleBind[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleMatch[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)]] and child::SimpleDisplay[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and child::SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]]]/SimpleTask[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleSubmit[not(@deviceclass) or contains(@deviceclass,$deviceclass)]) = 0)">
              <xsl:choose>
                <xsl:when test="@submit">
                  <input type="submit" name="Submit" value="{@submit}"/>
                </xsl:when>
                <xsl:otherwise>
                  <input type="submit" name="PAsubmit" value="{$submitString}"/>
                </xsl:otherwise>
              </xsl:choose>
            </xsl:if>
	  </div>
      </xsl:if>
    </xsl:when>
    <xsl:otherwise>
      <xsl:if test="(count(Action[(not(@modality) or @modality!='audio') and @target]) > 0) or                      (count(Action[(not(@modality) or @modality!='audio') and @target]) +         count(SimpleAction[not(@modality) or @modality!='audio'][not(@deviceclass) or         contains(@deviceclass,$deviceclass)]) = 0 and @submit)"> 
        <div>
          <xsl:apply-templates select="Action[(not(@modality) or @modality!='audio') and @target]" mode="render"/>
          <xsl:if test="count(Action[(not(@modality) or @modality!='audio') and @target]) + count(SimpleAction[not(@modality) or @modality!='audio']) = 0 ">
            <xsl:if test="@submit">
              <input type="submit" name="Submit" value="{@submit}"/>
            </xsl:if>
          </xsl:if>
	</div>
      </xsl:if>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>
  



<xsl:template match="SimpleBreak">
    <br/>
</xsl:template>


<xsl:template match="SimpleBreak[@rule='true']">
    <hr/>
</xsl:template>



<xsl:template match="SimpleHref" name="SimpleHrefHelper">
    <xsl:variable name="correctTarget">
       <xsl:call-template name="checkTarget"/>
    </xsl:variable>

    <a>
      <xsl:call-template name="renderTargetAttribute">
        <xsl:with-param name="theTarget" select="$correctTarget"/>
      </xsl:call-template>
      <xsl:call-template name="renderAccessButton"/>
      <xsl:if test="@label and (count(node())=0 or (count(node())=1 and text() and normalize-space(text())=''))">
        <xsl:value-of select="@label"/>
      </xsl:if>
      <xsl:choose>
        <xsl:when test="@src">
	  <xsl:call-template name="findImageExtension"/>
	  <xsl:choose>
	    <xsl:when test="@imagematched='false'">
	      <xsl:value-of select="@alt"/>
	    </xsl:when>
	    <xsl:otherwise>
              <img border="0">
	        <xsl:call-template name="imageHelper"/>
              </img>
	    </xsl:otherwise>
	  </xsl:choose>
        </xsl:when>
        <xsl:otherwise>
          <xsl:call-template name="recurseDown">
            <xsl:with-param name="needText">true</xsl:with-param>
          </xsl:call-template>
        </xsl:otherwise>
      </xsl:choose>
    </a>
</xsl:template>


<xsl:template match="SimpleForm/SimpleHref">
  <div>
    <xsl:call-template name="SimpleHrefHelper"/>
  </div>
</xsl:template>

<xsl:template match="SimpleMenu/SimpleHref">
  <div>
    <xsl:call-template name="SimpleHrefHelper"/>
  </div>
</xsl:template>



<xsl:template match="SimpleHref[@type]" mode="render">
  <a>
    <xsl:attribute name="href">
      <xsl:call-template name="checkTarget"/>
    </xsl:attribute>  
    <xsl:if test="@dtmf">
      <xsl:attribute name="accesskey">
        <xsl:value-of select="@dtmf"/>
      </xsl:attribute>
    </xsl:if>
    <xsl:if test="@dtmf">
      <xsl:choose>
        <xsl:when test="@dtmf='1'"><xsl:text disable-output-escaping="yes">__AMP__#63879;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='2'"><xsl:text disable-output-escaping="yes">__AMP__#63880;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='3'"><xsl:text disable-output-escaping="yes">__AMP__#63881;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='4'"><xsl:text disable-output-escaping="yes">__AMP__#63882;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='5'"><xsl:text disable-output-escaping="yes">__AMP__#63883;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='6'"><xsl:text disable-output-escaping="yes">__AMP__#63884;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='7'"><xsl:text disable-output-escaping="yes">__AMP__#63885;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='8'"><xsl:text disable-output-escaping="yes">__AMP__#63886;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='9'"><xsl:text disable-output-escaping="yes">__AMP__#63887;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='0'"><xsl:text disable-output-escaping="yes">__AMP__#63888;</xsl:text></xsl:when>
        <xsl:when test="@dtmf='*'"><xsl:text>[*]</xsl:text></xsl:when>
        <xsl:when test="@dtmf='#'"><xsl:text>[#]</xsl:text></xsl:when>
      </xsl:choose>
    </xsl:if>
    <xsl:if test="@label and (count(node())=0 or (count(node())=1 and text() and normalize-space(text())=''))">
      <xsl:value-of select="@label"/>
    </xsl:if>
      <xsl:if test="@src">
          <img src="@src" border="0">
          </img>
      </xsl:if>
    <xsl:call-template name="recurseDown">
      <xsl:with-param name="needText">true</xsl:with-param>
    </xsl:call-template>
  </a>
</xsl:template>


<xsl:template match="SimpleFormItem/SimpleHref|SimpleFormSelect/SimpleHref"/>



<xsl:template match="SimpleEmail">
  <a href="mailto:{@target}">
    <xsl:call-template name="recurseDown">
      <xsl:with-param name="needText">true</xsl:with-param>
    </xsl:call-template>
  </a>
</xsl:template>



<xsl:template match="SimpleResult/SimpleTimer" priority="3.0"/>
<xsl:template match="SimpleContainer/SimpleTimer" priority="3.0"/>


<xsl:template match="SimpleTimer">
  <A href="{./@target}">Skip this page</A>
  <br/>
</xsl:template>



<xsl:template match="Strong|SimpleStrong">
  <strong>
    <xsl:call-template name="recurseDown">
      <xsl:with-param name="needText">true</xsl:with-param>
    </xsl:call-template>
  </strong>
</xsl:template>


<xsl:template match="Emphasis|Em|SimpleEm">
    <em>
      <xsl:call-template name="recurseDown">
        <xsl:with-param name="needText">true</xsl:with-param>
      </xsl:call-template>
    </em>
</xsl:template>


<xsl:template match="SimpleUnderline">
  <U>
      <xsl:call-template name="recurseDown">
        <xsl:with-param name="needText">true</xsl:with-param>
      </xsl:call-template>
  </U>
</xsl:template>



<xsl:template match="SimplePhone">
  <xsl:value-of select="."/>
  <xsl:value-of select="concat('(' ,@target, ') ')"/>
</xsl:template>


<xsl:template match="SimpleMenu/SimplePhone">
  <div>
    <xsl:call-template name="SimplePhoneHelper"/>
  </div>
</xsl:template>


<xsl:template name="SimplePhoneHelper">
  <xsl:call-template name="halign"/>
  <xsl:value-of select="."/>
  <xsl:value-of select="concat('(' ,@target, ') ')"/>
</xsl:template>


<xsl:template match="SimpleText/SimplePhone">
  <div>
    <xsl:call-template name="SimplePhoneHelper"/>
  </div>
</xsl:template>



<xsl:template match="SimpleRow/SimpleCol/SimpleTitle">
  <xsl:apply-templates select="." mode="render"/>
</xsl:template>


<xsl:template match="SimpleTitle" name="SimpleTitleHelper" mode="render">
  <xsl:if test="(not(@modality) or @modality !='audio') and (not(@deviceclass) or contains(@deviceclass,$deviceclass))">
  <xsl:choose>
    
    <xsl:when test="@font or @color or @size">
    <font>
      <xsl:copy-of select="@size"/>
      <xsl:copy-of select="@color"/>
      <xsl:if test="@font">
        <xsl:attribute name="face">
          <xsl:value-of select="@font"/>
        </xsl:attribute>
      </xsl:if>
      <xsl:call-template name="recurseDown">
        <xsl:with-param name="needText">true</xsl:with-param>
      </xsl:call-template>
    </font>
    </xsl:when>
    <xsl:otherwise>
      <xsl:call-template name="recurseDown">
        <xsl:with-param name="needText">true</xsl:with-param>
      </xsl:call-template>
    </xsl:otherwise>
  </xsl:choose>
  </xsl:if>
</xsl:template>


<xsl:template name="renderCardLevelTitle">
  <xsl:param name="needCheckTitle">true</xsl:param>
  <xsl:variable name="titleVar">
    <xsl:call-template name="renderGenericTitleHelper">
      <xsl:with-param name="needCheckTitle" select="$needCheckTitle"/>
    </xsl:call-template>
  </xsl:variable>
  <xsl:if test="boolean(normalize-space($titleVar)) and string-length($titleVar) != 0">
    <div>
      <xsl:call-template name="halign"/>
      <xsl:copy-of select="$titleVar"/>
    </div>
  </xsl:if>
</xsl:template>


<xsl:template name="renderGenericTitleHelper">
  <xsl:param name="needCheckTitle">true</xsl:param>
  <xsl:choose>
    <xsl:when test="SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
      <xsl:apply-templates select="SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]" mode="render"/>
    </xsl:when>
    <xsl:otherwise>
      <xsl:call-template name="findTitle">
        <xsl:with-param name="needCheckTitle" select="$needCheckTitle"/>
      </xsl:call-template>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>


<xsl:template name="renderSimpleTitleOnly">
  <xsl:if test="SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
    <xsl:apply-templates select="SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]" mode="render"/>
  </xsl:if>
</xsl:template>


<xsl:template name="findTitle">
  <xsl:param name="needCheckTitle">true</xsl:param>
  <xsl:choose>
    <xsl:when test="$needCheckTitle='true' and @title">
      <xsl:value-of select="normalize-space(@title)"/>
    </xsl:when>
    <xsl:otherwise>
      <xsl:if test="normalize-space(text()) != '' and normalize-space(text()) != ' '">
        <xsl:value-of select="text()"/>
      </xsl:if>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>






<xsl:template name="find_name">
  <xsl:choose>
    <xsl:when test="@id"><xsl:value-of select="@id"/></xsl:when>
    <xsl:when test="@name"><xsl:value-of select="@name"/></xsl:when>
    <xsl:otherwise/>
  </xsl:choose>
</xsl:template>


<xsl:template name="find_value">
  <xsl:choose>
    <xsl:when test="@value"><xsl:value-of select="@value"/></xsl:when>
    <xsl:when test="@default"><xsl:value-of select="@default"/></xsl:when>
  </xsl:choose>
</xsl:template>



<xsl:template match="dollar">
  <xsl:text>$</xsl:text>
  <xsl:call-template name="recurseDown">
    <xsl:with-param name="needText">true</xsl:with-param>
  </xsl:call-template>
</xsl:template>




<xsl:template name="halign">
  <xsl:variable name="alignVar">
    <xsl:choose>
      <xsl:when test="boolean(@halign)"><xsl:value-of select="@halign"/></xsl:when>
      <xsl:when test="boolean(../@halign)"><xsl:value-of select="../@halign"/></xsl:when>
    </xsl:choose>
  </xsl:variable>
  <xsl:if test="boolean(normalize-space($alignVar))">
    <xsl:attribute name="align">
      <xsl:value-of select="$alignVar"/>
    </xsl:attribute>
  </xsl:if>
</xsl:template>


 
<xsl:template name="valign">
  <xsl:variable name="valignVar">
    <xsl:choose>
      <xsl:when test="boolean(@valign)"><xsl:value-of select="@valign"/></xsl:when>
      <xsl:when test="boolean(../@valign)"><xsl:value-of select="../@valign"/></xsl:when>
    </xsl:choose>
  </xsl:variable>
  <xsl:if test="boolean(normalize-space($valignVar))">
    <xsl:attribute name="valign">
      <xsl:choose>
        <xsl:when test="$valignVar='center'">middle</xsl:when>
        <xsl:otherwise><xsl:value-of select="$valignVar"/></xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
  </xsl:if>
</xsl:template>



<xsl:template name="insert_BR">
  <xsl:param name="N"/>
  <br/>
  <xsl:if test="$N>=0">
    <xsl:call-template name="insert_BR">
      <xsl:with-param name="N" select="$N - 1"/>
    </xsl:call-template>
  </xsl:if>
</xsl:template>




<xsl:template name="recurseDown">
  <xsl:param name="needText">false</xsl:param>
  <xsl:param name="needSimpleActionVar">true</xsl:param>
  <xsl:variable name="idText">
    <xsl:value-of select="generate-id(text())"/>
  </xsl:variable>
  <xsl:for-each select="child::node()[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass, $deviceclass)]">
    <xsl:choose>
      <xsl:when test="local-name(.)='SimpleAction' and $needSimpleActionVar='false'"/>
      <xsl:when test="local-name(.) != 'SimpleTitle' and local-name(.) != 'Action'">
        <xsl:if test="$needText = 'true' or generate-id(.) != $idText">
          <xsl:apply-templates select="."/>
        </xsl:if>
      </xsl:when>
    </xsl:choose>
  </xsl:for-each>
</xsl:template>



<xsl:template name="recurseDownWithCheck">
  <xsl:param name="needSimpleAction">true</xsl:param>
  <xsl:call-template name="recurseDown">
    <xsl:with-param name="needText">
      <xsl:choose>
        <xsl:when test="SimpleTitle[not(@modality) or @modality!='audio'][not(@deviceclass) or contains(@deviceclass,$deviceclass)] or @title">true</xsl:when>
        <xsl:otherwise>false</xsl:otherwise>
      </xsl:choose>
    </xsl:with-param>
    <xsl:with-param name="needSimpleActionVar">
      <xsl:value-of select="$needSimpleAction"/>
    </xsl:with-param>
  </xsl:call-template>
</xsl:template>


<xsl:template name="renderWidth">
  <xsl:attribute name="width">100%</xsl:attribute>
</xsl:template>


<xsl:template name="split">
  <xsl:param name="targetString"/>
  <xsl:if test="boolean(normalize-space($targetString))">
    <xsl:variable name="hasAMP">
      <xsl:call-template name="containTest">
        <xsl:with-param name="stringVar"><xsl:value-of select="$targetString"/></xsl:with-param>
        <xsl:with-param name="subStringVar">__AMP__</xsl:with-param>
      </xsl:call-template>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="contains($targetString, '?')">
        <xsl:call-template name="split">
          <xsl:with-param name="targetString" select="substring-after($targetString, '?')"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:when test="contains($targetString, '&amp;')">
        <xsl:choose>
          <xsl:when test="$hasAMP = 'true'">
            <xsl:variable name="len1">
              <xsl:value-of select="string-length(substring-before($targetString, '&amp;'))"/>
            </xsl:variable>
            <xsl:variable name="len2">
              <xsl:value-of select="string-length(substring-before($targetString, '__AMP__'))"/>
            </xsl:variable>        
            <xsl:choose>
              <xsl:when test="$len1 &lt; $len2 ">
                <xsl:call-template name="splitHelper">
                  <xsl:with-param name="nameValuePair" select="substring-before($targetString, '&amp;')"/>
                </xsl:call-template>
                <xsl:call-template name="split">
                  <xsl:with-param name="targetString" select="substring-after($targetString, '&amp;')"/>
                </xsl:call-template>
              </xsl:when>
              <xsl:otherwise>
                <xsl:call-template name="splitHelper">
                  <xsl:with-param name="nameValuePair" select="substring-before($targetString, '__AMP__')"/>
                </xsl:call-template>
                <xsl:call-template name="split">
                  <xsl:with-param name="targetString" select="substring-after($targetString, '__AMP__')"/>
                </xsl:call-template>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:when>
          <xsl:otherwise>
            <xsl:call-template name="splitHelper">
              <xsl:with-param name="nameValuePair" select="substring-before($targetString, '&amp;')"/>
            </xsl:call-template>
            <xsl:call-template name="split">
              <xsl:with-param name="targetString" select="substring-after($targetString, '&amp;')"/>
            </xsl:call-template>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="$hasAMP = 'true'">
        <xsl:call-template name="splitHelper">
          <xsl:with-param name="nameValuePair" select="substring-before($targetString, '__AMP__')"/>
        </xsl:call-template>
        <xsl:call-template name="split">
          <xsl:with-param name="targetString" select="substring-after($targetString, '__AMP__')"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="splitHelper">
          <xsl:with-param name="nameValuePair" select="$targetString"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:if>
</xsl:template>


<xsl:template name="containTest">
  <xsl:param name="stringVar"/>
  <xsl:param name="subStringVar"/>
  <xsl:variable name="leng">
    <xsl:value-of select="string-length(substring-before($stringVar, $subStringVar))"/>
  </xsl:variable>
  <xsl:choose>
    <xsl:when test="$leng > 0">true</xsl:when>
    <xsl:when test="($leng = 0) and starts-with($stringVar, $subStringVar)">true</xsl:when>
    <xsl:otherwise>false</xsl:otherwise>
  </xsl:choose>
</xsl:template>

      

<xsl:template name="splitHelper">
  <xsl:param name="nameValuePair"/>
  <xsl:if test="boolean(normalize-space($nameValuePair)) and contains($nameValuePair, '=')">
    <input type="hidden">
      <xsl:attribute name="name">
        <xsl:variable name="tmpVarName">	
          <xsl:value-of select="substring-before($nameValuePair, '=')"/>
        </xsl:variable>
        <xsl:value-of select="p2g:decodeURLValue($tmpVarName)"/>	
      </xsl:attribute>
      <xsl:attribute name="value">
        <xsl:variable name="tmpVarValue">
          <xsl:value-of select="substring-after($nameValuePair, '=')"/>
        </xsl:variable>
        <xsl:value-of select="p2g:decodeURLValue($tmpVarValue)"/>	
      </xsl:attribute>
    </input>
  </xsl:if>
</xsl:template>




<xsl:template match="SimpleActionForm">
  <form>
    <xsl:call-template name="actionParameterHelper"/>
    <xsl:call-template name="SimpleActionHelper"/>
  </form>
</xsl:template>


<xsl:template match="SimpleActionItem">
  <xsl:call-template name="SimpleFormItemPlain"/>
</xsl:template>


<xsl:template match="SimpleActionSelect">
  <xsl:call-template name="SimpleFormSelectPlain"/>
</xsl:template>


<xsl:template match="SimpleActionOption">
  <xsl:call-template name="SimpleFormOptionHelper"/>
</xsl:template>



<xsl:template name="findAttrValue">
   <xsl:param name="attributeName" select="'NOT_DEFINED'"/>
   <xsl:if test="(string-length($attributeName) != 0) and not($attributeName = 'NOT_DEFINED')">
       <xsl:choose>
         <xsl:when test="./SimpleAttr[@name=$attributeName and (not(@deviceclass) or @deviceclass='')]"> 
            <xsl:value-of select="./SimpleAttr[@name=$attributeName and (not(@deviceclass) or @deviceclass='')]"/>
         </xsl:when>
         <xsl:otherwise>
          <xsl:value-of select="./@*[local-name() = $attributeName]"/>
         </xsl:otherwise>
       </xsl:choose>
   </xsl:if>
</xsl:template>



<xsl:template name="checkTarget">
  <xsl:choose>
     <xsl:when test="@static_target">
           <xsl:value-of select="@static_target"/>
     </xsl:when>
     <xsl:otherwise>
           <xsl:value-of select="p2g:replace(string(@target),'&amp;','__AMP__')"/>
     </xsl:otherwise>
  </xsl:choose>
</xsl:template>



<xsl:template name="findActionDescendent">
  <xsl:variable name="theType" select="@type"/>
  <xsl:variable name="curNodeID" select="generate-id(.)"/>
  <xsl:choose>
    <xsl:when test="@type and ../*//SimpleAction[not(@deviceclass) or contains(@deviceclass,$deviceclass)][@type=$theType and generate-id() != $curNodeID]">
      <xsl:text>true</xsl:text>
    </xsl:when>
    <xsl:otherwise>
      <xsl:text>false</xsl:text>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>




<xsl:template name="findBindDescendent">
  <xsl:variable name="theType" select="SimpleMatch[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]/@type"/>
  <xsl:variable name="curNodeID">
    <xsl:for-each select="SimpleMatch[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)][1]">
      <xsl:value-of select="generate-id(.)"/>
    </xsl:for-each>
  </xsl:variable>

  <xsl:choose>
    <xsl:when test="string-length($theType) != 0 and ../*//SimpleBind[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleMatch[not(@deviceclass) or contains(@deviceclass,$deviceclass)]/SimpleKey[not(@deviceclass) or contains(@deviceclass,$deviceclass)][@type=$theType and generate-id() != $curNodeID]">
      <xsl:text>true</xsl:text>
    </xsl:when>
    <xsl:otherwise>
      <xsl:text>false</xsl:text>
    </xsl:otherwise>
  </xsl:choose>
</xsl:template>

<xsl:template name="renderTargetAttribute">
  <xsl:param name="theTarget"/>

  <xsl:attribute name="href">
    <xsl:choose>
      <xsl:when test="starts-with($theTarget, 'callto:')">
        <xsl:value-of select="concat('tel:',substring-after($theTarget,'callto:'))"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$theTarget"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:attribute>
</xsl:template>

<xsl:template name="renderAccessButton">
  <xsl:if test="@dtmf">
    <xsl:attribute name="accesskey">
      <xsl:value-of select="@dtmf"/>
    </xsl:attribute>
    <xsl:choose>
      <xsl:when test="@dtmf='1'"><xsl:text disable-output-escaping="yes">__AMP__#63879;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='2'"><xsl:text disable-output-escaping="yes">__AMP__#63880;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='3'"><xsl:text disable-output-escaping="yes">__AMP__#63881;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='4'"><xsl:text disable-output-escaping="yes">__AMP__#63882;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='5'"><xsl:text disable-output-escaping="yes">__AMP__#63883;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='6'"><xsl:text disable-output-escaping="yes">__AMP__#63884;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='7'"><xsl:text disable-output-escaping="yes">__AMP__#63885;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='8'"><xsl:text disable-output-escaping="yes">__AMP__#63886;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='9'"><xsl:text disable-output-escaping="yes">__AMP__#63887;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='0'"><xsl:text disable-output-escaping="yes">__AMP__#63888;</xsl:text></xsl:when>
      <xsl:when test="@dtmf='*'"><xsl:text>[*]</xsl:text></xsl:when>
      <xsl:when test="@dtmf='#'"><xsl:text>[#]</xsl:text></xsl:when>
    </xsl:choose>
  </xsl:if>
</xsl:template>

<xsl:template name="renderSpace">
  <xsl:param name="N" select="number(1)"/>
  <font>
    <xsl:call-template name="print-nbsp">
      <xsl:with-param name="N" select="number($N - 1)"/>
    </xsl:call-template>
  </font>
</xsl:template>

<xsl:template name="print-nbsp">
  <xsl:param name="N" select="number(1)"/>

  <xsl:text disable-output-escaping="yes">&amp;nbsp;</xsl:text>
  <xsl:if test="$N > 0">
    <xsl:call-template name="print-nbsp">
      <xsl:with-param name="N" select="number($N - 1)"/>
    </xsl:call-template>
  </xsl:if>
</xsl:template>

</xsl:stylesheet>
