 <!-- $Header: mxml-wml11-wig.xsl 120.0.12010000.2 2009/07/28 06:14:14 htank noship $-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:p2g="http://www.oracle.com/XSL/Transform/java/oracle.panama.core.xform.XSLJava" xmlns:ora="http://www.oracle.com/XSL/Transform/java" version="1.0" exclude-result-prefixes="p2g ora">
  <xsl:output encoding="UTF-8"/>     
  <xsl:variable name="absoluteURL">
      <xsl:choose>
          <xsl:when test="contains(p2g:getAbsoluteURL(), '/ptg/rm')">
              <xsl:value-of select="substring-before(p2g:getAbsoluteURL(), '/ptg/rm')"/>
          </xsl:when>
          <xsl:otherwise>
              <xsl:value-of select="p2g:getAbsoluteURL()"/>
          </xsl:otherwise>
      </xsl:choose>
  </xsl:variable>
  <xsl:variable name="gv-script-file" select="'/ptg/scripts/wml11/util.wmls#'"/> 
  <xsl:variable name="localBack" select="'%local stylesheet.back%'"/>
  <xsl:variable name="localDone" select="'%local stylesheet.done%'"/>
  <xsl:variable name="localEdit" select="'%local stylesheet.edit%'"/>
  <xsl:variable name="localImage" select="'%local stylesheet.altimage%'"/>
  <xsl:variable name="localMainForm" select="'%local stylesheet.main%'"/>
  <xsl:variable name="localNext" select="'%local stylesheet.next%'"/>
  <xsl:variable name="localNo" select="'%local stylesheet.no%'"/>
  <xsl:variable name="localOk" select="'%local stylesheet.ok%'"/>
  <xsl:variable name="localPick" select="'%local stylesheet.pick%'"/>
  <xsl:variable name="localSelect" select="'%local stylesheet.select%'"/>
  <xsl:variable name="localSend" select="'%local stylesheet.send%'"/>
  <xsl:variable name="localSubmit" select="'%local stylesheet.submit%'"/>
  <xsl:variable name="localYes" select="'%local stylesheet.yes%'"/>
  <xsl:variable name="localexitmessage" select="'%local stylesheet.exit%'"/>
  <xsl:variable name="localselectconfirm" select="'%local stylesheet.selectconfirm%'"/>
  <xsl:variable name="logicalDevice" select="//_LOGICAL_DEVICE"/>
  <xsl:template match="/">
    <xsl:apply-templates select="//SimpleResult"/>
  </xsl:template>
  <xsl:template match="@title">
     <xsl:variable name="textNode" select="."/>
       <xsl:call-template name="process-text"><xsl:with-param name="textNode" select="$textNode"/>
       </xsl:call-template>    
  </xsl:template>
  <xsl:template match="Action">
    <xsl:param name="contextNode"/>
    <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">      
      <xsl:variable name="targetVar">
        <xsl:call-template name="find_target"/>
      </xsl:variable>
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($contextNode)) and ($contextNode='menu') and string-length(normalize-space($targetVar))>0">  
          <option>
              <xsl:call-template name="render-option-valueoronpick">
                 <xsl:with-param name="targetVar" select="$targetVar"/>       
              </xsl:call-template>   
            <xsl:value-of select="$labelVar"/>
          </option>
        </xsl:when>
        <xsl:when test="string(@type) and contains(@type,'extended')">
          <do>
            <xsl:call-template name="render-type-attribute-for-bind"/> 
            <xsl:call-template name="gen_task_elements"/>
          </do>
        </xsl:when>
        <xsl:when test="boolean(normalize-space($contextNode)) and ($contextNode='menu') and not(string-length(normalize-space($targetVar))>0)">
        </xsl:when>
        <xsl:otherwise>
          <anchor title="{$labelVar}">
            <xsl:call-template name="gen_task_elements"/>
          </anchor>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:if>                
  </xsl:template>
  <xsl:template match="Em">
    <xsl:choose>
       <xsl:when test="ancestor::SimpleHref">
          <xsl:apply-templates/>
       </xsl:when>
       <xsl:when test="ancestor::SimpleMenuItem or ancestor::SimpleFormOption">
         <xsl:value-of select="."/>
       </xsl:when>
      <xsl:when test="./*[ self::Emphasis or self::Strong or self::Em or self::SimpleEm or self::SimpleStrong]">
        <i>
          <xsl:apply-templates/>
        </i>
      </xsl:when>
      <xsl:otherwise>
        <em>
           <xsl:apply-templates/>
        </em>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="Emphasis">
    <xsl:choose>
       <xsl:when test="ancestor::SimpleHref">
          <xsl:apply-templates/>
       </xsl:when>
       <xsl:when test="ancestor::SimpleMenuItem or ancestor::SimpleFormOption">
         <xsl:value-of select="."/>
       </xsl:when>
      <xsl:when test="./*[ self::Emphasis or self::Strong or self::Em or self::SimpleEm or self::SimpleStrong]">
        <i>
          <xsl:apply-templates/>
        </i>
      </xsl:when>
      <xsl:otherwise>
        <em>
           <xsl:apply-templates/>
        </em>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleAction">
    <xsl:param name="contextNode"/>
    <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">      
      <xsl:variable name="targetVar">
        <xsl:call-template name="find_target"/>
      </xsl:variable>
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($contextNode)) and ($contextNode='menu') and string-length(normalize-space($targetVar))>0">  
          <option>
              <xsl:call-template name="render-option-valueoronpick">
                 <xsl:with-param name="targetVar" select="$targetVar"/>       
              </xsl:call-template>   
            <xsl:value-of select="$labelVar"/>
          </option>
        </xsl:when>
        <xsl:when test="string(@type) and contains(@type,'extended')">
          <do>
            <xsl:call-template name="render-type-attribute-for-bind"/> 
            <xsl:call-template name="gen_task_elements"/>
          </do>
        </xsl:when>
        <xsl:when test="boolean(normalize-space($contextNode)) and ($contextNode='menu') and not(string-length(normalize-space($targetVar))>0)">
        </xsl:when>
        <xsl:otherwise>
          <anchor title="{$labelVar}">
            <xsl:call-template name="gen_task_elements"/>
          </anchor>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:if>                
  </xsl:template>
  <xsl:template match="SimpleAttr" priority="2">
  </xsl:template>
  <xsl:template match="SimpleAudio">
      <xsl:apply-templates/>  
  </xsl:template>
  <xsl:template match="SimpleBind">
    <xsl:param name="contextNode" select="'none'"/>
    <xsl:if test="./SimpleMatch/SimpleKey or ./SimpleMatch/SimpleEvent[@type='onenterforward' or @type='onenterbackward' or @type='ontimer' or @type='onpick']">
      <xsl:for-each select="./SimpleMatch/SimpleKey|./SimpleMatch/SimpleEvent[@type='onenterforward' or @type='onenterbackward' or @type='ontimer' or @type='onpick']"> 
         <xsl:choose>
          <xsl:when test="boolean(normalize-space($contextNode)) and $contextNode='menu'">
            <option>
              <xsl:for-each select="ancestor::SimpleBind">
                <xsl:call-template name="gen_bindtaskforoptioninmenu"/>
              </xsl:for-each>
              <xsl:call-template name="findlabelforbind"/>
            </option>
          </xsl:when>
          <xsl:when test="string(@type) and contains(@type,'extended')">
            <do type="{@type}">
              <xsl:for-each select="ancestor::SimpleBind">
                <xsl:call-template name="gen_bindtask"/>
              </xsl:for-each>
            </do>
          </xsl:when>
          <xsl:otherwise>
            <anchor>
             <xsl:attribute name="title">
              <xsl:call-template name="findlabelforbind"/>
             </xsl:attribute>
              <xsl:for-each select="ancestor::SimpleBind">
                <xsl:call-template name="gen_bindtask"/>
              </xsl:for-each>
            </anchor>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:for-each>
    </xsl:if>    
  </xsl:template>
  <xsl:template match="SimpleBind/SimpleMatch/SimpleMItem">
    <xsl:choose>
      <xsl:when test="ancestor::SimpleForm">
        <xsl:for-each select="ancestor::SimpleBind">        
          <anchor>
            <xsl:call-template name="gen_bindtask"/>
          </anchor>              
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
        <xsl:for-each select="ancestor::SimpleBind"> 
            <option>
              <xsl:call-template name="gen_bindtaskforoptioninmenu"/>
              <xsl:apply-templates select="./SimpleDisplay"/>
            </option>   
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleBreak">
    <xsl:choose>
      <xsl:when test="ancestor::SimpleMenuItem"/>         
      <xsl:otherwise><xsl:text>__LT__br/></xsl:text>     
      </xsl:otherwise>      
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleBreak[@rule='true']" priority="2">
  </xsl:template>
  <xsl:template match="SimpleCase" priority="2">
  </xsl:template>
  <xsl:template match="SimpleCatch" priority="2">
  </xsl:template>
  <xsl:template match="SimpleClear" priority="2">
  </xsl:template>
  <xsl:template match="SimpleConfirm" priority="2">
  </xsl:template>
  <xsl:template match="SimpleDTMF" priority="2">
  </xsl:template>
  <xsl:template match="SimpleDefault" priority="2">
  </xsl:template>
  <xsl:template match="SimpleDisconnect" priority="2">
  </xsl:template>
  <xsl:template match="SimpleEm">
    <xsl:choose>
       <xsl:when test="ancestor::SimpleHref">
          <xsl:apply-templates/>
       </xsl:when>
       <xsl:when test="ancestor::SimpleMenuItem or ancestor::SimpleFormOption">
         <xsl:value-of select="."/>
       </xsl:when>
      <xsl:when test="./*[ self::Emphasis or self::Strong or self::Em or self::SimpleEm or self::SimpleStrong]">
        <i>
          <xsl:apply-templates/>
        </i>
      </xsl:when>
      <xsl:otherwise>
        <em>
           <xsl:apply-templates/>
        </em>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleEmail">
        <xsl:apply-templates/>     
  </xsl:template>
  <xsl:template match="SimpleEvent" priority="2">
  </xsl:template>
  <xsl:template match="SimpleExit" priority="2">
  </xsl:template>
  <xsl:template match="SimpleFinish" priority="2">
  </xsl:template>
  <xsl:template match="SimpleFooter/SimpleHref">
    <xsl:variable name="targetVar">
      <xsl:call-template name="find_target"/>
    </xsl:variable>    
     <do type="options">                     
       <xsl:call-template name="gen_task_elements"/>
     </do>
  </xsl:template>
  <xsl:template match="SimpleFormItem">
    <xsl:if test="not(@type = 'hidden') and not(@displaymode='hidden')">    
      <xsl:call-template name="render-title"/>       
      <xsl:apply-templates select="dollar|text()|SimpleBreak|SimpleHelp|SimpleValue|SimpleHref" mode="formrecurse"/>   
      <p>
        <input>
          <xsl:call-template name="gen_titleattribute"/>
          <xsl:call-template name="gen_value_or_default"/>
          <xsl:call-template name="gen_formitemattributes"/>
        </input>
        <xsl:apply-templates select="SimpleAction|SimpleBind|Action"/>
      </p>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleFormOption">
    <option>     
      <xsl:call-template name="gen_value_or_default"/>
      <xsl:call-template name="insert_star">
        <xsl:with-param name="N">
          <xsl:value-of select="count(ancestor::SimpleFormSelect) - 1"/>
        </xsl:with-param>
      </xsl:call-template>
       <xsl:choose>
         <xsl:when test="./SimpleTextItem">
           <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind)  and not(self::SimpleTitle)]|SimpleTitle"/>
         </xsl:when>
         <xsl:otherwise>
            <xsl:apply-templates select="text()|dollar"/>
         </xsl:otherwise>
       </xsl:choose>
    </option>
    <xsl:apply-templates select="*[self::SimpleFormSelect]"/>
  </xsl:template>
  <xsl:template match="SimpleFormSelect">
    <xsl:choose>
      <xsl:when test="boolean(parent::SimpleFormOption)">
          <xsl:apply-templates select="SimpleFormOption"/>
      </xsl:when>
      <xsl:when test="boolean(parent::SimpleFormSelect)">         
        <xsl:apply-templates select="SimpleFormOption"/>         
      </xsl:when>
    <xsl:otherwise>   
    <xsl:call-template name="render-title"/>   
    <xsl:apply-templates select="text()|dollar|SimpleTextItem|SimpleValue|SimpleImage|SimpleHref|SimpleValue|SimpleBreak|SimpleStrong|SimpleEm|SimpleHelp" mode="formrecurse"/>   
    <p>     
      <select>
        <xsl:call-template name="render-formselect-attributes"/>                 
        <xsl:apply-templates select="SimpleFormOption|SimpleFormSelect|SimpleOptGroup"/>
      </select>
      <xsl:apply-templates select="SimpleAction|SimpleBind|Action"/>
    </p>
    </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleFormSelect[boolean(../@target) or boolean(../@static_target)]/SimpleAction[(not(@target) and not(@static_target))]" priority="1.5">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">     
       <xsl:variable name="targetVar">
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:if test="(boolean(normalize-space($targetVar)) and string-length($targetVar) > 0) or count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
        <do>
          <xsl:call-template name="render-type-attribute-for-bind"/>         
          <go>
            <xsl:attribute name="href">             
                  <xsl:value-of select="$targetVar"/>
                  <xsl:choose>
                    <xsl:when test="not(contains($targetVar, '?'))">
                      <xsl:text>?</xsl:text>
                    </xsl:when>
                    <xsl:when test="contains($targetVar,'?') and (ancestor::SimpleForm/SimpleFormItem or ancestor::SimpleForm/SimpleFormSelect)">
                      <xsl:variable name="targetTail" select="substring-after($targetVar,'?')"/>
                      <xsl:text>&amp;</xsl:text>
                    </xsl:when>
                  </xsl:choose>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
    	          <xsl:if test="position() != 1">
                      <xsl:text>&amp;</xsl:text>
                    </xsl:if>
                    <xsl:call-template name="render-getmethod-variables"/>                                    
                  </xsl:for-each>
                  <xsl:choose>
                    <xsl:when test="(@name and @label)">
                      <xsl:text>&amp;</xsl:text><xsl:value-of select="@name"/><xsl:value-of select="concat('=',@label)"/>
                    </xsl:when>
                    <xsl:when test="(@name and @value)">
                      <xsl:text>&amp;</xsl:text><xsl:value-of select="@name"/><xsl:value-of select="concat('=',@value)"/>
                    </xsl:when>
                    <xsl:otherwise/>
                  </xsl:choose>  
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <xsl:text>&amp;PAMSelect=true</xsl:text>
                  </xsl:if>             
            </xsl:attribute>
            <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
               <xsl:attribute name="method">
                 <xsl:value-of select="'post'"/>
               </xsl:attribute>                                              
            </xsl:if>
          </go>
        </do>
      </xsl:if>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleForm[@target or @static_target]/SimpleAction[(not(@target) and not(@static_target))]" priority="1.5">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">     
       <xsl:variable name="targetVar">
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:if test="(boolean(normalize-space($targetVar)) and string-length($targetVar) > 0) or count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
        <do>
          <xsl:call-template name="render-type-attribute-for-bind"/>         
          <go>
            <xsl:attribute name="href">             
                  <xsl:value-of select="$targetVar"/>
                  <xsl:choose>
                    <xsl:when test="not(contains($targetVar, '?'))">
                      <xsl:text>?</xsl:text>
                    </xsl:when>
                    <xsl:when test="contains($targetVar,'?') and (ancestor::SimpleForm/SimpleFormItem or ancestor::SimpleForm/SimpleFormSelect)">
                      <xsl:variable name="targetTail" select="substring-after($targetVar,'?')"/>
                      <xsl:text>&amp;</xsl:text>
                    </xsl:when>
                  </xsl:choose>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
    	          <xsl:if test="position() != 1">
                      <xsl:text>&amp;</xsl:text>
                    </xsl:if>
                    <xsl:call-template name="render-getmethod-variables"/>                                    
                  </xsl:for-each>
                  <xsl:choose>
                    <xsl:when test="(@name and @label)">
                      <xsl:text>&amp;</xsl:text><xsl:value-of select="@name"/><xsl:value-of select="concat('=',@label)"/>
                    </xsl:when>
                    <xsl:when test="(@name and @value)">
                      <xsl:text>&amp;</xsl:text><xsl:value-of select="@name"/><xsl:value-of select="concat('=',@value)"/>
                    </xsl:when>
                    <xsl:otherwise/>
                  </xsl:choose>  
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <xsl:text>&amp;PAMSelect=true</xsl:text>
                  </xsl:if>             
            </xsl:attribute>
            <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
               <xsl:attribute name="method">
                 <xsl:value-of select="'post'"/>
               </xsl:attribute>                                              
            </xsl:if>
          </go>
        </do>
      </xsl:if>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleGo" priority="2">
  </xsl:template>
  <xsl:template match="SimpleGrammar" priority="2">
  </xsl:template>
  <xsl:template match="SimpleHeader/SimpleHref">
    <xsl:variable name="targetVar">
      <xsl:call-template name="find_target"/>
    </xsl:variable>    
     <do type="options">                     
       <xsl:call-template name="gen_task_elements"/>
     </do>
  </xsl:template>
  <xsl:template match="SimpleHelp">
    <xsl:apply-templates/>         
  </xsl:template>
  <xsl:template match="SimpleHelp[not(parent::SimpleContainer)]">
    <xsl:choose>
      <xsl:when test="parent::SimpleFormItem or parent::SimpleFormSelect">
        <xsl:apply-templates/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="."/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleHref">
    <xsl:variable name="hreftarget">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(@type)">
        <do>
          <xsl:attribute name="type">
            <xsl:choose>
              <xsl:when test="string-length(@type)=string-length('accept') and contains(@type, 'accept')">
                <xsl:text>accept</xsl:text>
              </xsl:when>
              <xsl:otherwise>
                <xsl:text>options</xsl:text>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>                 
          <go href="{$hreftarget}">
            <xsl:copy-of select="@method"/>
          </go>
        </do>
      </xsl:when>
      <xsl:otherwise>
        <xsl:choose>
          <xsl:when test="ancestor::SimpleMenuItem or ancestor::SimpleFormOption or ancestor::SimpleDisplay[parent::SimpleBind/SimpleMatch/SimpleMItem]">
             <xsl:value-of select="."/>
          </xsl:when>
          <xsl:when test="parent::SimpleMenu">
            <option>
              <xsl:call-template name="render-option-valueoronpick">
                 <xsl:with-param name="targetVar" select="$hreftarget"/>       
              </xsl:call-template>             
              <xsl:apply-templates/> 
            </option>
          </xsl:when>
          <xsl:otherwise>
            <xsl:call-template name="render-anchor"/>            
          </xsl:otherwise>
        </xsl:choose>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleImage">
    <xsl:choose>           
      <xsl:when test="(ancestor::SimpleFormOption or ancestor::SimpleHref[parent::SimpleMenu] or ancestor::SimplePhone[parent::SimpleMenu] or ancestor::SimpleMenuItem or ancestor::SimpleDisplay[parent::SimpleBind/SimpleMatch/SimpleMItem])">
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="genSimpleImage"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleKey" priority="2">
  </xsl:template>
  <xsl:template match="SimpleLink" priority="2">
  </xsl:template>
  <xsl:template match="SimpleMatch" priority="2">
  </xsl:template>
  <xsl:template match="SimpleMenuItemField">
    <xsl:for-each select="../SimpleMenuItemField">
      <xsl:value-of select="."/>
      <xsl:if test="position() != last()">
        <xsl:text>:</xsl:text>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template match="SimpleMeta" priority="2">
  </xsl:template>
  <xsl:template match="SimpleOptGroup">
    <xsl:apply-templates select="SimpleFormOption"/>     
  </xsl:template>
  <xsl:template match="SimplePhone">
        <xsl:call-template name="genSimplePhone"/>      
  </xsl:template>
  <xsl:template match="SimpleProperty" priority="2">
  </xsl:template>
  <xsl:template match="SimpleRefresh" priority="2">
  </xsl:template>
  <xsl:template match="SimpleReprompt" priority="2">
  </xsl:template>
  <xsl:template match="SimpleResult">
    <wml>
      <xsl:apply-templates select="." mode="recurse"/>
      <xsl:call-template name="gen_helpercards"/>
    </wml>
  </xsl:template>
  <xsl:template match="SimpleRow">
    <xsl:for-each select="./SimpleCol">
      <xsl:apply-templates/> 
      <xsl:if test="position()!=last()">
        <xsl:text/> 
      </xsl:if>
    </xsl:for-each>
    <xsl:if test="position()!=last()">
      <br/> 
    </xsl:if>   
  </xsl:template>
  <xsl:template match="SimpleRuler" priority="2">
  </xsl:template>
  <xsl:template match="SimpleScript" priority="2">
  </xsl:template>
  <xsl:template match="SimpleSpeech">
      <xsl:apply-templates/>  
  </xsl:template>
  <xsl:template match="SimpleStrong">
    <xsl:choose>
       <xsl:when test="ancestor::SimpleHref">
          <xsl:apply-templates/>
       </xsl:when>
       <xsl:when test="ancestor::SimpleTextField or ancestor::SimpleMenuItem or ancestor::SimpleFormOption">
         <xsl:value-of select="."/>
       </xsl:when>
      <xsl:when test="./*[ self::Emphasis or self::Strong or self::Em or self::SimpleEm or self::SimpleStrong]">
        <strong><xsl:apply-templates/></strong>
      </xsl:when>
      <xsl:otherwise>
        <b><xsl:apply-templates/></b>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleStyle" priority="2">
  </xsl:template>
  <xsl:template match="SimpleSubmit" priority="2">
  </xsl:template>
  <xsl:template match="SimpleSwitch" priority="2">
  </xsl:template>
  <xsl:template match="SimpleTableHeader">
    <xsl:for-each select="SimpleCol">
      <xsl:text>__LT__strong></xsl:text> 
      <xsl:apply-templates/> 
      <xsl:text>__LT__/strong></xsl:text> 
      <xsl:if test="position()!=last()">
        <xsl:text/> 
      </xsl:if>
    </xsl:for-each>
      <br/>   
  </xsl:template>
  <xsl:template match="SimpleTask" priority="2">
  </xsl:template>
  <xsl:template match="SimpleTextField">
    <xsl:apply-templates select="SimpleTitle" mode="textfieldrecurse"/>
    <xsl:apply-templates select="*[not(self::SimpleTitle)]|text()|dollar" mode="textfieldrecurse"/>
  </xsl:template>
  <xsl:template match="SimpleTextItem">
    <xsl:choose>           
      <xsl:when test="parent::SimpleText or parent::SimpleForm or parent::SimpleFormItem or parent::SimpleFormSelect or parent::SimpleTable or parent::SimpleMenu or parent::SimpleHelp">
        <xsl:choose>
        <xsl:when test="child::*">
          <p>             
            <xsl:apply-templates/>            
          </p>
        </xsl:when>               
        <xsl:when test="./text() and string-length(normalize-space(./text()))>0">
          <p>             
            <xsl:apply-templates/>            
          </p>
        </xsl:when>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>      
        <xsl:apply-templates/>       
      </xsl:otherwise>
    </xsl:choose> 
  </xsl:template>
  <xsl:template match="SimpleTitle">
    <xsl:variable name="content" select="."/>
    <xsl:if test="boolean(normalize-space($content)) and string-length(normalize-space($content))>0">
      <p>      
        <xsl:apply-templates select="text()|dollar|SimpleAudio|SimpleSpeech|SimpleTextItem|SimpleBreak|SimpleValue|SimpleImage|SimpleStrong|SimpleEm|em|strong|emphasis|SimpleSpan|SimpleUnderline"/>
      </p>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleUnderline">
    <xsl:choose>
     <xsl:when test="parent::SimpleHref">
            <xsl:apply-templates/>
     </xsl:when>
      <xsl:when test="ancestor::SimpleMenuItem or ancestor::SimpleFormOption">
             <xsl:value-of select="."/>
      </xsl:when>
      <xsl:otherwise>
       <u>
        <xsl:apply-templates/>
       </u>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleValue">
   <xsl:if test="not(contains(@name,'patime'))">        
      <xsl:text>$</xsl:text>
      <xsl:value-of select="@name"/>    
   </xsl:if>
  </xsl:template>
  <xsl:template match="Strong">
    <xsl:choose>
       <xsl:when test="ancestor::SimpleHref">
          <xsl:apply-templates/>
       </xsl:when>
       <xsl:when test="ancestor::SimpleTextField or ancestor::SimpleMenuItem or ancestor::SimpleFormOption">
         <xsl:value-of select="."/>
       </xsl:when>
      <xsl:when test="./*[ self::Emphasis or self::Strong or self::Em or self::SimpleEm or self::SimpleStrong]">
        <strong><xsl:apply-templates/></strong>
      </xsl:when>
      <xsl:otherwise>
        <b><xsl:apply-templates/></b>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="audio" priority="2">
  </xsl:template>
  <xsl:template match="dollar">
    <xsl:text>$$</xsl:text>
    <xsl:apply-templates/>
  </xsl:template>
  <xsl:template match="text()">
     <xsl:variable name="textNode" select="."/>
       <xsl:call-template name="process-text"><xsl:with-param name="textNode" select="$textNode"/>
       </xsl:call-template>    
  </xsl:template>
  <xsl:template name="actionInFormHelper" match="SimpleFormItem[boolean(../@target) or ../@static_target]/SimpleAction[(not(@target) and not(@static_target))]" priority="1.5">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">     
       <xsl:variable name="targetVar">
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:if test="(boolean(normalize-space($targetVar)) and string-length($targetVar) > 0) or count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
        <do>
          <xsl:call-template name="render-type-attribute-for-bind"/>         
          <go>
            <xsl:attribute name="href">             
                  <xsl:value-of select="$targetVar"/>
                  <xsl:choose>
                    <xsl:when test="not(contains($targetVar, '?'))">
                      <xsl:text>?</xsl:text>
                    </xsl:when>
                    <xsl:when test="contains($targetVar,'?') and (ancestor::SimpleForm/SimpleFormItem or ancestor::SimpleForm/SimpleFormSelect)">
                      <xsl:variable name="targetTail" select="substring-after($targetVar,'?')"/>
                      <xsl:text>&amp;</xsl:text>
                    </xsl:when>
                  </xsl:choose>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
    	          <xsl:if test="position() != 1">
                      <xsl:text>&amp;</xsl:text>
                    </xsl:if>
                    <xsl:call-template name="render-getmethod-variables"/>                                    
                  </xsl:for-each>
                  <xsl:choose>
                    <xsl:when test="(@name and @label)">
                      <xsl:text>&amp;</xsl:text><xsl:value-of select="@name"/><xsl:value-of select="concat('=',@label)"/>
                    </xsl:when>
                    <xsl:when test="(@name and @value)">
                      <xsl:text>&amp;</xsl:text><xsl:value-of select="@name"/><xsl:value-of select="concat('=',@value)"/>
                    </xsl:when>
                    <xsl:otherwise/>
                  </xsl:choose>  
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <xsl:text>&amp;PAMSelect=true</xsl:text>
                  </xsl:if>             
            </xsl:attribute>
            <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
               <xsl:attribute name="method">
                 <xsl:value-of select="'post'"/>
               </xsl:attribute>                                              
            </xsl:if>
          </go>
        </do>
      </xsl:if>
    </xsl:if>
  </xsl:template>
  <xsl:template name="cleanphonenumber">
      <xsl:param name="val" select="''"/>
      <xsl:variable name="phoneNum" select="translate($val,'    ()-.','')"/>
      <xsl:value-of select="$phoneNum"/>
  </xsl:template>
  <xsl:template name="containTest">
    <xsl:param name="stringVar"/>
    <xsl:param name="subStringVar"/>
    <xsl:variable name="leng" select="string-length(substring-before($stringVar, $subStringVar))"/>
    <xsl:choose>
      <xsl:when test="$leng > 0">true</xsl:when>
      <xsl:when test="($leng = 0) and starts-with($stringVar, $subStringVar)">true</xsl:when>
      <xsl:otherwise>false</xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="find_key">
    <xsl:choose>
      <xsl:when test="@name">
        <xsl:value-of select="p2g:replace(string(@name), ' ','_')"/>
      </xsl:when>
      <xsl:when test="@id">
        <xsl:value-of select="p2g:replace(string(@id), ' ','_')"/>      
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="find_name">
    <xsl:choose>
      <xsl:when test="@id">
        <xsl:value-of select="p2g:replace(string(@id), ' ','_')"/>      
      </xsl:when>
      <xsl:when test="@name">
        <xsl:value-of select="p2g:replace(string(@name), ' ','_')"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="find_target">
    <xsl:variable name="targetVar">
      <xsl:choose>
        <xsl:when test="starts-with(@static_target,'callto:')">
          <xsl:text>wtai://wp/mc;</xsl:text>
          <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@static_target,'callto:')"/>
          </xsl:call-template>
        </xsl:when>
        <xsl:when test="boolean(@static_target) and string-length(@static_target)>0">
          <xsl:value-of select="@static_target"/>
        </xsl:when>
        <xsl:when test="boolean(@number) and string-length(@number)>0">
          <xsl:text>wtai://wp/mc;</xsl:text>
          <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="@number"/>
          </xsl:call-template>   
        </xsl:when>
        <xsl:when test="starts-with(@target,'callto:')">
          <xsl:text>wtai://wp/mc;</xsl:text>
          <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@target,'callto:')"/>
          </xsl:call-template>
        </xsl:when>
        <xsl:otherwise>
         <xsl:choose>
          <xsl:when test="contains(@target,'http') or contains(@target,'www') or contains(@target,':')"/>
          <xsl:otherwise>
            <xsl:if test="string(@target) and not(contains(@target,'#'))">
              <xsl:value-of select="$absoluteURL"/>
            </xsl:if>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:choose>
          <xsl:when test="string(@target) and contains(@target,'#') and not(string-length(substring-after(normalize-space(@target),'#'))>0)">
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="@target"/>
          </xsl:otherwise>
        </xsl:choose>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:value-of select="$targetVar"/>
  </xsl:template>
  <xsl:template name="findlabelforbind">
     <xsl:choose>
       <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
       <xsl:when test="../../SimpleDisplay[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss']/SimpleTextItem[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss'][not(@count) or number(@count) &lt; 2][1]/text()">
         <xsl:value-of select="../../SimpleDisplay[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss']/SimpleTextItem[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss'][not(@count) or number(@count) &lt; 2][1]/text()"/>
       </xsl:when>
       <xsl:otherwise>
         <xsl:value-of select="'OK'"/>
       </xsl:otherwise>
     </xsl:choose>
  </xsl:template>
  <xsl:template name="format_dollar">
     <xsl:param name="conDollar"/>
     <xsl:value-of select="p2g:replace(string($conDollar), '$', '$$')"/>
  </xsl:template>
  <xsl:template name="genSimpleImage">
    <xsl:choose>
      <xsl:when test="boolean(@src) and boolean(@target)">
        <a>
          <xsl:attribute name="href">
            <xsl:value-of select="@target"/>
          </xsl:attribute>
          <xsl:call-template name="gen_image"/>       
        </a>
        <xsl:apply-templates/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="gen_image"/>         
        <xsl:apply-templates/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="genSimplePhone">
    <xsl:variable name="phoneNum" select="p2g:cleanPhoneNumber(string(@target))"/>
    <xsl:choose>
      <xsl:when test="parent::SimpleMenu">
        <option>         
          <xsl:attribute name="onpick"><xsl:value-of select="concat('wtai://wp/mc;',$phoneNum)"/>
        </xsl:attribute>
        <xsl:apply-templates/>
        </option>       
      </xsl:when>
      <xsl:otherwise>
        <a href="wtai://wp/mc;{$phoneNum}">
          <xsl:copy-of select="@title"/>
          <xsl:apply-templates/>
        </a>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="gen_action">
    <xsl:if test="../Action">
      <xsl:for-each select="../Action">
        <xsl:apply-templates select=".">
          <xsl:with-param name="contextNode" select="$contextNode"/>
        </xsl:apply-templates>
      </xsl:for-each>
      <xsl:for-each select="ancestor::SimpleResult/Action">
        <xsl:apply-templates select=".">
          <xsl:with-param name="contextNode" select="$contextNode"/>
        </xsl:apply-templates>
      </xsl:for-each>
     <xsl:apply-templates select="Action">
       <xsl:with-param name="contextNode" select="$contextNode"/>
     </xsl:apply-templates>
    </xsl:if>
  </xsl:template>
  <xsl:template name="gen_actionhrefimage">
    <xsl:if test="string(@src) and string(@alt)">
      <img>             
       <xsl:attribute name="alt">                   
         <xsl:value-of select="@alt"/>
       </xsl:attribute>
      </img>   
    </xsl:if>
  </xsl:template>
  <xsl:template name="gen_bindtask">
   <xsl:for-each select="./SimpleTask"> 
     <xsl:call-template name="gen_tasks"/>  
   </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_bindtaskforoptioninmenu">
   <xsl:for-each select="./SimpleTask[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss']/*[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss'][1]"> 
    <xsl:choose> 
      <xsl:when test="local-name(.)='SimpleGo'">
            <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
            <xsl:call-template name="render-option-valueoronpick">
               <xsl:with-param name="targetVar" select="$targetVar"/>       
            </xsl:call-template>            
      </xsl:when>
      <xsl:when test="local-name(.)='SimpleSubmit'">
          <xsl:attribute name="onpick">
           <xsl:call-template name="get_formtargetwithvariablesforoptioninmenu"/>
          </xsl:attribute>
      </xsl:when>
      <xsl:when test="local-name(.)='SimpleDisconnect' or local-name(.)='SimpleExit'">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <xsl:attribute name="onpick">
            <xsl:value-of select="concat('#',generate-id())"/>
          </xsl:attribute>
      </xsl:when>
      <xsl:when test="local-name(.)='SimpleSwitch'">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <xsl:attribute name="onpick">
            <xsl:value-of select="concat('#',generate-id(),'sw$(',@name,')')"/>
          </xsl:attribute>
      </xsl:when>
      <xsl:otherwise>
          <xsl:attribute name="onpick">
          </xsl:attribute>
      </xsl:otherwise>
    </xsl:choose> 
   </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_cardattributes">
    <xsl:if test="@newcontext">
      <xsl:copy-of select="@newcontext"/>        
    </xsl:if>         
  </xsl:template>
  <xsl:template name="gen_cardsforexit">
        <xsl:for-each select=".//SimpleTask/SimpleExit|.//SimpleTask/SimpleDisconnect"> 
        <card id="{generate-id()}">
          <p>
            <xsl:value-of select="$localexitmessage"/>
          </p>
        </card>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_cardsforswitchcase">
        <xsl:for-each select=".//SimpleTask/SimpleSwitch/SimpleCase"> 
        <card id="{generate-id(..)}sw{@value}">
          <do type="accept">
            <xsl:call-template name="gen_tasks"/>
          </do>       
        </card>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_cardsforswitchdefault">
        <xsl:for-each select=".//SimpleTask[1]/SimpleSwitch/SimpleDefault"> 
        <card id="{generate-id(..)}sw">
          <do type="accept">
            <xsl:call-template name="gen_tasks"/>
          </do>       
        </card>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_formitemattributes">
    <xsl:variable name="keyVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
    <xsl:attribute name="name"><xsl:value-of select="$keyVar"/></xsl:attribute>
     <xsl:if test="boolean(@type) and boolean(@displaymode)">
      <xsl:attribute name="type">
       <xsl:choose>
         <xsl:when test="boolean(@displaymode) and @displaymode='noecho'">           
             <xsl:text>password</xsl:text>          
         </xsl:when>
         <xsl:when test="@type='password'">          
             <xsl:value-of select="@type"/>          
         </xsl:when>
         <xsl:otherwise>          
             <xsl:text>text</xsl:text>          
         </xsl:otherwise>
       </xsl:choose>
      </xsl:attribute>
    </xsl:if>  
    <xsl:choose>
      <xsl:when test="@format='numeric' or @type='digits' or @type='number'">
        <xsl:attribute name="format">*N</xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(@format)">
        <xsl:attribute name="format">
           <xsl:value-of select="@format"/>
        </xsl:attribute>
      </xsl:when>
    </xsl:choose>
    <xsl:choose>
      <xsl:when test="boolean(@emptyok)">
        <xsl:attribute name="emptyok">
          <xsl:value-of select="@emptyok"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(@mandatory)">
        <xsl:choose>
          <xsl:when test="@mandatory='no'">
            <xsl:attribute name="emptyok">true</xsl:attribute>
          </xsl:when>
          <xsl:when test="@mandatory='yes'">
            <xsl:attribute name="emptyok">false</xsl:attribute>
          </xsl:when>
          <xsl:otherwise/>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>   
      <xsl:copy-of select="@class"/>
      <xsl:copy-of select="@maxlength"/>                 
  </xsl:template>
  <xsl:template name="gen_go_elements_attrs">
    <xsl:variable name="targetVar">
      <xsl:choose>
        <xsl:when test="ancestor::SimpleMenuItem">
          <xsl:for-each select="ancestor::SimpleMenuItem"> 
            <xsl:call-template name="find_target"/>
          </xsl:for-each> 
        </xsl:when>
        <xsl:otherwise>
          <xsl:call-template name="find_target"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <go>
      <xsl:attribute name="href"><xsl:value-of select="$targetVar"/>
      </xsl:attribute>   
      <xsl:copy-of select="@method"/>     
      <xsl:choose>
        <xsl:when test="@method='post' or @method='POST'">
          <xsl:call-template name="gen_postfields"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:call-template name="gen_setvars"/>
        </xsl:otherwise>
      </xsl:choose>
    </go>
  </xsl:template>
  <xsl:template name="gen_helpercards">
    <xsl:call-template name="gen_cardsforexit"/>
    <xsl:call-template name="gen_cardsforswitchcase"/>
    <xsl:call-template name="gen_cardsforswitchdefault"/>
  </xsl:template>
  <xsl:template name="gen_image">
    <xsl:variable name="src" select="@src"/>
    <xsl:variable name="target" select="@target"/>
    <xsl:variable name="alt" select="@alt"/>
    <xsl:variable name="addExtension" select="@addImageExtension"/>   
    <xsl:if test="string(@src) and string(@alt)">
      <img>
        <xsl:attribute name="alt">                   
          <xsl:value-of select="@alt"/>
        </xsl:attribute>   
      </img>
    </xsl:if>    
  </xsl:template>
  <xsl:template name="gen_iname_ivalue">
    <xsl:if test="@iname">
      <xsl:copy-of select="@iname"/>     
    </xsl:if>    
  </xsl:template>
  <xsl:template name="gen_labelattribute">
          <xsl:choose>
            <xsl:when test="boolean(@label) and string-length(@label)>0">
              <xsl:attribute name="title">
                <xsl:value-of select="@label"/>
              </xsl:attribute>
            </xsl:when>
            <xsl:otherwise/>
          </xsl:choose>
  </xsl:template>
  <xsl:template name="gen_nameattribute">
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:attribute name="id">
      <xsl:choose>    
        <xsl:when test="boolean(normalize-space($idVar))">
          <xsl:value-of select="$idVar"/>
        </xsl:when>     
        <xsl:when test=" position()=1 and ancestor::SimpleContainer[@name or @id]">
          <xsl:for-each select="ancestor::SimpleContainer[1]">
            <xsl:call-template name="find_name"/>
          </xsl:for-each>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="generate-id(.)"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
  </xsl:template>
  <xsl:template name="gen_nextnameofformitemorformselect">
    <xsl:variable name="nCNName">
      <xsl:for-each select="./child::*[self::SimpleFormItem or self::SimpleFormSelect or self::SimpleTextField or self::SimpleTextItem][1]"> 
        <xsl:call-template name="find_name"/>
      </xsl:for-each>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($nCNName))">
      <xsl:value-of select="$nCNName"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="gen_noop_element">
            <noop/>
  </xsl:template>
  <xsl:template name="gen_postfields">
  </xsl:template>
  <xsl:template name="gen_prev_element">
              <prev>
                  <xsl:call-template name="gen_setvars"/>
              </prev>
  </xsl:template>
  <xsl:template name="gen_refresh_element">
    <refresh>
      <xsl:call-template name="gen_setvars"/>
    </refresh>
  </xsl:template>
  <xsl:template name="gen_refreshsetvars">
    <xsl:for-each select="//SimpleResult/SimpleContainer/SimpleForm|//SimpleResult/SimpleForm">
        <xsl:for-each select="SimpleFormItem|SimpleFormSelect">
          <setvar>
            <xsl:attribute name="name">
              <xsl:value-of select="@name"/>
            </xsl:attribute>
            <xsl:attribute name="value"/>
          </setvar>
        </xsl:for-each>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_setvars">
    <xsl:if test="./SimpleName">
      <xsl:for-each select="SimpleName">
        <setvar>
          <xsl:attribute name="name">
            <xsl:value-of select="@name"/>
          </xsl:attribute>
          <xsl:attribute name="value">
                <xsl:variable name="tempText" select="normalize-space(.)"/>
               <xsl:value-of select="string($tempText)"/>
          </xsl:attribute>
        </setvar>
      </xsl:for-each>
    </xsl:if>
  </xsl:template>
  <xsl:template name="gen_simpleaction">
    <xsl:param name="conNode"/>
    <xsl:param name="contextNode" select="'none'"/>
    <xsl:for-each select="../SimpleAction">
      <xsl:if test="not(@type=$conNode/SimpleAction/@type)">
        <xsl:apply-templates select=".">
         <xsl:with-param name="contextNode" select="$contextNode"/>
        </xsl:apply-templates>
      </xsl:if>
    </xsl:for-each>
    <xsl:for-each select="ancestor::SimpleResult/SimpleAction">
      <xsl:if test="not(@type=$conNode/SimpleAction/@type)">
        <xsl:apply-templates select=".">
          <xsl:with-param name="contextNode" select="$contextNode"/>
        </xsl:apply-templates>
      </xsl:if>
    </xsl:for-each>
     <xsl:for-each select="ancestor::SimpleResult/SimpleBind">    
        <xsl:apply-templates select=".">
          <xsl:with-param name="contextNode" select="$contextNode"/>
        </xsl:apply-templates>    
    </xsl:for-each>    
    <xsl:choose>
      <xsl:when test="$contextNode='menu'">     
        <xsl:apply-templates select="SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleMItem)]">   
          <xsl:with-param name="contextNode" select="$contextNode"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="SimpleAction|../SimpleBind|SimpleBind"/>   
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="gen_submitactionforserialform">
  <xsl:param name="formnode"/>
  <xsl:for-each select="$formnode">
    <xsl:variable name="formtarget">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    <xsl:if test="(boolean(normalize-space($formtarget)) or parent::SimpleForm[@target] or count(SimpleFormSelect[@multiple='true' or @type='checkbox'])>0 or count(parent::SimpleFormSelect[@multiple='true' or @type='checkbox'])>0) and not(count(./SimpleAction[not(@target) and not(@static_target)])>0)">     
      <do type="accept">
        <xsl:call-template name="render-formtarget-withvariables">
          <xsl:with-param name="formnode" select="."/>
          <xsl:with-param name="formtarget" select="$formtarget"/>
        </xsl:call-template>
      </do>
    </xsl:if>
  </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_task_elements">
        <xsl:choose>
          <xsl:when test="(@task='go' or @task='GO' or @task='gosub' or @task='GOSUB')">
            <xsl:call-template name="gen_go_elements_attrs"/>
          </xsl:when>
          <xsl:when test="(@task='return' or @task='RETURN' or @task='EXIT' or @task='exit' or  @task='cancel' or @task='CANCEL')">
            <xsl:call-template name="gen_prev_element"/>
          </xsl:when>
          <xsl:when test="(@task='refresh' or @task='REFRESH'or @task='reset' or @task='RESET')">
            <xsl:call-template name="gen_refresh_element"/>
          </xsl:when>
          <xsl:when test="(@task='prev' or @task='PREV')">
            <xsl:call-template name="gen_prev_element"/>
          </xsl:when>
          <xsl:when test="(@task='noop' or @task='NOOP')">
            <xsl:call-template name="gen_noop_element"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:call-template name="gen_go_elements_attrs"/>
          </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template name="gen_tasks">
   <xsl:for-each select="./*[1]"> 
    <xsl:choose> 
      <xsl:when test="self::SimpleGo">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <go href="{$targetVar}">
           <xsl:copy-of select="@method"/>          
            <xsl:call-template name="gen_postfields"/>
          </go>
      </xsl:when>          
      <xsl:when test="self::SimpleSubmit">
           <xsl:call-template name="get_formtargetwithvariables"/>
      </xsl:when>
      <xsl:when test="self::SimpleDisconnect or self::SimpleExit">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <go href="#{generate-id()}">
           <xsl:copy-of select="@method"/>          
            <xsl:call-template name="gen_postfields"/>
          </go>
      </xsl:when>
      <xsl:when test="self::SimpleSwitch">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <go href="#{generate-id()}sw$({@name})">
           <xsl:copy-of select="@method"/>      
           <xsl:call-template name="gen_postfields"/>
          </go>
      </xsl:when>
      <xsl:otherwise>
          <go href="">
          </go>
      </xsl:otherwise>
    </xsl:choose> 
   </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_titleattribute">
        <xsl:choose>
          <xsl:when test="boolean(@bookmarktitle) and string-length(@bookmarktitle)>0">
            <xsl:attribute name="title">
              <xsl:value-of select="@bookmarktitle"/>
            </xsl:attribute>
          </xsl:when>
          <xsl:when test="./SimpleTitle[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss'][1]">
              <xsl:for-each select="./SimpleTitle[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss'][1]">
            <xsl:attribute name="title">
                <xsl:value-of select="."/>
            </xsl:attribute>
          </xsl:for-each>
          </xsl:when>
          <xsl:when test="boolean(@title) and string-length(@title)>0">
            <xsl:attribute name="title">
              <xsl:value-of select="@title"/>
            </xsl:attribute>
          </xsl:when>
          <xsl:when test="string(normalize-space(text())) and string-length(normalize-space(text()))>0">
            <xsl:attribute name="title">
             <xsl:for-each select="text()">
              <xsl:value-of select="normalize-space(.)"/>
             </xsl:for-each>
            </xsl:attribute>
          </xsl:when>
          <xsl:otherwise>
              <xsl:attribute name="title">
                <xsl:choose>
                  <xsl:when test="self::SimpleFormItem">
                    <xsl:value-of select="'input'"/> 
                  </xsl:when>
                  <xsl:otherwise>
                    <xsl:value-of select="'select'"/> 
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:attribute>
          </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template name="gen_value_or_default">
    <xsl:choose>
      <xsl:when test="boolean(@value) and string-length(@value)>0">
        <xsl:attribute name="value">
          <xsl:value-of select="p2g:replace(string(@value),'$','$$')"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(@default) and string-length(@default)>0">
        <xsl:attribute name="value">
          <xsl:value-of select="p2g:replace(string(@default),'$','$$')"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="get_formtargetwithvariables">
    <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
    <xsl:variable name="formtarget">
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($targetVar))">
          <xsl:value-of select="$targetVar"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="ancestor-or-self::SimpleForm[1]">
            <xsl:call-template name="find_target"/>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>  
    <xsl:choose>
       <xsl:when test="not(count(./SimpleName)>0) and ancestor-or-self::SimpleForm">
        <go>
          <xsl:attribute name="href">            
                <xsl:value-of select="$formtarget"/>
                <xsl:choose>
                  <xsl:when test="not(contains($formtarget, '?'))">
                    <xsl:text>?</xsl:text>
                  </xsl:when>
                  <xsl:when test="contains($formtarget,'?')">
                    <xsl:variable name="targetTail" select="substring-after($formtarget,'?')"/>
                    <xsl:text>&amp;</xsl:text>
                  </xsl:when>
                </xsl:choose>
                <xsl:for-each select="ancestor-or-self::SimpleForm/SimpleFormItem |ancestor-or-self::SimpleForm/SimpleFormSelect">
                  <xsl:variable name="idVarInside">
                    <xsl:call-template name="find_key"/>
                  </xsl:variable>
  	          <xsl:if test="position() != 1">
                    <xsl:text>&amp;</xsl:text>
                  </xsl:if>
                  <xsl:call-template name="render-getmethod-variables"/>                
                </xsl:for-each>
                <xsl:if test="@name and @value">
                  <xsl:text>&amp;</xsl:text>
                  <xsl:value-of select="@name"/>
                  <xsl:text>=</xsl:text>
                  <xsl:value-of select="@value"/>
                </xsl:if>
                <xsl:if test="count(ancestor-or-self::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                  <xsl:text>&amp;PAMSelect=true</xsl:text>
                </xsl:if>              
          </xsl:attribute>
          <xsl:if test="boolean(@method) and @method='post'">
            <xsl:attribute name="method">
              <xsl:value-of select="'post'"/>
            </xsl:attribute>           
          </xsl:if>
        </go>
       </xsl:when>
       <xsl:when test="count(./SimpleName)>0">
         <xsl:call-template name="render-task-for-simplesubmit"/> 
       </xsl:when>
       <xsl:otherwise>
         <go href="{$formtarget}">
         </go>
       </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="get_formtargetwithvariablesforoptioninmenu">
    <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
    <xsl:variable name="formtarget">
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($targetVar))">
          <xsl:value-of select="$targetVar"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="ancestor-or-self::SimpleForm[1]">
            <xsl:call-template name="find_target"/>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>  
    <xsl:choose>
       <xsl:when test="not(count(./SimpleName)>0) and ancestor-or-self::SimpleForm">                  
                <xsl:value-of select="$formtarget"/>
                <xsl:choose>
                  <xsl:when test="not(contains($formtarget, '?'))">
                    <xsl:text>?</xsl:text>
                  </xsl:when>
                  <xsl:when test="contains($formtarget,'?')">
                    <xsl:variable name="targetTail" select="substring-after($formtarget,'?')"/>
                    <xsl:text>&amp;</xsl:text>
                  </xsl:when>
                </xsl:choose>
                <xsl:for-each select="ancestor-or-self::SimpleForm/SimpleFormItem |ancestor-or-self::SimpleForm/SimpleFormSelect">
                  <xsl:variable name="idVarInside">
                    <xsl:call-template name="find_key"/>
                  </xsl:variable>
  	          <xsl:if test="position() != 1">
                    <xsl:text>&amp;</xsl:text>
                  </xsl:if>
                  <xsl:call-template name="render-getmethod-variables"/>                
                </xsl:for-each>
                <xsl:if test="@name and @value">
                  <xsl:text>&amp;</xsl:text>
                  <xsl:value-of select="@name"/>
                  <xsl:text>=</xsl:text>
                  <xsl:value-of select="@value"/>
                </xsl:if>
                <xsl:if test="count(ancestor-or-self::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                  <xsl:text>&amp;PAMSelect=true</xsl:text>
                </xsl:if>                               
       </xsl:when>
       <xsl:when test="count(./SimpleName)>0">
         <xsl:value-of select="$formtarget"/>
            <xsl:choose>
              <xsl:when test="not(contains($formtarget, '?'))">
                <xsl:text>?</xsl:text>
              </xsl:when>
              <xsl:when test="contains($formtarget,'?')">
                <xsl:variable name="targetTail" select="substring-after($formtarget,'?')"/>
                <xsl:text>&amp;</xsl:text>
              </xsl:when>
            </xsl:choose>
            <xsl:for-each select="./SimpleName">
  	        <xsl:if test="position() != 1">
                <xsl:text>&amp;</xsl:text>
              </xsl:if>
                  <xsl:value-of select="@name"/>
                  <xsl:text>=</xsl:text>
                  <xsl:choose>
                    <xsl:when test="string-length(normalize-space(.))>0">
                      <xsl:value-of select="."/>
                    </xsl:when>
                    <xsl:otherwise>
                      <xsl:text>$(</xsl:text>
                      <xsl:value-of select="@name"/>
                      <xsl:text>)</xsl:text>
                    </xsl:otherwise>
                  </xsl:choose>
            </xsl:for-each>
            <xsl:if test="@name">
            <xsl:text>&amp;</xsl:text>
            <xsl:value-of select="@name"/>
            <xsl:text>=</xsl:text>
            <xsl:value-of select="@value"/>
            </xsl:if>
       </xsl:when>
       <xsl:otherwise>
         <xsl:value-of select="$formtarget"/>        
       </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="halign">
    <xsl:choose>
      <xsl:when test="boolean(@align) and string-length(@align)>0">
        <xsl:attribute name="align">
          <xsl:value-of select="@align"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(@halign) and string-length(@halign)>0">
        <xsl:attribute name="align">
          <xsl:value-of select="@halign"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(../@halign) and string-length(../@halign)>0">
        <xsl:attribute name="align">
          <xsl:value-of select="../@halign"/>
        </xsl:attribute>
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="insert_star">
  <xsl:param name="N"/>
  <xsl:if test="$N>0">
    <xsl:text>*</xsl:text>
    <xsl:call-template name="insert_star">
      <xsl:with-param name="N" select="$N - 1"/>
    </xsl:call-template>
  </xsl:if>
  </xsl:template>
  <xsl:template name="link_next">
    <xsl:param name="contextNode" select="'none'"/> 
    <xsl:variable name="elementId" select="generate-id(.)"/>      
    <xsl:variable name="pos">    
      <xsl:for-each select="../*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem]">
        <xsl:if test="$elementId=generate-id(.)">               
          <xsl:if test="position() != last()">notlast</xsl:if>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>   
    <xsl:if test="(not(ancestor::SimpleContainer) or ancestor::SimpleContainer[not(@autonext) or @autonext='true'] ) and $pos and string-length(normalize-space($pos))>0 and count(../*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem])>1">
      <xsl:variable name="nextCardName">
        <xsl:for-each select="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1]">
          <xsl:call-template name="find_name"/>
        </xsl:for-each>
      </xsl:variable>
      <xsl:variable name="nextCardFormName">
        <xsl:for-each select="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1][self::SimpleForm]">
          <xsl:call-template name="gen_nextnameofformitemorformselect"/>
        </xsl:for-each>
      </xsl:variable>
      <xsl:variable name="nextTarget">
        <xsl:choose>
          <xsl:when test="parent::SimpleContainer">         
            <xsl:if test="ancestor::SimpleContainer[not(@autonext) or @autonext='true']">      
              <xsl:if test="$pos and string-length(normalize-space($pos))>0">             
                <xsl:choose>
                  <xsl:when test="boolean(normalize-space($nextCardName))">
                    <xsl:value-of select="$nextCardName"/>
                  </xsl:when>
                  <xsl:when test="boolean(normalize-space($nextCardFormName))">
                    <xsl:value-of select="$nextCardFormName"/>
                  </xsl:when>
                  <xsl:otherwise>
                    <xsl:value-of select="generate-id(following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1])"/>
                  </xsl:otherwise>
                </xsl:choose>               
              </xsl:if>
            </xsl:if>
          </xsl:when>
          <xsl:when test="parent::SimpleResult">
            <xsl:if test="$pos and string-length(normalize-space($pos))>0">   
              <xsl:choose>
                <xsl:when test="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1][self::SimpleContainer]">
                  <xsl:choose>
                    <xsl:when test="following-sibling::*[1][self::SimpleContainer][@name or @id]">
                      <xsl:for-each select="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1]">
                        <xsl:call-template name="find_name"/>
                      </xsl:for-each>
                    </xsl:when>
                    <xsl:otherwise>
                      <xsl:for-each select="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1]/*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1]">
                        <xsl:choose>
                          <xsl:when test="@id or @name">
                           <xsl:call-template name="find_name"/>
                          </xsl:when>
                          <xsl:when test="self::SimpleForm">
                            <xsl:call-template name="gen_nextnameofformitemorformselect"/>
                          </xsl:when>
                          <xsl:otherwise>
                            <xsl:value-of select="generate-id(.)"/>
                          </xsl:otherwise>
                        </xsl:choose>
                      </xsl:for-each>
                    </xsl:otherwise>                 
                  </xsl:choose>               
                </xsl:when>
                <xsl:otherwise>                   
                  <xsl:choose>
                    <xsl:when test="boolean(normalize-space($nextCardName))">
                      <xsl:value-of select="$nextCardName"/>
                    </xsl:when>
                    <xsl:when test="boolean(normalize-space($nextCardFormName))">
                      <xsl:value-of select="$nextCardFormName"/>
                    </xsl:when>
                    <xsl:otherwise>
                      <xsl:value-of select="generate-id(following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1])"/>
                    </xsl:otherwise>
                  </xsl:choose>               
                </xsl:otherwise>
              </xsl:choose>                      
            </xsl:if>
          </xsl:when>                
        </xsl:choose>
      </xsl:variable>          
      <xsl:choose>
         <xsl:when test="self::SimpleMenu or (boolean($contextNode) and $contextNode='menu')">
           <option>
             <xsl:attribute name="onpick">
               <xsl:value-of select="concat('#',$nextTarget)"/>
             </xsl:attribute>       
             <xsl:value-of select="$localNext"/>   
           </option>
         </xsl:when>
         <xsl:otherwise>
           <anchor>
             <xsl:attribute name="title">
               <xsl:value-of select="$localNext"/>
             </xsl:attribute>             
             <go href="{concat('#',$nextTarget)}"/>               
           </anchor>
         </xsl:otherwise>
      </xsl:choose>           
    </xsl:if>      
  </xsl:template>
  <xsl:template name="process-text">
    <xsl:param name="textNode"/>
    <xsl:variable name="text1" select="p2g:replace(string($textNode), '$', '$$')"/>
      <xsl:variable name="text2">               
         <xsl:call-template name="soft_break">
           <xsl:with-param name="stringtobreak" select="$text1"/>
         </xsl:call-template>        
       </xsl:variable>
    <xsl:value-of select="p2g:replace(string($text2), ' ', '')"/>
  </xsl:template>
  <xsl:template name="render-actions">
   <xsl:param name="contextNode" select="'none'"/>
   <xsl:param name="formtarget" select="'none'"/>
    <xsl:variable name="genactionVar"><xsl:call-template name="gen_action"><xsl:with-param name="conNode" select="."/><xsl:with-param name="contextNode" select="$contextNode"/></xsl:call-template></xsl:variable>
    <xsl:variable name="nodeSetAction" select="ora:node-set($genactionVar)"/>
    <xsl:variable name="genactionVartemp">
      <xsl:if test="$nodeSetAction/anchor or $nodeSetAction/do or $nodeSetAction/option">n</xsl:if>
    </xsl:variable>
    <xsl:variable name="gensimpleactionVar"><xsl:call-template name="gen_simpleaction"><xsl:with-param name="conNode" select="."/><xsl:with-param name="contextNode" select="$contextNode"/></xsl:call-template></xsl:variable>
    <xsl:variable name="nodeSetSimpleAction" select="ora:node-set($gensimpleactionVar)"/>
    <xsl:variable name="gensimpleactionVartemp">
      <xsl:if test="$nodeSetSimpleAction/anchor or $nodeSetSimpleAction/do or $nodeSetSimpleAction/option">n</xsl:if>
    </xsl:variable>
    <xsl:variable name="genNextVar"><xsl:call-template name="link_next"><xsl:with-param name="contextNode" select="$contextNode"/></xsl:call-template></xsl:variable>
    <xsl:variable name="nodeSetNext" select="ora:node-set($genNextVar)"/>
    <xsl:variable name="genNextVartemp">
      <xsl:if test="$nodeSetNext/anchor or $nodeSetNext/do or $nodeSetNext/option">n</xsl:if>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($contextNode)) and $contextNode='menu'">          
        <xsl:if test="boolean(string(normalize-space($genactionVartemp))) or boolean(string(normalize-space($gensimpleactionVartemp))) or boolean(string(normalize-space($genNextVartemp)))">            
            <xsl:copy-of select="$genNextVar"/>    
            <xsl:copy-of select="$genactionVar"/>
            <xsl:copy-of select="$gensimpleactionVar"/>          
        </xsl:if>      
      </xsl:when>
      <xsl:when test="boolean(normalize-space($contextNode)) and $contextNode='form'">
       <xsl:if test="((boolean(normalize-space($formtarget)) or count(SimpleFormSelect[@multiple='true' or @type='checkbox'])>0) and not(count(SimpleAction[not(@target) and not(@static_target)])>0)) or string(normalize-space($genactionVartemp)) or string(normalize-space($gensimpleactionVartemp))or string(normalize-space($genNextVartemp))">
          <p>
            <xsl:if test="(boolean(normalize-space($formtarget)) or count(SimpleFormSelect[@multiple='true' or @type='checkbox'])>0) and not(count(SimpleAction[not(@target) and not(@static_target)])>0)">      
              <do type="accept">
                <xsl:call-template name="render-formtarget-withvariables">
                  <xsl:with-param name="formnode" select="."/> 
                  <xsl:with-param name="formtarget" select="$formtarget"/> 
                </xsl:call-template>
              </do>
            </xsl:if>                
            <xsl:copy-of select="$genactionVar"/>
            <xsl:copy-of select="$gensimpleactionVar"/>
             <xsl:copy-of select="$genNextVar"/>    
          </p>
        </xsl:if>            
      </xsl:when>
      <xsl:otherwise>
       <xsl:if test="string(normalize-space($genactionVartemp)) or string(normalize-space($gensimpleactionVartemp)) or string(normalize-space($genNextVartemp))">
          <p>     
            <xsl:copy-of select="$genNextVar"/>    
            <xsl:copy-of select="$genactionVar"/>
            <xsl:copy-of select="$gensimpleactionVar"/>
          </p>
        </xsl:if>      
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="render-align-mode-attributes">
    <xsl:call-template name="halign"/>
    <xsl:call-template name="valign"/>
    <xsl:call-template name="wrapmode"/>
  </xsl:template>
  <xsl:template name="render-anchor">
    <a>
      <xsl:if test="@label"> 
        <xsl:attribute name="title"><xsl:value-of select="@label"/>
        </xsl:attribute>
      </xsl:if>      
      <xsl:variable name="targetVar">           
        <xsl:call-template name="find_target"/>         
      </xsl:variable>  
      <xsl:attribute name="href"><xsl:value-of select="$targetVar"/></xsl:attribute>  
      <xsl:if test="@src">                    
        <xsl:call-template name="gen_actionhrefimage"/>
      </xsl:if>
      <xsl:apply-templates/>
    </a>
  </xsl:template>
  <xsl:template name="render-attribute">
    <xsl:param name="node"/>
    <xsl:param name="name"/>    
    <xsl:if test="boolean(string(normalize-space($node)))">
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($name))">
          <xsl:attribute name="{$name}">
            <xsl:value-of select="normalize-space($node)"/>
          </xsl:attribute>
        </xsl:when>        
      </xsl:choose>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-attributes-timer-next">
    <xsl:call-template name="gen_nameattribute"/>        
    <xsl:call-template name="gen_cardattributes"/>       
    <xsl:apply-templates select="../SimpleHref[@type]"/>    
    <xsl:call-template name="render-header"/>     
  </xsl:template>
  <xsl:template name="render-formselect-attributes">
    <xsl:variable name="keyVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>     
    <xsl:attribute name="name"><xsl:value-of select="$keyVar"/></xsl:attribute>
    <xsl:call-template name="gen_titleattribute"/>                         
  </xsl:template>
  <xsl:template name="render-formtarget-withvariables">
    <xsl:param name="formnode"/>
    <xsl:param name="formtarget"/>
    <xsl:for-each select="$formnode">
       <xsl:call-template name="get_formtargetwithvariables"/>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-getmethod-variables">
    <xsl:variable name="idVarInside">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="(boolean(@type) and @type='hidden') or (boolean(@displaymode) and @displaymode='hidden')">
          <xsl:variable name="default">
            <xsl:call-template name="value_or_default"/>
          </xsl:variable>
        <xsl:value-of select="concat($idVarInside, '=', $default)"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:choose>
          <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
            <xsl:value-of select="concat('_mselect', $idVarInside)"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$idVarInside"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:text>=$(</xsl:text>
        <xsl:value-of select="$idVarInside"/>
        <xsl:text>)</xsl:text>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="render-header">
    <xsl:variable name="header">
      <xsl:call-template name="render-header-helper"/>       
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($header))">
    <p>
      <xsl:value-of select="$header"/>
    </p>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-header-helper">
    <xsl:variable name="idOfContainer" select="generate-id(ancestor::SimpleContainer)"/>
    <xsl:variable name="posInContainer" select="position()"/>    
    <xsl:for-each select="ancestor::SimpleResult/SimpleContainer">
      <xsl:if test="position()=1 and  generate-id()=$idOfContainer and $posInContainer=1 ">
        <xsl:for-each select="ancestor::SimpleResult/SimpleHeader/SimpleTitle|ancestor::SimpleResult/SimpleHeader/SimpleTextItem">
          <xsl:apply-templates select="."/>
          <xsl:if test="position()!=last()">
            <xsl:text>__LT__br/></xsl:text>
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-name-attribute-for-do">
    <xsl:choose>
      <xsl:when test="boolean(@name) or boolean(@id)">
        <xsl:choose>
          <xsl:when test="@name">
            <xsl:attribute name="name"><xsl:value-of select="@name"/></xsl:attribute>
          </xsl:when>
          <xsl:when test="@id">
            <xsl:attribute name="name"><xsl:value-of select="@id"/></xsl:attribute>
          </xsl:when>
          <xsl:otherwise/>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="name"><xsl:value-of select="generate-id()"/></xsl:attribute>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="render-name-attribute-form">
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:variable name="firstChildElementId">
      <xsl:for-each select="SimpleFormItem|SimpleFormSelect|SimpleTextField|SimpleTextItem">
        <xsl:if test="position()=1">
          <xsl:call-template name="find_name"/>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>
    <xsl:attribute name="id">
      <xsl:choose>
        <xsl:when test="position()=1 and ancestor::SimpleContainer[@id or @name]">
          <xsl:for-each select="ancestor::SimpleContainer[1]">
            <xsl:call-template name="find_name"/>
          </xsl:for-each>
        </xsl:when>
        <xsl:when test="boolean(normalize-space($idVar))">
          <xsl:value-of select="$idVar"/>
        </xsl:when>
        <xsl:when test="boolean(normalize-space($firstChildElementId))">
          <xsl:value-of select="$firstChildElementId"/>
        </xsl:when>      
        <xsl:otherwise>
          <xsl:value-of select="generate-id(.)"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
  </xsl:template>
  <xsl:template name="render-option-valueoronpick">
      <xsl:param name="targetVar"/>
      <xsl:choose>
          <xsl:when test="not(@nop) and contains($targetVar,'PAckey')">               
              <xsl:attribute name="value">             
                  <xsl:value-of select="substring-after($targetVar,'PAckey=')"/>
              </xsl:attribute>               
          </xsl:when>
          <xsl:otherwise>
              <xsl:attribute name="onpick">
                <xsl:choose>       
                  <xsl:when test="contains($targetVar,'mailto:')">             
                  </xsl:when>             
                  <xsl:otherwise>             
                    <xsl:value-of select="$targetVar"/>            
                  </xsl:otherwise>            
                </xsl:choose>     
              </xsl:attribute>   
          </xsl:otherwise>
      </xsl:choose>  
  </xsl:template>
  <xsl:template name="render-post-target">
    <xsl:param name="formtarget"/>
      <xsl:choose>
        <xsl:when test="not(contains($formtarget, '?'))">
          <xsl:value-of select="$formtarget"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="substring-before($formtarget,'?')"/>
        </xsl:otherwise>
      </xsl:choose>
  </xsl:template>
  <xsl:template name="render-postmethod-variables">
    <xsl:variable name="idVarInside">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
    <postfield> 
      <xsl:attribute name="name">
        <xsl:choose>
          <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
            <xsl:value-of select="concat('_mselect', $idVarInside)"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$idVarInside"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:attribute name="value">
        <xsl:choose>
          <xsl:when test="(boolean(@type) and @type='hidden') or (boolean(@displaymode) and @displaymode='hidden')">
                <xsl:call-template name="value_or_default"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text>$</xsl:text>
            <xsl:value-of select="$idVarInside"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
    </postfield>
  </xsl:template>
  <xsl:template name="render-task-for-simplesubmit">
    <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
    <xsl:variable name="formtarget">
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($targetVar))">
          <xsl:value-of select="$targetVar"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:for-each select="ancestor-or-self::SimpleForm[1]">
            <xsl:call-template name="find_target"/>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <go>
      <xsl:attribute name="href">        
            <xsl:value-of select="$formtarget"/>
            <xsl:choose>
              <xsl:when test="not(contains($formtarget, '?'))">
                <xsl:text>?</xsl:text>
              </xsl:when>
              <xsl:when test="contains($formtarget,'?')">
                <xsl:variable name="targetTail" select="substring-after($formtarget,'?')"/>
                <xsl:text>&amp;</xsl:text>
              </xsl:when>
            </xsl:choose>
            <xsl:for-each select="./SimpleName">
  	        <xsl:if test="position() != 1">
                <xsl:text>&amp;</xsl:text>
              </xsl:if>
                  <xsl:value-of select="@name"/>
                  <xsl:text>=</xsl:text>
                  <xsl:choose>
                    <xsl:when test="string-length(normalize-space(.))>0">
                      <xsl:value-of select="."/>
                    </xsl:when>
                    <xsl:otherwise>
                      <xsl:text>$(</xsl:text>
                      <xsl:value-of select="@name"/>
                      <xsl:text>)</xsl:text>
                    </xsl:otherwise>
                  </xsl:choose>
            </xsl:for-each>
            <xsl:if test="@name">
            <xsl:text>&amp;</xsl:text>
            <xsl:value-of select="@name"/>
            <xsl:text>=</xsl:text>
            <xsl:value-of select="@value"/>
            </xsl:if>        
      </xsl:attribute>
      <xsl:if test="boolean(@method) and @method='post'">
        <xsl:attribute name="method">
          <xsl:value-of select="'post'"/>
        </xsl:attribute>               
      </xsl:if>
    </go>
  </xsl:template>
  <xsl:template name="render-title">
    <xsl:if test="@title and string(normalize-space(@title))">
      <p>        
        <b><xsl:value-of select="@title"/></b>
      </p>
    </xsl:if>
  </xsl:template>
  <xsl:template name="render-type-attribute-for-bind">
      <xsl:variable name="typeVar">
        <xsl:choose>
          <xsl:when test="@type='help' or @type='HELP' or @type='prev' or @type='PREV' or @type='delete' or @type='DELETE'"><xsl:value-of select="@type"/></xsl:when>
          <xsl:when test="@type='secondary' or @type='SECONDARY' or @type='SOFT1' or @type='soft1' or @type='option1' or @type='OPTION1' or @type='OPTION2' or @type='option2' or @type='options' or @type='OPTIONS' or  @type='SEND' or @type='send' ">options</xsl:when>
          <xsl:when test="@type='PRIMARY' or @type='primary' or @type='ACCEPT' or @type='accept' or @type='continue' or @type='CONTINUE' or @type='button' or @type='BUTTON'">accept</xsl:when>
          <xsl:when test="not(@type)">accept</xsl:when>
          <xsl:otherwise><xsl:value-of select="@type"/></xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:attribute name="type">
        <xsl:value-of select="$typeVar"/>
      </xsl:attribute>
  </xsl:template>
  <xsl:template name="soft_break">
    <xsl:param name="stringtobreak"/>
    <xsl:choose>
      <xsl:when test="(boolean(@softbreak) and @softbreak='true') or (ancestor::*[@softbreak and @softbreak='true'])">
        <xsl:value-of select="p2g:handleSoftBreak($stringtobreak, //_ScreenColumns, '__LT__br/>',0)"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:copy-of select="$stringtobreak"/>
      </xsl:otherwise>
    </xsl:choose>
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
    <xsl:if test="boolean(normalize-space($nameValuePair)) and contains($nameValuePair, '=')">
      <postfield name="{substring-before($nameValuePair, '=')}" value="{p2g:decodeURLValue(substring-after($nameValuePair, '='))}"/>
    </xsl:if>
  </xsl:template>
  <xsl:template name="valign">
    <xsl:choose>
      <xsl:when test="boolean(@valign) and string-length(@valign)>0">
        <xsl:attribute name="align">
          <xsl:value-of select="@valign"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(../@valign) and string-length(../@valign)>0">
        <xsl:attribute name="align">
          <xsl:value-of select="../@valign"/>
        </xsl:attribute>
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="value_or_default">
    <xsl:choose>
      <xsl:when test="@value">
        <xsl:value-of select="p2g:replace(string(@value),'$','$$')"/>
      </xsl:when>
      <xsl:when test="@default">
        <xsl:value-of select="p2g:replace(string(@default),'$','$$')"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="wrapmode">
    <xsl:choose>
      <xsl:when test="boolean(@wrapmode) and string-length(@wrapmode)>0">
        <xsl:attribute name="mode">
          <xsl:value-of select="@wrapmode"/>
        </xsl:attribute>
      </xsl:when>     
      <xsl:when test="boolean(@mode) and string-length(@mode)>0">
        <xsl:copy-of select="@mode"/>  
      </xsl:when>                 
      <xsl:when test="self::SimpleMenu or self::SimpleFormSelect">
        <xsl:attribute name="mode">
          <xsl:text>nowrap</xsl:text>
        </xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(../@mode) and string-length(../@mode)>0">
        <xsl:attribute name="mode">
          <xsl:value-of select="../@mode"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(../@wrapmode) and string-length(../@wrapmode)>0">
        <xsl:attribute name="mode">
          <xsl:value-of select="../@wrapmode"/>
        </xsl:attribute>
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleContainer">
    <xsl:apply-templates select="SimpleForm|SimpleMenu|SimpleTable|SimpleText|SimpleTextItem|SimpleEmail|SimpleHelp|SimpleHref[not(@type)]|SimpleImage|SimplePhone" mode="cards"/>  
  </xsl:template>
  <xsl:template mode="cards" match="SimpleEmail">
        <card>              
          <xsl:call-template name="render-attributes-timer-next"/>                    
          <xsl:apply-templates select="." mode="textrecurse"/>        
          <xsl:call-template name="render-actions"/>               
        </card>     
  </xsl:template>
  <xsl:template mode="cards" match="SimpleForm[@layout='serial']">
  <card>                   
      <xsl:call-template name="render-name-attribute-form"/>           
      <xsl:call-template name="gen_cardattributes"/>                                         
      <xsl:apply-templates select="../SimpleHref[@type]"/>                 
      <xsl:call-template name="render-header"/>         
      <xsl:call-template name="render-title"/>        
      <xsl:if test="text()|dollar|SimpleHref[not(@type)]|SimpleValue">
        <p>
          <xsl:apply-templates select="text()|dollar|SimpleHref[not(@type)]|SimpleValue"/>
        </p>
      </xsl:if>
      <xsl:for-each select="SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleText|SimpleTextItem|SimpleTextField">
        <xsl:variable name="idVar">
          <xsl:call-template name="find_key"/>
        </xsl:variable>
        <xsl:if test="position()=1">
          <xsl:choose>
            <xsl:when test="local-name(.)='SimpleFormItem'">
              <xsl:apply-templates select="."/>
            </xsl:when>
            <xsl:when test="local-name(.)='SimpleText' or local-name(.)='SimpleTextItem' or local-name(.)='SimpleTextField'">              
              <xsl:apply-templates select="." mode="formrecurse"/>             
            </xsl:when>
            <xsl:when test="local-name(.)='SimpleFormSelect'">
             <p>
               <xsl:for-each select="SimpleTextItem|text()|SimpleTitle">
                 <xsl:value-of select="."/>
               </xsl:for-each>
               <a href="#{generate-id()}">
                 <xsl:value-of select="concat('(','$(',$idVar,'))')"/>
               </a>
               <xsl:text>__LT__br/></xsl:text>
             </p>
            </xsl:when>
            <xsl:otherwise> 
              <xsl:apply-templates/> 
            </xsl:otherwise> 
          </xsl:choose>
        </xsl:if>
      </xsl:for-each>
    <p>
      <xsl:if test="count(SimpleFormItem|SimpleFormSelect|SimpleText|SimpleTextItem|SimpleTextField) > 1">
        <anchor title="{$localNext}">
          <go href="{concat('#input','2')}"/>
        </anchor>
      </xsl:if>
      <xsl:if test="not(count(SimpleFormItem|SimpleFormSelect|SimpleText|SimpleTextItem|SimpleTextField) > 1)">
        <xsl:call-template name="gen_submitactionforserialform">
          <xsl:with-param name="formnode" select="."/>
        </xsl:call-template>
      </xsl:if>
    </p>
  </card>
      <xsl:apply-templates select="SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleTextItem|SimpleTextField" mode="serial"/>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleForm[count(SimpleFormSelect)>1]">
  <card>                   
      <xsl:call-template name="render-name-attribute-form"/>           
      <xsl:call-template name="gen_cardattributes"/>                                         
      <xsl:apply-templates select="../SimpleHref[@type]"/>                 
      <xsl:call-template name="render-header"/>         
      <xsl:call-template name="render-title"/>        
      <xsl:if test="text()|dollar|SimpleHref[not(@type)]|SimpleValue">
        <p>
          <xsl:apply-templates select="text()|dollar|SimpleHref[not(@type)]|SimpleValue"/>
        </p>
      </xsl:if>
      <xsl:for-each select="SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleText|SimpleTextItem|SimpleTextField">
        <xsl:variable name="idVar">
          <xsl:call-template name="find_key"/>
        </xsl:variable>
        <xsl:if test="position()=1">
          <xsl:choose>
            <xsl:when test="local-name(.)='SimpleFormItem'">
              <xsl:apply-templates select="."/>
            </xsl:when>
            <xsl:when test="local-name(.)='SimpleText' or local-name(.)='SimpleTextItem' or local-name(.)='SimpleTextField'">              
              <xsl:apply-templates select="." mode="formrecurse"/>             
            </xsl:when>
            <xsl:when test="local-name(.)='SimpleFormSelect'">
             <p>
               <xsl:for-each select="SimpleTextItem|text()|SimpleTitle">
                 <xsl:value-of select="."/>
               </xsl:for-each>
               <a href="#{generate-id()}">
                 <xsl:value-of select="concat('(','$(',$idVar,'))')"/>
               </a>
               <xsl:text>__LT__br/></xsl:text>
             </p>
            </xsl:when>
            <xsl:otherwise> 
              <xsl:apply-templates/> 
            </xsl:otherwise> 
          </xsl:choose>
        </xsl:if>
      </xsl:for-each>
    <p>
      <xsl:if test="count(SimpleFormItem|SimpleFormSelect|SimpleText|SimpleTextItem|SimpleTextField) > 1">
        <anchor title="{$localNext}">
          <go href="{concat('#input','2')}"/>
        </anchor>
      </xsl:if>
      <xsl:if test="not(count(SimpleFormItem|SimpleFormSelect|SimpleText|SimpleTextItem|SimpleTextField) > 1)">
        <xsl:call-template name="gen_submitactionforserialform">
          <xsl:with-param name="formnode" select="."/>
        </xsl:call-template>
      </xsl:if>
    </p>
  </card>
      <xsl:apply-templates select="SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleTextItem|SimpleTextField" mode="serial"/>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleHelp">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>         
          <xsl:apply-templates select="." mode="recurse"/>         
        </card>      
  </xsl:template>
  <xsl:template mode="cards" match="SimpleHref[not(@type)]">
        <card>              
          <xsl:call-template name="render-attributes-timer-next"/>                    
          <xsl:apply-templates select="." mode="textrecurse"/>        
          <xsl:call-template name="render-actions"/>               
        </card>     
  </xsl:template>
  <xsl:template mode="cards" match="SimpleImage">
        <card>              
          <xsl:call-template name="render-attributes-timer-next"/>                    
          <xsl:apply-templates select="." mode="textrecurse"/>        
          <xsl:call-template name="render-actions"/>               
        </card>     
  </xsl:template>
  <xsl:template mode="cards" match="SimpleMenu">
    <xsl:choose>
      <xsl:when test="boolean(parent::SimpleMenuItem)">
        <xsl:apply-templates select="SimpleMenuItem" mode="menuoption"/> 
      </xsl:when>
      <xsl:when test="boolean(parent::SimpleMenu)">          
        <xsl:apply-templates select="SimpleMenuItem" mode="menuoption"/>          
      </xsl:when>
      <xsl:otherwise> 
        <card>    
          <xsl:call-template name="render-attributes-timer-next"/>           
          <xsl:call-template name="render-title"/>                    
          <xsl:apply-templates select="SimpleTitle|dollar|SimpleTextItem|SimpleImage|SimpleValue|SimpleBreak|SimpleStrong|SimpleEm|SimpleHelp|(SimpleMenuItem|SimpleHref|SimpleMenu|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)[1]|text()" mode="menurecurse"> 
            <xsl:with-param name="contextNode" select="."/>
          </xsl:apply-templates>                                     
        </card>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="cards" match="SimplePhone">
        <card>              
          <xsl:call-template name="render-attributes-timer-next"/>                    
          <xsl:apply-templates select="." mode="textrecurse"/>        
          <xsl:call-template name="render-actions"/>               
        </card>     
  </xsl:template>
  <xsl:template mode="cards" match="SimpleTable">
    <xsl:choose>
      <xsl:when test="parent::SimpleText">
        <p>          
          <xsl:apply-templates select="SimpleTitle|SimpleTextItem|text()|dollar"/>          
          <xsl:apply-templates select="*[not(self::SimpleTitle) and not(self::SimpleTextItem) and not(self::dollar)]"/>          
        </p>
      </xsl:when>
      <xsl:otherwise>
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>                            
          <xsl:call-template name="render-title"/>         
          <xsl:apply-templates select="SimpleTitle|SimpleTextItem|dollar|SimpleAction|SimpleBreak|Action|(SimpleTableHeader|SimpleTableBody|SimpleRow)[1]|text()" mode="tablerecurse"/>
          <xsl:call-template name="render-actions"/> 
        </card>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleText">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>         
          <xsl:apply-templates select="." mode="recurse"/>         
        </card>      
  </xsl:template>
  <xsl:template mode="cards" match="SimpleTextItem">
        <card>              
          <xsl:call-template name="render-attributes-timer-next"/>                    
          <xsl:apply-templates select="." mode="textrecurse"/>        
          <xsl:call-template name="render-actions"/>               
        </card>     
  </xsl:template>
  <xsl:template mode="cards" name="SimpleForm" match="SimpleForm">
    <xsl:variable name="formtarget">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    <card>
      <xsl:call-template name="render-name-attribute-form"/>           
      <xsl:call-template name="gen_cardattributes"/>                                         
      <xsl:apply-templates select="../SimpleHref[@type]"/>                 
        <xsl:call-template name="render-header"/>         
        <xsl:call-template name="render-title"/> 
        <xsl:apply-templates select="SimpleTitle|SimpleFormItem|SimpleFormSelect|text()|dollar|SimpleHref[not(@type)]|SimpleTextItem|SimpleTextField|SimpleValue|SimpleHelp" mode="formrecurse"/>
        <xsl:call-template name="render-actions"> 
          <xsl:with-param name="contextNode" select="'form'"/>      
          <xsl:with-param name="formtarget" select="$formtarget"/>
        </xsl:call-template>
    </card>
  </xsl:template>
  <xsl:template mode="formrecurse" match="Action">
        <xsl:apply-templates select="."/>                
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleAction">
        <xsl:apply-templates select="."/>                
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleBind">
        <xsl:apply-templates select="."/>                
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleBreak">
    <xsl:choose>     
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(string(normalize-space($textExist)))">
          <p>         
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>
      <xsl:when test="self::text() and not(string-length(normalize-space(.))>0)">                                  
      </xsl:when>
      <xsl:otherwise>
        <p>                 
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>             
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleFormItem">
        <xsl:apply-templates select="."/>                
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleFormSelect">
        <xsl:apply-templates select="."/>                
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleHelp">
    <xsl:choose>     
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(string(normalize-space($textExist)))">
          <p>         
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>
      <xsl:when test="self::text() and not(string-length(normalize-space(.))>0)">                                  
      </xsl:when>
      <xsl:otherwise>
        <p>                 
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>             
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleHref[not(@type)]">
    <xsl:choose>     
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(string(normalize-space($textExist)))">
          <p>         
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>
      <xsl:when test="self::text() and not(string-length(normalize-space(.))>0)">                                  
      </xsl:when>
      <xsl:otherwise>
        <p>                 
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>             
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleTextField">
    <xsl:choose>     
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(string(normalize-space($textExist)))">
          <p>         
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>
      <xsl:when test="self::text() and not(string-length(normalize-space(.))>0)">                                  
      </xsl:when>
      <xsl:otherwise>
        <p>                 
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>             
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleTextItem">
        <xsl:apply-templates select="."/>                
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleTitle">
        <xsl:apply-templates select="."/>                
  </xsl:template>
  <xsl:template mode="formrecurse" match="SimpleValue">
    <xsl:choose>     
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(string(normalize-space($textExist)))">
          <p>         
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>
      <xsl:when test="self::text() and not(string-length(normalize-space(.))>0)">                                  
      </xsl:when>
      <xsl:otherwise>
        <p>                 
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>             
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formrecurse" match="dollar">
    <xsl:choose>     
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(string(normalize-space($textExist)))">
          <p>         
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>
      <xsl:when test="self::text() and not(string-length(normalize-space(.))>0)">                                  
      </xsl:when>
      <xsl:otherwise>
        <p>                 
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>             
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formrecurse" match="text()">
    <xsl:choose>     
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(string(normalize-space($textExist)))">
          <p>         
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>
      <xsl:when test="self::text() and not(string-length(normalize-space(.))>0)">                                  
      </xsl:when>
      <xsl:otherwise>
        <p>                 
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>             
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="menuitemrecurse" match="SimpleHref">
    <xsl:apply-templates select="./SimpleMenuItem|./SimpleMenu" mode="menuoption"/>        
  </xsl:template>
  <xsl:template mode="menuitemrecurse" match="SimpleMenuItem">
    <xsl:apply-templates select="./SimpleMenuItem|./SimpleMenu" mode="menuoption"/>        
  </xsl:template>
  <xsl:template mode="menuitemrecurse" match="SimplePhone">
    <xsl:apply-templates select="./SimpleMenuItem|./SimpleMenu" mode="menuoption"/>        
  </xsl:template>
  <xsl:template mode="menuoption" match="SimpleBind/SimpleMatch/SimpleMItem">
    <xsl:choose>
      <xsl:when test="self::SimpleMItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="targetVar">
          <xsl:call-template name="find_target"/>
        </xsl:variable>                 
        <option>                     
          <xsl:call-template name="gen_value_or_default"/>
          <xsl:call-template name="render-option-valueoronpick">
              <xsl:with-param name="targetVar" select="$targetVar"/>       
          </xsl:call-template>           
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>       
        </option>            
        <xsl:apply-templates select="." mode="menuitemrecurse"/>
        </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="menuoption" match="SimpleHref">
    <xsl:choose>
      <xsl:when test="self::SimpleMItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="targetVar">
          <xsl:call-template name="find_target"/>
        </xsl:variable>                 
        <option>                     
          <xsl:call-template name="gen_value_or_default"/>
          <xsl:call-template name="render-option-valueoronpick">
              <xsl:with-param name="targetVar" select="$targetVar"/>       
          </xsl:call-template>           
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>       
        </option>            
        <xsl:apply-templates select="." mode="menuitemrecurse"/>
        </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="menuoption" match="SimpleMenu">
    <xsl:apply-templates select="."/>        
  </xsl:template>
  <xsl:template mode="menuoption" match="SimpleMenuItem">
    <xsl:choose>
      <xsl:when test="self::SimpleMItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="targetVar">
          <xsl:call-template name="find_target"/>
        </xsl:variable>                 
        <option>                     
          <xsl:call-template name="gen_value_or_default"/>
          <xsl:call-template name="render-option-valueoronpick">
              <xsl:with-param name="targetVar" select="$targetVar"/>       
          </xsl:call-template>           
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>       
        </option>            
        <xsl:apply-templates select="." mode="menuitemrecurse"/>
        </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="menuoption" match="SimplePhone">
    <xsl:choose>
      <xsl:when test="self::SimpleMItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="targetVar">
          <xsl:call-template name="find_target"/>
        </xsl:variable>                 
        <option>                     
          <xsl:call-template name="gen_value_or_default"/>
          <xsl:call-template name="render-option-valueoronpick">
              <xsl:with-param name="targetVar" select="$targetVar"/>       
          </xsl:call-template>           
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>       
        </option>            
        <xsl:apply-templates select="." mode="menuitemrecurse"/>
        </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="menurecurse" match="Action">
        <xsl:choose>
          <xsl:when test="self::SimpleTitle">
            <xsl:if test="not(../child::*[self::SimpleMenuItem or self::SimpleHref or self::SimpleMenu or self::SimplePhone or self::SimpleBind/SimpleMatch/SimpleMItem])">            
               <xsl:apply-templates select="."/>       
            </xsl:if>
          </xsl:when>
          <xsl:otherwise>
            <xsl:apply-templates select="."/>       
          </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleAction">
        <xsl:choose>
          <xsl:when test="self::SimpleTitle">
            <xsl:if test="not(../child::*[self::SimpleMenuItem or self::SimpleHref or self::SimpleMenu or self::SimplePhone or self::SimpleBind/SimpleMatch/SimpleMItem])">            
               <xsl:apply-templates select="."/>       
            </xsl:if>
          </xsl:when>
          <xsl:otherwise>
            <xsl:apply-templates select="."/>       
          </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleBind">
        <xsl:choose>
          <xsl:when test="self::SimpleTitle">
            <xsl:if test="not(../child::*[self::SimpleMenuItem or self::SimpleHref or self::SimpleMenu or self::SimplePhone or self::SimpleBind/SimpleMatch/SimpleMItem])">            
               <xsl:apply-templates select="."/>       
            </xsl:if>
          </xsl:when>
          <xsl:otherwise>
            <xsl:apply-templates select="."/>       
          </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleBind/SimpleMatch/SimpleMItem">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
      <xsl:variable name="idVar">
        <xsl:call-template name="find_key"/>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">
          <p>                           
           <xsl:variable name="selectname" select="concat('menu',generate-id(.))"/> 
           <select name="{$selectname}">
             <xsl:call-template name="gen_titleattribute"/>                       
             <xsl:call-template name="gen_iname_ivalue"/>
             <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>            
             <xsl:call-template name="render-actions">
               <xsl:with-param name="contextNode" select="'menu'"/>
             </xsl:call-template>
           </select>   
           <xsl:variable name="commonTarget">
              <xsl:for-each select="(SimpleMenuItem|SimpleHref|SimplePhone|./SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo|../SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo)[not(@nop) and contains(@target,'PAckey')][1]">
                <xsl:value-of select="substring-before(@target,'PAckey')"/>
              </xsl:for-each>
            </xsl:variable>
           <xsl:if test="boolean(normalize-space($commonTarget))">
             <do type="accept">
               <xsl:choose>
                 <xsl:when test="contains($commonTarget,'http') or contains($commonTarget,'www') or contains($commonTarget,':')">
                <go href="{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:when>
                 <xsl:otherwise>
                <go href="{$absoluteURL}{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:otherwise>
               </xsl:choose>
             </do>
           </xsl:if>                           
         </p>
        </xsl:when>
        <xsl:otherwise>         
          <xsl:call-template name="render-actions"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleBreak">
        <xsl:choose>
          <xsl:when test="self::SimpleTitle">
            <xsl:if test="not(../child::*[self::SimpleMenuItem or self::SimpleHref or self::SimpleMenu or self::SimplePhone or self::SimpleBind/SimpleMatch/SimpleMItem])">            
               <xsl:apply-templates select="."/>       
            </xsl:if>
          </xsl:when>
          <xsl:otherwise>
            <xsl:apply-templates select="."/>       
          </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleEm">
    <p>      
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleHelp">
    <p>      
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleHref">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
      <xsl:variable name="idVar">
        <xsl:call-template name="find_key"/>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">
          <p>                           
           <xsl:variable name="selectname" select="concat('menu',generate-id(.))"/> 
           <select name="{$selectname}">
             <xsl:call-template name="gen_titleattribute"/>                       
             <xsl:call-template name="gen_iname_ivalue"/>
             <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>            
             <xsl:call-template name="render-actions">
               <xsl:with-param name="contextNode" select="'menu'"/>
             </xsl:call-template>
           </select>   
           <xsl:variable name="commonTarget">
              <xsl:for-each select="(SimpleMenuItem|SimpleHref|SimplePhone|./SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo|../SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo)[not(@nop) and contains(@target,'PAckey')][1]">
                <xsl:value-of select="substring-before(@target,'PAckey')"/>
              </xsl:for-each>
            </xsl:variable>
           <xsl:if test="boolean(normalize-space($commonTarget))">
             <do type="accept">
               <xsl:choose>
                 <xsl:when test="contains($commonTarget,'http') or contains($commonTarget,'www') or contains($commonTarget,':')">
                <go href="{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:when>
                 <xsl:otherwise>
                <go href="{$absoluteURL}{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:otherwise>
               </xsl:choose>
             </do>
           </xsl:if>                           
         </p>
        </xsl:when>
        <xsl:otherwise>         
          <xsl:call-template name="render-actions"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleImage">
    <p>      
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleMenu">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
      <xsl:variable name="idVar">
        <xsl:call-template name="find_key"/>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">
          <p>                           
           <xsl:variable name="selectname" select="concat('menu',generate-id(.))"/> 
           <select name="{$selectname}">
             <xsl:call-template name="gen_titleattribute"/>                       
             <xsl:call-template name="gen_iname_ivalue"/>
             <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>            
             <xsl:call-template name="render-actions">
               <xsl:with-param name="contextNode" select="'menu'"/>
             </xsl:call-template>
           </select>   
           <xsl:variable name="commonTarget">
              <xsl:for-each select="(SimpleMenuItem|SimpleHref|SimplePhone|./SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo|../SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo)[not(@nop) and contains(@target,'PAckey')][1]">
                <xsl:value-of select="substring-before(@target,'PAckey')"/>
              </xsl:for-each>
            </xsl:variable>
           <xsl:if test="boolean(normalize-space($commonTarget))">
             <do type="accept">
               <xsl:choose>
                 <xsl:when test="contains($commonTarget,'http') or contains($commonTarget,'www') or contains($commonTarget,':')">
                <go href="{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:when>
                 <xsl:otherwise>
                <go href="{$absoluteURL}{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:otherwise>
               </xsl:choose>
             </do>
           </xsl:if>                           
         </p>
        </xsl:when>
        <xsl:otherwise>         
          <xsl:call-template name="render-actions"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleMenuItem">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
      <xsl:variable name="idVar">
        <xsl:call-template name="find_key"/>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">
          <p>                           
           <xsl:variable name="selectname" select="concat('menu',generate-id(.))"/> 
           <select name="{$selectname}">
             <xsl:call-template name="gen_titleattribute"/>                       
             <xsl:call-template name="gen_iname_ivalue"/>
             <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>            
             <xsl:call-template name="render-actions">
               <xsl:with-param name="contextNode" select="'menu'"/>
             </xsl:call-template>
           </select>   
           <xsl:variable name="commonTarget">
              <xsl:for-each select="(SimpleMenuItem|SimpleHref|SimplePhone|./SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo|../SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo)[not(@nop) and contains(@target,'PAckey')][1]">
                <xsl:value-of select="substring-before(@target,'PAckey')"/>
              </xsl:for-each>
            </xsl:variable>
           <xsl:if test="boolean(normalize-space($commonTarget))">
             <do type="accept">
               <xsl:choose>
                 <xsl:when test="contains($commonTarget,'http') or contains($commonTarget,'www') or contains($commonTarget,':')">
                <go href="{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:when>
                 <xsl:otherwise>
                <go href="{$absoluteURL}{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:otherwise>
               </xsl:choose>
             </do>
           </xsl:if>                           
         </p>
        </xsl:when>
        <xsl:otherwise>         
          <xsl:call-template name="render-actions"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimplePhone">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
      <xsl:variable name="idVar">
        <xsl:call-template name="find_key"/>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">
          <p>                           
           <xsl:variable name="selectname" select="concat('menu',generate-id(.))"/> 
           <select name="{$selectname}">
             <xsl:call-template name="gen_titleattribute"/>                       
             <xsl:call-template name="gen_iname_ivalue"/>
             <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>            
             <xsl:call-template name="render-actions">
               <xsl:with-param name="contextNode" select="'menu'"/>
             </xsl:call-template>
           </select>   
           <xsl:variable name="commonTarget">
              <xsl:for-each select="(SimpleMenuItem|SimpleHref|SimplePhone|./SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo|../SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo)[not(@nop) and contains(@target,'PAckey')][1]">
                <xsl:value-of select="substring-before(@target,'PAckey')"/>
              </xsl:for-each>
            </xsl:variable>
           <xsl:if test="boolean(normalize-space($commonTarget))">
             <do type="accept">
               <xsl:choose>
                 <xsl:when test="contains($commonTarget,'http') or contains($commonTarget,'www') or contains($commonTarget,':')">
                <go href="{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:when>
                 <xsl:otherwise>
                <go href="{$absoluteURL}{$commonTarget}PAckey=$({$selectname})"/>
                 </xsl:otherwise>
               </xsl:choose>
             </do>
           </xsl:if>                           
         </p>
        </xsl:when>
        <xsl:otherwise>         
          <xsl:call-template name="render-actions"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleStrong">
    <p>      
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleTextItem">
        <xsl:choose>
          <xsl:when test="self::SimpleTitle">
            <xsl:if test="not(../child::*[self::SimpleMenuItem or self::SimpleHref or self::SimpleMenu or self::SimplePhone or self::SimpleBind/SimpleMatch/SimpleMItem])">            
               <xsl:apply-templates select="."/>       
            </xsl:if>
          </xsl:when>
          <xsl:otherwise>
            <xsl:apply-templates select="."/>       
          </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleTitle">
        <xsl:choose>
          <xsl:when test="self::SimpleTitle">
            <xsl:if test="not(../child::*[self::SimpleMenuItem or self::SimpleHref or self::SimpleMenu or self::SimplePhone or self::SimpleBind/SimpleMatch/SimpleMItem])">            
               <xsl:apply-templates select="."/>       
            </xsl:if>
          </xsl:when>
          <xsl:otherwise>
            <xsl:apply-templates select="."/>       
          </xsl:otherwise>
        </xsl:choose>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleValue">
    <p>      
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="menurecurse" match="dollar">
    <p>      
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="menurecurse" match="text()">
    <xsl:variable name="tmpExists" select="."/>
    <xsl:if test="boolean(normalize-space($tmpExists)) and string-length(normalize-space($tmpExists))>0">
    <p>      
      <xsl:apply-templates select="."/>
    </p>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="recurse" match="SimpleHelp">
    <xsl:call-template name="render-title"/>
    <xsl:apply-templates select="SimpleTitle|text()|dollar|SimpleTextItem|SimpleTable|SimpleBreak|SimpleImage|SimpleHref[not(@type)]|SimplePhone|SimpleAudio|SimpleSpeech|SimpleValue" mode="textrecurse"/>       
    <xsl:call-template name="render-actions"/>
  </xsl:template>
  <xsl:template mode="recurse" match="SimpleResult">
    <xsl:apply-templates select="SimpleTextItem|SimpleText|SimpleMenu|SimpleForm|SimpleTable|SimpleHelp|SimpleImage|SimpleHref|SimplePhone|SimpleEmail|SimpleContainer" mode="cards"/>    
  </xsl:template>
  <xsl:template mode="recurse" match="SimpleText">
    <xsl:call-template name="render-title"/>
    <xsl:apply-templates select="SimpleTitle|text()|dollar|SimpleTextItem|SimpleTable|SimpleBreak|SimpleImage|SimpleHref[not(@type)]|SimplePhone|SimpleAudio|SimpleSpeech|SimpleValue" mode="textrecurse"/>       
    <xsl:call-template name="render-actions"/>
  </xsl:template>
  <xsl:template mode="serial" match="SimpleFormItem">
  <xsl:if test="position()!=1 and not(@type= 'hidden') and not(@displaymode='hidden')">
    <xsl:variable name="idVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
    <card id="input{position()}"> 
    <p>
    <xsl:apply-templates select="dollar|SimpleBreak|SimpleHelp|SimpleValue|SimpleHref"/>
    <input name="{$idVar}">
    <xsl:call-template name="gen_titleattribute"/>
    <xsl:call-template name="gen_value_or_default"/>
    <xsl:call-template name="gen_formitemattributes"/>
    </input>
    </p>
    <p>
    <xsl:if test="position()!=last()">
      <anchor title="{$localNext}"> 
        <go href="{concat('#input',position()+1)}"/>
      </anchor>
    </xsl:if>
    <xsl:if test="position()=last()">
      <xsl:call-template name="gen_submitactionforserialform">
        <xsl:with-param name="formnode" select=".."/>
      </xsl:call-template>
      <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
      <xsl:apply-templates select="../Action|../SimpleAction|../SimpleBind"/>
    </xsl:if>
    </p>
    </card>
  </xsl:if>
  </xsl:template>
  <xsl:template mode="serial" match="SimpleFormSelect">
  <xsl:variable name="keyVar">
    <xsl:call-template name="find_key"/>
  </xsl:variable>
  <xsl:variable name="idVar">
    <xsl:call-template name="find_name"/>
  </xsl:variable>
  <card id="input{position()}">
  <xsl:choose>
    <xsl:when test="boolean(parent::SimpleFormOption)">
      <xsl:apply-templates select="SimpleFormOption"/>
    </xsl:when>
    <xsl:when test="boolean(parent::SimpleFormSelect)">
      <xsl:apply-templates select="SimpleFormOption"/>
    </xsl:when>
    <xsl:otherwise>     
      <xsl:apply-templates select="dollar|SimpleTextItem|SimpleValue|SimpleImage|SimpleHref|SimpleValue|SimpleBreak|SimpleStrong|SimpleEm|SimpleHelp" mode="formrecurse"/>
      <p>
      <select name="{$keyVar}">
                <xsl:call-template name="gen_titleattribute"/>
        <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') or (@displaymode and @displaymode='checkbox')">
        </xsl:if>
        <xsl:apply-templates select="SimpleFormOption|SimpleFormSelect|SimpleOptGroup"/>
      </select>
      </p>
      <p>
        <xsl:if test="position()=last()">
          <xsl:call-template name="gen_submitactionforserialform">
            <xsl:with-param name="formnode" select=".."/>
          </xsl:call-template>
          <xsl:apply-templates select="../Action|../SimpleAction|../SimpleBind"/>
        </xsl:if>
        <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
        <xsl:if test="position()!=last()">
          <anchor title="{$localNext}">
            <go href="{concat('#input',position()+1)}"/>
          </anchor>
        </xsl:if>
      </p>
  </xsl:otherwise>
  </xsl:choose>
  </card>
  </xsl:template>
  <xsl:template mode="serial" match="SimpleText">
  <xsl:if test="position()!=1">
  <card id="input{position()}">
    <xsl:call-template name="gen_cardattributes"/>
    <xsl:call-template name="render-title"/>   
    <xsl:apply-templates select="text()|dollar|SimpleTextItem|SimpleTable|SimpleHelp|SimpleBreak| SimpleImage| SimpleHref[not(@type)]|SimplePhone|SimpleAudio|SimpleSpeech|SimpleValue" mode="formrecurse"/>      
    <p>
    <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>
    <xsl:if test="position()!=last()">
      <anchor title="{$localNext}">
        <go href="{concat('#input',position()+1)}"/>
      </anchor>
    </xsl:if>
    <xsl:if test="position()=last()">
      <xsl:call-template name="gen_submitactionforserialform">
        <xsl:with-param name="formnode" select=".."/>
      </xsl:call-template>
      <xsl:apply-templates select="../Action|../SimpleAction|../SimpleBind"/>
    </xsl:if>
    </p>
  </card>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="serial" match="SimpleTextField">
  <xsl:if test="position()!=1">
  <card id="input{position()}">
    <xsl:call-template name="gen_cardattributes"/>
    <xsl:call-template name="render-title"/>   
    <xsl:apply-templates select="text()|dollar|SimpleTextItem|SimpleTable|SimpleHelp|SimpleBreak| SimpleImage| SimpleHref[not(@type)]|SimplePhone|SimpleAudio|SimpleSpeech|SimpleValue" mode="formrecurse"/>      
    <p>
    <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>
    <xsl:if test="position()!=last()">
      <anchor title="{$localNext}">
        <go href="{concat('#input',position()+1)}"/>
      </anchor>
    </xsl:if>
    <xsl:if test="position()=last()">
      <xsl:call-template name="gen_submitactionforserialform">
        <xsl:with-param name="formnode" select=".."/>
      </xsl:call-template>
      <xsl:apply-templates select="../Action|../SimpleAction|../SimpleBind"/>
    </xsl:if>
    </p>
  </card>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="serial" match="SimpleTextItem">
  <xsl:if test="position()!=1">
  <card id="input{position()}">
    <xsl:call-template name="gen_cardattributes"/>
    <xsl:call-template name="render-title"/>   
    <xsl:apply-templates select="text()|dollar|SimpleTextItem|SimpleTable|SimpleHelp|SimpleBreak| SimpleImage| SimpleHref[not(@type)]|SimplePhone|SimpleAudio|SimpleSpeech|SimpleValue" mode="formrecurse"/>      
    <p>
    <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>
    <xsl:if test="position()!=last()">
      <anchor title="{$localNext}">
        <go href="{concat('#input',position()+1)}"/>
      </anchor>
    </xsl:if>
    <xsl:if test="position()=last()">
      <xsl:call-template name="gen_submitactionforserialform">
        <xsl:with-param name="formnode" select=".."/>
      </xsl:call-template>
      <xsl:apply-templates select="../Action|../SimpleAction|../SimpleBind"/>
    </xsl:if>
    </p>
  </card>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="Action">
      <xsl:apply-templates select="."/>  
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleAction">
      <xsl:apply-templates select="."/>  
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleBind">
      <xsl:apply-templates select="."/>  
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleBreak">
    <p>     
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleRow">
    <xsl:for-each select="..">
      <xsl:if test="count(SimpleTableHeader|SimpleTableBody|SimpleRow)>0">            
        <p>                 
          <xsl:call-template name="halign"/>
          <xsl:apply-templates select="(SimpleTableBody|SimpleTableHeader|SimpleRow)"/>        
        </p>       
     </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleTableBody">
    <xsl:for-each select="..">
      <xsl:if test="count(SimpleTableHeader|SimpleTableBody|SimpleRow)>0">            
        <p>                 
          <xsl:call-template name="halign"/>
          <xsl:apply-templates select="(SimpleTableBody|SimpleTableHeader|SimpleRow)"/>        
        </p>       
     </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleTableHeader">
    <xsl:for-each select="..">
      <xsl:if test="count(SimpleTableHeader|SimpleTableBody|SimpleRow)>0">            
        <p>                 
          <xsl:call-template name="halign"/>
          <xsl:apply-templates select="(SimpleTableBody|SimpleTableHeader|SimpleRow)"/>        
        </p>       
     </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleTextItem">
    <p>     
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleTitle">
    <p>     
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="dollar">
    <p>     
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="text()">
    <xsl:variable name="tmpExists" select="normalize-space(.)"/>
    <xsl:if test="boolean(normalize-space($tmpExists)) and string-length($tmpExists)>0">
    <p>     
      <xsl:apply-templates select="."/>
    </p>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="textfieldrecurse" match="*">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates/>  
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="."/>         
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textfieldrecurse" match="SimpleTextItem">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates/>  
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="."/>         
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textfieldrecurse" match="SimpleTitle">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates/>  
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="."/>         
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textfieldrecurse" match="dollar">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates/>  
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="."/>         
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textfieldrecurse" match="text()">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates/>  
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="."/>         
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="Action">
     <xsl:apply-templates select="."/>               
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleAction">
     <xsl:apply-templates select="."/>               
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleAudio">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleBind">
     <xsl:apply-templates select="."/>               
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleBreak[not(@rule)]">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleHelp">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleHref[not(@type)]">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleImage">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimplePhone">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleSpeech">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleTable">
     <p>
     <xsl:apply-templates select="."/>
     </p>
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleTextItem">
     <xsl:apply-templates select="."/>               
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleTitle">
     <xsl:apply-templates select="."/>               
  </xsl:template>
  <xsl:template mode="textrecurse" match="SimpleValue">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="dollar">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="textrecurse" match="text()">
    <xsl:choose>
      <xsl:when test="self::text()">
        <xsl:variable name="textExist" select="."/>
        <xsl:if test="boolean(normalize-space($textExist))">
          <p>                  
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>     
      </xsl:when>    
      <xsl:when test="self::SimpleBreak">
      </xsl:when>     
      <xsl:when test="self::SimpleImage">
        <xsl:if test="string(@src) and string(@alt)">
          <p>                 
            <xsl:apply-templates select="."/>     
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise> 
         <p>                 
            <xsl:apply-templates select="."/>     
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
</xsl:stylesheet>
