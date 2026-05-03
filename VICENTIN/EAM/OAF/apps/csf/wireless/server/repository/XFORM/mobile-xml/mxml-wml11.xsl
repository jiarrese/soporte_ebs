 <!-- $Header: mxml-wml11.xsl 120.0.12010000.2 2009/07/28 06:15:32 htank noship $-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:p2g="http://www.oracle.com/XSL/Transform/java/oracle.apps.csf.wireless.server.XSLJava" version="1.0" exclude-result-prefixes="p2g">
    <xsl:param name="printDocType" select="false()"/>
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
  <xsl:variable name="localBack" select="p2g:getLocalizedMessage('stylesheet.back')"/>
  <xsl:variable name="localDone" select="'Done'"/>
  <xsl:variable name="localEdit" select="p2g:getLocalizedMessage('stylesheet.edit')"/>
  <xsl:variable name="localImage" select="p2g:getLocalizedMessage('stylesheet.altimage')"/>
  <xsl:variable name="localMainForm" select="'Main'"/>  
  <xsl:variable name="localNext" select="p2g:getLocalizedMessage('stylesheet.next')"/>
  <xsl:variable name="localNo" select="p2g:getLocalizedMessage('stylesheet.no')"/>
  <xsl:variable name="localOk" select="p2g:getLocalizedMessage('stylesheet.ok')"/>
  <xsl:variable name="localPick" select="p2g:getLocalizedMessage('stylesheet.pick')"/>
  <xsl:variable name="localSelect" select="p2g:getLocalizedMessage('stylesheet.select')"/>
  <xsl:variable name="localSend" select="p2g:getLocalizedMessage('stylesheet.send')"/>
  <xsl:variable name="localSubmit" select="p2g:getLocalizedMessage('stylesheet.submit')"/>
  <xsl:variable name="localYes" select="p2g:getLocalizedMessage('stylesheet.yes')"/>
  <xsl:variable name="localexitmessage" select="p2g:getLocalizedMessage('stylesheet.exit')"/>
  <xsl:variable name="localselectconfirm" select="p2g:getLocalizedMessage('stylesheet.selectconfirm')"/>
  <xsl:variable name="logicalDevice" select="//_LOGICAL_DEVICE"/>
  <xsl:template match="/">
      <xsl:if test="$printDocType = true()">
          <xsl:call-template name="print-doc-type"/>
      </xsl:if>
    <xsl:apply-templates select="//SimpleResult"/>
  </xsl:template>
  <xsl:template match="@title">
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
       <xsl:call-template name="process-text"><xsl:with-param name="textNode" select="$textNode"/>
       </xsl:call-template>
  </xsl:template>
  <xsl:template match="Action">
    <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
      <xsl:variable name="targetVar">
        <xsl:call-template name="find_target"/>
      </xsl:variable>
      <xsl:variable name="labelVar">
          <xsl:choose>
            <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
             </xsl:call-template>
	   </xsl:when>
            <xsl:otherwise>OK</xsl:otherwise>
          </xsl:choose>
        </xsl:variable>
      <xsl:choose>
      <xsl:when test="contains($targetVar,'mailto:')">      
      <p>Mail <xsl:value-of select="substring-after($targetVar,'mailto:')"/></p>
      </xsl:when>
      <xsl:otherwise>        
         <do label="{$labelVar}">
           <xsl:call-template name="render-type-attribute-for-bind"/>
           <xsl:call-template name="render-name-attribute-for-do"/>
           <xsl:copy-of select="@optional"/>
           <xsl:call-template name="gen_task_elements"/>
         </do>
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
  <xsl:template match="SimpleAttr" priority="2">
  </xsl:template>
  <xsl:template match="SimpleAudio">
      <xsl:apply-templates/>
  </xsl:template>
  <xsl:template match="SimpleBind">
    <xsl:if test="./SimpleMatch/SimpleKey">
       <xsl:for-each select="./SimpleMatch/SimpleKey">
      <do>
         <xsl:call-template name="render-type-attribute-for-bind"/>
	 <xsl:attribute name="label">	 
         <xsl:choose>
           <xsl:when test="@label">
	     <xsl:call-template name="process-text">
               <xsl:with-param name="textNode" select="@label"/>
             </xsl:call-template></xsl:when>
           <xsl:when test="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()">
	   <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()"/> 
	     </xsl:call-template>
           </xsl:when>
           <xsl:otherwise><xsl:value-of select="'OK'"/></xsl:otherwise>
         </xsl:choose>
	 </xsl:attribute>
         <xsl:call-template name="render-name-attribute-for-do"/>
         <xsl:for-each select="ancestor::SimpleBind">
           <xsl:call-template name="gen_bindtask"/>
         </xsl:for-each>
      </do>
       </xsl:for-each>
    </xsl:if>
    <xsl:if test="./SimpleMatch/SimpleEvent[@type='onenterforward' or @type='onenterbackward' or @type='ontimer' or @type='onpick']">
       <xsl:for-each select="./SimpleMatch/SimpleEvent[@type='onenterforward' or @type='onenterbackward' or @type='ontimer' or @type='onpick']">
      <onevent>
         <xsl:copy-of select="@type"/>
         <xsl:for-each select="ancestor::SimpleBind">
           <xsl:call-template name="gen_bindtask"/>
         </xsl:for-each>
      </onevent>
       </xsl:for-each>
    </xsl:if>
    <xsl:if test="not(./SimpleMatch) and ./SimpleTask">      
      <do type="options">  
         <xsl:attribute name="label">
         <xsl:choose>
           <xsl:when test="@label">
	     <xsl:call-template name="process-text">
               <xsl:with-param name="textNode" select="@label"/>
             </xsl:call-template></xsl:when>
           <xsl:when test="SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()">
	   <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()"/> 
	     </xsl:call-template>
           </xsl:when>
	    <xsl:when test="SimpleTask/SimpleSubmit/@value">
                   <xsl:value-of select="SimpleTask/SimpleSubmit/@value"/>                   
                 </xsl:when>
           <xsl:otherwise><xsl:value-of select="'OK'"/></xsl:otherwise>
         </xsl:choose> 
	 </xsl:attribute>
         <xsl:for-each select="ancestor-or-self::SimpleBind">
           <xsl:call-template name="gen_bindtask"/>
         </xsl:for-each>
      </do>    
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleBind/SimpleMatch/SimpleMItem">
    <xsl:choose>
      <xsl:when test="ancestor::SimpleForm">
        <xsl:for-each select="ancestor::SimpleBind">
          <anchor>           
            <xsl:for-each select="./SimpleTask">
              <xsl:call-template name="gen_SimpleMItemtasks"/>
            </xsl:for-each>
          </anchor><br/>
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
        <xsl:for-each select="ancestor::SimpleBind">            
             <anchor>           
               <xsl:for-each select="./SimpleTask">
                 <xsl:call-template name="gen_SimpleMItemtasks"/>
               </xsl:for-each>
                <xsl:apply-templates select="./SimpleDisplay"/>    
             </anchor><br/>                                               
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleBreak">
    <xsl:choose>
      <xsl:when test="ancestor::SimpleMenuItem"/>
      <xsl:otherwise><br/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleBreak[@rule='true']" priority="2">
  </xsl:template>
  <xsl:template match="SimpleCache">
    <meta http-equiv="Cache-Control" content="max-age={@ttl*1000}">
      <xsl:choose>
        <xsl:when test="@policy='public'">
          <xsl:attribute name="forua">
            <xsl:value-of select="'true'"/>
          </xsl:attribute>
        </xsl:when>
        <xsl:when test="@policy='private'">
         <xsl:attribute name="forua">
            <xsl:value-of select="'false'"/>
          </xsl:attribute>
        </xsl:when>
        <xsl:otherwise/>
      </xsl:choose>
    </meta>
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
    <xsl:variable name="labelVar">
      <xsl:choose>
        <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
        <xsl:when test="normalize-space(.)"><xsl:value-of select="normalize-space(.)"/></xsl:when>
        <xsl:otherwise><xsl:value-of select="$localOk"/></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
     <do type="options" label="{$labelVar}">
       <xsl:call-template name="render-name-attribute-for-do"/>
       <xsl:copy-of select="@optional"/>
       <xsl:call-template name="gen_task_elements"/>
     </do>
  </xsl:template>
  <xsl:template match="SimpleForm/SimpleAction" priority="1.5">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
       <xsl:variable name="formtargetVar">       
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
       <xsl:variable name="actiontargetVar">              
         <xsl:call-template name="find_target"/>
       </xsl:variable>
       <xsl:variable name="targetVar">
         <xsl:choose>
           <xsl:when test="string-length(normalize-space($actiontargetVar))>0">
             <xsl:value-of select="normalize-space($actiontargetVar)"/>
           </xsl:when>
           <xsl:otherwise><xsl:value-of select="normalize-space($formtargetVar)"/></xsl:otherwise>
         </xsl:choose>
       </xsl:variable>
    <xsl:variable name="name">      
             <xsl:if test="@name">
                 <xsl:value-of select="@name"/>             
             </xsl:if>           
     </xsl:variable>
     <xsl:variable name="value">      
              <xsl:choose>		      
		      <xsl:when test="@value">
	                <xsl:value-of select="@value"/>  
                      </xsl:when>
                      <xsl:when test="@label">
	                <xsl:value-of select="@label"/>             
		      </xsl:when>
	      </xsl:choose>            
     </xsl:variable>
     <xsl:variable name="isCached">
        <xsl:if test="string(normalize-space($name)) and string(normalize-space($value))">
        <xsl:value-of select="p2g:reCacheURL($targetVar,$name,$value)"/>
	</xsl:if>
     </xsl:variable>     
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
           </xsl:call-template></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>     
       <xsl:choose>
         <xsl:when test="contains($targetVar,'mailto:')">      
           <p>Mail <xsl:value-of select="substring-after($targetVar,'mailto:')"/></p>
         </xsl:when>
         <xsl:when test="contains($targetVar,'#') or contains($targetVar,'wtai://wp/mc;')">   
           <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">              
              <xsl:if test="not(contains($targetVar,'mailto:'))">               
                 <do label="{$labelVar}">
                   <xsl:call-template name="render-type-attribute-for-bind"/>
                   <xsl:call-template name="render-name-attribute-for-do"/>
                   <xsl:copy-of select="@optional"/>
                   <xsl:call-template name="gen_task_elements"/>
                 </do>
               </xsl:if>
             </xsl:if>    
         </xsl:when>
         <xsl:otherwise>
          <do label="{$labelVar}">
            <xsl:call-template name="render-type-attribute-for-bind"/>
            <xsl:call-template name="render-name-attribute-for-do"/>
            <go>
              <xsl:attribute name="href">
                <xsl:choose>
                  <xsl:when test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                    <xsl:call-template name="render-post-target">
                       <xsl:with-param name="formtarget" select="$targetVar"/>
                     </xsl:call-template>
                  </xsl:when>
                  <xsl:otherwise>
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
                    <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <xsl:value-of select="concat('&amp;',@name,'=',p2g:encode(string(@value)))"/>  
                    </xsl:if>                     
                    <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                      <xsl:text>&amp;PAMSelect=true</xsl:text>
                    </xsl:if>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:attribute>
              <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                 <xsl:attribute name="method">
                   <xsl:value-of select="'post'"/>
                 </xsl:attribute>
                 <xsl:call-template name="split">
                     <xsl:with-param name="targetString" select="$targetVar"/>
                   </xsl:call-template>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
                    <xsl:call-template name="render-postmethod-variables"/>
                  </xsl:for-each>         
                  <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <postfield name="{@name}" value="{@value}"/> 
                    </xsl:if>           
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <postfield name="PAMSelect" value="true"/>
                  </xsl:if>
              </xsl:if>
            </go>
          </do>
         </xsl:otherwise>
        </xsl:choose>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleFormItem">
    <xsl:if test="not(@type = 'hidden') and not(@displaymode='hidden')">
      <xsl:call-template name="render-title"/>
      <xsl:apply-templates select="SimpleTitle|dollar|text()|SimpleBreak|SimpleHelp|SimpleValue|SimpleHref" mode="formrecurse"/>
      <p>
        <input>
          <xsl:call-template name="gen_titleattribute"/>
          <xsl:call-template name="gen_value_or_default"/>
          <xsl:call-template name="gen_formitemattributes"/>
        </input>
      </p>
      <p align="left" mode="wrap">      
      <xsl:for-each select="./SimpleAction|./SimpleBind">
         <xsl:apply-templates mode="render-action-anchor" select="."/>
	 <xsl:if test="position()!=last()">
           <br/>
         </xsl:if>
      </xsl:for-each>
      </p>
    </xsl:if>
  </xsl:template>
  <xsl:template match="SimpleFormItem[@type='signature' or @type='Signature']" priority="2.0">
  </xsl:template>
  <xsl:template match="SimpleFormOption">
    <option>
      <xsl:call-template name="gen_labelattribute"/>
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
    <xsl:apply-templates select="SimpleTitle|text()|dollar|SimpleTextItem|SimpleValue|SimpleImage|SimpleHref|SimpleValue|SimpleBreak|SimpleStrong|SimpleEm|SimpleHelp" mode="formrecurse"/>   
    <p>
      <xsl:call-template name="render-align-mode-attributes"/>
      <select>
        <xsl:call-template name="render-formselect-attributes"/>                 
        <xsl:apply-templates select="SimpleFormOption|SimpleFormSelect|SimpleOptGroup"/>
      </select>
    </p>
     <p align="left" mode="wrap">      
      <xsl:for-each select="./SimpleAction|./SimpleBind">
         <xsl:apply-templates mode="render-action-anchor" select="."/>
	 <xsl:if test="position()!=last()">
           <br/>
         </xsl:if>
      </xsl:for-each>
      </p>
    </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleFormSelect/SimpleAction" priority="1.5">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
       <xsl:variable name="formtargetVar">       
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
       <xsl:variable name="actiontargetVar">              
         <xsl:call-template name="find_target"/>
       </xsl:variable>
       <xsl:variable name="targetVar">
         <xsl:choose>
           <xsl:when test="string-length(normalize-space($actiontargetVar))>0">
             <xsl:value-of select="normalize-space($actiontargetVar)"/>
           </xsl:when>
           <xsl:otherwise><xsl:value-of select="normalize-space($formtargetVar)"/></xsl:otherwise>
         </xsl:choose>
       </xsl:variable>
    <xsl:variable name="name">      
             <xsl:if test="@name">
                 <xsl:value-of select="@name"/>             
             </xsl:if>           
     </xsl:variable>
     <xsl:variable name="value">      
              <xsl:choose>		      
		      <xsl:when test="@value">
	                <xsl:value-of select="@value"/>  
                      </xsl:when>
                      <xsl:when test="@label">
	                <xsl:value-of select="@label"/>             
		      </xsl:when>
	      </xsl:choose>            
     </xsl:variable>
     <xsl:variable name="isCached">
        <xsl:if test="string(normalize-space($name)) and string(normalize-space($value))">
        <xsl:value-of select="p2g:reCacheURL($targetVar,$name,$value)"/>
	</xsl:if>
     </xsl:variable>     
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
           </xsl:call-template></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>     
       <xsl:choose>
         <xsl:when test="contains($targetVar,'mailto:')">      
           <p>Mail <xsl:value-of select="substring-after($targetVar,'mailto:')"/></p>
         </xsl:when>
         <xsl:when test="contains($targetVar,'#') or contains($targetVar,'wtai://wp/mc;')">   
           <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">              
              <xsl:if test="not(contains($targetVar,'mailto:'))">               
                 <do label="{$labelVar}">
                   <xsl:call-template name="render-type-attribute-for-bind"/>
                   <xsl:call-template name="render-name-attribute-for-do"/>
                   <xsl:copy-of select="@optional"/>
                   <xsl:call-template name="gen_task_elements"/>
                 </do>
               </xsl:if>
             </xsl:if>    
         </xsl:when>
         <xsl:otherwise>
          <do label="{$labelVar}">
            <xsl:call-template name="render-type-attribute-for-bind"/>
            <xsl:call-template name="render-name-attribute-for-do"/>
            <go>
              <xsl:attribute name="href">
                <xsl:choose>
                  <xsl:when test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                    <xsl:call-template name="render-post-target">
                       <xsl:with-param name="formtarget" select="$targetVar"/>
                     </xsl:call-template>
                  </xsl:when>
                  <xsl:otherwise>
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
                    <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <xsl:value-of select="concat('&amp;',@name,'=',p2g:encode(string(@value)))"/>  
                    </xsl:if>                     
                    <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                      <xsl:text>&amp;PAMSelect=true</xsl:text>
                    </xsl:if>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:attribute>
              <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                 <xsl:attribute name="method">
                   <xsl:value-of select="'post'"/>
                 </xsl:attribute>
                 <xsl:call-template name="split">
                     <xsl:with-param name="targetString" select="$targetVar"/>
                   </xsl:call-template>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
                    <xsl:call-template name="render-postmethod-variables"/>
                  </xsl:for-each>         
                  <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <postfield name="{@name}" value="{@value}"/> 
                    </xsl:if>           
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <postfield name="PAMSelect" value="true"/>
                  </xsl:if>
              </xsl:if>
            </go>
          </do>
         </xsl:otherwise>
        </xsl:choose>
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
    <xsl:variable name="labelVar">
      <xsl:choose>
        <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
        <xsl:when test="normalize-space(.)"><xsl:value-of select="normalize-space(.)"/></xsl:when>
        <xsl:otherwise><xsl:value-of select="$localOk"/></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
     <do type="options" label="{$labelVar}">
       <xsl:call-template name="render-name-attribute-for-do"/>
       <xsl:copy-of select="@optional"/>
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
          <xsl:copy-of select="@label"/>
          <xsl:copy-of select="@name"/>
          <xsl:copy-of select="@optional"/>
          <go href="{$hreftarget}"/>
        </do>
      </xsl:when>
      <xsl:otherwise>
        <xsl:choose>
          <xsl:when test="ancestor::SimpleMenuItem or ancestor::SimpleFormOption or ancestor::SimpleDisplay[parent::SimpleBind/SimpleMatch/SimpleMItem]">
             <xsl:value-of select="."/>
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
  <xsl:template match="SimpleMeta">
    <meta>
      <xsl:copy-of select="@content"/>
      <xsl:choose>
        <xsl:when test="@http-equiv">
          <xsl:attribute name="http-equiv">
            <xsl:choose>
              <xsl:when test="@http-equiv">
                <xsl:value-of select="@http-equiv"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="concat('Cache-','Control')"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
        </xsl:when>
        <xsl:when test="@name">
          <xsl:attribute name="name">
            <xsl:value-of select="@name"/>
          </xsl:attribute>
        </xsl:when>
        <xsl:otherwise/>
      </xsl:choose>
      <xsl:attribute name="forua">
        <xsl:choose>
          <xsl:when test="@forua">
            <xsl:value-of select="@forua"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text>true</xsl:text>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
    </meta>
  </xsl:template>
  <xsl:template match="SimpleOptGroup">
          <optgroup title="{@label}">
            <xsl:apply-templates select="SimpleFormOption"/>
          </optgroup>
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
      <xsl:call-template name="render-head-element"/>
      <xsl:call-template name="render-template-element"/>
      <xsl:apply-templates select="." mode="recurse"/>
      <xsl:call-template name="gen_helpercards"/>
      <xsl:if test="not(count(SimpleText|SimpleMenu|SimpleForm|SimpleTable|SimpleImage|SimpleHref|SimplePhone|SimpleEmail|SimpleContainer[SimpleMenu or SimpleTable or SimpleForm or SimpleText])>0)">
        <card id="emptycard{generate-id(.)}">
          <p>This application does not have any content for WAP browsers.</p>
        </card>
      </xsl:if>
    </wml>
  </xsl:template>
  <xsl:template match="SimpleRow">
      <xsl:for-each select="./SimpleCol">
        <xsl:apply-templates/><br/>
      </xsl:for-each>    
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
        <strong><xsl:apply-templates/></strong><br/>	
      </xsl:for-each>    
  </xsl:template>
  <xsl:template match="SimpleTask" priority="2">
  </xsl:template>
  <xsl:template match="SimpleTextField">
          <xsl:apply-templates select="SimpleTitle" mode="textfieldrecurse"/>
          <xsl:apply-templates select="*[not(self::SimpleTitle)]|text()|dollar" mode="textfieldrecurse"/>     
  </xsl:template>
  <xsl:template match="SimpleTextItem">
    <xsl:choose>
      <xsl:when test="parent::SimpleContainer or parent::SimpleResult or parent::SimpleText or parent::SimpleForm or parent::SimpleFormItem or parent::SimpleFormSelect or parent::SimpleTable or parent::SimpleMenu or parent::SimpleHelp">
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:apply-templates/>
         </p>
       </xsl:when>
       <xsl:otherwise>
         <xsl:apply-templates/>
       </xsl:otherwise>
     </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleTimer">
    <timer value="{@timer div 100}">
      <xsl:if test="@id">
        <xsl:attribute name="name">
          <xsl:value-of select="@id"/>
        </xsl:attribute>
      </xsl:if>
    </timer>
  </xsl:template>
  <xsl:template match="SimpleTitle">
    <p>
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="text()|dollar|SimpleAudio|SimpleSpeech|SimpleTextItem|SimpleBreak|SimpleValue|SimpleImage|SimpleStrong|SimpleEm|em|strong|emphasis|SimpleSpan|SimpleUnderline"/>
    </p>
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
      <xsl:text>$(</xsl:text>
        <xsl:value-of select="@name"/>
      <xsl:text>)</xsl:text>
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
       <xsl:call-template name="process-text"><xsl:with-param name="textNode" select="$textNode"/>
       </xsl:call-template>
  </xsl:template>
  <xsl:template name="SimpleAction" match="SimpleAction">
    <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
      <xsl:variable name="targetVar">
        <xsl:call-template name="find_target"/>
      </xsl:variable>
      <xsl:variable name="labelVar">
          <xsl:choose>
            <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
             </xsl:call-template>
	   </xsl:when>
            <xsl:otherwise>OK</xsl:otherwise>
          </xsl:choose>
        </xsl:variable>
      <xsl:choose>
      <xsl:when test="contains($targetVar,'mailto:')">      
      <p>Mail <xsl:value-of select="substring-after($targetVar,'mailto:')"/></p>
      </xsl:when>
      <xsl:otherwise>        
         <do label="{$labelVar}">
           <xsl:call-template name="render-type-attribute-for-bind"/>
           <xsl:call-template name="render-name-attribute-for-do"/>
           <xsl:copy-of select="@optional"/>
           <xsl:call-template name="gen_task_elements"/>
         </do>
       </xsl:otherwise>
       </xsl:choose>       
    </xsl:if>
  </xsl:template>
  <xsl:template name="actionInFormHelper" match="SimpleFormItem/SimpleAction" priority="1.5">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
       <xsl:variable name="formtargetVar">       
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
       <xsl:variable name="actiontargetVar">              
         <xsl:call-template name="find_target"/>
       </xsl:variable>
       <xsl:variable name="targetVar">
         <xsl:choose>
           <xsl:when test="string-length(normalize-space($actiontargetVar))>0">
             <xsl:value-of select="normalize-space($actiontargetVar)"/>
           </xsl:when>
           <xsl:otherwise><xsl:value-of select="normalize-space($formtargetVar)"/></xsl:otherwise>
         </xsl:choose>
       </xsl:variable>
    <xsl:variable name="name">      
             <xsl:if test="@name">
                 <xsl:value-of select="@name"/>             
             </xsl:if>           
     </xsl:variable>
     <xsl:variable name="value">      
              <xsl:choose>		      
		      <xsl:when test="@value">
	                <xsl:value-of select="@value"/>  
                      </xsl:when>
                      <xsl:when test="@label">
	                <xsl:value-of select="@label"/>             
		      </xsl:when>
	      </xsl:choose>            
     </xsl:variable>
     <xsl:variable name="isCached">
        <xsl:if test="string(normalize-space($name)) and string(normalize-space($value))">
        <xsl:value-of select="p2g:reCacheURL($targetVar,$name,$value)"/>
	</xsl:if>
     </xsl:variable>     
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
           </xsl:call-template></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>     
       <xsl:choose>
         <xsl:when test="contains($targetVar,'mailto:')">      
           <p>Mail <xsl:value-of select="substring-after($targetVar,'mailto:')"/></p>
         </xsl:when>
         <xsl:when test="contains($targetVar,'#') or contains($targetVar,'wtai://wp/mc;')">   
           <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">              
              <xsl:if test="not(contains($targetVar,'mailto:'))">               
                 <do label="{$labelVar}">
                   <xsl:call-template name="render-type-attribute-for-bind"/>
                   <xsl:call-template name="render-name-attribute-for-do"/>
                   <xsl:copy-of select="@optional"/>
                   <xsl:call-template name="gen_task_elements"/>
                 </do>
               </xsl:if>
             </xsl:if>    
         </xsl:when>
         <xsl:otherwise>
          <do label="{$labelVar}">
            <xsl:call-template name="render-type-attribute-for-bind"/>
            <xsl:call-template name="render-name-attribute-for-do"/>
            <go>
              <xsl:attribute name="href">
                <xsl:choose>
                  <xsl:when test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                    <xsl:call-template name="render-post-target">
                       <xsl:with-param name="formtarget" select="$targetVar"/>
                     </xsl:call-template>
                  </xsl:when>
                  <xsl:otherwise>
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
                    <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <xsl:value-of select="concat('&amp;',@name,'=',p2g:encode(string(@value)))"/>  
                    </xsl:if>                     
                    <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                      <xsl:text>&amp;PAMSelect=true</xsl:text>
                    </xsl:if>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:attribute>
              <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                 <xsl:attribute name="method">
                   <xsl:value-of select="'post'"/>
                 </xsl:attribute>
                 <xsl:call-template name="split">
                     <xsl:with-param name="targetString" select="$targetVar"/>
                   </xsl:call-template>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
                    <xsl:call-template name="render-postmethod-variables"/>
                  </xsl:for-each>         
                  <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <postfield name="{@name}" value="{@value}"/> 
                    </xsl:if>           
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <postfield name="PAMSelect" value="true"/>
                  </xsl:if>
              </xsl:if>
            </go>
          </do>
         </xsl:otherwise>
        </xsl:choose>
    </xsl:if>
  </xsl:template>
  <xsl:template name="anchorlink_next">
    <xsl:if test="not(ancestor::SimpleContainer) or ancestor::SimpleContainer[not(@autonext) or @autonext='true']">
      <xsl:variable name="nextTarget">
        <xsl:apply-templates select="following-sibling::*[self::SimpleContainer or                                                           self::SimpleText or                                                           self::SimpleMenu or                                                           self::SimpleForm or                                                           self::SimpleTable or                                                           self::SimpleHelp or                                                           self::SimpleHref or                                                           self::SimplePhone or                                                           self::SimpleImage or                                                           self::Email][1]" mode="link_next"/>
      </xsl:variable>
      <xsl:variable name="nextTitleNode">
          <xsl:value-of select="following-sibling::*[self::SimpleContainer or                                                           self::SimpleText or                                                           self::SimpleMenu or                                                           self::SimpleForm or                                                           self::SimpleTable or                                                           self::SimpleHelp or                                                           self::SimpleHref or                                                           self::SimplePhone or                                                           self::SimpleImage or                                                           self::Email][1]/SimpleTitle[1]"/>
      </xsl:variable>
      <xsl:if test="boolean(normalize-space($nextTarget))">
       <xsl:variable name="title">
        <xsl:choose>
              <xsl:when test="ancestor::SimpleContainer[@nextlabel]">
                <xsl:value-of select="ancestor::SimpleContainer/@nextlabel"/>
              </xsl:when>
	      <xsl:when test="boolean(normalize-space($nextTitleNode))">
	             <xsl:value-of select="normalize-space($nextTitleNode)"/>
	      </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="$localNext"/>
              </xsl:otherwise>
            </xsl:choose>
       </xsl:variable>
       <p>
        <anchor>
          <xsl:attribute name="title">
              <xsl:value-of select="normalize-space($title)"/>
          </xsl:attribute>                  
          <go href="{concat('#',$nextTarget)}"/>
	      <xsl:value-of select="normalize-space($title)"/>
        </anchor>
       </p>
      </xsl:if>
    </xsl:if>
  </xsl:template>
  <xsl:template name="cleanphonenumber">
      <xsl:param name="val"/>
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
  <xsl:template name="findImageExtension">
    <xsl:variable name="temp" select="p2g:processImage(.,'wbmp')"/>
  </xsl:template>
  <xsl:template name="find_key">
    <xsl:choose>
      <xsl:when test="boolean(normalize-space(@name))">
        <xsl:value-of select="p2g:replace(string(@name), ' ','_')"/>
      </xsl:when>
      <xsl:when test="boolean(normalize-space(@id))">
        <xsl:value-of select="p2g:replace(string(@id), ' ','_')"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="find_name">
    <xsl:choose>
      <xsl:when test="boolean(normalize-space(@id))">
        <xsl:value-of select="p2g:replace(string(@id), ' ','_')"/>
      </xsl:when>
      <xsl:when test="boolean(normalize-space(@name))">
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
          <xsl:value-of select="@target"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:value-of select="$targetVar"/>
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
        <a href="wtai://wp/mc;{$phoneNum}">
          <xsl:copy-of select="@title"/>
          <xsl:apply-templates/>
        </a>
      </xsl:when>
      <xsl:otherwise>
        <a href="wtai://wp/mc;{$phoneNum}">
          <xsl:copy-of select="@title"/>
          <xsl:apply-templates/>
        </a>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="gen_SimpleMItemtasks">
   <xsl:for-each select="./*[1]">
    <xsl:choose>
      <xsl:when test="self::SimpleGo">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <go>
           <xsl:copy-of select="@method"/>
           <xsl:copy-of select="@sendreferer"/>
           <xsl:call-template name="render-menuitemhref">
              <xsl:with-param name="targetVar" select="$targetVar"/>
           </xsl:call-template>           
          </go>
      </xsl:when>
      <xsl:when test="self::SimpleRefresh">
          <refresh>
            <xsl:call-template name="gen_refreshsetvars"/>
          </refresh>
      </xsl:when>
      <xsl:when test="self::SimpleClear">
          <refresh>
            <xsl:call-template name="gen_setvars"/>
          </refresh>
      </xsl:when>
      <xsl:when test="self::SimplePrev">
          <prev>
            <xsl:call-template name="gen_setvars"/>
          </prev>
      </xsl:when>
      <xsl:when test="self::SimpleSubmit">
           <xsl:call-template name="get_formtargetwithvariables"/>
      </xsl:when>
      <xsl:when test="self::SimpleDisconnect or self::SimpleExit">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <go href="#{generate-id()}">
           <xsl:copy-of select="@method"/>
           <xsl:copy-of select="@sendreferer"/>
            <xsl:call-template name="gen_postfields"/>
          </go>
      </xsl:when>
      <xsl:when test="self::SimpleSwitch">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <go href="#{generate-id()}sw$({@name}:escape)">
           <xsl:copy-of select="@method"/>
           <xsl:copy-of select="@sendreferer"/>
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
  <xsl:template name="gen_action">
    <xsl:if test="../Action">
      <xsl:for-each select="../Action">
        <xsl:apply-templates select="."/>
      </xsl:for-each>
      <xsl:for-each select="ancestor::SimpleResult/Action">
        <xsl:apply-templates select="."/>
      </xsl:for-each>
    </xsl:if>
  </xsl:template>
  <xsl:template name="gen_actionhrefimage">
    <xsl:call-template name="findImageExtension"/>
      <img>
       <xsl:call-template name="render-image-attributes"/>
       <xsl:attribute name="alt">
         <xsl:choose>
           <xsl:when test="boolean(normalize-space(@alt))">
               <xsl:value-of select="@alt"/>
           </xsl:when>
           <xsl:otherwise><xsl:value-of select="$localImage"/></xsl:otherwise>
         </xsl:choose>
       </xsl:attribute>
      </img>
  </xsl:template>
  <xsl:template name="gen_actionlinks">
      <xsl:call-template name="anchorlink_next"/>
      <p align="left" mode="wrap">      
      <xsl:for-each select=".//SimpleAction|.//SimpleBind|../SimpleAction|../SimpleBind">
         <xsl:apply-templates mode="render-action-anchor" select="."/>
	 <xsl:if test="position()!=last()">
           <br/>
         </xsl:if>
      </xsl:for-each>
      </p>
  </xsl:template>
  <xsl:template name="gen_bindtask">
   <xsl:for-each select="./SimpleTask">
     <xsl:call-template name="gen_tasks"/>
   </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_cardattributes">
    <xsl:variable name="elementId" select="generate-id()"/>
    <xsl:variable name="pos">
      <xsl:if test="ancestor::SimpleResult/SimpleTimer">
        <xsl:for-each select="(ancestor::SimpleResult/*|ancestor::SimpleResult/SimpleContainer/*)[self::SimpleMenu or self::SimpleText or self::SimpleForm or self::SimpleTable or self::SimpleImage or self::SimpleHelp or self::SimplePhone or self::SimpleEmail]|SimpleHref[not(@type)]">          <xsl:if test="generate-id()=$elementId">
            <xsl:value-of select="position()"/>
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
    </xsl:variable>
    <xsl:call-template name="gen_titleattribute"/>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space(@ordered))">
        <xsl:copy-of select="@ordered"/>
      </xsl:when>
      <xsl:when test="parent::SimpleContainer/@ordered">
        <xsl:attribute name="ordered">
          <xsl:value-of select="../@ordered"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
    <xsl:choose>
      <xsl:when test="./SimpleTimer">
        <xsl:for-each select="./SimpleTimer">
          <xsl:attribute name="ontimer">
            <xsl:call-template name="find_target"/>
          </xsl:attribute>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="../SimpleTimer">
        <xsl:for-each select="../SimpleTimer">
          <xsl:attribute name="ontimer">
            <xsl:call-template name="find_target"/>
          </xsl:attribute>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="ancestor::SimpleResult/SimpleTimer and $pos=1">
        <xsl:for-each select="ancestor::SimpleResult/SimpleTimer[1]">
          <xsl:attribute name="ontimer">
            <xsl:call-template name="find_target"/>
          </xsl:attribute>
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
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
        <onevent type="onenterforward">
          <xsl:call-template name="gen_tasks"/>
        </onevent>
         <onevent type="onenterbackward">
              <prev/>
        </onevent>
        </card>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_cardsforswitchdefault">
        <xsl:for-each select=".//SimpleTask[1]/SimpleSwitch/SimpleDefault">
        <card id="{generate-id(..)}sw">
        <onevent type="onenterforward">
          <xsl:call-template name="gen_tasks"/>
        </onevent>
         <onevent type="onenterbackward">
              <prev/>
        </onevent>
        </card>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_formactionlinks">
      <xsl:call-template name="anchorlink_next"/>
      <p align="left" mode="wrap">      
      <xsl:for-each select="./SimpleAction|./SimpleBind|../SimpleAction|../SimpleBind">
         <xsl:apply-templates mode="render-action-anchor" select="."/>
	 <xsl:if test="position()!=last()">
           <br/>
         </xsl:if>
      </xsl:for-each>
      </p>
  </xsl:template>
  <xsl:template name="gen_formitemattributes">
    <xsl:variable name="keyVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
    <xsl:attribute name="name"><xsl:value-of select="$keyVar"/></xsl:attribute>
    <xsl:if test="boolean(@type) or boolean(@displaymode)">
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
      <xsl:copy-of select="@tabindex"/>
      <xsl:copy-of select="@maxlength"/>
      <xsl:copy-of select="@size"/>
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
      <xsl:copy-of select="@sendreferer"/>
      <xsl:copy-of select="@method"/>
      <xsl:copy-of select="@accept-charset"/>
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
    <xsl:for-each select="descendant::SimpleMenu[1]">
      <xsl:variable name="commonTarget">
        <xsl:for-each select="(SimpleMenuItem|SimpleHref|SimplePhone|./SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo|../SimpleBind[./SimpleMatch/SimpleMItem]/SimpleTask/SimpleGo)[(contains(@target,'PAckey') or contains(@static_target,'PAckey'))and not(@nop)][1]">
            <xsl:variable name="targetVar">
               <xsl:call-template name="find_target"/>
            </xsl:variable>
            <xsl:value-of select="substring-before($targetVar,'PAckey')"/>
        </xsl:for-each>
      </xsl:variable>           
      <card id="hmenu">      
        <xsl:if test="boolean(normalize-space($commonTarget))">   
          <onevent type="onenterforward">        
           <xsl:choose>
             <xsl:when test="contains($commonTarget,'http') or contains($commonTarget,'www') or contains($commonTarget,':')">
            <go href="{$commonTarget}PAckey=$(pkey)"/>
             </xsl:when>
             <xsl:otherwise>
            <go href="{$absoluteURL}{$commonTarget}PAckey=$(pkey)"/>
             </xsl:otherwise>
           </xsl:choose>
          </onevent>
        </xsl:if>    
      <onevent type="onenterbackward">
        <prev/>
      </onevent>
     </card>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_image">
    <xsl:variable name="src" select="@src"/>
    <xsl:variable name="target" select="@target"/>
    <xsl:variable name="alt" select="@alt"/>
    <xsl:variable name="addExtension" select="@addImageExtension"/>
    <xsl:call-template name="findImageExtension"/>
    <xsl:choose>
     <xsl:when test="boolean(normalize-space(string(@imagematched))) and contains(@imagematched,'false')">
       <xsl:value-of select="@alt"/>
     </xsl:when>
     <xsl:otherwise>
     <img>
     <xsl:for-each select="@*">
      <xsl:choose>
        <xsl:when test="name()='target' and not(boolean(normalize-space($src)))">
          <xsl:attribute name="src">
            <xsl:choose>
              <xsl:when test="not(boolean(normalize-space($addExtension))) or $addExtension='true'">
                <xsl:value-of select="concat($target, '.wbmp')"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="$target"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
        </xsl:when>
      </xsl:choose>
     </xsl:for-each>
     <xsl:call-template name="render-image-attributes"/>
     <xsl:if test="not(boolean(normalize-space($src))) and not(boolean(normalize-space($target)))">
       <xsl:attribute name="src"/>
     </xsl:if>
      <xsl:attribute name="alt"><xsl:value-of select="$alt"/></xsl:attribute>
      </img>
     </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="gen_iname_ivalue">
    <xsl:if test="boolean(normalize-space(@iname))">
      <xsl:copy-of select="@iname"/>
    </xsl:if>
    <xsl:if test="boolean(normalize-space(@idefault))">
      <xsl:attribute name="ivalue">
        <xsl:value-of select="@idefault"/>
      </xsl:attribute>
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
        <xsl:otherwise>
          <xsl:variable name="scName">
            <xsl:if test="position()=1 and parent::SimpleContainer">
              <xsl:apply-templates select="parent::SimpleContainer" mode="find_name"/>
            </xsl:if>
          </xsl:variable>
          <xsl:choose>
            <xsl:when test="boolean(normalize-space($scName))">
              <xsl:value-of select="$scName"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="generate-id(.)"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
  </xsl:template>
  <xsl:template name="gen_nextnameofformitemorformselect">
    <xsl:variable name="nCNName">
      <xsl:apply-templates select="*[self::SimpleFormItem or self::SimpleFormSelect or self::SimpleTextField or self::SimpleTextItem][1]" mode="find_name"/>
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
    <xsl:for-each select="../SimpleAction">
      <xsl:if test="not(@type=$conNode/SimpleAction/@type)">
        <xsl:apply-templates select="."/>
      </xsl:if>
    </xsl:for-each>
    <xsl:for-each select="ancestor::SimpleResult/SimpleAction">
      <xsl:if test="not(@type=$conNode/SimpleAction/@type)">
        <xsl:apply-templates select="."/>
      </xsl:if>
    </xsl:for-each>
     <xsl:for-each select="ancestor::SimpleResult/SimpleBind">
        <xsl:apply-templates select="."/>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="gen_tabularformitemformselectlinks">
    <xsl:variable name="currentId" select="generate-id()"/>
    <xsl:variable name="idVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
    <xsl:if test="not(@type= 'hidden') and not(@displaymode='hidden') and not(@type='signature') and not(@type='Signature')">
      <option>
      <xsl:choose>
        <xsl:when test="self::SimpleHref or self::SimpleTextItem">
          <xsl:attribute name="onpick"><xsl:call-template name="find_target"/></xsl:attribute>
           <xsl:value-of select="."/>
        </xsl:when>
        <xsl:when test="self::SimpleTextField">
          <xsl:attribute name="onpick"><xsl:call-template name="find_target"/></xsl:attribute>
          <xsl:value-of select="."/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:attribute name="onpick"><xsl:value-of select="concat('#',generate-id())"/>
          </xsl:attribute>
          <xsl:attribute name="title">
            <xsl:choose><xsl:when test="self::SimpleFormItem">
                         <xsl:value-of select="$localEdit"/></xsl:when>
                    <xsl:when test="self::SimpleFormSelect">
                         <xsl:value-of select="$localSelect"/></xsl:when>
            </xsl:choose>
          </xsl:attribute>
          <xsl:text>[</xsl:text>
          <xsl:choose>
            <xsl:when test="self::SimpleFormItem and (@type='password' or @displaymode='noecho')">
              <xsl:value-of select="'*****'"/>
            </xsl:when>
            <xsl:otherwise><xsl:value-of select="concat('$','(',$idVar,')')"/></xsl:otherwise>
          </xsl:choose>
          <xsl:text>]</xsl:text>
          <xsl:for-each select="SimpleTextItem|text()|SimpleTitle">
            <xsl:value-of select="."/>
          </xsl:for-each>
        </xsl:otherwise>
      </xsl:choose>
      </option>
    </xsl:if>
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
           <xsl:copy-of select="@sendreferer"/>
            <xsl:call-template name="gen_postfields"/>
          </go>
      </xsl:when>
      <xsl:when test="self::SimpleRefresh">
          <refresh>
            <xsl:call-template name="gen_refreshsetvars"/>
          </refresh>
      </xsl:when>
      <xsl:when test="self::SimpleClear">
          <refresh>
            <xsl:call-template name="gen_setvars"/>
          </refresh>
      </xsl:when>
      <xsl:when test="self::SimplePrev">
          <prev>
            <xsl:call-template name="gen_setvars"/>
          </prev>
      </xsl:when>
      <xsl:when test="self::SimpleSubmit">
           <xsl:call-template name="get_formtargetwithvariables"/>
      </xsl:when>
      <xsl:when test="self::SimpleDisconnect or self::SimpleExit">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <go href="#{generate-id()}">
           <xsl:copy-of select="@method"/>
           <xsl:copy-of select="@sendreferer"/>
            <xsl:call-template name="gen_postfields"/>
          </go>
      </xsl:when>
      <xsl:when test="self::SimpleSwitch">
          <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
          <go href="#{generate-id()}sw$({@name}:escape)">
           <xsl:copy-of select="@method"/>
           <xsl:copy-of select="@sendreferer"/>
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
      <xsl:when test="boolean(@title) and string-length(@title)>0">
        <xsl:copy-of select="@title"/>       
      </xsl:when>
      <xsl:otherwise/>        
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
      <xsl:otherwise>
        <xsl:attribute name="value"/>           
      </xsl:otherwise>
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
            <xsl:choose>
              <xsl:when test="boolean(@method) and @method='post'">
                <xsl:call-template name="render-post-target">
                  <xsl:with-param name="formtarget" select="$formtarget"/>
                </xsl:call-template>
              </xsl:when>
              <xsl:otherwise>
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
              </xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
          <xsl:if test="boolean(@method) and @method='post'">
            <xsl:attribute name="method">
              <xsl:value-of select="'post'"/>
            </xsl:attribute>
            <xsl:call-template name="split">
              <xsl:with-param name="targetString" select="$formtarget"/>
            </xsl:call-template>
            <xsl:for-each select="ancestor-or-self::SimpleForm/SimpleFormItem |ancestor-or-self::SimpleForm/SimpleFormSelect">
              <xsl:call-template name="render-postmethod-variables"/>
            </xsl:for-each>
            <xsl:if test="@name and @value">
              <postfield name="{@name}" value="{@value}"/>
            </xsl:if>
            <xsl:if test="count(ancestor-or-self::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
              <postfield name="PAMSelect" value="true"/>
            </xsl:if>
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
      <xsl:otherwise>
        <xsl:attribute name="align">left</xsl:attribute>
      </xsl:otherwise>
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
    <xsl:if test="not(ancestor::SimpleContainer) or ancestor::SimpleContainer[not(@autonext) or @autonext='true']">
      <xsl:variable name="nextTarget">
        <xsl:apply-templates select="following-sibling::*[self::SimpleContainer or                                                           self::SimpleText or                                                           self::SimpleMenu or                                                           self::SimpleForm or                                                           self::SimpleTable or                                                           self::SimpleHelp or                                                           self::SimpleHref or                                                           self::SimplePhone or                                                           self::SimpleImage or                                                           self::Email][1]" mode="link_next"/>
      </xsl:variable>
      <xsl:variable name="nextTitleNode">
          <xsl:value-of select="following-sibling::*[self::SimpleContainer or                                                           self::SimpleText or                                                           self::SimpleMenu or                                                           self::SimpleForm or                                                           self::SimpleTable or                                                           self::SimpleHelp or                                                           self::SimpleHref or                                                           self::SimplePhone or                                                           self::SimpleImage or                                                           self::Email][1]/SimpleTitle[1]"/>
      </xsl:variable>
      <xsl:if test="boolean(normalize-space($nextTarget))">
        <do name="next">
          <xsl:attribute name="label">
            <xsl:choose>
              <xsl:when test="ancestor::SimpleContainer[@nextlabel]">
                <xsl:value-of select="ancestor::SimpleContainer/@nextlabel"/>
              </xsl:when>
	       <xsl:when test="boolean(normalize-space($nextTitleNode))">
	          <xsl:value-of select="normalize-space($nextTitleNode)"/>
	      </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="$localNext"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
          <xsl:attribute name="type">
            <xsl:choose>
              <xsl:when test="self::SimpleMenu">
                <xsl:value-of select="'options'"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="'accept'"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
          <go href="{concat('#',$nextTarget)}"/>
        </do>
      </xsl:if>
    </xsl:if>
  </xsl:template>
  <xsl:template name="print-doc-type">
      <xsl:text disable-output-escaping="yes">&lt;!DOCTYPE wml PUBLIC "-//WAPFORUM//DTD WML 1.1//EN" "http://www.wapforum.org/DTD/wml_1.1.xml"></xsl:text>
  </xsl:template>
  <xsl:template name="process-text">
    <xsl:param name="textNode"/>
    <xsl:variable name="text1" select="p2g:replace(string($textNode),'$','$$')"/>
      <xsl:variable name="text2">
         <xsl:call-template name="soft_break">
           <xsl:with-param name="stringtobreak" select="$text1"/>
         </xsl:call-template>
       </xsl:variable>
    <xsl:value-of select="p2g:replace(string($text2), ' ',' ')"/>
  </xsl:template>
  <xsl:template name="render-align-mode-attributes">
    <xsl:call-template name="halign"/>
    <xsl:call-template name="wrapmode"/>
  </xsl:template>
  <xsl:template name="render-anchor">
      <xsl:variable name="targetVar">
        <xsl:call-template name="find_target"/>
      </xsl:variable>   
      <xsl:variable name="hasContent">
          <xsl:value-of select="."/>
      </xsl:variable>
      <xsl:choose>
      <xsl:when test="contains($targetVar,'mailto:')">
         <xsl:choose>
          <xsl:when test="string-length(normalize-space($hasContent))>0">
              <xsl:apply-templates/>
	  </xsl:when>
	  <xsl:when test="@label">
	      <xsl:value-of select="@label"/>
	  </xsl:when>	
         </xsl:choose>     
         <xsl:value-of select="concat('(Mail ',substring-after($targetVar,'mailto:'),')')"/>
      </xsl:when>
      <xsl:otherwise>
      <a>
      <xsl:if test="@label">
        <xsl:attribute name="title"><xsl:value-of select="@label"/>
        </xsl:attribute>
      </xsl:if>              
      <xsl:call-template name="render-opthref">
          <xsl:with-param name="targetVar" select="$targetVar"/>  
      </xsl:call-template>           
      <xsl:if test="@src">
        <xsl:call-template name="gen_actionhrefimage"/>
      </xsl:if>     
      <xsl:choose>
          <xsl:when test="string-length(normalize-space($hasContent))>0">
              <xsl:apply-templates/>
	  </xsl:when>
	  <xsl:when test="@label">
	      <xsl:value-of select="@label"/>
	  </xsl:when>	
      </xsl:choose>     
      <xsl:if test="contains($targetVar,'mailto:')">
        <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>
      </xsl:if>
      </a>
    </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="render-attribute">
    <xsl:param name="node"/>
    <xsl:param name="name"/>
    <xsl:if test="string(normalize-space($node))">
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
    <xsl:call-template name="gen_titleattribute"/>
    <xsl:apply-templates select="(../SimpleBind|SimpleBind)[./SimpleMatch/SimpleEvent]"/>
    <xsl:call-template name="simpletimer"/>
    <xsl:apply-templates select="../SimpleHref[@type]"/>
    <xsl:call-template name="link_next"/>
    <xsl:call-template name="render-header"/>
  </xsl:template>
  <xsl:template name="render-formselect-attributes">
    <xsl:variable name="keyVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
    <xsl:attribute name="name"><xsl:value-of select="$keyVar"/></xsl:attribute>
    <xsl:call-template name="gen_titleattribute"/>
    <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
      <xsl:attribute name="multiple">true</xsl:attribute>
    </xsl:if>
    <xsl:call-template name="gen_iname_ivalue"/>
    <xsl:if test="count(descendant::SimpleFormOption[@selected='true'])>0">
      <xsl:attribute name="value">
        <xsl:for-each select="descendant::SimpleFormOption[@selected='true']">
          <xsl:if test="@selected='true'">
            <xsl:value-of select="@value"/>
          </xsl:if>
          <xsl:if test="position()!=last()">
            <xsl:text>;</xsl:text>
          </xsl:if>
        </xsl:for-each>
      </xsl:attribute>
    </xsl:if>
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
        <xsl:text>:escape)</xsl:text>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="render-head-element">
    <head>
      <xsl:choose>
        <xsl:when test="SimpleMeta">
          <xsl:apply-templates select="SimpleMeta"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:choose>
            <xsl:when test="./SimpleCache">
              <xsl:apply-templates select="SimpleCache"/>
            </xsl:when>
            <xsl:otherwise>
              <meta http-equiv="Cache-Control" content="max-age=10" forua="true"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:if test="@domain and @path">
        <access>
          <xsl:copy-of select="@domain"/>
          <xsl:copy-of select="@path"/>
        </access>
      </xsl:if>
    </head>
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
            <br/>
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-image-attributes">
    <xsl:for-each select="@*">
      <xsl:choose>
        <xsl:when test="name()='src'">
          <xsl:attribute name="src">
                <xsl:value-of select="."/>
          </xsl:attribute>
        </xsl:when>
        <xsl:when test="name()='icon'">
          <xsl:attribute name="localsrc">
            <xsl:value-of select="."/>
          </xsl:attribute>
        </xsl:when>
      </xsl:choose>
    </xsl:for-each>
    <xsl:copy-of select="@hspace"/>
    <xsl:copy-of select="@vspace"/>
    <xsl:copy-of select="@height"/>
    <xsl:copy-of select="@width"/>
    <xsl:call-template name="valign"/>
  </xsl:template>
  <xsl:template name="render-menuitemhref">
      <xsl:param name="targetVar"/>
      <xsl:choose>       
        <xsl:when test="contains($targetVar,'mailto:')">             
          <xsl:attribute name="href"/>
        </xsl:when>        
        <xsl:when test="not(@nop) and contains($targetVar,'PAckey')">               
          <xsl:attribute name="href">
                <xsl:value-of select="concat('#','hmenu')"/>
          </xsl:attribute> 
          <setvar name="pkey" value="{substring-after($targetVar,'PAckey=')}"/> 
        </xsl:when>
        <xsl:otherwise>   
          <xsl:attribute name="href">          
            <xsl:value-of select="$targetVar"/>            
          </xsl:attribute>                  
        </xsl:otherwise>            
      </xsl:choose>  
  </xsl:template>
  <xsl:template name="render-name-attribute-for-do">
    <xsl:choose>
      <xsl:when test="boolean(@name) or boolean(@id)">
        <xsl:choose>
          <xsl:when test="@name">
            <xsl:attribute name="name"><xsl:value-of select="concat(@name,generate-id(.))"/></xsl:attribute>
          </xsl:when>
          <xsl:when test="@id">
            <xsl:attribute name="name"><xsl:value-of select="concat(@id,generate-id(.))"/></xsl:attribute>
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
    <xsl:attribute name="id">
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($idVar))">
          <xsl:value-of select="$idVar"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:variable name="scName">
            <xsl:if test="position()=1 and parent::SimpleContainer">
              <xsl:apply-templates select="parent::SimpleContainer" mode="find_name"/>
            </xsl:if>
          </xsl:variable>
          <xsl:choose>
            <xsl:when test="boolean(normalize-space($scName))">
              <xsl:value-of select="$scName"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:variable name="firstChildElementId">
                <xsl:call-template name="gen_nextnameofformitemorformselect"/>
              </xsl:variable>
              <xsl:choose>
                <xsl:when test="boolean(normalize-space($firstChildElementId))">
                  <xsl:value-of select="$firstChildElementId"/>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:value-of select="generate-id(.)"/>
                </xsl:otherwise>
              </xsl:choose>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
  </xsl:template>
  <xsl:template name="render-opthref">
      <xsl:param name="targetVar"/>
      <xsl:choose>       
        <xsl:when test="contains($targetVar,'mailto:')">             
          <xsl:attribute name="href"/>
        </xsl:when>        
        <xsl:otherwise>   
          <xsl:attribute name="href">          
            <xsl:value-of select="$targetVar"/>            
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
         <xsl:value-of select="concat(substring-before($formtarget,'?'),'?PAsubmit','=','true')"/>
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
  <xsl:template name="render-selected-or-default-value">
    <xsl:choose>
      <xsl:when test="self::SimpleFormSelect">
        <xsl:for-each select="descendant::SimpleFormOption[@selected='true']">
          <xsl:value-of select="@value"/>
          <xsl:if test="position() != last()">
            <xsl:text>;</xsl:text>
          </xsl:if>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="@value">
        <xsl:value-of select="p2g:replace(string(@value),'$','$$')"/>
      </xsl:when>
      <xsl:when test="@default">
        <xsl:value-of select="p2g:replace(string(@default),'$','$$')"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  <xsl:template name="render-setvariables-card">
    <card>
      <xsl:call-template name="render-name-attribute-form"/>
      <onevent type="onenterforward"><go href="#form{generate-id()}">
                <xsl:for-each select="(SimpleFormItem|SimpleFormSelect)">
                 <xsl:if test="not(@type= 'hidden') and not(@displaymode='hidden')">
                  <setvar>
                  <xsl:variable name="idVarInside">
                    <xsl:call-template name="find_key"/>
                  </xsl:variable>
                      <xsl:choose>
                        <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
                          <xsl:attribute name="name">
                            <xsl:value-of select="$idVarInside"/>
                          </xsl:attribute>
                          <xsl:attribute name="value">
                            <xsl:call-template name="render-selected-or-default-value"/>
                          </xsl:attribute>
                        </xsl:when>
                        <xsl:otherwise>
                          <xsl:attribute name="name">
                            <xsl:value-of select="$idVarInside"/>
                          </xsl:attribute>
                          <xsl:attribute name="value">
                            <xsl:call-template name="value_or_default"/>
                          </xsl:attribute>
                        </xsl:otherwise>
                      </xsl:choose>
                  </setvar>
                 </xsl:if>
                </xsl:for-each>
                <xsl:for-each select="SimpleFormSelect[(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox')]">
                  <setvar>
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
                    <xsl:attribute name="name">
                      <xsl:value-of select="concat($idVarInside,'_display')"/>
                    </xsl:attribute>
                    <xsl:attribute name="value">
                      <xsl:for-each select="descendant::SimpleFormOption[@selected='true']">
                        <xsl:value-of select="."/>
                        <xsl:if test="position() != last()">
                          <xsl:text>;</xsl:text>
                        </xsl:if>
                      </xsl:for-each>
                    </xsl:attribute>
                  </setvar>
                </xsl:for-each>
      </go>
      </onevent>
        <onevent type="onenterbackward"><prev/></onevent>
    </card>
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
        <xsl:choose>
          <xsl:when test="boolean(@method) and @method='post'">
            <xsl:call-template name="render-post-target">
              <xsl:with-param name="formtarget" select="$formtarget"/>
            </xsl:call-template>
          </xsl:when>
          <xsl:otherwise>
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
                      <xsl:text>:escape)</xsl:text>
                    </xsl:otherwise>
                  </xsl:choose>
            </xsl:for-each>
            <xsl:if test="@name and @value">
            <xsl:text>&amp;</xsl:text>
            <xsl:value-of select="@name"/>
            <xsl:text>=</xsl:text>
            <xsl:value-of select="@value"/>
            </xsl:if>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:if test="boolean(@method) and @method='post'">
        <xsl:attribute name="method">
          <xsl:value-of select="'post'"/>
        </xsl:attribute>
        <xsl:call-template name="split">
          <xsl:with-param name="targetString" select="$formtarget"/>
        </xsl:call-template>
        <xsl:for-each select="./SimpleName">
          <postfield>
            <xsl:attribute name="name">
              <xsl:value-of select="@name"/>
            </xsl:attribute>
            <xsl:attribute name="value">
              <xsl:choose>
                <xsl:when test="string-length(normalize-space(.))>0">
                  <xsl:value-of select="."/>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:text>$</xsl:text>
                  <xsl:value-of select="@name"/>
                </xsl:otherwise>
              </xsl:choose>
            </xsl:attribute>
          </postfield>
        </xsl:for-each>
        <xsl:if test="@name and @value">
          <postfield name="{@name}" value="{@value}"/>
        </xsl:if>
      </xsl:if>
    </go>
  </xsl:template>
  <xsl:template name="render-template-element">
    <template>
      <xsl:if test="string-length(SimpleContainer/@redirect) > 0">
        <xsl:attribute name="onenterforward">
          <xsl:value-of select="SimpleContainer/@redirect"/>
        </xsl:attribute>
        <onevent type="onenterbackward"><prev/></onevent>
      </xsl:if>           
      <do type="prev" label="{$localBack}">
        <prev/>
      </do>
      <xsl:apply-templates select="SimpleHeader/SimpleHref|SimpleFooter/SimpleHref|SimpleHeader/SimpleAction|SimpleFooter/SimpleAction|Action|SimpleBind"/>    
    </template>       
  </xsl:template>
  <xsl:template name="render-title">
    <xsl:if test="@title and string(normalize-space(@title))">
      <p>
        <xsl:call-template name="render-align-mode-attributes"/>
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
          <xsl:when test="not(@type) and ancestor::SimpleMenu">options</xsl:when>
          <xsl:when test="not(@type)">accept</xsl:when>
          <xsl:otherwise><xsl:value-of select="@type"/></xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:attribute name="type">
        <xsl:value-of select="$typeVar"/>
      </xsl:attribute>
  </xsl:template>
  <xsl:template name="simpletimer">
    <xsl:variable name="elementId" select="generate-id()"/>
    <xsl:variable name="pos">
      <xsl:for-each select="(ancestor::SimpleResult/*|ancestor::SimpleResult/SimpleContainer/*)[self::SimpleMenu or self::SimpleText or self::SimpleForm or self::SimpleTable or self::SimpleImage or self::SimpleHelp or self::SimplePhone or self::SimpleEmail]|SimpleHref[not(@type)]">
        <xsl:if test="generate-id()=$elementId">
          <xsl:value-of select="position()"/>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="./SimpleTimer">
        <xsl:for-each select="./SimpleTimer[1]">
          <xsl:apply-templates select="."/>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="../SimpleTimer">
        <xsl:for-each select="../SimpleTimer[1]">
          <xsl:apply-templates select="."/>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="ancestor::SimpleResult/SimpleTimer and $pos=1">
        <xsl:for-each select="ancestor::SimpleResult/SimpleTimer[1]">
          <xsl:apply-templates select="."/>
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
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
      <xsl:when test="boolean(normalize-space(@wrapmode)) and starts-with(normalize-space(@wrapmode),'truncate')"/>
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
    <xsl:apply-templates select="SimpleForm|SimpleMenu|SimpleTable|SimpleText|SimpleEmail|SimpleHelp|SimpleHref[not(@type)]|SimpleImage|SimplePhone" mode="cards"/>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleEmail">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>
          <xsl:apply-templates select="." mode="textrecurse"/>
          <xsl:apply-templates select="Action|SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent)]"/>
          <xsl:call-template name="gen_simpleaction">
           <xsl:with-param name="conNode" select="."/>
          </xsl:call-template>
          <xsl:call-template name="gen_action"/>
        </card>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleForm[@layout='tabular']">
    <xsl:call-template name="SimpleForm"/>    
  </xsl:template>
  <xsl:template mode="cards" match="SimpleHelp">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>
          <xsl:apply-templates select="." mode="recurse"/>
          <xsl:call-template name="gen_actionlinks"/>
        </card>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleHref[not(@type)]">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>
          <xsl:apply-templates select="." mode="textrecurse"/>
          <xsl:apply-templates select="Action|SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent)]"/>
          <xsl:call-template name="gen_simpleaction">
           <xsl:with-param name="conNode" select="."/>
          </xsl:call-template>
          <xsl:call-template name="gen_action"/>
        </card>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleImage">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>
          <xsl:apply-templates select="." mode="textrecurse"/>
          <xsl:apply-templates select="Action|SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent)]"/>
          <xsl:call-template name="gen_simpleaction">
           <xsl:with-param name="conNode" select="."/>
          </xsl:call-template>
          <xsl:call-template name="gen_action"/>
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
          <p>
              <xsl:apply-templates select="dollar|SimpleTextItem|SimpleTitle|SimpleImage|SimpleValue|SimpleBreak|SimpleStrong|SimpleEm|SimpleHelp|(SimpleMenuItem|SimpleHref|SimpleMenu|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)[1]|text()" mode="menurecurse">
                  <xsl:with-param name="contextNode" select="."/>
              </xsl:apply-templates>              
          </p>       
          <xsl:call-template name="gen_actionlinks"/>   
          <xsl:apply-templates select="(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent) and not(descendant::SimpleMItem)]|Action|SimpleAction" mode="menurecurse">
              <xsl:with-param name="contextNode" select="."/>
          </xsl:apply-templates>         
          <xsl:call-template name="gen_action"/>
          <xsl:call-template name="gen_simpleaction">
           <xsl:with-param name="conNode" select="."/>
          </xsl:call-template>
        </card>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="cards" match="SimplePhone">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>
          <xsl:apply-templates select="." mode="textrecurse"/>
          <xsl:apply-templates select="Action|SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent)]"/>
          <xsl:call-template name="gen_simpleaction">
           <xsl:with-param name="conNode" select="."/>
          </xsl:call-template>
          <xsl:call-template name="gen_action"/>
        </card>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleTable">
    <xsl:choose>
      <xsl:when test="parent::SimpleText">
        <p>
          <xsl:variable name="ncol">
            <xsl:choose>
              <xsl:when test="count(SimpleTableHeader)>0">
                <xsl:value-of select="count(SimpleTableHeader/SimpleCol)"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="ceiling(count(.//SimpleRow/SimpleCol)div count(.//SimpleRow) )"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:variable>
          <xsl:apply-templates select="SimpleTitle|SimpleTextItem|text()|dollar"/>         
            <xsl:apply-templates select="*[not(self::SimpleTitle) and not(self::SimpleTextItem) and not(self::dollar)]"/>          
        </p>
      </xsl:when>
      <xsl:otherwise>
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>
          <xsl:call-template name="render-title"/>
          <xsl:apply-templates select="SimpleTitle|SimpleTextItem|dollar|SimpleAction|(SimpleBind|../SimpleBind)[not(./SimpleMatch/SimpleEvent)]|SimpleBreak|Action|(SimpleTableHeader|SimpleTableBody|SimpleRow)[1]|text()" mode="tablerecurse"/>
          <xsl:call-template name="gen_simpleaction">
               <xsl:with-param name="conNode" select="."/>
             </xsl:call-template>
          <xsl:call-template name="gen_action"/>
          <xsl:call-template name="gen_actionlinks"/>
        </card>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleText">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>
          <xsl:apply-templates select="." mode="recurse"/>
          <xsl:call-template name="gen_actionlinks"/>
        </card>
  </xsl:template>
  <xsl:template mode="cards" match="SimpleTextItem">
        <card>
          <xsl:call-template name="render-attributes-timer-next"/>
          <xsl:apply-templates select="." mode="textrecurse"/>
          <xsl:apply-templates select="Action|SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent)]"/>
          <xsl:call-template name="gen_simpleaction">
           <xsl:with-param name="conNode" select="."/>
          </xsl:call-template>
          <xsl:call-template name="gen_action"/>
        </card>
  </xsl:template>
  <xsl:template mode="cards" name="SimpleForm" match="SimpleForm">
    <xsl:variable name="formtarget">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    <card>
      <xsl:call-template name="render-name-attribute-form"/>           
      <xsl:call-template name="gen_cardattributes"/>               
      <xsl:apply-templates select="(../SimpleBind|SimpleBind)[./SimpleMatch/SimpleEvent]"/>
      <xsl:call-template name="simpletimer"/>                
      <xsl:apply-templates select="../SimpleHref[@type]"/>      
      <xsl:if test="(boolean(normalize-space($formtarget)) or count(SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0) and not(count(SimpleAction[not(@target) and not(@static_target)])>0)">
        <do type="accept" name="MyHome">
          <xsl:attribute name="label">
            <xsl:choose>
              <xsl:when test="boolean(@submit)">
                <xsl:value-of select="@submit"/>
              </xsl:when>
              <xsl:otherwise><xsl:value-of select="$localSubmit"/></xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
        <xsl:call-template name="render-formtarget-withvariables">
          <xsl:with-param name="formnode" select="."/>
          <xsl:with-param name="formtarget" select="$formtarget"/>
        </xsl:call-template>
        </do>
      </xsl:if>    
       <xsl:for-each select="SimpleFormItem|SimpleFormSelect">        
          <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>        
      </xsl:for-each>
        <xsl:call-template name="render-header"/>               
        <xsl:apply-templates select="Action|SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent)]|SimpleTitle|SimpleFormItem|SimpleFormSelect|text()|dollar|SimpleHref[not(@type)]|SimpleTextItem|SimpleTextField|SimpleValue|SimpleHelp" mode="formrecurse"/>
        <xsl:if test="(boolean(normalize-space($formtarget)) or count(SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0) and not(count(SimpleAction[not(@target) and not(@static_target)])>0)">
        <xsl:variable name="labelVar">
            <xsl:choose>
                <xsl:when test="boolean(@submit)">
                    <xsl:value-of select="@submit"/>
                </xsl:when>
                <xsl:otherwise><xsl:value-of select="$localSubmit"/></xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <p>
          <anchor title="{$labelVar}">         
        <xsl:call-template name="render-formtarget-withvariables">
          <xsl:with-param name="formnode" select="."/>
          <xsl:with-param name="formtarget" select="$formtarget"/>
        </xsl:call-template>
            <xsl:value-of select="$labelVar"/>
        </anchor>
        </p>
      </xsl:if>    
        <xsl:call-template name="gen_formactionlinks"/>
        <xsl:call-template name="gen_simpleaction">
          <xsl:with-param name="conNode" select="."/> 
        </xsl:call-template>
        <xsl:call-template name="gen_action"/>
    </card>
  </xsl:template>
  <xsl:template mode="find_name" match="*">
    <xsl:call-template name="find_name"/>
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
          <xsl:call-template name="render-align-mode-attributes"/>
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
          <xsl:call-template name="render-align-mode-attributes"/>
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
          <xsl:call-template name="render-align-mode-attributes"/>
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
          <xsl:call-template name="render-align-mode-attributes"/>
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
          <xsl:call-template name="render-align-mode-attributes"/>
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
          <xsl:call-template name="render-align-mode-attributes"/>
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
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="Action">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="SimpleAction">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="SimpleBind">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="SimpleHelp">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="SimpleHref[not(@type) and not(@layout)]">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="SimpleTitle">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="SimpleValue">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="dollar">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="formtabular" match="text()">
    <xsl:choose>
      <xsl:when test="self::SimpleTitle or self::SimpleTextItem">
        <xsl:apply-templates select="."/>
      </xsl:when>
      <xsl:when test="self::Action or self::SimpleAction or self::SimpleBind">
        <xsl:apply-templates select="."/>
      </xsl:when>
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
      <xsl:otherwise>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <xsl:apply-templates select="."/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="*">
  </xsl:template>
  <xsl:template mode="link_next" match="Email">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleContainer">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="*[self::SimpleText or                                        self::SimpleForm or                                        self::SimpleMenu or                                        self::SimpleTable or                                        self::SimpleHelp or                                        self::SimpleHref or                                        self::SimplePhone or                                        self::SimpleImage or                                        self::Email][1]" mode="link_next"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleForm">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="firstChildName">
          <xsl:call-template name="gen_nextnameofformitemorformselect"/>
        </xsl:variable>
        <xsl:choose>
          <xsl:when test="boolean(normalize-space($firstChildName))">
            <xsl:value-of select="$firstChildName"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="generate-id(.)"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleHelp">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleHref">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleImage">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleMenu">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimplePhone">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleTable">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleText">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="link_next" match="SimpleTextItem">
    <xsl:variable name="name">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($name))">
        <xsl:value-of select="$name"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="generate-id(.)"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="menu-mode" match="SimpleTextItem">
      <xsl:apply-templates/>
      <br/>
  </xsl:template>
  <xsl:template mode="menu-mode" match="SimpleTitle">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="text()|dollar|SimpleAudio|SimpleSpeech|SimpleTextItem|SimpleBreak|SimpleValue|SimpleImage|SimpleStrong|SimpleEm|em|strong|emphasis|SimpleSpan|SimpleUnderline"/>
      <br/>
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
	<xsl:choose>
	<xsl:when test="contains($targetVar,'mailto:')">
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>             
            <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>          
	</xsl:when>
	<xsl:otherwise>
        <anchor>
            <xsl:call-template name="gen_labelattribute"/>                   
            <go>            
               <xsl:call-template name="render-menuitemhref">
                  <xsl:with-param name="targetVar" select="$targetVar"/>  
               </xsl:call-template>              
           </go>               
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>                
        </anchor>
	</xsl:otherwise>
	</xsl:choose>
        <br/>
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
	<xsl:choose>
	<xsl:when test="contains($targetVar,'mailto:')">
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>             
            <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>          
	</xsl:when>
	<xsl:otherwise>
        <anchor>
            <xsl:call-template name="gen_labelattribute"/>                   
            <go>            
               <xsl:call-template name="render-menuitemhref">
                  <xsl:with-param name="targetVar" select="$targetVar"/>  
               </xsl:call-template>              
           </go>               
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>                
        </anchor>
	</xsl:otherwise>
	</xsl:choose>
        <br/>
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
	<xsl:choose>
	<xsl:when test="contains($targetVar,'mailto:')">
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>             
            <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>          
	</xsl:when>
	<xsl:otherwise>
        <anchor>
            <xsl:call-template name="gen_labelattribute"/>                   
            <go>            
               <xsl:call-template name="render-menuitemhref">
                  <xsl:with-param name="targetVar" select="$targetVar"/>  
               </xsl:call-template>              
           </go>               
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>                
        </anchor>
	</xsl:otherwise>
	</xsl:choose>
        <br/>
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
	<xsl:choose>
	<xsl:when test="contains($targetVar,'mailto:')">
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>             
            <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>          
	</xsl:when>
	<xsl:otherwise>
        <anchor>
            <xsl:call-template name="gen_labelattribute"/>                   
            <go>            
               <xsl:call-template name="render-menuitemhref">
                  <xsl:with-param name="targetVar" select="$targetVar"/>  
               </xsl:call-template>              
           </go>               
          <xsl:choose>
            <xsl:when test="./SimpleTextItem">
             <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]"/>        
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind) and not(self::SimpleMenuItem) and not(self::SimpleTitle) and not(self::SimpleMenu) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]"/>        
            </xsl:otherwise>
          </xsl:choose>                
        </anchor>
	</xsl:otherwise>
	</xsl:choose>
        <br/>
        <xsl:apply-templates select="." mode="menuitemrecurse"/>
        </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template mode="menurecurse" match="Action">
      <xsl:apply-templates select="."/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleAction">
      <xsl:apply-templates select="."/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleBind">
      <xsl:apply-templates select="."/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleBind/SimpleMatch/SimpleMItem">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
       <xsl:if test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">                  
         <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>                        
       </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleBreak">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
      <br/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleEm">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
      <br/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleHelp">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
      <br/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleHref">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
       <xsl:if test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">                  
         <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>                        
       </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleImage">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
      <br/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleMenu">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
       <xsl:if test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">                  
         <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>                        
       </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleMenuItem">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
       <xsl:if test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">                  
         <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>                        
       </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimplePhone">
    <xsl:param name="contextNode"/>
    <xsl:for-each select="$contextNode">
       <xsl:if test="count((SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone))>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">                  
         <xsl:apply-templates select="(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem)" mode="menuoption"/>                        
       </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleStrong">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
      <br/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleTextItem">
      <xsl:apply-templates select="." mode="menu-mode"/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleTitle">
      <xsl:apply-templates select="." mode="menu-mode"/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="SimpleValue">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
      <br/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="dollar">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
      <br/>
  </xsl:template>
  <xsl:template mode="menurecurse" match="text()">
    <xsl:variable name="tmpExists" select="."/>
    <xsl:if test="boolean(normalize-space($tmpExists)) and string-length(normalize-space($tmpExists))>0">
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
      <br/>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="recurse" match="SimpleHelp">
    <xsl:call-template name="render-title"/>
    <xsl:apply-templates select="Action|SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent)]|SimpleTitle|text()|dollar|SimpleTextItem|SimpleTable|SimpleBreak|SimpleImage|SimpleHref[not(@type)]|SimplePhone|SimpleAudio|SimpleSpeech|SimpleValue" mode="textrecurse"/>
    <xsl:call-template name="gen_simpleaction">
      <xsl:with-param name="conNode" select="."/>
    </xsl:call-template>
    <xsl:call-template name="gen_action"/>
  </xsl:template>
  <xsl:template mode="recurse" match="SimpleResult">
    <xsl:apply-templates select="SimpleTextItem|SimpleText|SimpleMenu|SimpleForm|SimpleTable|SimpleHelp|SimpleImage|SimpleHref|SimplePhone|SimpleEmail|SimpleContainer" mode="cards"/>
  </xsl:template>
  <xsl:template mode="recurse" match="SimpleText">
    <xsl:call-template name="render-title"/>
    <xsl:apply-templates select="Action|SimpleAction|(../SimpleBind|SimpleBind)[not(./SimpleMatch/SimpleEvent)]|SimpleTitle|text()|dollar|SimpleTextItem|SimpleTable|SimpleBreak|SimpleImage|SimpleHref[not(@type)]|SimplePhone|SimpleAudio|SimpleSpeech|SimpleValue" mode="textrecurse"/>
    <xsl:call-template name="gen_simpleaction">
      <xsl:with-param name="conNode" select="."/>
    </xsl:call-template>
    <xsl:call-template name="gen_action"/>
  </xsl:template>
  <xsl:template mode="render-action-anchor" match="SimpleAction">
    <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
      <xsl:variable name="targetVar">
        <xsl:call-template name="find_target"/>
      </xsl:variable>
       <xsl:variable name="labelVar">
          <xsl:choose>
            <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
           </xsl:call-template></xsl:when>
            <xsl:otherwise>OK</xsl:otherwise>
          </xsl:choose>
        </xsl:variable>       
       <xsl:choose>
      <xsl:when test="contains($targetVar,'mailto:')">            
         <xsl:value-of select="'Mail'"/><xsl:value-of select="substring-after($targetVar,'mailto:')"/>
      </xsl:when>
      <xsl:otherwise>                 
            <anchor title="{$labelVar}">                        
                <xsl:call-template name="gen_task_elements"/>                
		 <xsl:value-of select="$labelVar"/>
		  <xsl:if test="@src or @icon">
              <xsl:call-template name="gen_actionhrefimage"/>
            </xsl:if>
            </anchor>	    
       </xsl:otherwise>
       </xsl:choose>        
    </xsl:if>      
  </xsl:template>
  <xsl:template mode="render-action-anchor" match="SimpleBind">
    <xsl:if test="./SimpleMatch/SimpleKey">
       <xsl:for-each select="./SimpleMatch/SimpleKey"> 
           <xsl:variable name="labelVar">
	     <xsl:call-template name="process-text">
               <xsl:with-param name="textNode">
               <xsl:choose>
                 <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
                 <xsl:when test="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()">
                   <xsl:value-of select="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()"/>                   
                 </xsl:when>
                 <xsl:otherwise>
                   <xsl:value-of select="'OK'"/>                   
                 </xsl:otherwise>
               </xsl:choose> 
	       </xsl:with-param>
             </xsl:call-template>
           </xsl:variable>            
            <anchor>      
               <xsl:attribute name="title"><xsl:value-of select="$labelVar"/></xsl:attribute>  
               <xsl:for-each select="ancestor::SimpleBind">
                 <xsl:call-template name="gen_bindtask"/>
               </xsl:for-each>
                 <xsl:value-of select="$labelVar"/>
		 <xsl:if test="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/SimpleImage">
             <xsl:for-each select="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/SimpleImage[1]">
               <xsl:call-template name="gen_actionhrefimage"/>
             </xsl:for-each>
            </xsl:if>
            </anchor>	             
       </xsl:for-each>
    </xsl:if>     
    <xsl:if test="not(./SimpleMatch) and ./SimpleTask">      
       <xsl:variable name="labelVar">
             <xsl:call-template name="process-text">
               <xsl:with-param name="textNode">
             <xsl:choose>
                 <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
                 <xsl:when test="SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()">
                   <xsl:value-of select="SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()"/>                   
                 </xsl:when>
		 <xsl:when test="SimpleTask/SimpleSubmit/@value">
                   <xsl:value-of select="SimpleTask/SimpleSubmit/@value"/>                   
                 </xsl:when>
                 <xsl:otherwise>
                   <xsl:value-of select="'OK'"/>                   
                 </xsl:otherwise>
               </xsl:choose>
	        </xsl:with-param>
             </xsl:call-template>
           </xsl:variable>             
            <anchor>      
               <xsl:attribute name="title"><xsl:value-of select="$labelVar"/></xsl:attribute>  
               <xsl:for-each select="ancestor-or-self::SimpleBind">
                 <xsl:call-template name="gen_bindtask"/>
               </xsl:for-each>
                <xsl:value-of select="$labelVar"/>
		 <xsl:if test="SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/SimpleImage">
             <xsl:for-each select="SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/SimpleImage[1]">
               <xsl:call-template name="gen_actionhrefimage"/>
             </xsl:for-each>
           </xsl:if>
            </anchor>	    
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-action-anchor" match="SimpleForm/SimpleAction">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
       <xsl:variable name="formtargetVar">       
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
       <xsl:variable name="actiontargetVar">              
         <xsl:call-template name="find_target"/>
       </xsl:variable>
       <xsl:variable name="targetVar">
         <xsl:choose>
           <xsl:when test="string-length(normalize-space($actiontargetVar))>0">
             <xsl:value-of select="normalize-space($actiontargetVar)"/>
           </xsl:when>
           <xsl:otherwise><xsl:value-of select="normalize-space($formtargetVar)"/></xsl:otherwise>
         </xsl:choose>
       </xsl:variable>
       <xsl:variable name="name">      
             <xsl:if test="@name">
                 <xsl:value-of select="@name"/>             
             </xsl:if>           
     </xsl:variable>
     <xsl:variable name="value">      
              <xsl:choose>		      
		      <xsl:when test="@value">
	                <xsl:value-of select="@value"/>  
                      </xsl:when>
                      <xsl:when test="@label">
	                <xsl:value-of select="@label"/>             
		      </xsl:when>
	      </xsl:choose>            
     </xsl:variable>
     <xsl:variable name="isCached">
        <xsl:if test="boolean(string(normalize-space($name))) and boolean(string(normalize-space($value)))">
        <xsl:value-of select="p2g:reCacheURL($targetVar,$name,$value)"/>
	</xsl:if>
     </xsl:variable>     
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
           </xsl:call-template></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>     
       <xsl:choose>
          <xsl:when test="contains($targetVar,'mailto:')">      
           <xsl:value-of select="'Mail'"/><xsl:value-of select="substring-after($targetVar,'mailto:')"/>
         </xsl:when>
         <xsl:when test="contains($targetVar,'#') or contains($targetVar,'wtai://wp/mc;')">   
           <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">              
              <xsl:if test="not(contains($targetVar,'mailto:'))">                           
                 <anchor> <xsl:attribute name="title"><xsl:value-of select="$labelVar"/></xsl:attribute>                  
                   <xsl:call-template name="gen_task_elements"/>
                    <xsl:value-of select="$labelVar"/>
		    <xsl:if test="@src or @icon">
                  <xsl:call-template name="gen_actionhrefimage"/>
                  </xsl:if>
                 </anchor>		                  
               </xsl:if>
             </xsl:if>    
         </xsl:when>
         <xsl:otherwise>          
          <anchor><xsl:attribute name="title"><xsl:value-of select="$labelVar"/></xsl:attribute>           
            <go>
              <xsl:attribute name="href">
                <xsl:choose>
                  <xsl:when test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                    <xsl:call-template name="render-post-target">
                       <xsl:with-param name="formtarget" select="$targetVar"/>
                     </xsl:call-template>
                  </xsl:when>
                  <xsl:otherwise>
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
                    <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <xsl:value-of select="concat('&amp;',@name,'=',p2g:encode(string(@value)))"/>  
                    </xsl:if>                    
                    <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                      <xsl:text>&amp;PAMSelect=true</xsl:text>
                    </xsl:if>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:attribute>
              <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                 <xsl:attribute name="method">
                   <xsl:value-of select="'post'"/>
                 </xsl:attribute>
                 <xsl:call-template name="split">
                     <xsl:with-param name="targetString" select="$targetVar"/>
                   </xsl:call-template>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
                    <xsl:call-template name="render-postmethod-variables"/>
                  </xsl:for-each> 
                  <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <postfield name="{@name}" value="{@value}"/> 
                  </xsl:if>                  
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <postfield name="PAMSelect" value="true"/>
                  </xsl:if>
              </xsl:if>              
            </go>
            <xsl:value-of select="$labelVar"/>
	    <xsl:if test="@src or @icon">
              <xsl:call-template name="gen_actionhrefimage"/>
            </xsl:if>
          </anchor>	            
         </xsl:otherwise>
        </xsl:choose>	
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-action-anchor" match="SimpleFormSelect/SimpleAction">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
       <xsl:variable name="formtargetVar">       
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
       <xsl:variable name="actiontargetVar">              
         <xsl:call-template name="find_target"/>
       </xsl:variable>
       <xsl:variable name="targetVar">
         <xsl:choose>
           <xsl:when test="string-length(normalize-space($actiontargetVar))>0">
             <xsl:value-of select="normalize-space($actiontargetVar)"/>
           </xsl:when>
           <xsl:otherwise><xsl:value-of select="normalize-space($formtargetVar)"/></xsl:otherwise>
         </xsl:choose>
       </xsl:variable>
       <xsl:variable name="name">      
             <xsl:if test="@name">
                 <xsl:value-of select="@name"/>             
             </xsl:if>           
     </xsl:variable>
     <xsl:variable name="value">      
              <xsl:choose>		      
		      <xsl:when test="@value">
	                <xsl:value-of select="@value"/>  
                      </xsl:when>
                      <xsl:when test="@label">
	                <xsl:value-of select="@label"/>             
		      </xsl:when>
	      </xsl:choose>            
     </xsl:variable>
     <xsl:variable name="isCached">
        <xsl:if test="boolean(string(normalize-space($name))) and boolean(string(normalize-space($value)))">
        <xsl:value-of select="p2g:reCacheURL($targetVar,$name,$value)"/>
	</xsl:if>
     </xsl:variable>     
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
           </xsl:call-template></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>     
       <xsl:choose>
          <xsl:when test="contains($targetVar,'mailto:')">      
           <xsl:value-of select="'Mail'"/><xsl:value-of select="substring-after($targetVar,'mailto:')"/>
         </xsl:when>
         <xsl:when test="contains($targetVar,'#') or contains($targetVar,'wtai://wp/mc;')">   
           <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">              
              <xsl:if test="not(contains($targetVar,'mailto:'))">                           
                 <anchor> <xsl:attribute name="title"><xsl:value-of select="$labelVar"/></xsl:attribute>                  
                   <xsl:call-template name="gen_task_elements"/>
                    <xsl:value-of select="$labelVar"/>
		    <xsl:if test="@src or @icon">
                  <xsl:call-template name="gen_actionhrefimage"/>
                  </xsl:if>
                 </anchor>		                  
               </xsl:if>
             </xsl:if>    
         </xsl:when>
         <xsl:otherwise>          
          <anchor><xsl:attribute name="title"><xsl:value-of select="$labelVar"/></xsl:attribute>           
            <go>
              <xsl:attribute name="href">
                <xsl:choose>
                  <xsl:when test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                    <xsl:call-template name="render-post-target">
                       <xsl:with-param name="formtarget" select="$targetVar"/>
                     </xsl:call-template>
                  </xsl:when>
                  <xsl:otherwise>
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
                    <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <xsl:value-of select="concat('&amp;',@name,'=',p2g:encode(string(@value)))"/>  
                    </xsl:if>                    
                    <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                      <xsl:text>&amp;PAMSelect=true</xsl:text>
                    </xsl:if>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:attribute>
              <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                 <xsl:attribute name="method">
                   <xsl:value-of select="'post'"/>
                 </xsl:attribute>
                 <xsl:call-template name="split">
                     <xsl:with-param name="targetString" select="$targetVar"/>
                   </xsl:call-template>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
                    <xsl:call-template name="render-postmethod-variables"/>
                  </xsl:for-each> 
                  <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <postfield name="{@name}" value="{@value}"/> 
                  </xsl:if>                  
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <postfield name="PAMSelect" value="true"/>
                  </xsl:if>
              </xsl:if>              
            </go>
            <xsl:value-of select="$labelVar"/>
	    <xsl:if test="@src or @icon">
              <xsl:call-template name="gen_actionhrefimage"/>
            </xsl:if>
          </anchor>	            
         </xsl:otherwise>
        </xsl:choose>	
    </xsl:if>
  </xsl:template>
  <xsl:template mode="render-action-anchor" name="actionInFormHelper" match="SimpleFormItem/SimpleAction">
     <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">
       <xsl:variable name="formtargetVar">       
         <xsl:for-each select="ancestor::SimpleForm">
           <xsl:call-template name="find_target"/>
         </xsl:for-each>
       </xsl:variable>
       <xsl:variable name="actiontargetVar">              
         <xsl:call-template name="find_target"/>
       </xsl:variable>
       <xsl:variable name="targetVar">
         <xsl:choose>
           <xsl:when test="string-length(normalize-space($actiontargetVar))>0">
             <xsl:value-of select="normalize-space($actiontargetVar)"/>
           </xsl:when>
           <xsl:otherwise><xsl:value-of select="normalize-space($formtargetVar)"/></xsl:otherwise>
         </xsl:choose>
       </xsl:variable>
       <xsl:variable name="name">      
             <xsl:if test="@name">
                 <xsl:value-of select="@name"/>             
             </xsl:if>           
     </xsl:variable>
     <xsl:variable name="value">      
              <xsl:choose>		      
		      <xsl:when test="@value">
	                <xsl:value-of select="@value"/>  
                      </xsl:when>
                      <xsl:when test="@label">
	                <xsl:value-of select="@label"/>             
		      </xsl:when>
	      </xsl:choose>            
     </xsl:variable>
     <xsl:variable name="isCached">
        <xsl:if test="boolean(string(normalize-space($name))) and boolean(string(normalize-space($value)))">
        <xsl:value-of select="p2g:reCacheURL($targetVar,$name,$value)"/>
	</xsl:if>
     </xsl:variable>     
      <xsl:variable name="labelVar">
        <xsl:choose>
          <xsl:when test="@label"><xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="@label"/>
           </xsl:call-template></xsl:when>
          <xsl:otherwise>OK</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>     
       <xsl:choose>
          <xsl:when test="contains($targetVar,'mailto:')">      
           <xsl:value-of select="'Mail'"/><xsl:value-of select="substring-after($targetVar,'mailto:')"/>
         </xsl:when>
         <xsl:when test="contains($targetVar,'#') or contains($targetVar,'wtai://wp/mc;')">   
           <xsl:if test="not(@type='nospeech' or @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or  @type='error'  or @type='submit' or @type='cancel' or @type='exit')">              
              <xsl:if test="not(contains($targetVar,'mailto:'))">                           
                 <anchor> <xsl:attribute name="title"><xsl:value-of select="$labelVar"/></xsl:attribute>                  
                   <xsl:call-template name="gen_task_elements"/>
                    <xsl:value-of select="$labelVar"/>
		    <xsl:if test="@src or @icon">
                  <xsl:call-template name="gen_actionhrefimage"/>
                  </xsl:if>
                 </anchor>		                  
               </xsl:if>
             </xsl:if>    
         </xsl:when>
         <xsl:otherwise>          
          <anchor><xsl:attribute name="title"><xsl:value-of select="$labelVar"/></xsl:attribute>           
            <go>
              <xsl:attribute name="href">
                <xsl:choose>
                  <xsl:when test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                    <xsl:call-template name="render-post-target">
                       <xsl:with-param name="formtarget" select="$targetVar"/>
                     </xsl:call-template>
                  </xsl:when>
                  <xsl:otherwise>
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
                    <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <xsl:value-of select="concat('&amp;',@name,'=',p2g:encode(string(@value)))"/>  
                    </xsl:if>                    
                    <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                      <xsl:text>&amp;PAMSelect=true</xsl:text>
                    </xsl:if>
                  </xsl:otherwise>
                </xsl:choose>
              </xsl:attribute>
              <xsl:if test="boolean(ancestor::SimpleForm/@method) and ancestor::SimpleForm/@method='post'">
                 <xsl:attribute name="method">
                   <xsl:value-of select="'post'"/>
                 </xsl:attribute>
                 <xsl:call-template name="split">
                     <xsl:with-param name="targetString" select="$targetVar"/>
                   </xsl:call-template>
                  <xsl:for-each select="ancestor::SimpleForm/SimpleFormItem | ancestor::SimpleForm/SimpleFormSelect">
                    <xsl:variable name="idVarInside">
                      <xsl:call-template name="find_key"/>
                    </xsl:variable>
                    <xsl:call-template name="render-postmethod-variables"/>
                  </xsl:for-each> 
                  <xsl:if test="not(boolean(normalize-space($isCached))) and (@name and @value)">
                       <postfield name="{@name}" value="{@value}"/> 
                  </xsl:if>                  
                  <xsl:if test="count(ancestor::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
                    <postfield name="PAMSelect" value="true"/>
                  </xsl:if>
              </xsl:if>              
            </go>
            <xsl:value-of select="$labelVar"/>
	    <xsl:if test="@src or @icon">
              <xsl:call-template name="gen_actionhrefimage"/>
            </xsl:if>
          </anchor>	            
         </xsl:otherwise>
        </xsl:choose>	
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
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleRow">
    <xsl:for-each select="..">
      <xsl:if test="count(SimpleTableHeader|SimpleTableBody|SimpleRow)>0">
        <xsl:variable name="ncol">
          <xsl:choose>
            <xsl:when test="count(SimpleTableHeader)>0">
              <xsl:value-of select="count(SimpleTableHeader/SimpleCol)"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="ceiling(count(.//SimpleRow/SimpleCol)div count(.//SimpleRow) )"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:variable>
        <p>
         <xsl:call-template name="render-align-mode-attributes"/>         
          <xsl:apply-templates select="(SimpleTableBody|SimpleTableHeader|SimpleRow)"/>         
        </p>
     </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleTableBody">
    <xsl:for-each select="..">
      <xsl:if test="count(SimpleTableHeader|SimpleTableBody|SimpleRow)>0">
        <xsl:variable name="ncol">
          <xsl:choose>
            <xsl:when test="count(SimpleTableHeader)>0">
              <xsl:value-of select="count(SimpleTableHeader/SimpleCol)"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="ceiling(count(.//SimpleRow/SimpleCol)div count(.//SimpleRow) )"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:variable>
        <p>
         <xsl:call-template name="render-align-mode-attributes"/>         
          <xsl:apply-templates select="(SimpleTableBody|SimpleTableHeader|SimpleRow)"/>         
        </p>
     </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleTableHeader">
    <xsl:for-each select="..">
      <xsl:if test="count(SimpleTableHeader|SimpleTableBody|SimpleRow)>0">
        <xsl:variable name="ncol">
          <xsl:choose>
            <xsl:when test="count(SimpleTableHeader)>0">
              <xsl:value-of select="count(SimpleTableHeader/SimpleCol)"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="ceiling(count(.//SimpleRow/SimpleCol)div count(.//SimpleRow) )"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:variable>
        <p>
         <xsl:call-template name="render-align-mode-attributes"/>         
          <xsl:apply-templates select="(SimpleTableBody|SimpleTableHeader|SimpleRow)"/>         
        </p>
     </xsl:if>
    </xsl:for-each>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleTextItem">
      <xsl:apply-templates select="."/>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="SimpleTitle">
      <xsl:apply-templates select="."/>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="dollar">
    <p>
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
    </p>
  </xsl:template>
  <xsl:template mode="tablerecurse" match="text()">
    <xsl:variable name="tmpExists" select="normalize-space(.)"/>
    <xsl:if test="boolean($tmpExists) and string-length($tmpExists)>0">
    <p>
      <xsl:call-template name="render-align-mode-attributes"/>
      <xsl:apply-templates select="."/>
    </p>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="tabular" match="SimpleFormItem">
    <xsl:if test="not(@type= 'hidden') and not(@displaymode='hidden')">
      <card id="{generate-id()}">
        <xsl:call-template name="render-title"/>
        <xsl:apply-templates select="SimpleTitle|dollar|text()|SimpleBreak|SimpleHelp|SimpleValue|SimpleHref" mode="formrecurse"/>
        <p>
          <xsl:call-template name="render-align-mode-attributes"/>
          <input>
            <xsl:call-template name="gen_titleattribute"/>
            <xsl:call-template name="gen_value_or_default"/>
            <xsl:call-template name="gen_formitemattributes"/>
          </input>
        </p>
        <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
         <do type="accept" label="ok" name="return">
          <go href="#form{generate-id(parent::SimpleForm)}"/>
         </do>
      </card>
    </xsl:if>
  </xsl:template>
  <xsl:template mode="tabular" match="SimpleFormItem[@type='signature' or @type='Signature']" priority="2">
  </xsl:template>
  <xsl:template mode="tabular" match="SimpleFormSelect">
    <card id="{generate-id()}">
    <xsl:choose>
      <xsl:when test="boolean(parent::SimpleFormOption)">
          <xsl:apply-templates select="SimpleFormOption"/>
      </xsl:when>
      <xsl:when test="boolean(parent::SimpleFormSelect)">
          <optgroup>
              <xsl:call-template name="gen_titleattribute"/>
            <xsl:apply-templates select="SimpleFormOption"/>
          </optgroup>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="render-title"/>
        <xsl:apply-templates select="SimpleTitle|text()|dollar|SimpleTextItem|SimpleValue|SimpleImage|SimpleHref|SimpleValue|SimpleBreak|SimpleStrong|SimpleEm|SimpleHelp" mode="formrecurse"/>
        <p>
        <select>
          <xsl:call-template name="render-formselect-attributes"/>
          <xsl:apply-templates select="SimpleFormOption|SimpleFormSelect|SimpleOptGroup"/>
        </select>
        </p>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
      <do type="accept" label="ok" name="return">
         <go href="#form{generate-id(parent::SimpleForm)}"/>
      </do>
    </card>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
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
           <xsl:call-template name="render-align-mode-attributes"/>
           <xsl:call-template name="process-text">
             <xsl:with-param name="textNode" select="$textExist"/>
           </xsl:call-template>
          </p>
        </xsl:if>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise>
         <p>
            <xsl:call-template name="render-align-mode-attributes"/>
            <xsl:apply-templates select="."/>
         </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
</xsl:stylesheet>
