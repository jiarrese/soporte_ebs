 <!-- $Header: mxml-html40.xsl 120.0.12010000.3 2010/04/13 12:35:46 htank noship $-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:saxon="http://www.oracle.com/XSL/Transform/java" xmlns:p2g="http://www.oracle.com/XSL/Transform/java/oracle.apps.csf.wireless.server.XSLJava" xmlns:oracle="http://www.oracle.com/XSL/Transform/java" version="1.0" extension-element-prefixes="oracle saxon" exclude-result-prefixes="oracle p2g saxon">
    <xsl:param name="printDocType" select="false()"/>
  <xsl:output method="html" indent="no"/>
  <xsl:strip-space elements="*"/>
  <xsl:variable name="gv-SimpleResult" select="//SimpleResult"/>
  <xsl:variable name="gv-backgroundColor">
    <xsl:call-template name="get-background-color"/>
  </xsl:variable>
  <xsl:variable name="gv-cell-tag">
    <xsl:value-of select="'td'"/>
  </xsl:variable>
  <xsl:variable name="gv-cellspacing" select="number(0)"/>
  <xsl:variable name="gv-deviceclass" select="//_DeviceCategory[1]"/>
  <xsl:variable name="gv-fontTag">
    <xsl:value-of select="'font'"/>
  </xsl:variable>
  <xsl:variable name="gv-formLabelAlignment" select="'right'"/>
  <xsl:variable name="gv-header-tag">
    <xsl:value-of select="'th'"/>
  </xsl:variable>
  <xsl:variable name="gv-logicalDevice" select="//_LOGICAL_DEVICE[1]"/>
  <xsl:variable name="gv-namedLinkAttr">
    <xsl:value-of select="'name'"/>
  </xsl:variable>
  <xsl:variable name="gv-row-tag">
    <xsl:value-of select="'tr'"/>
  </xsl:variable>
  <xsl:variable name="gv-screen-width" select="//_Screenwidth[1]"/>
  <xsl:variable name="gv-submitString" select="p2g:getLocalizedMessage('stylesheet.submit')"/>
  <xsl:variable name="gv-table-tag">
    <xsl:value-of select="'table'"/>
  </xsl:variable>
  <xsl:variable name="gv-voiceCapable" select="p2g:isVoiceCapable()"/>
  <xsl:template match="/">
      <xsl:if test="$printDocType = true()">
          <xsl:call-template name="print-doc-type"/>
      </xsl:if>
    <xsl:for-each select="$gv-SimpleResult">
      <html>
        <xsl:call-template name="render-html"/>
      </html>
    </xsl:for-each>
  </xsl:template>
  <xsl:template match="SimpleAction">
    <xsl:if test="not(@type = 'nospeech' or                       @type = 'noinput' or                       @type = 'nomatch' or                       @type = 'badnext' or                       @type = 'anyerror' or                       @type = 'error' or                       @type = 'cancel' or                       @type = 'exit' or                       @type = 'help'                      )">
      <xsl:apply-templates mode="render-context" select="."/>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleActionForm">
    <form>
      <xsl:apply-templates mode="render-form-action" select="."/>
      <xsl:apply-templates mode="process" select="*"/>
    </form>
  </xsl:template>
  <xsl:template match="SimpleActionItem">
    <xsl:call-template name="renderGenericTitleHelper"/>
    <xsl:call-template name="renderSimpleFormItemHelper"/>
    <xsl:apply-templates mode="process" select="*"/>
  </xsl:template>
  <xsl:template match="SimpleActionSelect">
    <xsl:call-template name="renderGenericTitleHelper"/>
    <xsl:call-template name="SimpleFormSelectPlain"/>
  </xsl:template>
  <xsl:template match="SimpleAssign">
  </xsl:template>
  <xsl:template match="SimpleAudio">
    <xsl:apply-templates mode="process" select="node()"/>
  </xsl:template>
  <xsl:template match="SimpleBind">
    <xsl:apply-templates mode="render-context" select="."/>
  </xsl:template>
  <xsl:template match="SimpleBreak">
    <xsl:choose>
      <xsl:when test="@rule = 'true'"><hr/></xsl:when>
      <xsl:otherwise><br/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleCache">
  </xsl:template>
  <xsl:template match="SimpleCase">
  </xsl:template>
  <xsl:template match="SimpleCatch">
  </xsl:template>
  <xsl:template match="SimpleClear">
  </xsl:template>
  <xsl:template match="SimpleCol">
    <xsl:element name="{$gv-cell-tag}">
      <xsl:call-template name="render-SimpleCol-attributes"/>
      <xsl:apply-templates mode="process" select="node()"/>
    </xsl:element>
  </xsl:template>
  <xsl:template match="SimpleContainer">
    <xsl:call-template name="render-SimpleContainer-anchor"/>
    <xsl:apply-templates mode="process-simplecontainer" select="node()"/>
    <xsl:if test="SimpleHref[@type]">
      <div>
        <xsl:call-template name="div-halign"/>
        <xsl:apply-templates select="SimpleHref[@type]"/>
      </div>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleDTMF">
  </xsl:template>
  <xsl:template match="SimpleDisconnect">
  </xsl:template>
  <xsl:template match="SimpleDisplay">
  </xsl:template>
  <xsl:template match="SimpleEm">
    <em>
      <xsl:apply-templates mode="process" select="node()"/>
    </em>
  </xsl:template>
  <xsl:template match="SimpleEmail">
    <a href="mailto:{@target}">
      <xsl:apply-templates mode="process" select="node()"/>
    </a>
  </xsl:template>
  <xsl:template match="SimpleEvent">
  </xsl:template>
  <xsl:template match="SimpleExit">
  </xsl:template>
  <xsl:template match="SimpleFinish">
  </xsl:template>
  <xsl:template match="SimpleFooter">
    <xsl:choose>
      <xsl:when test="@target">
        <form>
          <xsl:apply-templates mode="render-form-action" select="."/>
          <xsl:apply-templates mode="process" select="node()"/>
        </form>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="process" select="node()"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleForm">
    <xsl:call-template name="renderCardLevelTitle"/>
    <form>
      <xsl:apply-templates mode="render-form-enctype" select="."/>
      <xsl:apply-templates mode="render-misc-form-attributes" select="."/>
      <xsl:apply-templates mode="render-form-action" select="."/>
      <xsl:call-template name="processTabularHelper">
        <xsl:with-param name="curPos" select="number(1)"/>
        <xsl:with-param name="bgColor">
          <xsl:choose>
            <xsl:when test="@bgcolor != ''">
              <xsl:value-of select="@bgcolor"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="$gv-backgroundColor"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:with-param>
      </xsl:call-template>
      <xsl:for-each select="SimpleFormItem[@type = 'hidden' or @displaymode = 'hidden']">
        <input type="hidden">
          <xsl:call-template name="render-name-attribute"/>
          <xsl:call-template name="render-value-attribute"/>
        </input>
      </xsl:for-each>
      <xsl:call-template name="renderAction"/>
      <xsl:apply-templates mode="render-default-button" select="."/>      
    </form>
  </xsl:template>
  <xsl:template match="SimpleFormItem">
      <xsl:choose>
          <xsl:when test="@type = 'signature'"/>
          <xsl:when test="@type = 'hidden' or @displaymode = 'hidden'"/>
          <xsl:otherwise>
              <xsl:apply-templates mode="render-context" select="."/>
          </xsl:otherwise>
      </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleFormOption">
  </xsl:template>
  <xsl:template match="SimpleFormOption[ancestor::SimpleFormSelect]">
    <xsl:choose>
      <xsl:when test="ancestor::SimpleFormSelect[@displaymode='checkbox' or @type='radio' or @type='checkbox']">
        <input>
            <xsl:call-template name="render-common-input-attributes"/>
          <xsl:call-template name="render-value-attribute"/>
          <xsl:apply-templates mode="render-SimpleFormOption-input-attributes" select="ancestor::SimpleFormSelect">
            <xsl:with-param name="selected" select="@selected"/>
          </xsl:apply-templates>
        </input>
        <xsl:call-template name="render-title-helper"/>
        <xsl:apply-templates mode="rich-text" select="."/>
      </xsl:when>
      <xsl:otherwise>
        <option>
          <xsl:call-template name="render-option-attributes"/>
          <xsl:apply-templates mode="plain-text" select="."/>
        </option>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleFormSelect">
    <xsl:apply-templates mode="render-context" select="."/>
  </xsl:template>
  <xsl:template match="SimpleFormSelect/SimpleOptGroup">
    <xsl:apply-templates mode="process" select="*"/>
  </xsl:template>
  <xsl:template match="SimpleGo">
  </xsl:template>
  <xsl:template match="SimpleGrammar">
  </xsl:template>
  <xsl:template match="SimpleHeader">
    <xsl:variable name="title" select="SimpleTitle[1]"/>
    <xsl:variable name="href" select="SimpleHref"/>
    <xsl:variable name="text-item" select="SimpleTextItem[1]"/>
    <table>
      <xsl:call-template name="render-table-attributes"/>
      <tr>
        <td>
          <xsl:call-template name="render-SimpleHeader-title-attributes">
            <xsl:with-param name="href" select="$href"/>
            <xsl:with-param name="text-item" select="$text-item"/>
          </xsl:call-template>
          <xsl:if test="$title">
            <xsl:call-template name="render-SimpleHeader-title">
              <xsl:with-param name="title" select="$title"/>
            </xsl:call-template>
          </xsl:if>
        </td>
        <xsl:if test="$href">
          <td>
            <xsl:call-template name="render-SimpleHeader-attributes"/>
            <xsl:call-template name="render-SimpleHeader-href">
              <xsl:with-param name="href" select="$href"/>
            </xsl:call-template>
          </td>
        </xsl:if>
      </tr>
      <xsl:if test="$text-item">
        <tr>
          <td>
            <xsl:call-template name="render-SimpleHeader-attributes"/>
            <xsl:call-template name="render-SimpleHeader-text">
              <xsl:with-param name="text-item" select="$text-item"/>
            </xsl:call-template>
          </td>
        </tr>
      </xsl:if>
    </table>
  </xsl:template>
  <xsl:template match="SimpleHelp">
    <xsl:apply-templates mode="render-context" select="."/>
  </xsl:template>
  <xsl:template match="SimpleHref">
    <xsl:apply-templates mode="render-context" select="."/>
  </xsl:template>
  <xsl:template match="SimpleImage">
    <xsl:apply-templates mode="render-image" select="."/>
    <xsl:apply-templates mode="process" select="node()"/>
  </xsl:template>
  <xsl:template match="SimpleImage[@target]">
    <xsl:call-template name="render-anchor"/>
  </xsl:template>
  <xsl:template match="SimpleKey">
  </xsl:template>
  <xsl:template match="SimpleMItem">
  </xsl:template>
  <xsl:template match="SimpleMatch">
  </xsl:template>
  <xsl:template match="SimpleMenu">
    <xsl:call-template name="renderCardLevelTitle"/>
    <xsl:call-template name="processTabularHelper">
      <xsl:with-param name="curPos" select="number(1)"/>
      <xsl:with-param name="bgColor" select="$gv-backgroundColor"/>
    </xsl:call-template>
    <xsl:apply-templates select="Action[@target]"/>
  </xsl:template>
  <xsl:template match="SimpleMenuItem">
    <xsl:apply-templates mode="render-context" select="."/>
  </xsl:template>
  <xsl:template match="SimpleMenuItemField">
  </xsl:template>
  <xsl:template match="SimpleMeta">
    <meta>
      <xsl:copy-of select="@content"/>
      <xsl:copy-of select="@http-equiv"/>
      <xsl:copy-of select="@name"/>
    </meta>
  </xsl:template>
  <xsl:template match="SimpleName">
  </xsl:template>
  <xsl:template match="SimpleOptGroup">
  </xsl:template>
  <xsl:template match="SimplePhone">
    <xsl:apply-templates mode="render-context" select="."/>
  </xsl:template>
  <xsl:template match="SimplePrev">
  </xsl:template>
  <xsl:template match="SimpleProperty">
  </xsl:template>
  <xsl:template match="SimpleRefresh">
  </xsl:template>
  <xsl:template match="SimpleReprompt">
  </xsl:template>
  <xsl:template match="SimpleResult">
  </xsl:template>
  <xsl:template match="SimpleRow">
    <xsl:element name="{$gv-row-tag}">
      <xsl:call-template name="render-SimpleRow-attributes"/>
      <xsl:apply-templates select="SimpleCol"/>
    </xsl:element>
  </xsl:template>
  <xsl:template match="SimpleSpan">
    <xsl:apply-templates mode="render-with-font" select="."/>
  </xsl:template>
  <xsl:template match="SimpleSpeech">
    <xsl:apply-templates mode="process" select="node()"/>
  </xsl:template>
  <xsl:template match="SimpleStrong">
    <strong>
      <xsl:apply-templates mode="process" select="node()"/>
    </strong>
  </xsl:template>
  <xsl:template match="SimpleSubmit">
  </xsl:template>
  <xsl:template match="SimpleSwitch">
  </xsl:template>
  <xsl:template match="SimpleTable">
    <xsl:call-template name="renderCardLevelTitle"/>
    <xsl:element name="{$gv-table-tag}">
      <xsl:call-template name="render-SimpleTable-attributes"/>
      <xsl:apply-templates mode="process" select="*"/>
    </xsl:element>
  </xsl:template>
  <xsl:template match="SimpleTableBody">
    <xsl:apply-templates select="SimpleRow"/>
  </xsl:template>
  <xsl:template match="SimpleTableHeader">
    <xsl:element name="{$gv-row-tag}">
      <xsl:call-template name="render-SimpleRow-attributes"/>
      <xsl:apply-templates mode="header" select="SimpleCol"/>
    </xsl:element>
  </xsl:template>
  <xsl:template match="SimpleTask">
  </xsl:template>
  <xsl:template match="SimpleText">
    <xsl:call-template name="renderCardLevelTitle"/>
    <xsl:apply-templates mode="process" select="node()"/>
    <xsl:apply-templates select="Action[@target]"/>
  </xsl:template>
  <xsl:template match="SimpleTextField">
    <xsl:apply-templates mode="render-context" select="."/>
  </xsl:template>
  <xsl:template match="SimpleTextItem">
    <xsl:apply-templates mode="render-context" select="."/>
  </xsl:template>
  <xsl:template match="SimpleTimer">
    <xsl:if test="not(parent::SimpleResult or parent::SimpleContainer)">
      <A href="{@target}">Skip this page</A>
      <br/>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleTitle">
    <xsl:apply-templates mode="render-with-font" select="."/>
  </xsl:template>
  <xsl:template match="SimpleUnderline">
    <u>
      <xsl:apply-templates mode="process" select="node()"/>
    </u>
  </xsl:template>
  <xsl:template match="SimpleValue">
  </xsl:template>
  <xsl:template match="dollar">
    <xsl:if test="not(self::SimpleFormItem or self::SimpleFormSelect)">
      <xsl:value-of select="'$'"/>
      <xsl:apply-templates mode="process" select="node()"/>
    </xsl:if>
  </xsl:template>
  <xsl:template match="text()">
          <xsl:variable name="textNode">
               <xsl:choose>
                 <xsl:when test="ancestor::SimpleTextItem[@wrapmode='truncate' and @truncate_char]">        
                   <xsl:value-of select="p2g:truncate(string(.),number(normalize-space(ancestor::SimpleTextItem/@truncate_char)),boolean(''))"/>         
                 </xsl:when>
                 <xsl:when test="ancestor::SimpleTextItem[@wrapmode='truncate_left' and @truncate_char]">        
                   <xsl:value-of select="p2g:truncate(string(.),number(normalize-space(ancestor::SimpleTextItem/@truncate_char)),boolean('true'))"/>         
                 </xsl:when>
                 <xsl:otherwise>
                   <xsl:value-of select="."/>
                 </xsl:otherwise>
               </xsl:choose>
           </xsl:variable>     
        <xsl:value-of select="$textNode"/>
  </xsl:template>
  <xsl:template name="SimpleFormSelectPlain">
    <xsl:choose>
      <xsl:when test="@displaymode='checkbox' or @type='radio' or @type='checkbox'">
        <xsl:apply-templates mode="process" select="*"/>
      </xsl:when>
      <xsl:otherwise>
        <select>
          <xsl:call-template name="render-select-attributes"/>
          <xsl:call-template name="render-name-attribute"/>
          <xsl:if test="@multiple = 'true'">
            <xsl:variable name="options" select="count(.//SimpleFormOption)"/>
            <xsl:attribute name="multiple">
              <xsl:value-of select="'multiple'"/>
            </xsl:attribute>
            <xsl:attribute name="size">
              <xsl:choose>
                <xsl:when test="@size > 0">
                  <xsl:value-of select="@size"/>
                </xsl:when>
                <xsl:when test="$options > 0">
                  <xsl:value-of select="$options"/>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:value-of select="'1'"/>
                </xsl:otherwise>
              </xsl:choose>
            </xsl:attribute>
          </xsl:if>
          <xsl:apply-templates mode="process-SimpleFormSelect-children" select="*"/>
        </select>
        <xsl:apply-templates mode="process-SimpleFormSelect-action" select="*"/>
        <xsl:apply-templates select="SimpleHelp"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="check-font-attributes">
    <xsl:choose>
      <xsl:when test="@size or @color or @font">
        <xsl:value-of select="true()"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="false()"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="clean-phone-number">
      <xsl:param name="number"/>
      <xsl:value-of select="translate($number, '    ()-', '')"/>
  </xsl:template>
  <xsl:template name="div-halign">
    <xsl:call-template name="halign"/>
  </xsl:template>
  <xsl:template name="findImageExtension">
    <xsl:if test="normalize-space(@src) and not(@imagematched)">
      <xsl:variable name="temp" select="p2g:processImage(.,'gif')"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="get-background-color">
    <xsl:choose>
      <xsl:when test="normalize-space($gv-SimpleResult/@bgcolor)">
        <xsl:value-of select="$gv-SimpleResult/@bgcolor"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="'#FFFFFF'"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="get-name">
    <xsl:choose>
      <xsl:when test="boolean(normalize-space(@id))"><xsl:value-of select="normalize-space(@id)"/></xsl:when>
      <xsl:when test="boolean(normalize-space(@name))"><xsl:value-of select="normalize-space(@name)"/></xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="halign">
      <xsl:variable name="align" select="normalize-space(ancestor-or-self::*[@halign][1]/@halign)"/>
      <xsl:if test="$align = 'left' or $align = 'center' or $align = 'right'">
          <xsl:attribute name="align">
              <xsl:value-of select="$align"/>
          </xsl:attribute>
      </xsl:if>
  </xsl:template>
  <xsl:template name="normalize-content">
        <xsl:param name="content"/>
        <!--
        <xsl:choose>
            <xsl:when test="function-available('oracle:node-set')">
                <xsl:apply-templates mode="normalize-content" select="oracle:node-set($content)/node()"/>
            </xsl:when>
            <xsl:when test="function-available('saxon:node-set')">
                <xsl:apply-templates mode="normalize-content" select="saxon:node-set($content)/node()"/>
            </xsl:when>
            <xsl:otherwise>-->
                <xsl:copy-of select="$content"/>
            <!--</xsl:otherwise>
        </xsl:choose>-->
  </xsl:template>
  <xsl:template name="print-doc-type">
  </xsl:template>
  <xsl:template name="print-nbsp">
    <xsl:param name="N" select="number(1)"/>
    <xsl:value-of disable-output-escaping="yes" select="'&amp;nbsp;'"/>
    <xsl:if test="$N > 0">
      <xsl:call-template name="print-nbsp">
        <xsl:with-param name="N" select="number($N - 1)"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>
  <xsl:template name="processTabularHelper">
    <xsl:param name="curPos"/>
    <xsl:param name="bgColor"/>
    <xsl:variable name="curElement" select="*[position() = $curPos]"/>
    <xsl:choose>
      <xsl:when test="local-name($curElement) = 'SimpleRuler'      or                       local-name($curElement) = 'SimpleBreak'      or                       local-name($curElement) = 'SimpleTitle'      or                       local-name($curElement) = 'SimpleActionForm'">
        <xsl:apply-templates mode="process" select="$curElement"/>
        <xsl:if test="count(*) > $curPos">
          <xsl:call-template name="processTabularHelper">
            <xsl:with-param name="curPos" select="number($curPos+1)"/>
            <xsl:with-param name="bgColor" select="$bgColor"/>
          </xsl:call-template>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="nextPos">
          <xsl:choose>
            <xsl:when test="local-name($curElement) = 'SimpleMenuItem' and count($curElement/SimpleMenuItemField) > 0">
              <xsl:for-each select="                                     *[position() > $curPos]                                     [self::SimpleActionForm or                                     self::SimpleRuler      or                                     self::SimpleBreak      or                                     (self::SimpleMenuItem and count(./SimpleMenuItemField) = 0)][1]">
                <xsl:value-of select="number(1 + count(preceding-sibling::*))"/>
              </xsl:for-each>
            </xsl:when>
            <xsl:otherwise>
              <xsl:for-each select="                                     *[position() > $curPos]                                     [self::SimpleRuler      or                                     self::SimpleActionForm or                                     self::SimpleBreak      or                                     (self::SimpleMenuItem and count(./SimpleMenuItemField) > 0)][1]">
                <xsl:value-of select="number(1 + count(preceding-sibling::*))"/>
              </xsl:for-each>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:variable>
        <xsl:call-template name="render-TabularHelper-body">
          <xsl:with-param name="curPos" select="$curPos"/>
          <xsl:with-param name="nextPos" select="$nextPos"/>
          <xsl:with-param name="bgColor" select="$bgColor"/>
        </xsl:call-template>
        <xsl:if test="$nextPos > 0">
          <xsl:call-template name="processTabularHelper">
            <xsl:with-param name="curPos" select="number($nextPos)"/>
            <xsl:with-param name="bgColor" select="$bgColor"/>
          </xsl:call-template>
        </xsl:if>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="render-SimpleCol-attributes">
    <xsl:if test="$gv-cell-tag = 'td'">
      <xsl:call-template name="valign"/>
      <xsl:call-template name="halign"/>
      <xsl:if test="@wrapmode='nowrap'">
        <xsl:attribute name="nowrap"/>
      </xsl:if>
      <xsl:copy-of select="@rowspan"/>
      <xsl:copy-of select="@colspan"/>
      <xsl:copy-of select="@height"/>
      <xsl:copy-of select="@width"/>
      <xsl:copy-of select="@bgcolor"/>
      <xsl:copy-of select="@bordercolor"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-SimpleContainer-anchor">
    <xsl:if test="count(../SimpleContainer) > 1">
      <a>
        <xsl:attribute name="{$gv-namedLinkAttr}">
          <xsl:variable name="idVar">
            <xsl:call-template name="get-name"/>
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
      </a>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-SimpleHeader-attributes">
    <xsl:attribute name="align">
      <xsl:value-of select="'right'"/>
    </xsl:attribute>
    <xsl:attribute name="nowrap"/>
  </xsl:template>
  <xsl:template name="render-SimpleHeader-href">
    <xsl:param name="href"/>
    <xsl:for-each select="$href">
      <xsl:if test="position() != 1">
        <xsl:value-of select="'|'"/>
      </xsl:if>
      <xsl:apply-templates select="."/>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-SimpleHeader-text">
    <xsl:param name="text-item"/>
    <xsl:apply-templates select="$text-item"/>
  </xsl:template>
  <xsl:template name="render-SimpleHeader-title">
    <xsl:param name="title"/>
    <xsl:apply-templates select="$title"/>
  </xsl:template>
  <xsl:template name="render-SimpleHeader-title-attributes">
    <xsl:param name="href"/>
    <xsl:param name="text-item"/>
    <xsl:if test="$text-item and $href">
      <xsl:attribute name="rowspan">
        <xsl:value-of select="'2'"/>
      </xsl:attribute>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-SimpleRow-attributes">
    <xsl:if test="$gv-row-tag = 'tr'">
      <xsl:call-template name="halign"/>
      <xsl:call-template name="valign"/>
      <xsl:copy-of select="@height"/>
      <xsl:copy-of select="@width"/>
      <xsl:copy-of select="@bgcolor"/>
      <xsl:copy-of select="@bordercolor"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-SimpleTable-attributes">
    <xsl:if test="$gv-table-tag = 'table'">
      <xsl:copy-of select="@border"/>
      <xsl:copy-of select="@cellspacing"/>
      <xsl:copy-of select="@cellpadding"/>
      <xsl:copy-of select="@bordercolor"/>
      <xsl:copy-of select="@bgcolor"/>
      <xsl:copy-of select="@height"/>
      <xsl:copy-of select="@width"/>
      <xsl:call-template name="halign"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-TabularHelper-body">
    <xsl:param name="curPos"/>
    <xsl:param name="nextPos"/>
    <xsl:param name="bgColor"/>
    <xsl:element name="{$gv-table-tag}">
      <xsl:call-template name="render-table-attributes">
        <xsl:with-param name="bgColor" select="$bgColor"/>
      </xsl:call-template>
      <xsl:choose>
        <xsl:when test="$nextPos > 0">
          <xsl:apply-templates mode="process" select="*[position() >= $curPos and position() &lt; $nextPos]"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:apply-templates mode="process" select="*[position() >= $curPos]"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:element>
  </xsl:template>
  <xsl:template name="render-anchor">
      <xsl:param name="target">
          <xsl:call-template name="checkTarget"/>
      </xsl:param>
      <xsl:choose>
          <xsl:when test="not(normalize-space($target)) and @number">
              <xsl:call-template name="render-callto">
                  <xsl:with-param name="target">
                      <xsl:call-template name="clean-phone-number">
                          <xsl:with-param name="number" select="@number"/>
                      </xsl:call-template>
                  </xsl:with-param>
              </xsl:call-template>
          </xsl:when>
          <xsl:when test="starts-with($target, 'callto:')">
              <xsl:call-template name="render-callto">
                  <xsl:with-param name="target" select="$target"/>
              </xsl:call-template>
          </xsl:when>
          <xsl:otherwise>
              <xsl:variable name="body">
                  <xsl:call-template name="normalize-content">
                      <xsl:with-param name="content">
                          <xsl:apply-templates mode="render-anchor-body" select="."/>
                      </xsl:with-param>
                  </xsl:call-template>
              </xsl:variable>
              <xsl:if test="boolean($body)">
                  <a href="{$target}">
                      <xsl:call-template name="render-anchor-attributes"/>
                      <xsl:copy-of select="$body"/>
                  </a>
              </xsl:if>
          </xsl:otherwise>
      </xsl:choose>
  </xsl:template>
  <xsl:template name="render-anchor-attributes">
      <xsl:copy-of select="@accesskey"/>
      <xsl:copy-of select="@charset"/>
      <xsl:copy-of select="@hreflang"/>
      <xsl:copy-of select="@rel"/>
      <xsl:copy-of select="@rev"/>
      <xsl:call-template name="render-tabindex"/>
  </xsl:template>
  <xsl:template name="render-body">
    <xsl:apply-templates mode="process" select="$gv-SimpleResult/node()"/>
  </xsl:template>
  <xsl:template name="render-body-attributes">
    <xsl:attribute name="bgcolor">
      <xsl:value-of select="$gv-backgroundColor"/>
    </xsl:attribute>
    <xsl:if test="@linkcolor != ''">
      <xsl:attribute name="link">
        <xsl:value-of select="@linkcolor"/>
      </xsl:attribute>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-callto">
      <xsl:param name="target"/>  
      <xsl:choose>
          <xsl:when test="$gv-voiceCapable = 'true'">
              <xsl:variable name="body">
                  <xsl:call-template name="normalize-content">
                      <xsl:with-param name="content">
                          <xsl:apply-templates mode="render-anchor-body" select="."/>
                      </xsl:with-param>
                  </xsl:call-template>
              </xsl:variable>
              <xsl:if test="boolean($body)">
                  <a>
                      <xsl:call-template name="render-callto-href">
                          <xsl:with-param name="target" select="$target"/>
                      </xsl:call-template>
                      <xsl:call-template name="render-anchor-attributes"/>
                      <xsl:copy-of select="$body"/>
                  </a>
              </xsl:if>
          </xsl:when>
          <xsl:otherwise>
              <xsl:call-template name="render-phone-number">
                  <xsl:with-param name="target" select="$target"/>
              </xsl:call-template>
          </xsl:otherwise>
      </xsl:choose>
  </xsl:template>
  <xsl:template name="render-callto-href">
    <xsl:param name="target"/>
    <xsl:attribute name="href">
        <xsl:choose>
            <xsl:when test="starts-with($target, 'callto:')">
                <xsl:value-of select="concat('tel:', substring-after($target,'callto:'))"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="concat('tel:', $target)"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:attribute>
  </xsl:template>
  <xsl:template name="render-common-input-attributes">
      <xsl:copy-of select="@accept"/>
      <xsl:copy-of select="@align"/>
      <xsl:copy-of select="@alt"/>
      <xsl:copy-of select="@disabled"/>
      <xsl:copy-of select="@readonly"/>
      <xsl:call-template name="render-tabindex"/>
  </xsl:template>
  <xsl:template name="render-default-css-properties">
      <style type="text/css">
        <xsl:value-of select="'table, tr, td, th { border-style: none }'"/>
        <xsl:if test="$gv-backgroundColor != ''">
          <xsl:value-of select="concat('body { background-color: ', $gv-backgroundColor, ' }')"/>
        </xsl:if>
        <xsl:if test="normalize-space(@linkcolor) != ''">
          <xsl:value-of select="concat('a:link { color: ', normalize-space(@linkcolor), ' }')"/>
        </xsl:if>
        <xsl:if test="normalize-space(@alinkcolor) != ''">
          <xsl:value-of select="concat('a:active { color: ', normalize-space(@alinkcolor), ' }')"/>
        </xsl:if>
        <xsl:if test="normalize-space(@vlinkcolor) != ''">
          <xsl:value-of select="concat('a:visited { color: ',normalize-space(@vlinkcolor), ' }')"/>
        </xsl:if>
      </style>
  </xsl:template>
  <xsl:template name="render-font-attributes">
    <xsl:copy-of select="@size"/>
    <xsl:copy-of select="@color"/>
    <xsl:if test="boolean(normalize-space(@font))">
      <xsl:attribute name="face">
        <xsl:apply-templates select="@font"/>
      </xsl:attribute>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-head">
    <xsl:call-template name="render-head-title"/>
    <xsl:call-template name="renderRedirectMeta"/>
    <xsl:call-template name="renderCacheMeta"/>
    <xsl:apply-templates select="SimpleMeta"/>
  </xsl:template>
  <xsl:template name="render-head-title">
    <xsl:variable name="titleVar" select="normalize-space(SimpleContainer[1]/SimpleTitle[1])"/>
	<xsl:choose>
      <xsl:when test="boolean(normalize-space($titleVar))">
        <title>
          <xsl:value-of select="$titleVar"/>
        </title>
      </xsl:when>
	  <xsl:otherwise>
        <title>Mobile Field Service Wireless</title>	    
	  </xsl:otherwise>
	</xsl:choose>
  </xsl:template>
  <xsl:template name="render-html">
    <head>
      <xsl:call-template name="render-head"/>
    </head>
    <body>
      <xsl:call-template name="render-body-attributes"/>
      <xsl:call-template name="render-body"/>
    </body>
  </xsl:template>
  <xsl:template name="render-id-navigation">
    <xsl:variable name="id">
      <xsl:call-template name="get-name"/>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($id))">
      <a>
        <xsl:attribute name="{$gv-namedLinkAttr}">
          <xsl:value-of select="$id"/>
        </xsl:attribute>
      </a>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-input-control">
      <input>
          <xsl:call-template name="render-common-input-attributes"/>
          <xsl:call-template name="render-name-attribute"/>
          <xsl:call-template name="render-value-attribute"/>
          <xsl:copy-of select="@size"/>
          <xsl:copy-of select="@maxlength"/>
          <xsl:call-template name="render-input-type"/>
      </input>
  </xsl:template>
  <xsl:template name="render-input-type">
      <xsl:attribute name="type">
        <xsl:choose>
          <xsl:when test="@displaymode='hidden' or @type='hidden'">
            <xsl:value-of select="'hidden'"/>
          </xsl:when>
          <xsl:when test="@displaymode='noecho' or @type='password'">
            <xsl:value-of select="'password'"/>
          </xsl:when>
          <xsl:when test="@type='file'">
            <xsl:value-of select="'file'"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="'text'"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
  </xsl:template>
  <xsl:template name="render-linear-cell-attributes">
      <xsl:param name="colspan"/>
      <xsl:if test="$gv-cell-tag = 'td'">
          <xsl:call-template name="valign"/>
          <xsl:call-template name="halign"/>
          <xsl:if test="boolean(normalize-space($colspan)) and $colspan > 0">
              <xsl:attribute name="colspan">
                  <xsl:value-of select="$colspan"/>
              </xsl:attribute>
              <xsl:if test="self::SimpleAction">
                  <xsl:copy-of select="@align"/>
              </xsl:if>
          </xsl:if>
      </xsl:if>
  </xsl:template>
  <xsl:template name="render-multiple-submit-method">
    <xsl:choose>
      <xsl:when test="boolean(normalize-space(@method))">
        <xsl:value-of select="normalize-space(@method)"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="'post'"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="render-name-attribute">
    <xsl:variable name="nameVar">
      <xsl:call-template name="get-name"/>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($nameVar))">
      <xsl:attribute name="name"><xsl:value-of select="$nameVar"/></xsl:attribute>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-onclick-event">
  </xsl:template>
  <xsl:template name="render-option-attributes">
          <xsl:call-template name="render-value-attribute"/>
    <xsl:if test="@selected = 'true'">
      <xsl:attribute name="selected">
        <xsl:value-of select="'selected'"/>
      </xsl:attribute>
    </xsl:if>

      <xsl:copy-of select="@disabled"/>
  </xsl:template>
  <xsl:template name="render-phone-number">
    <xsl:param name="target"/>
    <xsl:if test="boolean(normalize-space($target))">
      <xsl:choose>
        <xsl:when test="starts-with($target, 'callto:')">
          <xsl:value-of select="concat('(',substring-after($target,'callto:'),')')"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="concat('(',$target,')')"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-row-attributes">
    <xsl:if test="$gv-row-tag = 'tr'">
      <xsl:call-template name="halign"/>
      <xsl:call-template name="valign"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-select-attributes">
      <xsl:copy-of select="@disabled"/>
      <xsl:call-template name="render-tabindex"/>
  </xsl:template>
  <xsl:template name="render-space">
    <xsl:param name="N" select="number(1)"/>
    <xsl:call-template name="print-nbsp">
      <xsl:with-param name="N" select="number($N - 1)"/>
    </xsl:call-template>
  </xsl:template>
  <xsl:template name="render-tabindex">
      <xsl:choose>
          <xsl:when test="normalize-space(@tabindex)">
              <xsl:copy-of select="@tabindex"/>
          </xsl:when>
          <xsl:otherwise>
              <xsl:attribute name="tabindex">
                  <xsl:number level="any" count="*" format="1"/>
              </xsl:attribute>
          </xsl:otherwise>
      </xsl:choose>
  </xsl:template>
  <xsl:template name="render-table-attributes">
    <xsl:param name="bgColor"/>
    <xsl:if test="$gv-table-tag = 'table'">
      <xsl:call-template name="halign"/>
      <xsl:attribute name="border">
        <xsl:value-of select="'0'"/>
      </xsl:attribute>
      <xsl:attribute name="cellpadding">
        <xsl:value-of select="'0'"/>
      </xsl:attribute>
      <xsl:attribute name="cellspacing">
        <xsl:value-of select="$gv-cellspacing"/>
      </xsl:attribute>
      <xsl:attribute name="bgcolor">
        <xsl:choose>
          <xsl:when test="boolean(normalize-space($bgColor))">
            <xsl:value-of select="$bgColor"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$gv-backgroundColor"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-tabular-content-cell-attributes">
    <xsl:if test="$gv-cell-tag = 'td'">
      <xsl:attribute name="align">
        <xsl:value-of select="'left'"/>
      </xsl:attribute>
      <xsl:call-template name="valign"/>
      <xsl:call-template name="render-space"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-tabular-label-cell-attributes">
    <xsl:if test="$gv-cell-tag = 'td'">
      <xsl:attribute name="align">
        <xsl:value-of select="$gv-formLabelAlignment"/>
      </xsl:attribute>
      <xsl:call-template name="valign"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-textarea-attributes">
      <xsl:copy-of select="@accesskey"/>
      <xsl:copy-of select="@disabled"/>
      <xsl:copy-of select="@readonly"/>
      <xsl:call-template name="render-tabindex"/>
  </xsl:template>
  <xsl:template name="render-title-helper">
    <xsl:variable name="title">
       <xsl:call-template name="renderGenericTitleHelper"/>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($title))">
      <xsl:copy-of select="$title"/>
      <xsl:call-template name="render-space"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-value-attribute">
      <xsl:attribute name="value">
          <xsl:choose>
              <xsl:when test="boolean(normalize-space(@value))"><xsl:value-of select="@value"/></xsl:when>
              <xsl:when test="boolean(normalize-space(@default))"><xsl:value-of select="@default"/></xsl:when>
              <xsl:otherwise><xsl:value-of select="''"/></xsl:otherwise>
          </xsl:choose>
      </xsl:attribute>
  </xsl:template>
  <xsl:template name="renderAction">
    <xsl:variable name="actions" select="Action[not(@target)]"/>
    <xsl:choose>
      <xsl:when test="boolean($actions)">
        <xsl:apply-templates select="$actions"/>
      </xsl:when>
      <xsl:when test="0 = (count(.//SimpleBind/SimpleTask/SimpleSubmit) +                            count(.//SimpleFormItem/SimpleAction) +                            count(.//SimpleFormSelect/SimpleAction) +                            count(.//SimpleAction[not(@target or @static_target) or                                               (@target and not(starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:'))) or                                               (@static_target and not(starts-with(@static_target, '#') or starts-with(@static_target, 'callto:') or starts-with(@static_target, 'mailto:')))]) )">
        <xsl:apply-templates mode="render-input-button" select="."/>
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="renderCacheMeta">
    <xsl:variable name="cachedata" select="SimpleCache[@ttl]"/>
    <xsl:choose>
      <xsl:when test="$cachedata">
        <xsl:apply-templates mode="renderCacheMeta" select="$cachedata">
          <xsl:sort select="@ttl" data-type="number" order="ascending"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise>
        <meta http-equiv="Pragma" content="no-cache"/>
        <meta http-equiv="Cache-Control" content="no-cache"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="renderCardLevelTitle">
    <xsl:call-template name="render-id-navigation"/>
    <xsl:variable name="title">
      <xsl:call-template name="renderGenericTitleHelper"/>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($title))">
      <div>
        <xsl:call-template name="div-halign"/>
        <xsl:copy-of select="$title"/>
      </div>
    </xsl:if>
  </xsl:template>
  <xsl:template name="renderGenericTitleHelper">
    <xsl:variable name="title" select="SimpleTitle[1]"/>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($title))">
        <xsl:apply-templates select="$title"/>
      </xsl:when>
      <xsl:when test="boolean(normalize-space(@title))">
        <xsl:apply-templates mode="render-label" select="@title"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-label" select="node()[1]"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="renderRedirectMeta">
    <xsl:variable name="timer" select="SimpleTimer[@timer]"/>
    <xsl:choose>
      <xsl:when test="normalize-space($timer)">
        <xsl:apply-templates mode="renderRedirectMeta" select="$timer">
          <xsl:sort select="@timer" data-type="number" order="ascending"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="renderRedirectMeta" select="SimpleContainer/SimpleTimer[@timer]">
          <xsl:sort select="@timer" data-type="number" order="ascending"/>
        </xsl:apply-templates>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="renderSimpleFormItemHelper">
    <xsl:choose>
      <xsl:when test="@displaymode = 'textarea' or @type = 'textarea'">
        <textarea>
          <xsl:call-template name="render-textarea-attributes"/>
          <xsl:call-template name="render-name-attribute"/>
          <xsl:copy-of select="@rows"/>
          <xsl:copy-of select="@cols"/>
          <xsl:choose>
              <xsl:when test="boolean(normalize-space(@value))">
                  <xsl:value-of select="normalize-space(@value)"/>
              </xsl:when>
              <xsl:otherwise>
                  <xsl:value-of select="' '"/>
              </xsl:otherwise>
          </xsl:choose>
        </textarea>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="render-input-control"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="split">
    <xsl:param name="targetString"/>
    <xsl:if test="$targetString != ''">
      <xsl:variable name="hasAMP" select="contains($targetString, '__AMP__')"/>
      <xsl:choose>
        <xsl:when test="contains($targetString, '&amp;')">
          <xsl:choose>
            <xsl:when test="$hasAMP = true()">
              <xsl:variable name="len1" select="string-length(substring-before($targetString, '&amp;'))"/>
              <xsl:variable name="len2" select="string-length(substring-before($targetString, '__AMP__'))"/>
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
  <xsl:template name="splitHelper">
    <xsl:param name="nameValuePair"/>
    <xsl:if test="contains($nameValuePair, '=')">
      <input type="hidden">
        <xsl:attribute name="name">
          <xsl:value-of select="p2g:decodeURLValue(substring-before($nameValuePair, '='))"/>
        </xsl:attribute>
        <xsl:attribute name="value">
          <xsl:value-of select="p2g:decodeURLValue(substring-after($nameValuePair, '='))"/>
        </xsl:attribute>
      </input>
    </xsl:if>
  </xsl:template>
  <xsl:template name="valign">
      <xsl:variable name="align" select="normalize-space(ancestor-or-self::*[@valign][1]/@valign)"/>
      <xsl:attribute name="valign">
          <xsl:choose>
              <xsl:when test="$align = 'top' or $align = 'middle' or $align = 'bottom'">
                  <xsl:value-of select="$align"/>
              </xsl:when>
              <xsl:otherwise>
                  <xsl:choose>
                      <xsl:when test="ancestor::SimpleForm or ancestor::SimpleMenu">
                          <xsl:value-of select="'middle'"/>
                      </xsl:when>
                      <xsl:otherwise>
                          <xsl:value-of select="'top'"/>
                      </xsl:otherwise>
                  </xsl:choose>
              </xsl:otherwise>
          </xsl:choose>
      </xsl:attribute>
  </xsl:template>
  <xsl:template mode="checkTarget" name="checkTarget" match="*">
    <xsl:param name="stop"/>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space(@static_target))">
        <xsl:value-of select="normalize-space(@static_target)"/>
      </xsl:when>
      <xsl:when test="boolean(normalize-space(@target))">
        <xsl:value-of select="normalize-space(@target)"/>
      </xsl:when>
      <xsl:when test="not(normalize-space($stop))">
        <xsl:apply-templates mode="get-action-target" select="."/>
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="get-action-target" match="*">
  </xsl:template>
  <xsl:template mode="get-action-target" match="SimpleBind[SimpleTask/SimpleGo or SimpleTask/SimplePrev/Go]">
    <xsl:apply-templates mode="checkTarget" select="SimpleTask//SimpleGo[@target or static_target][1]">
      <xsl:with-param name="stop" select="'stop'"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="get-action-target" match="SimpleBind[SimpleTask/SimpleSubmit]">
    <xsl:apply-templates mode="checkTarget" select="SimpleTask/SimpleSubmit[@target or static_target][1]">
      <xsl:with-param name="stop" select="'stop'"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="get-action-target" match="SimpleMenuItemField">
    <xsl:apply-templates mode="checkTarget" select="..">
      <xsl:with-param name="stop" select="'stop'"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="get-anchor-target" match="SimpleBind[SimpleTask/SimpleSubmit]">
    <xsl:apply-templates mode="checkTarget" select="SimpleTask/SimpleSubmit[@target or @static_target][1]"/>
  </xsl:template>
  <xsl:template mode="header" match="SimpleCol">
    <xsl:element name="{$gv-header-tag}">
      <xsl:call-template name="render-SimpleCol-attributes"/>
      <xsl:apply-templates mode="process" select="node()"/>
    </xsl:element>
  </xsl:template>
  <xsl:template mode="normalize-content" match="*">
        <xsl:element name="{name(.)}">
            <xsl:copy-of select="@*"/>
            <xsl:apply-templates mode="normalize-content" select="node()"/>
        </xsl:element>
  </xsl:template>
  <xsl:template mode="normalize-content" match="text()">
        <xsl:if test="preceding-sibling::*[1]">
            <xsl:value-of select="' '"/>
        </xsl:if>
        <xsl:value-of select="normalize-space(.)"/>
        <xsl:if test="following-sibling::*[1]">
            <xsl:value-of select="' '"/>
        </xsl:if>
  </xsl:template>
  <xsl:template mode="plain-text" match="SimpleFormOption">
    <xsl:if test="parent::SimpleOptGroup/@label">
      <xsl:value-of select="concat(../@label, ':')"/>
    </xsl:if>
    <xsl:apply-templates mode="render-text" select="."/>
  </xsl:template>
  <xsl:template mode="process" match="Action">
  </xsl:template>
  <xsl:template mode="process" match="SimpleTitle">
  </xsl:template>
  <xsl:template mode="process" match="node()">
    <xsl:apply-templates select="."/>
  </xsl:template>
  <xsl:template mode="process-SimpleFormSelect-action" match="*">
  </xsl:template>
  <xsl:template mode="process-SimpleFormSelect-action" match="SimpleAction">
    <xsl:apply-templates select="."/>
  </xsl:template>
  <xsl:template mode="process-SimpleFormSelect-action" match="SimpleBind">
    <xsl:apply-templates select="."/>
  </xsl:template>
  <xsl:template mode="process-SimpleFormSelect-children" match="*">
    <xsl:apply-templates mode="process" select="."/>
  </xsl:template>
  <xsl:template mode="process-SimpleFormSelect-children" match="SimpleAction">
  </xsl:template>
  <xsl:template mode="process-SimpleFormSelect-children" match="SimpleBind">
  </xsl:template>
  <xsl:template mode="process-SimpleFormSelect-children" match="SimpleHelp">
  </xsl:template>
  <xsl:template mode="process-simplecontainer" match="SimpleHref[@type]">
  </xsl:template>
  <xsl:template mode="process-simplecontainer" match="node()">
    <xsl:apply-templates mode="process" select="."/>
  </xsl:template>
  <xsl:template mode="render-SimpleFormOption-input-attributes" match="SimpleFormSelect">
    <xsl:param name="selected"/>
    <xsl:if test="boolean(normalize-space(@name))">
      <xsl:attribute name="name">
        <xsl:value-of select="normalize-space(@name)"/>
      </xsl:attribute>
    </xsl:if>
    <xsl:attribute name="type">
      <xsl:choose>
        <xsl:when test="@displaymode='checkbox'">
          <xsl:choose>
            <xsl:when test="@multiple='true'">
              <xsl:value-of select="'checkbox'"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="'radio'"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="normalize-space(@type)"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
    <xsl:if test="$selected = 'true'">
      <xsl:attribute name="checked">
        <xsl:value-of select="'checked'"/>
      </xsl:attribute>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-action" match="SimpleAction">
    <xsl:variable name="pnode" select="preceding-sibling::*[1]"/>
    <xsl:variable name="target">
       <xsl:apply-templates mode="checkTarget" select="$pnode"/>
    </xsl:variable>
    <xsl:if test="not($pnode) or $pnode[not(self::SimpleAction or self::SimpleBind)] or                   (boolean(normalize-space($target)) and (starts-with($target, '#') or starts-with($target, 'callto:') or starts-with($target, 'mailto:')))">
      <xsl:choose>
        <xsl:when test="parent::SimpleForm">
          <xsl:apply-templates mode="render-simpleform" select=".">
            <xsl:with-param name="mode" select="'render-next-action'"/>
          </xsl:apply-templates>
        </xsl:when>
        <xsl:otherwise>
          <xsl:call-template name="render-space"/>
          <xsl:apply-templates mode="render-next-action" select="."/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-action" match="SimpleBind">
    <xsl:variable name="pnode" select="preceding-sibling::*[1]"/>
    <xsl:variable name="target">
       <xsl:apply-templates mode="checkTarget" select="$pnode"/>
    </xsl:variable>
    <xsl:if test="not($pnode) or $pnode[not(self::SimpleAction or self::SimpleBind)] or                   (boolean(normalize-space($target)) and (starts-with($target, '#') or starts-with($target, 'callto:') or starts-with($target, 'mailto:')))">
      <xsl:choose>
        <xsl:when test="parent::SimpleForm">
          <xsl:apply-templates mode="render-simpleform" select=".">
            <xsl:with-param name="mode" select="'render-next-action'"/>
          </xsl:apply-templates>
        </xsl:when>
        <xsl:otherwise>
          <xsl:call-template name="render-space"/>
          <xsl:apply-templates mode="render-next-action" select="."/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-anchor-body" match="*">
    <xsl:apply-templates mode="render-image" select="."/>
    <xsl:choose>
      <xsl:when test="normalize-space(@label) and not(normalize-space(.))">
        <xsl:apply-templates mode="render-label" select="@label"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="process" select="node()"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-anchor-body" match="SimpleBind[SimpleDisplay/SimpleTextItem]">
    <xsl:choose>
      <xsl:when test="boolean(SimpleDisplay/SimpleTextItem/SimpleImage)">
        <xsl:apply-templates mode="process" select="SimpleDisplay/SimpleTextItem/SimpleImage[1]"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="process" select="SimpleDisplay/SimpleTextItem[1]"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-border-attribute" match="*">
    <xsl:variable name="border" select="normalize-space(@border)"/>
    <xsl:variable name="bordercolor" select="normalize-space(@bordercolor)"/>
    <xsl:if test="$border or $bordercolor">
      <xsl:variable name="border-value">
        <xsl:if test="$border">
          <xsl:variable name="width">
            <xsl:apply-templates mode="render-border-value" select="@border"/>
          </xsl:variable>
          <xsl:value-of select="concat($width, ' ')"/>
        </xsl:if>
        <xsl:if test="($border and $border != 0) or $bordercolor">
          <xsl:value-of select="'solid '"/>
        </xsl:if>
        <xsl:if test="$bordercolor">
          <xsl:value-of select="$bordercolor"/>
        </xsl:if>
      </xsl:variable>
      <xsl:value-of select="concat('border: ', normalize-space($border-value))"/>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-border-value" match="@border">
    <xsl:choose>
      <xsl:when test="number(.) = 'NaN'">
        <xsl:value-of select="normalize-space(.)"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="concat(normalize-space(.), 'px')"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-content" match="*">
  </xsl:template>
  <xsl:template mode="render-content" match="Action">
    <xsl:call-template name="render-anchor"/>
    <xsl:if test="position() != last()">
      <xsl:call-template name="render-space"/>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleAction">
        <xsl:param name="mode"/>
        <xsl:choose>
            <xsl:when test="$mode = 'render-simpleform'">
                <xsl:apply-templates mode="render-input-button" select="."/>
            </xsl:when>
            <xsl:when test="$mode = 'render-next-action'">
                <xsl:apply-templates mode="render-next-action" select="."/>
            </xsl:when>
            <xsl:when test="ancestor::SimpleForm">
                <xsl:apply-templates mode="render-input-button" select="."/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:call-template name="render-anchor"/>
                <xsl:if test="not(boolean(normalize-space($mode)))">
                    <xsl:call-template name="render-space"/>
                </xsl:if>
            </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleBind[SimpleTask/SimpleGo or SimpleTask/SimplePrev/SimpleGo]">
      <xsl:call-template name="render-anchor"/>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleBind[SimpleTask/SimpleSubmit]">
        <xsl:param name="mode"/>
        <xsl:choose>
            <xsl:when test="$mode = 'render-simpleform'">
                <xsl:apply-templates mode="render-input-button" select="."/>
            </xsl:when>
            <xsl:when test="$mode = 'render-next-action'">
                <xsl:apply-templates mode="render-next-action" select="."/>
            </xsl:when>
            <xsl:when test="ancestor::SimpleForm">
                <xsl:apply-templates mode="render-input-button" select="."/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:call-template name="render-anchor"/>
                <xsl:if test="not(boolean(normalize-space($mode)))">
                    <xsl:call-template name="render-space"/>
                </xsl:if>
            </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleContainer/SimpleTextItem">
    <div>
      <xsl:apply-templates mode="render-with-font" select="."/>
    </div>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleFormItem">
    <xsl:call-template name="renderSimpleFormItemHelper"/>
    <xsl:apply-templates mode="process" select="*"/>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleFormSelect">
    <xsl:call-template name="SimpleFormSelectPlain"/>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleHelp">
    <div>
      <xsl:apply-templates mode="render-with-font" select="."/>
    </div>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleHref">
      <xsl:call-template name="render-anchor"/>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleMenuItem">
      <xsl:call-template name="render-anchor"/>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleMenuItemField">
      <xsl:call-template name="render-anchor"/>
  </xsl:template>
  <xsl:template mode="render-content" match="SimplePhone">
    <xsl:call-template name="render-phone-number">
      <xsl:with-param name="target" select="@target"/>
    </xsl:call-template>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleTextField">
    <xsl:apply-templates mode="process" select="node()"/>
  </xsl:template>
  <xsl:template mode="render-content" match="SimpleTextItem">
    <xsl:apply-templates mode="render-with-font" select="."/>
  </xsl:template>
  <xsl:template mode="render-context" match="*">
    <xsl:param name="mode"/>
    <xsl:choose>
      <xsl:when test="ancestor::SimpleTable">
        <xsl:apply-templates mode="render-table-context" select=".">
          <xsl:with-param name="mode" select="$mode"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:when test="ancestor::SimpleForm or parent::SimpleFormSelect or parent::SimpleFormItem">
        <xsl:apply-templates mode="render-form-context" select=".">
          <xsl:with-param name="mode" select="$mode"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:when test="ancestor::SimpleMenu">
        <xsl:apply-templates mode="render-menu-context" select=".">
          <xsl:with-param name="mode" select="$mode"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:when test="ancestor::SimpleText">
        <xsl:apply-templates mode="render-text-context" select=".">
          <xsl:with-param name="mode" select="$mode"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-free-context" select=".">
          <xsl:with-param name="mode" select="$mode"/>
        </xsl:apply-templates>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-default-button" match="SimpleForm">
      <xsl:variable name="allactions" select="descendant::*[self::Action or self::SimpleAction or self::SimpleBind/SimpleTask/SimpleSubmit]"/>
          <xsl:if test="count($allactions) > 0">
            <input type="hidden" name="default_PAbutton">
		<xsl:attribute name="value">
			<xsl:apply-templates mode="render-input-button-name" select="$allactions[1]"/>		
      		</xsl:attribute>
      	    </input>
          </xsl:if>
  </xsl:template>
  <xsl:template mode="render-default-button" match="SimpleFormItem">
      <xsl:variable name="allactions" select="descendant::*[self::Action or self::SimpleAction or self::SimpleBind/SimpleTask/SimpleSubmit]"/>
          <xsl:if test="count($allactions) > 0">
            <input type="hidden" name="default_PAbutton">
		<xsl:attribute name="value">
			<xsl:apply-templates mode="render-input-button-name" select="$allactions[1]"/>		
      		</xsl:attribute>
      	    </input>
          </xsl:if>
  </xsl:template>
  <xsl:template mode="render-default-button" match="SimpleFormSelect">
      <xsl:variable name="allactions" select="descendant::*[self::Action or self::SimpleAction or self::SimpleBind/SimpleTask/SimpleSubmit]"/>
          <xsl:if test="count($allactions) > 0">
            <input type="hidden" name="default_PAbutton">
		<xsl:attribute name="value">
			<xsl:apply-templates mode="render-input-button-name" select="$allactions[1]"/>		
      		</xsl:attribute>
      	    </input>
          </xsl:if>
  </xsl:template>
  <xsl:template mode="render-form-action" match="*">
  </xsl:template>
  <xsl:template mode="render-form-action" match="SimpleForm">
    <xsl:variable name="submit" select=".//SimpleBind/SimpleTask/SimpleSubmit[@target or @static_target]"/>
    <xsl:variable name="action" select=".//Action[@target][not(starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:'))]"/>
    <xsl:variable name="simple" select=".//SimpleAction[(@target and not(starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:'))) or                                                         (@static_target and not(starts-with(@static_target, '#') or starts-with(@static_target, 'callto:') or starts-with(@static_target, 'mailto:')))]"/>
    <xsl:variable name="action-count" select="count($submit) + count($action) + count($simple)"/>
    <xsl:choose>
      <xsl:when test="$action-count > 1">
        <xsl:apply-templates mode="render-multiple-submit" select="."/>
      </xsl:when>
      <xsl:when test="$action-count = 0">
        <xsl:apply-templates mode="render-single-submit" select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-single-submit" select="$submit | $action | $simple"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-form-action" match="SimpleFormItem">
    <xsl:variable name="submit" select=".//SimpleBind/SimpleTask/SimpleSubmit[@target or @static_target]"/>
    <xsl:variable name="action" select=".//Action[@target][not(starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:'))]"/>
    <xsl:variable name="simple" select=".//SimpleAction[(@target and not(starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:'))) or                                                         (@static_target and not(starts-with(@static_target, '#') or starts-with(@static_target, 'callto:') or starts-with(@static_target, 'mailto:')))]"/>
    <xsl:variable name="action-count" select="count($submit) + count($action) + count($simple)"/>
    <xsl:choose>
      <xsl:when test="$action-count > 1">
        <xsl:apply-templates mode="render-multiple-submit" select="."/>
      </xsl:when>
      <xsl:when test="$action-count = 0">
        <xsl:apply-templates mode="render-single-submit" select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-single-submit" select="$submit | $action | $simple"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-form-action" match="SimpleFormSelect">
    <xsl:variable name="submit" select=".//SimpleBind/SimpleTask/SimpleSubmit[@target or @static_target]"/>
    <xsl:variable name="action" select=".//Action[@target][not(starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:'))]"/>
    <xsl:variable name="simple" select=".//SimpleAction[(@target and not(starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:'))) or                                                         (@static_target and not(starts-with(@static_target, '#') or starts-with(@static_target, 'callto:') or starts-with(@static_target, 'mailto:')))]"/>
    <xsl:variable name="action-count" select="count($submit) + count($action) + count($simple)"/>
    <xsl:choose>
      <xsl:when test="$action-count > 1">
        <xsl:apply-templates mode="render-multiple-submit" select="."/>
      </xsl:when>
      <xsl:when test="$action-count = 0">
        <xsl:apply-templates mode="render-single-submit" select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-single-submit" select="$submit | $action | $simple"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-form-context" match="*">
    <xsl:param name="mode"/>
    <xsl:apply-templates mode="render-simpleform" select=".">
      <xsl:with-param name="mode" select="$mode"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-form-context" match="Action">
    <xsl:choose>
      <xsl:when test="starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:')">
        <xsl:call-template name="render-anchor"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-input-button" select="."/>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="position() != last()">
      <xsl:call-template name="render-space"/>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-form-context" match="SimpleAction">
    <xsl:param name="mode"/>
    <xsl:variable name="target">
      <xsl:call-template name="checkTarget"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="starts-with($target, '#') or starts-with($target, 'callto:') or starts-with($target, 'mailto:')">
        <xsl:apply-templates mode="render-simpleform" select=".">
          <xsl:with-param name="mode" select="'render-anchor'"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:when test="boolean(normalize-space($mode)) and $mode = 'render-next-action'">
        <xsl:apply-templates mode="render-next-action" select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-action" select="."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-form-context" match="SimpleBind[SimpleTask/SimpleGo or SimpleTask/SimplePrev/SimpleGo]">
    <xsl:apply-templates mode="render-simpleform" select=".">
      <xsl:with-param name="mode" select="'render-anchor'"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-form-context" match="SimpleBind[SimpleTask/SimpleSubmit]">
    <xsl:param name="mode"/>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($mode)) and $mode = 'render-next-action'">
        <xsl:apply-templates mode="render-next-action" select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-action" select="."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-form-enctype" match="*">
      <xsl:if test="descendant-or-self::SimpleFormItem[@type = 'file']">
          <xsl:attribute name="enctype">
              <xsl:value-of select="'multipart/form-data'"/>
          </xsl:attribute>
      </xsl:if>
  </xsl:template>
  <xsl:template mode="render-free-context" match="*">
    <xsl:param name="mode"/>
    <xsl:apply-templates mode="render-content" select=".">
      <xsl:with-param name="mode" select="$mode"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-free-context" match="SimpleFormItem">
    <xsl:param name="mode"/>
    <form>
      <xsl:apply-templates mode="render-form-enctype" select="."/>
      <xsl:apply-templates mode="render-misc-form-attributes" select="."/>
      <xsl:apply-templates mode="render-form-action" select="."/>
      <xsl:apply-templates mode="render-content" select=".">
        <xsl:with-param name="mode" select="$mode"/>
      </xsl:apply-templates>
      <xsl:apply-templates mode="render-default-button" select="."/>
    </form>
  </xsl:template>
  <xsl:template mode="render-free-context" match="SimpleFormSelect">
    <xsl:param name="mode"/>
    <form>
      <xsl:apply-templates mode="render-form-enctype" select="."/>
      <xsl:apply-templates mode="render-misc-form-attributes" select="."/>
      <xsl:apply-templates mode="render-form-action" select="."/>
      <xsl:apply-templates mode="render-content" select=".">
        <xsl:with-param name="mode" select="$mode"/>
      </xsl:apply-templates>
      <xsl:apply-templates mode="render-default-button" select="."/>
    </form>
  </xsl:template>
  <xsl:template mode="render-free-context" match="SimpleTextField">
  </xsl:template>
  <xsl:template mode="render-image" match="*">
    <xsl:call-template name="findImageExtension"/>
    <xsl:choose>
      <xsl:when test="boolean(@src) and normalize-space(@src) and (not(@imagematched) or @imagematched = 'true')">
        <img>
          <xsl:apply-templates mode="render-image-attributes" select="."/>
        </img>
      </xsl:when>
      <xsl:when test="boolean(@image) and normalize-space(@image)">
        <img>
          <xsl:attribute name="src">
            <xsl:apply-templates mode="render-image-extension" select="@image"/>
          </xsl:attribute>
          <xsl:attribute name="alt"/>
        </img>
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-image-attributes" match="*">
    <xsl:copy-of select="@src"/>
    <xsl:copy-of select="@alt"/>
    <xsl:copy-of select="@hspace"/>
    <xsl:copy-of select="@vspace"/>
    <xsl:choose>
      <xsl:when test="@border">
        <xsl:copy-of select="@border"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="border">
          <xsl:value-of select="'0'"/>
        </xsl:attribute>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:copy-of select="@width"/>
    <xsl:copy-of select="@height"/>
    <xsl:call-template name="halign"/>
  </xsl:template>
  <xsl:template mode="render-image-extension" match="@*">
    <xsl:value-of select="concat(normalize-space(.), '.gif')"/>
  </xsl:template>
  <xsl:template mode="render-input-button" match="*">
    <input>
      <xsl:call-template name="render-common-input-attributes"/>
      <xsl:attribute name="name">
        <xsl:apply-templates mode="render-input-button-name" select="."/>
      </xsl:attribute>
      <xsl:variable name="btype">
        <xsl:apply-templates mode="render-input-button-type" select="."/>
      </xsl:variable>
      <xsl:attribute name="type">
        <xsl:value-of select="$btype"/>
      </xsl:attribute>
      <xsl:if test="normalize-space($btype) = 'image'">
        <xsl:attribute name="src">
          <xsl:apply-templates mode="render-input-button-image-attributes" select="."/>
        </xsl:attribute>
      </xsl:if>
      <xsl:attribute name="value">
        <xsl:apply-templates mode="render-input-button-value" select="."/>
      </xsl:attribute>
      <xsl:call-template name="render-onclick-event"/>
    </input>
  </xsl:template>
  <xsl:template mode="render-input-button-image-attributes" match="*">
    <xsl:apply-templates mode="render-label" select="@src"/>
  </xsl:template>
  <xsl:template mode="render-input-button-image-attributes" match="SimpleBind">
    <xsl:apply-templates mode="render-label" select="SimpleDisplay/SimpleTextItem/SimpleImage[@src][1]/@src"/>
  </xsl:template>
  <xsl:template mode="render-input-button-name" match="*">
    <xsl:choose>
      <xsl:when test="boolean(@id) and normalize-space(@id)">
        <xsl:apply-templates mode="render-label" select="@id"/>
      </xsl:when>
      <xsl:when test="boolean(@name) and normalize-space(@name)">
        <xsl:apply-templates mode="render-label" select="@name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="'PAsubmit'"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-input-button-name" match="SimpleBind[SimpleTask/SimpleSubmit]">
    <xsl:apply-templates mode="render-input-button-name" select="SimpleTask/SimpleSubmit[1]"/>
  </xsl:template>
  <xsl:template mode="render-input-button-name" match="SimpleForm[@id or @name]">
    <xsl:value-of select="'PAsubmit'"/>
  </xsl:template>
  <xsl:template mode="render-input-button-type" match="*">
    <xsl:call-template name="findImageExtension"/>
    <xsl:choose>
      <xsl:when test="boolean(@src) and normalize-space(@src) and (not(@imagematched) or @imagematched = 'true')">
        <xsl:value-of select="'image'"/>
      </xsl:when>
      <xsl:when test="boolean(@type)">
        <xsl:apply-templates mode="render-input-button-type" select="@type"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="'submit'"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-input-button-type" match="@*">
    <xsl:variable name="type" select="normalize-space(.)"/>
    <xsl:choose>
      <xsl:when test="translate($type,'reset','RESET') = 'RESET'">
        <xsl:value-of select="$type"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="'submit'"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-input-button-type" match="SimpleBind">
    <xsl:choose>
      <xsl:when test="SimpleDisplay/SimpleTextItem/SimpleImage">
        <xsl:apply-templates mode="render-input-button-type" select="SimpleDisplay/SimpleTextItem/SimpleImage[1]"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-input-button-type" select="SimpleTask/SimpleSubmit[1]"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-input-button-type" match="text()">
    <xsl:variable name="type" select="normalize-space(.)"/>
    <xsl:choose>
      <xsl:when test="translate($type,'reset','RESET') = 'RESET'">
        <xsl:value-of select="$type"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="'submit'"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-input-button-value" match="*">
    <xsl:value-of select="$gv-submitString"/>
  </xsl:template>
  <xsl:template mode="render-input-button-value" match="*[@label]">
    <xsl:apply-templates mode="render-input-button-value" select="@label"/>
  </xsl:template>
  <xsl:template mode="render-input-button-value" match="@*">
    <xsl:variable name="value" select="normalize-space(.)"/>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($value))">
        <xsl:value-of select="$value"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$gv-submitString"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-input-button-value" match="Action[@submit]">
    <xsl:apply-templates mode="render-input-button-value" select="@submit"/>
  </xsl:template>
  <xsl:template mode="render-input-button-value" match="SimpleBind[SimpleTask/SimpleSubmit/@value]">
    <xsl:apply-templates mode="render-input-button-value" select="SimpleTask/SimpleSubmit[@value][1]/@value"/>
  </xsl:template>
  <xsl:template mode="render-input-button-value" match="text()">
    <xsl:variable name="value" select="normalize-space(.)"/>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($value))">
        <xsl:value-of select="$value"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$gv-submitString"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-label" match="*">
  </xsl:template>
  <xsl:template mode="render-label" match="@*">
    <xsl:value-of select="normalize-space(.)"/>
  </xsl:template>
  <xsl:template mode="render-label" match="text()">
    <xsl:value-of select="normalize-space(.)"/>
  </xsl:template>
  <xsl:template mode="render-linear" match="*">
    <xsl:param name="colspan"/>
    <xsl:param name="title"/>
    <xsl:param name="mode"/>
    <xsl:element name="{$gv-cell-tag}">
      <xsl:call-template name="render-linear-cell-attributes">
        <xsl:with-param name="colspan" select="$colspan"/>
      </xsl:call-template>
      <xsl:if test="boolean(normalize-space($title))">
        <xsl:copy-of select="$title"/>
        <xsl:call-template name="render-space"/>
      </xsl:if>
      <xsl:apply-templates mode="render-content" select=".">
        <xsl:with-param name="mode" select="$mode"/>
      </xsl:apply-templates>
    </xsl:element>
  </xsl:template>
  <xsl:template mode="render-menu-context" match="*">
    <xsl:param name="mode"/>
    <xsl:apply-templates mode="render-simplemenu" select=".">
      <xsl:with-param name="mode" select="$mode"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-menu-context" match="SimpleFormItem">
  </xsl:template>
  <xsl:template mode="render-menu-context" match="SimpleFormSelect">
  </xsl:template>
  <xsl:template mode="render-menu-context" match="SimpleTextField">
  </xsl:template>
  <xsl:template mode="render-misc-form-attributes" match="*">
  </xsl:template>
  <xsl:template mode="render-multiple-submit" match="*">
    <xsl:variable name="servicehome" select="ancestor::*/@servicehome"/>
    <xsl:if test="boolean(normalize-space($servicehome))">
      <xsl:attribute name="action">
        <xsl:choose>
          <xsl:when test="contains($servicehome, '?')">
            <xsl:value-of select="substring-before($servicehome, '?')"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$servicehome"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:attribute name="method">
        <xsl:call-template name="render-multiple-submit-method"/>
      </xsl:attribute>
      <xsl:call-template name="split">
        <xsl:with-param name="targetString" select="substring-after($servicehome, '?')"/>
      </xsl:call-template>
      <xsl:apply-templates mode="render-multiple-submit-as-hidden" select=".//Action | .//SimpleAction | .//SimpleBind/SimpleTask/SimpleSubmit"/>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-multiple-submit-as-hidden" match="*">
    <xsl:variable name="name">
      <xsl:apply-templates mode="render-input-button-name" select="."/>
    </xsl:variable>
    <xsl:variable name="target">
      <xsl:call-template name="checkTarget"/>
    </xsl:variable>
    <xsl:if test="normalize-space($name) and normalize-space($target) and not(starts-with($target, '#') or starts-with($target, 'callto:') or starts-with($target, 'mailto:'))">
      <input type="hidden" name="PAaction">
        <xsl:attribute name="value">
          <xsl:value-of select="$name"/>
        </xsl:attribute>
      </input>
      <input type="hidden" name="{$name}_PAaction">
        <xsl:attribute name="value">
          <xsl:value-of select="$target"/>
        </xsl:attribute>
      </input>
      <input type="hidden" name="{$name}_PAmethod">
        <xsl:attribute name="value">
          <xsl:choose>
            <xsl:when test="boolean(normalize-space(@method))">
              <xsl:value-of select="@method"/>
            </xsl:when>
            <xsl:when test="boolean(normalize-space(ancestor::SimpleForm/@method))">
              <xsl:value-of select="ancestor::SimpleForm/@method"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="'get'"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:attribute>
      </input>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-next-action" match="*">
  </xsl:template>
  <xsl:template mode="render-next-action" match="SimpleAction">
    <xsl:apply-templates mode="render-input-button" select="."/>
    <xsl:call-template name="render-space"/>
    <xsl:apply-templates mode="render-next-action" select="following-sibling::*[1]"/>
  </xsl:template>
  <xsl:template mode="render-next-action" match="SimpleAction[starts-with(@static_target, '#') or starts-with(@static_target, 'callto:') or starts-with(@static_target, 'mailto:')]">
  </xsl:template>
  <xsl:template mode="render-next-action" match="SimpleAction[starts-with(@target, '#') or starts-with(@target, 'callto:') or starts-with(@target, 'mailto:')]">
  </xsl:template>
  <xsl:template mode="render-next-action" match="SimpleBind[SimpleTask/SimpleSubmit]">
    <xsl:apply-templates mode="render-input-button" select="."/>
    <xsl:call-template name="render-space"/>
    <xsl:apply-templates mode="render-next-action" select="following-sibling::*[1]"/>
  </xsl:template>
  <xsl:template mode="render-simpleform" match="*[not(parent::SimpleForm)]">
    <xsl:param name="mode"/>
    <xsl:apply-templates mode="render-content" select=".">
      <xsl:with-param name="mode" select="$mode"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-simpleform" match="*[parent::SimpleForm]">
    <xsl:param name="mode" select="'render-simpleform'"/>
    <xsl:element name="{$gv-row-tag}">
      <xsl:call-template name="render-row-attributes"/>
      <xsl:choose>
        <xsl:when test="../@layout = 'tabular'">
          <xsl:apply-templates mode="render-tabular" select=".">
            <xsl:with-param name="mode" select="$mode"/>
            <xsl:with-param name="title">
              <xsl:apply-templates mode="render-title" select="."/>
            </xsl:with-param>
          </xsl:apply-templates>
        </xsl:when>
        <xsl:otherwise>
          <xsl:apply-templates mode="render-linear" select=".">
            <xsl:with-param name="mode" select="$mode"/>
            <xsl:with-param name="title">
              <xsl:apply-templates mode="render-title" select="."/>
            </xsl:with-param>
          </xsl:apply-templates>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:element>
  </xsl:template>
  <xsl:template mode="render-simplemenu" match="*[not(parent::SimpleMenu)]">
    <xsl:param name="mode"/>
    <xsl:apply-templates mode="render-content" select=".">
      <xsl:with-param name="mode" select="$mode"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-simplemenu" match="*[parent::SimpleMenu]">
    <xsl:param name="mode" select="'render-simplemenu'"/>
    <xsl:element name="{$gv-row-tag}">
      <xsl:call-template name="render-row-attributes"/>
      <xsl:apply-templates mode="render-simplemenu-content" select=".">
        <xsl:with-param name="mode" select="$mode"/>
      </xsl:apply-templates>
    </xsl:element>
  </xsl:template>
  <xsl:template mode="render-simplemenu" match="SimpleMenu/SimpleMenuItem[SimpleMenuItemField]" priority="2.0">
    <xsl:param name="mode" select="'render-simplemenu'"/>
    <xsl:element name="{$gv-row-tag}">
      <xsl:call-template name="render-row-attributes"/>
      <xsl:apply-templates mode="render-simplemenu-content" select="SimpleMenuItemField">
        <xsl:with-param name="mode" select="$mode"/>
      </xsl:apply-templates>
    </xsl:element>
  </xsl:template>
  <xsl:template mode="render-simplemenu-content" match="*">
    <xsl:param name="mode"/>
    <xsl:element name="{$gv-cell-tag}">
      <xsl:call-template name="render-linear-cell-attributes"/>
      <xsl:apply-templates mode="render-content" select=".">
        <xsl:with-param name="mode" select="$mode"/>
      </xsl:apply-templates>
    </xsl:element>
  </xsl:template>
  <xsl:template mode="render-simpletext" match="*[not(parent::SimpleText)]">
    <xsl:param name="mode"/>
    <xsl:apply-templates mode="render-content" select=".">
      <xsl:with-param name="mode" select="$mode"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-simpletext" match="*[parent::SimpleText]">
    <xsl:param name="mode" select="'render-simpletext'"/>
    <div>
      <xsl:call-template name="div-halign"/>
      <xsl:apply-templates mode="render-content" select=".">
        <xsl:with-param name="mode" select="$mode"/>
      </xsl:apply-templates>
    </div>
  </xsl:template>
  <xsl:template mode="render-single-submit" match="*">
    <xsl:variable name="correctTarget">
      <xsl:call-template name="checkTarget"/>
    </xsl:variable>
    <xsl:if test="normalize-space($correctTarget)">
      <xsl:attribute name="action">
        <xsl:choose>
          <xsl:when test="contains($correctTarget, '?')">
            <xsl:value-of select="substring-before($correctTarget, '?')"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$correctTarget"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:attribute name="method">
        <xsl:choose>
          <xsl:when test="boolean(normalize-space(ancestor-or-self::*/@method))">
            <xsl:value-of select="ancestor-or-self::*/@method"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="'get'"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:call-template name="split">
        <xsl:with-param name="targetString" select="substring-after($correctTarget, '?')"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@bgcolor">
    <xsl:value-of select="concat('background-color: ', normalize-space(.))"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@cellpadding">
    <xsl:variable name="padding" select="concat(normalize-space(.), 'px')"/>
    <xsl:value-of select="concat('padding-left: ', $padding)"/>
    <xsl:value-of select="concat('; padding-right: ', $padding)"/>
    <xsl:value-of select="concat('; padding-top: ', $padding)"/>
    <xsl:value-of select="concat('; padding-bottom: ', $padding)"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@cellspacing">
    <xsl:variable name="margin" select="concat(normalize-space(.), 'px')"/>
    <xsl:value-of select="concat('margin-left: ', $margin)"/>
    <xsl:value-of select="concat('; margin-right: ', $margin)"/>
    <xsl:value-of select="concat('; margin-top: ', $margin)"/>
    <xsl:value-of select="concat('; margin-bottom: ', $margin)"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@color">
    <xsl:value-of select="concat('color: ', normalize-space(.))"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@font">
    <xsl:value-of select="concat('font-family: ', normalize-space(.))"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@halign">
    <xsl:value-of select="concat('text-align: ', normalize-space(.))"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@height">
    <xsl:value-of select="concat(local-name(.), ': ', normalize-space(.))"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@size">
    <xsl:choose>
      <xsl:when test="string(.) = '1'">
        <xsl:value-of select="'font-size: xx-small'"/>
      </xsl:when>
      <xsl:when test="string(.) = '2'">
        <xsl:value-of select="'font-size: x-small'"/>
      </xsl:when>
      <xsl:when test="string(.) = '3'">
        <xsl:value-of select="'font-size: small'"/>
      </xsl:when>
      <xsl:when test="string(.) = '4'">
        <xsl:value-of select="'font-size: medium'"/>
      </xsl:when>
      <xsl:when test="string(.) = '5'">
        <xsl:value-of select="'font-size: large'"/>
      </xsl:when>
      <xsl:when test="string(.) = '6'">
        <xsl:value-of select="'font-size: x-large'"/>
      </xsl:when>
      <xsl:when test="string(.) = '7'">
        <xsl:value-of select="'font-size: xx-large'"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="concat('font-size: ', normalize-space(.))"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@valign">
    <xsl:value-of select="concat('vertical-align: ', normalize-space(.))"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@width">
    <xsl:value-of select="concat(local-name(.), ': ', normalize-space(.))"/>
  </xsl:template>
  <xsl:template mode="render-style-attribute" match="@wrapmode">
    <xsl:value-of select="concat('white-space: ', normalize-space(.))"/>
  </xsl:template>
  <xsl:template mode="render-table-context" match="*">
    <xsl:param name="mode"/>
    <xsl:apply-templates mode="render-content" select=".">
      <xsl:with-param name="mode" select="$mode"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-table-context" match="SimpleTextField">
  </xsl:template>
  <xsl:template mode="render-tabular" match="*">
      <xsl:param name="title"/>
      <xsl:param name="mode"/>
      <xsl:element name="{$gv-cell-tag}">
          <xsl:call-template name="render-tabular-label-cell-attributes"/>
          <xsl:apply-templates mode="render-title" select=".">
              <xsl:with-param name="mode" select="$mode"/>
          </xsl:apply-templates>
      </xsl:element>
      <xsl:element name="{$gv-cell-tag}">
          <xsl:call-template name="render-tabular-content-cell-attributes"/>
          <xsl:apply-templates mode="render-content" select=".">
              <xsl:with-param name="mode" select="$mode"/>
          </xsl:apply-templates>
      </xsl:element>
  </xsl:template>
  <xsl:template mode="render-tabular" match="SimpleAction">
      <xsl:param name="title"/>
      <xsl:param name="mode"/>
      <xsl:apply-templates mode="render-linear" select=".">
        <xsl:with-param name="mode" select="$mode"/>
        <xsl:with-param name="title" select="$title"/>
        <xsl:with-param name="colspan" select="'2'"/>
      </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-tabular" match="SimpleBind[SimpleTask/SimpleSubmit]">
      <xsl:param name="title"/>
      <xsl:param name="mode"/>
      <xsl:apply-templates mode="render-linear" select=".">
        <xsl:with-param name="mode" select="$mode"/>
        <xsl:with-param name="title" select="$title"/>
        <xsl:with-param name="colspan" select="'2'"/>
      </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-text" match="node()">
    <xsl:value-of select="normalize-space(.)"/>
  </xsl:template>
  <xsl:template mode="render-text-context" match="*">
    <xsl:param name="mode"/>
    <xsl:apply-templates mode="render-simpletext" select=".">
      <xsl:with-param name="mode" select="$mode"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:template mode="render-text-context" match="SimpleTextField">
  </xsl:template>
  <xsl:template mode="render-title" match="SimpleAction">
    <xsl:call-template name="renderGenericTitleHelper"/>
  </xsl:template>
  <xsl:template mode="render-title" match="SimpleContainer">
    <xsl:apply-templates select="SimpleTitle[1]"/>
  </xsl:template>
  <xsl:template mode="render-title" match="SimpleFormItem">
    <xsl:call-template name="renderGenericTitleHelper"/>
  </xsl:template>
  <xsl:template mode="render-title" match="SimpleFormSelect">
    <xsl:call-template name="renderGenericTitleHelper"/>
  </xsl:template>
  <xsl:template mode="render-title" match="SimpleHelp">
    <xsl:apply-templates select="SimpleTitle[1]"/>
  </xsl:template>
  <xsl:template mode="render-title" match="SimpleHref">
    <xsl:apply-templates select="SimpleTitle[1]"/>
  </xsl:template>
  <xsl:template mode="render-title" match="SimpleTextField">
    <xsl:apply-templates select="SimpleTitle[1]"/>
  </xsl:template>
  <xsl:template mode="render-title" match="SimpleTextItem">
    <xsl:apply-templates select="SimpleTitle[1]"/>
  </xsl:template>
  <xsl:template mode="render-with-font" match="*">
    <xsl:variable name="font-style-attribute">
      <xsl:apply-templates mode="style-attribute" select="@font | @size | @color | @wrapmode"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($font-style-attribute))">
        <span>
          <xsl:attribute name="style">
            <xsl:value-of select="$font-style-attribute"/>
          </xsl:attribute>
          <xsl:apply-templates mode="render-with-font-return" select="."/>
        </span>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates mode="render-with-font-return" select="."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="render-with-font-return" match="SimpleHelp">
    <xsl:variable name="idVar">
      <xsl:call-template name="get-name"/>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($idVar))">
      <xsl:value-of select="concat($idVar, ': ')"/>
    </xsl:if>
    <xsl:apply-templates mode="process" select="node()"/>
  </xsl:template>
  <xsl:template mode="render-with-font-return" match="SimpleSpan">
    <xsl:apply-templates mode="process" select="node()"/>
  </xsl:template>
  <xsl:template mode="render-with-font-return" match="SimpleTextItem">
    <xsl:variable name="idVar">
      <xsl:call-template name="get-name"/>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($idVar))">
      <xsl:value-of select="concat($idVar, ': ')"/>
    </xsl:if>
    <xsl:apply-templates mode="process" select="node()"/>
  </xsl:template>
  <xsl:template mode="render-with-font-return" match="SimpleTitle">
    <xsl:apply-templates mode="process" select="node()"/>
  </xsl:template>
  <xsl:template mode="renderCacheMeta" match="SimpleCache">
    <xsl:if test="position() = 1">
      <meta http-equiv="Pragma">
        <xsl:attribute name="content">
          <xsl:value-of select="@ttl"/>
        </xsl:attribute>
      </meta>
      <meta http-equiv="Cache-Control">
        <xsl:attribute name="content">
          <xsl:value-of select="@ttl"/>
        </xsl:attribute>
      </meta>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="renderRedirectMeta" match="SimpleTimer">
    <xsl:if test="position() = 1">
      <xsl:variable name="theTarget">
        <xsl:call-template name="checkTarget"/>
      </xsl:variable>
      <meta content="{ceiling(@timer * 0.001)};url={$theTarget}" http-equiv="refresh"/>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="rich-text" match="SimpleFormOption">
    <xsl:if test="parent::SimpleOptGroup/@label">
      <xsl:value-of select="concat(../@label, ':')"/>
    </xsl:if>
    <xsl:apply-templates mode="process" select="*"/>
  </xsl:template>
  <xsl:template mode="style-attribute" match="@*">
    <xsl:if test="position() != 1">
      <xsl:value-of select="'; '"/>
    </xsl:if>
    <xsl:apply-templates mode="render-style-attribute" select="."/>
  </xsl:template>
</xsl:stylesheet>
