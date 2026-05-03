 <!-- $Header: mxml-hdml.xsl 120.0.12010000.2 2009/07/28 06:07:07 htank noship $-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:p2g="http://www.oracle.com/XSL/Transform/java/oracle.panama.core.xform.XSLJava" exclude-result-prefixes="p2g"> 
  

  <xsl:variable name="logicalDevice" select="//_LOGICAL_DEVICE"/>
  <xsl:variable name="localOk" select="p2g:getLocalizedMessage('stylesheet.ok')"/>
  <xsl:variable name="localBack" select="p2g:getLocalizedMessage('stylesheet.back')"/>
  <xsl:variable name="localImage" select="p2g:getLocalizedMessage('stylesheet.altimage')"/>
  <xsl:variable name="localEdit" select="p2g:getLocalizedMessage('stylesheet.edit')"/>
  <xsl:variable name="localexitmessage" select="p2g:getLocalizedMessage('stylesheet.exit')"/>
  <xsl:variable name="localNext" select="p2g:getLocalizedMessage('stylesheet.next')"/>
  <xsl:variable name="localNo" select="p2g:getLocalizedMessage('stylesheet.no')"/>
  <xsl:variable name="localPick" select="p2g:getLocalizedMessage('stylesheet.pick')"/>
  <xsl:variable name="localSelect" select="p2g:getLocalizedMessage('stylesheet.select')"/>
  <xsl:variable name="localselectconfirm" select="p2g:getLocalizedMessage('stylesheet.selectconfirm')"/>
  <xsl:variable name="localSend" select="p2g:getLocalizedMessage('stylesheet.send')"/>
  <xsl:variable name="localSubmit" select="p2g:getLocalizedMessage('stylesheet.submit')"/>
  <xsl:variable name="localYes" select="p2g:getLocalizedMessage('stylesheet.yes')"/>  
 
  
  
  
  
  
  <xsl:template name="find_name">
    <xsl:choose>
      <xsl:when test="@id">
        <xsl:value-of select="p2g:replace(string(@id), ' ', '_')"/>
      </xsl:when>
      <xsl:when test="@name">
        <xsl:value-of select="p2g:replace(string(@name), ' ', '_')"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="find_key">
    <xsl:choose>
      <xsl:when test="@name">
        <xsl:value-of select="p2g:replace(string(@name), ' ', '_')"/>
      </xsl:when>
      <xsl:when test="@id">
        <xsl:value-of select="p2g:replace(string(@id), ' ', '_')"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="find_target">   
      <xsl:choose>
        <xsl:when test="boolean(@static_target) and string-length(@static_target)>0">
          <xsl:value-of select="@static_target"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="@target"/>
        </xsl:otherwise>
      </xsl:choose>   
  </xsl:template>
    
  
  <xsl:template name="find_labelforitemoption">
    <xsl:choose>
      <xsl:when test="@label">
        <xsl:text> LABEL="</xsl:text>
        <xsl:value-of select="@label"/>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="find_labelforactionshref">
    <xsl:text> LABEL="</xsl:text>
    <xsl:choose>
      <xsl:when test="@label">
        <xsl:value-of select="@label"/>      
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$localOk"/>      
      </xsl:otherwise>
    </xsl:choose>
    <xsl:text>" </xsl:text>
  </xsl:template>
  
 
  
  <xsl:template name="halign">  
      <xsl:choose>
        <xsl:when test="boolean(@halign)">
          <xsl:if test="@halign!='left'">           
            <xsl:value-of select="concat('__LT__',@halign,'>')"/>           
          </xsl:if>
        </xsl:when>
        <xsl:when test="boolean(@align)">
          <xsl:if test="@align!='left'">
            <xsl:value-of select="concat('__LT__',@align,'>')"/>            
          </xsl:if>
        </xsl:when>
        <xsl:when test="boolean(../@halign)">
          <xsl:if test="../@halign!='left'">
            <xsl:value-of select="concat('__LT__',../@halign,'>')"/>                     
          </xsl:if>
        </xsl:when>
        <xsl:when test="boolean(../@align)">
          <xsl:if test="../@align!='left'">
            <xsl:value-of select="concat('__LT__',../@align,'>')"/>                   
          </xsl:if>
        </xsl:when>
      </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="wrapmode">
    <xsl:param name="node"/>
    <xsl:variable name="modeVar1" select="$node/@mode"/>
    <xsl:variable name="modeVar2" select="$node/../@mode"/>
    <xsl:variable name="modeVar3" select="$node/../../@mode"/>
    <xsl:variable name="wrapModeVar1" select="$node/@wrapmode"/>
    <xsl:variable name="wrapModeVar2" select="$node/../@wrapmode"/>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($modeVar1))">
        <xsl:choose>
          <xsl:when test="$modeVar1='wrap'">
            <xsl:text>__LT__WRAP></xsl:text>
          </xsl:when>
          <xsl:when test="$modeVar1='nowrap'">
            <xsl:text>__LT__LINE></xsl:text>
          </xsl:when>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="boolean(normalize-space($modeVar2))">
        <xsl:choose>
          <xsl:when test="$modeVar2='wrap'">
            <xsl:text>__LT__WRAP></xsl:text>
          </xsl:when>
          <xsl:when test="$modeVar2='nowrap'">
            <xsl:text>__LT__LINE></xsl:text>
          </xsl:when>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="boolean(normalize-space($wrapModeVar1))">
        <xsl:choose>
          <xsl:when test="$wrapModeVar1='wrap'">
            <xsl:text>__LT__WRAP></xsl:text>
          </xsl:when>
          <xsl:when test="$wrapModeVar1='nowrap'">
            <xsl:text>__LT__LINE></xsl:text>
          </xsl:when>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
        <xsl:if test="name()='SimpleMenuItem' or name()='SimpleFormOption'">
         <xsl:choose>
          <xsl:when test="$modeVar3='wrap'">
            <xsl:text>__LT__WRAP></xsl:text>
          </xsl:when>
          <xsl:when test="$modeVar3='nowrap'">
            <xsl:text>__LT__LINE></xsl:text>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text>__LT__LINE></xsl:text>
          </xsl:otherwise>
         </xsl:choose>
        </xsl:if>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="generate_simplehref_with_button">
    <xsl:for-each select="../SimpleHref[@type]">
      <xsl:text>__LT__ACTION TYPE=</xsl:text>
      <xsl:choose>
        <xsl:when test="@type='accept' or @type='ACCEPT' or @type='continue'">
          <xsl:text>ACCEPT</xsl:text>
        </xsl:when>
        <xsl:when test="@type='options1'">
          <xsl:text>SOFT1</xsl:text>
        </xsl:when>
        <xsl:otherwise>
          <xsl:text>SOFT1</xsl:text>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:call-template name="find_labelforactionshref"/>     
      <xsl:call-template name="render-task-dest"/>   
      <xsl:text>></xsl:text>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="render-task-dest">
    <xsl:choose>
      <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@static_target,'mailto:')">
          <xsl:text> TASK=GO DEST="mailto:</xsl:text>
          <xsl:value-of select="substring-after(@static_target,'mailto:')"/>
          <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="starts-with(@static_target,'callto:')">
        <xsl:text>TASK=CALL NUMBER="</xsl:text>       
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@static_target,'callto:')"/>
          </xsl:call-template>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="@static_target">
          <xsl:text> TASK=GO DEST="</xsl:text>
          <xsl:value-of select="@static_target"/>
          <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@target,'mailto:')">
        <xsl:text> TASK=GO DEST="mailto:</xsl:text>
        <xsl:value-of select="substring-after(@target,'mailto:')"/>
        <xsl:text>"</xsl:text>
      </xsl:when>
      <xsl:when test="@number">
        <xsl:text> TASK=CALL NUMBER="</xsl:text>        
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="@number"/>
          </xsl:call-template>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="@target">
        <xsl:choose>
          <xsl:when test="starts-with(@target,'callto:')">
            <xsl:text> TASK=CALL NUMBER="</xsl:text>            
            <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@target,'callto:')"/>
            </xsl:call-template>
            <xsl:text>" </xsl:text>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text> TASK=GO DEST="</xsl:text>
            <xsl:value-of select="@target"/>
            <xsl:text>" </xsl:text>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="gen_simpletimer">
    <xsl:variable name="elementId" select="generate-id()"/>
    <xsl:variable name="pos">
      <xsl:for-each select="(ancestor::SimpleResult/*|ancestor::SimpleResult/SimpleContainer/*)[self::SimpleMenu or self::SimpleText or self::SimpleForm or self::SimpleTable or self::SimpleImage or self::SimpleHelp or self::SimplePhone or self::SimpleEmail]|SimpleHref[@type]">
        <xsl:if test="generate-id()=$elementId">
          <xsl:value-of select="position()"/> 
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>

    <xsl:choose>
      <xsl:when test="./SimpleTimer">
        <xsl:for-each select="(./SimpleTimer)">
          <xsl:call-template name="simpletimer"/>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="../SimpleTimer">
        <xsl:for-each select="(../SimpleTimer)">
          <xsl:call-template name="simpletimer"/>
        </xsl:for-each>
      </xsl:when>
      <xsl:when test="ancestor::SimpleResult/SimpleTimer and $pos=1">
        <xsl:for-each select="(ancestor::SimpleResult/SimpleTimer)">
          <xsl:call-template name="simpletimer"/>
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  
  <xsl:template name="gen_nameattribute_form">
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:variable name="firstChildElementId">
      <xsl:for-each select="(SimpleFormItem|SimpleFormSelect|SimpleTextField|SimpleTextItem)[1]">
        <xsl:if test="position()=1">
          <xsl:call-template name="find_name"/>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>
    
    <xsl:attribute name="NAME">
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
  
  
  <xsl:template name="gen_nameattribute">   
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:attribute name="NAME">
      <xsl:choose>
        <xsl:when test="boolean(normalize-space($idVar))">
           <xsl:value-of select="$idVar"/>
        </xsl:when>
        <xsl:when test=" position()=1 and parent::SimpleContainer[@name or @id]">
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
   
  
  <xsl:template name="pretitlemode">
    <xsl:choose>
     <xsl:when test="boolean(./SimpleTitle/@wrapmode) and string-length(./SimpleTitle/@wrapmode)>0">
      <xsl:if test="./SimpleTitle/@wrapmode='nowrap'">
        <xsl:text>__LT__LINE></xsl:text>
      </xsl:if>
     </xsl:when>
     <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="posttitlemode">
    <xsl:choose>
     <xsl:when test="boolean(./SimpleTitle/@wrapmode) and string-length(./SimpleTitle/@wrapmode)>0">
      <xsl:if test="./SimpleTitle/@wrapmode='nowrap'">
        <xsl:text>__LT__WRAP></xsl:text>
      </xsl:if>
     </xsl:when>
     <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="link_next">       
    <xsl:variable name="elementId" select="generate-id(.)"/>      
    <xsl:variable name="pos">    
      <xsl:for-each select="../*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email]">
        <xsl:if test="$elementId=generate-id(.)">               
          <xsl:if test="position() != last()">notlast</xsl:if>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>   
    <xsl:if test="(not(ancestor::SimpleContainer) or ancestor::SimpleContainer[not(@autonext) or @autonext='true'] ) and $pos and string-length(normalize-space($pos))>0 and count(../*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email])>1">
      <xsl:variable name="nextCardName">
        <xsl:for-each select="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1]">
          <xsl:call-template name="find_name"/>
        </xsl:for-each>
      </xsl:variable>
    
      <xsl:variable name="nextCardFormName">
        <xsl:for-each select="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1][self::SimpleForm]">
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
                    <xsl:value-of select="generate-id(following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1])"/>
                  </xsl:otherwise>
                </xsl:choose>               
              </xsl:if>
            </xsl:if>
          </xsl:when>
          <xsl:when test="parent::SimpleResult">
            <xsl:if test="$pos and string-length(normalize-space($pos))>0">   
              <xsl:choose>
                <xsl:when test="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1][self::SimpleContainer]">
                  <xsl:choose>
                    <xsl:when test="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1]/*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email or self::SimpleTextItem][1][self::SimpleForm]">
                      <xsl:for-each select="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1]/*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1][self::SimpleForm]">
                        <xsl:variable name="firstChildElementId">
                          <xsl:for-each select="(SimpleFormItem|SimpleFormSelect|SimpleTextField|SimpleTextItem)[1]">
                            <xsl:if test="position()=1">
                              <xsl:call-template name="find_name"/>
                            </xsl:if>
                          </xsl:for-each>
                        </xsl:variable>
                        <xsl:choose>
                          <xsl:when test="parent::SimpleContainer[@id or @name]">
                            <xsl:for-each select="..">
                              <xsl:call-template name="find_name"/>
                            </xsl:for-each>
                          </xsl:when>
                          <xsl:when test="@id or @name">
                            <xsl:call-template name="find_name"/>
                          </xsl:when>
                          <xsl:when test="boolean(normalize-space($firstChildElementId))">
                            <xsl:call-template name="gen_nextnameofformitemorformselect"/>
                          </xsl:when>      
                          <xsl:otherwise>
                            <xsl:value-of select="generate-id(.)"/>
                          </xsl:otherwise>
                        </xsl:choose>
                      </xsl:for-each>
                    </xsl:when>
                    <xsl:otherwise>
                      <xsl:for-each select="following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1]/*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1]">
                        <xsl:choose>
                          <xsl:when test="@id or @name">
                           <xsl:call-template name="find_name"/>
                          </xsl:when>
                          <xsl:when test="parent::SimpleContainer[@id or @name]">
                            <xsl:for-each select="..">
                              <xsl:call-template name="find_name"/>
                            </xsl:for-each>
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
                      <xsl:value-of select="generate-id(following-sibling::*[self::SimpleContainer or self::SimpleText or self::SimpleMenu or self::SimpleForm or self::SimpleTable or self::SimpleHelp or self::SimpleHref or self::SimplePhone or self::SimpleImage or self::Email][1])"/>
                    </xsl:otherwise>
                  </xsl:choose>               
                </xsl:otherwise>
              </xsl:choose>                      
            </xsl:if>
          </xsl:when>                
        </xsl:choose>
      </xsl:variable>
      <xsl:variable name="nextTitleNode">
          <xsl:value-of select="following-sibling::*[self::SimpleContainer or                                                           self::SimpleText or                                                           self::SimpleMenu or                                                           self::SimpleForm or                                                           self::SimpleTable or                                                           self::SimpleHelp or                                                           self::SimpleHref or                                                           self::SimplePhone or                                                           self::SimpleImage or                                                           self::Email][1]/SimpleTitle[1]"/>
      </xsl:variable>
        
      <xsl:text>__LT__ACTION TYPE=</xsl:text>
      <xsl:choose>
        <xsl:when test="self::SimpleMenu">
          <xsl:text>SOFT1</xsl:text>
        </xsl:when>
        <xsl:otherwise><xsl:text>ACCEPT</xsl:text></xsl:otherwise>
      </xsl:choose>
      <xsl:text> TASK=GO LABEL="</xsl:text>
         <xsl:choose>
        <xsl:when test="ancestor::SimpleContainer[@nextlabel]">
          <xsl:value-of select="ancestor::SimpleContainer/@nextlabel"/>
        </xsl:when>
	 <xsl:when test="boolean(normalize-space($nextTitleNode))">
	          <xsl:value-of select="normalize-space($nextTitleNode)"/>
	      </xsl:when>
        <xsl:otherwise><xsl:value-of select="$localNext"/></xsl:otherwise>
      </xsl:choose>
      <xsl:text>" DEST="#</xsl:text>
      <xsl:value-of select="$nextTarget"/>
      <xsl:text>"></xsl:text>               
    </xsl:if>      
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
  
  
  <xsl:template name="insert_hyphen">
    <xsl:param name="N"/>
    <xsl:if test="$N>0">
      <xsl:text>-</xsl:text>
      <xsl:call-template name="insert_hyphen">
        <xsl:with-param name="N" select="$N - 1"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template> 
  
 
  
  
  <xsl:template match="/">
    <xsl:apply-templates select="//SimpleResult"/>
  </xsl:template>
  
  
  <xsl:template match="SimpleResult">
    <HDML>
      <xsl:attribute name="VERSION">
       <xsl:choose>
        <xsl:when test="@version">
            <xsl:value-of select="@version"/>
        </xsl:when>
        <xsl:otherwise><xsl:text>3.0</xsl:text></xsl:otherwise>
       </xsl:choose>
      </xsl:attribute>
      <xsl:call-template name="render-markable-meta-attributes"/>      
      <xsl:call-template name="render-public-ttl-attributes"/>           
      <xsl:apply-templates select="SimpleHeader/SimpleHref|SimpleFooter/SimpleHref|SimpleHeader/SimpleAction|SimpleFooter/SimpleAction"/>
      <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>
      <xsl:apply-templates select="SimpleText|SimpleMenu|SimpleForm|SimpleTable|SimpleHelp|SimpleImage|SimpleHref|SimplePhone|SimpleEmail|SimpleContainer"/>    
      <xsl:call-template name="gen_helper_cards"/>
    </HDML>
  </xsl:template>
  
  <xsl:template name="render-markable-meta-attributes">  
    <xsl:choose>
      <xsl:when test="@markable">
        <xsl:attribute name="MARKABLE">
          <xsl:value-of select="@markable"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:when test="./SimpleMeta[@name]">
        <xsl:for-each select="child::SimpleMeta[@name]">
          <xsl:if test="@name='vnd.up.markable'">
           <xsl:attribute name="MARKABLE">
             <xsl:choose>
               <xsl:when test="@content">
                 <xsl:value-of select="@content"/>
               </xsl:when>
               <xsl:otherwise>
                 <xsl:text>FALSE</xsl:text>
               </xsl:otherwise>
             </xsl:choose>
           </xsl:attribute>
          </xsl:if>
        </xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="MARKABLE">
          <xsl:text>TRUE</xsl:text>
        </xsl:attribute>
      </xsl:otherwise>
    </xsl:choose>  
  </xsl:template>
  
  <xsl:template name="render-public-ttl-attributes">  
    <xsl:attribute name="PUBLIC">
     <xsl:choose>
      <xsl:when test="@public">
        <xsl:value-of select="@public"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:text>TRUE</xsl:text>
      </xsl:otherwise>
     </xsl:choose>
    </xsl:attribute>
    <xsl:attribute name="TTL">
      <xsl:choose>
        <xsl:when test="child::SimpleCache[1]/@ttl">
          <xsl:value-of select="child::SimpleCache[1]/@ttl * 10"/>
        </xsl:when>
        <xsl:otherwise>10</xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
    <xsl:if test="@domain">
      <xsl:attribute name="ACCESSDOMAIN">
        <xsl:value-of select="@domain"/>
      </xsl:attribute>
    </xsl:if>
    <xsl:if test="@path">
      <xsl:attribute name="ACCESSPATH">
        <xsl:value-of select="@path"/>
      </xsl:attribute>
    </xsl:if>
  </xsl:template>
  
  
  
  <xsl:template match="SimpleContainer">
    <xsl:if test="(string-length(@redirect) > 0)">
      __LT__NODISPLAY> 
      __LT__ACTION TYPE=ACCEPT TASK=GO DEST="<xsl:value-of select="@redirect"/>">
      __LT__/NODISPLAY>
    </xsl:if>      
    <xsl:apply-templates select="SimpleForm|SimpleMenu|SimpleTable|SimpleText|SimpleEmail|SimpleHelp|SimpleHref[not(@type)]|SimpleImage|SimplePhone"/>     
  </xsl:template>
  
  
  <xsl:template name="gen_simpleaction">
    <xsl:param name="conNode"/>
    <xsl:apply-templates select="ancestor::SimpleResult/Action|ancestor::SimpleResult/SimpleAction|ancestor::SimpleResult/SimpleBind"/>
    <xsl:apply-templates select="../Action|../SimpleAction|../SimpleBind"/>
    <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>
  </xsl:template>
  
  
  <xsl:template name="gen_markable_bookmark">
    <xsl:if test="@markable">
      <xsl:attribute name="MARKABLE">
        <xsl:value-of select="@markable"/>
      </xsl:attribute>
    </xsl:if>
    <xsl:if test="@bookmark">
      <xsl:attribute name="BOOKMARK">
        <xsl:value-of select="@bookmark"/>
      </xsl:attribute>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template name="gen_idefault_ikey">
    <xsl:if test="@iname">
      <xsl:attribute name="IKEY">
        <xsl:value-of select="@iname"/>
      </xsl:attribute>
    </xsl:if>
    <xsl:if test="@idefault">
      <xsl:attribute name="IDEFAULT">
        <xsl:value-of select="@idefault"/>
      </xsl:attribute>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template match="SimpleText|SimpleHelp">   
    <xsl:choose>
      <xsl:when test="boolean(@nodisplay) and @nodisplay='true'">
        <NODISPLAY>
            <xsl:call-template name="gen_nameattribute"/>           
         <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
        </NODISPLAY>
      </xsl:when>
      <xsl:otherwise>         
        <DISPLAY>        
          <xsl:call-template name="render-attributes-timer-next"/>
           
          <xsl:call-template name="gen_headertitletextitem"/>           
          <xsl:call-template name="render-title"/>
          <xsl:apply-templates select="../SimpleTitle|SimpleTitle|SimpleTextItem|SimpleBreak|SimpleHelp|SimpleHref|SimpleImage|SimpleTable|SimplePhone|SimpleSpeech|SimpleAudio|SimpleValue|dollar|text()"/>
        </DISPLAY>
      </xsl:otherwise>
    </xsl:choose>         
  </xsl:template>
      
  <xsl:template name="render-title">
    <xsl:variable name="titleVar">
      <xsl:call-template name="findTitle_NeedTitle"/>
    </xsl:variable>
    <xsl:variable name="posttitlemode">
      <xsl:call-template name="posttitlemode"/>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($titleVar))">
      <xsl:call-template name="halign"/>
      <xsl:call-template name="pretitlemode"/>
      <xsl:copy-of select="$titleVar"/>
      <xsl:choose><xsl:when test="boolean(normalize-space($posttitlemode))"><xsl:value-of select="$posttitlemode"/></xsl:when>
       <xsl:when test="@mode or @wrapmode">
       </xsl:when>
       <xsl:otherwise>
       <xsl:text>__LT__BR></xsl:text>
       </xsl:otherwise>
      </xsl:choose>
    </xsl:if>
    <xsl:choose>
      <xsl:when test="@mode ='nowrap'">__LT__LINE></xsl:when>
      <xsl:when test="@mode ='wrap'">__LT__WRAP></xsl:when>
      <xsl:when test="@wrapmode ='nowrap'">__LT__LINE></xsl:when>
      <xsl:when test="@wrapmode ='wrap'">__LT__WRAP></xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
    
  <xsl:template name="render-attributes-timer-next">
    <xsl:call-template name="gen_titleattribute"/>
    <xsl:call-template name="gen_markable_bookmark"/>
    <xsl:call-template name="gen_nameattribute"/>      
    <xsl:call-template name="generate_simplehref_with_button"/>        
    <xsl:call-template name="link_next"/>       
    <xsl:call-template name="gen_simpleaction">
      <xsl:with-param name="conNode" select="."/>
    </xsl:call-template>
    <xsl:call-template name="gen_simpletimer"/>
  </xsl:template>
  
  
  <xsl:template match="SimpleForm[not(@layout='tabular')]/SimpleTextItem|SimpleForm[not(@layout='tabular')]/SimpleTextField">    
        <DISPLAY>
        <xsl:call-template name="gen_formelementname"/>      
        <xsl:call-template name="gen_titleattribute"/>
        <xsl:call-template name="gen_markable_bookmark"/>
       <xsl:if test="(../@target or ../@static_target or  ../SimpleFormSelect[@multiple='true' or @type='checkbox'] or position()!=last()) and not(count(SimpleAction[not(@target) and not(@static_target)])>0  and  position()=last())">
        <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO </xsl:text>     
        <xsl:text> LABEL="</xsl:text>
        <xsl:choose>
          <xsl:when test="position()=last()">
            <xsl:choose>
              <xsl:when test="boolean(../@submit)">
                <xsl:value-of select="../@submit"/>
                <xsl:text>" </xsl:text>
                <xsl:call-template name="gentargetforsimpleform"/>             
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="$localSubmit"/>
                <xsl:text>" </xsl:text>
                <xsl:call-template name="gentargetforsimpleform"/>      
              </xsl:otherwise>
            </xsl:choose>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$localNext"/>
            <xsl:text>" DEST="#</xsl:text>
            <xsl:value-of select="concat(generate-id(..),'input',position()+1)"/>
            <xsl:text>" ></xsl:text>
          </xsl:otherwise>
        </xsl:choose>       
       </xsl:if>
        <xsl:call-template name="generate_simplehref_with_button"/>
        <xsl:if test="position()=last()">
          <xsl:apply-templates select="../SimpleAction|../Action|../SimpleBind"/>
        </xsl:if>
        <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
        <xsl:call-template name="gen_simpletimer"/>
           
          <xsl:if test="position()=1">
          <xsl:call-template name="gen_headertitletextitem"/>           
          </xsl:if>
      <xsl:choose>
       <xsl:when test="self::SimpleTextItem">
          <xsl:call-template name="gen_FormTitle_initemandselect"/>
          <xsl:call-template name="wrapmode">
            <xsl:with-param name="node" select="."/>
          </xsl:call-template>
          <xsl:apply-templates select="SimpleHref|SimpleImage|SimpleSpeech|SimpleAudio|SimpleValue|dollar|text()|SimpleBreak|SimpleEm|SimpleStrong|SimpleSpan|SimpleUnderline"/>
       </xsl:when>
       <xsl:when test="self::SimpleTextField">
          <xsl:call-template name="gen_FormTitle_initemandselect"/>
          <xsl:apply-templates select="SimpleTitle"/>
          <xsl:apply-templates select="*[not(self::SimpleTitle)]|text()"/>
       </xsl:when>
      </xsl:choose>
        </DISPLAY>
  </xsl:template>
  
  <xsl:template name="gentargetforsimpleform">
    <xsl:for-each select="ancestor::SimpleForm[1]">
    <xsl:variable name="formTarget">
      <xsl:call-template name="find_target"/>
    </xsl:variable> 
    
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:call-template name="render-formtarget-withvariables">
      <xsl:with-param name="formnode" select="."/>
      <xsl:with-param name="idVar" select="$idVar"/>
      <xsl:with-param name="formTarget" select="$formTarget"/>
    </xsl:call-template>
    </xsl:for-each>
  </xsl:template>
  
  
  <xsl:template name="gen_formelementname">
    <xsl:variable name="formId" select="generate-id(..)"/>
    <xsl:variable name="posInContainer">             
      <xsl:for-each select="../../*[self::SimpleForm or self::SimpleTable or self::SimpleMenu or self::SimpleText or self::SimpleEmail or self::SimpleImage or self::SimplePhone or self::SimpleHelp or self::SimpleHref[not(@type)]]">
        <xsl:if test="$formId = generate-id(.)">
          <xsl:value-of select="position()"/>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="position()=1">
        <xsl:choose>
          <xsl:when test="$posInContainer = 1 and ancestor::SimpleContainer[@id or @name]">
          <xsl:for-each select="ancestor::SimpleContainer">
            <xsl:attribute name="NAME">
              <xsl:call-template name="find_name"/>
            </xsl:attribute>
          </xsl:for-each>
          </xsl:when>
          <xsl:when test="parent::SimpleForm[@id or @name]">
            <xsl:for-each select="parent::SimpleForm">
            <xsl:attribute name="NAME">
            <xsl:choose>
              <xsl:when test="@id"><xsl:value-of select="p2g:replace(string(@id), ' ', '_')"/></xsl:when>
              <xsl:when test="@name"><xsl:value-of select="p2g:replace(string(@name), ' ', '_')"/></xsl:when>
              <xsl:otherwise>ok</xsl:otherwise>
            </xsl:choose>
            </xsl:attribute>
            </xsl:for-each>
          </xsl:when>
	  <xsl:when test="@id or @name">
              <xsl:attribute name="NAME">
                 <xsl:choose>
                   <xsl:when test="@id"><xsl:value-of select="p2g:replace(string(@id), ' ', '_')"/></xsl:when>
                   <xsl:when test="@name"><xsl:value-of select="p2g:replace(string(@name), ' ', '_')"/></xsl:when>
                   <xsl:otherwise>ok</xsl:otherwise>
                 </xsl:choose>
              </xsl:attribute>
	  </xsl:when>
          <xsl:otherwise>
             <xsl:attribute name="NAME">
	         <xsl:value-of select="generate-id(..)"/>
             </xsl:attribute>
            
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
        <xsl:attribute name="NAME">
          <xsl:value-of select="concat(generate-id(..),'input', position())"/>
        </xsl:attribute>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
    
   
  <xsl:template name="gen_headertitletextitem">   
    <xsl:variable name="idOfContainer" select="generate-id(ancestor::SimpleContainer)"/>
    <xsl:variable name="posInContainer" select="position()"/>    
    <xsl:for-each select="ancestor::SimpleResult/SimpleContainer">
      <xsl:if test="position()=1 and  generate-id()=$idOfContainer and $posInContainer = 1 ">
        <xsl:for-each select="ancestor::SimpleResult/SimpleHeader/SimpleTitle|ancestor::SimpleResult/SimpleHeader/SimpleTextItem">
          <xsl:apply-templates select="."/>
           <xsl:if test="not(following-sibling::*) or  following-sibling::*[1][not(self::SimpleBreak)]">
            <xsl:text>__LT__BR></xsl:text>
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
    </xsl:for-each>    
  </xsl:template>
  
  
  <xsl:template name="gen_helper_cards">
    <xsl:call-template name="gen_simplerefreshclear_cards"/>
    <xsl:call-template name="gen_exitdisconnectcards"/>
    <xsl:call-template name="gen_cardsforswitchcase"/>
   <xsl:call-template name="gen_cardsforswitchdefault"/>
  </xsl:template>
  
  
  
  <xsl:template name="gen_simplerefreshclear_cards">
   <xsl:for-each select=".//SimpleRefresh">
   <NODISPLAY NAME="{generate-id()}">
   <xsl:text>__LT__ACTION CLEAR="TRUE" TASK="return" Type="ACCEPT"</xsl:text>
     <xsl:if test="count(./SimpleName) > 0"> 
       <xsl:text> vars=</xsl:text>
        <xsl:for-each select="SimpleName">
          <xsl:value-of select="@name"/>
          <xsl:text>=</xsl:text>
          <xsl:value-of select="normalize-space(.)"/>
          <xsl:if test="position() != last()">
            <xsl:text>__AMP__</xsl:text>
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
    <xsl:text>></xsl:text>
   </NODISPLAY>
   </xsl:for-each>
   <xsl:for-each select=".//SimpleClear">
   <NODISPLAY NAME="{generate-id()}">
   <xsl:text>__LT__ACTION TASK="return" Type="ACCEPT"</xsl:text>
      <xsl:if test="count(./SimpleName) > 0">
        <xsl:text> vars=</xsl:text>
        <xsl:for-each select="SimpleName">
          <xsl:value-of select="@name"/>
          <xsl:text>=</xsl:text>
          <xsl:value-of select="normalize-space(.)"/>
          <xsl:if test="position() != last()">
            <xsl:text>__AMP__</xsl:text>
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
    <xsl:text>></xsl:text>
   </NODISPLAY>
   </xsl:for-each>
  </xsl:template>
  
  
  
  <xsl:template match="SimpleTextItem">
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="@title">
        <xsl:value-of select="@title"/>
        <xsl:text>:</xsl:text>
      </xsl:when>
      <xsl:when test="boolean(normalize-space($idVar))">
        <xsl:value-of select="$idVar"/>
        <xsl:text>:</xsl:text>
      </xsl:when>
    </xsl:choose>        
    <xsl:choose>
      <xsl:when test="parent::SimpleTitle or parent::SimpleTextItem">
        <xsl:value-of select="."/>
      </xsl:when>
      <xsl:when test="parent::SimpleDisplay">
        <xsl:apply-templates/>
      </xsl:when>
      <xsl:when test="parent::SimpleMenuItem">
      </xsl:when>
      <xsl:otherwise>
        <xsl:choose>
          <xsl:when test="@wrapmode='nowrap'">
            __LT__LINE>
          </xsl:when>
          <xsl:when test="@wrapmode='wrap'">
            __LT__WRAP>
          </xsl:when>
          <xsl:when test="@mode='nowrap'">
            __LT__LINE>
          </xsl:when>
          <xsl:when test="@mode='wrap'">
            __LT__WRAP>
          </xsl:when>
          <xsl:otherwise>
          </xsl:otherwise>
        </xsl:choose>
        
        <xsl:call-template name="halign">
         <xsl:with-param name="node" select="."/>
        </xsl:call-template>         
        <xsl:choose>
          <xsl:when test="boolean(@softbreak) and @softbreak='true'">
            <xsl:value-of select="p2g:handleSoftBreak(text(), //_ScreenColumns,'__LT__BR>',0)"/> 
          </xsl:when>
          <xsl:otherwise><xsl:apply-templates/></xsl:otherwise>
        </xsl:choose>
        <xsl:if test="not(count(following-sibling::*) = 0)">
          <xsl:if test="not(parent::SimpleMenu) and not(parent::SimpleForm[@layout='tabular']) and not(ancestor::SimpleMenuItem) and not(ancestor::SimpleFormOption) and not(ancestor::SimpleDisplay) and not(following::*[1][self::SimpleBreak])">
          <xsl:text> __LT__BR></xsl:text>
          </xsl:if>
        </xsl:if>        
      </xsl:otherwise>
    </xsl:choose>    
  </xsl:template>
  
  
  <xsl:template match="SimpleForm">    
    <xsl:variable name="formTarget">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    <xsl:apply-templates select="(SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden') and not(@type='signature')] | SimpleFormSelect | SimpleTextItem|SimpleTextField)"/>      
    
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
   <xsl:if test="(boolean(normalize-space($formTarget)) or SimpleFormSelect[@multiple='true' or @type='checkbox']) and not(count(SimpleAction[not(@target) and not(@static_target)])>0)">
    <NODISPLAY>
      <xsl:attribute name="NAME">
        <xsl:value-of select="concat(generate-id(),'input', count((SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden') and not(@type='signature')]| SimpleFormSelect|SimpleTextItem|SimpleTextField)) + 1)"/>
      </xsl:attribute>
      <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO LABEL="</xsl:text>      
        <xsl:value-of select="$localSend"/><xsl:text>" </xsl:text>
       <xsl:call-template name="render-formtarget-withvariables">
         <xsl:with-param name="formnode" select="."/>         
         <xsl:with-param name="formTarget" select="$formTarget"/>
         <xsl:with-param name="idVar" select="$idVar"/>
       </xsl:call-template>
    </NODISPLAY>
   </xsl:if>
  </xsl:template>
  
  <xsl:template name="render-formtarget-withvariables">
    <xsl:param name="formnode"/>
    <xsl:param name="formTarget"/>
    <xsl:for-each select="$formnode">
       <xsl:call-template name="get_formtargetwithvariables"/>
    </xsl:for-each>
  </xsl:template>
     
    
  <xsl:template name="val_or_default">
    <xsl:choose>
      <xsl:when test="boolean(@value)">
          <xsl:value-of select="p2g:replace(string(@value),'$','__AMP_EXPLICIT__dol;')"/>
      </xsl:when>
      <xsl:when test="boolean(@default)">
          <xsl:value-of select="p2g:replace(string(@default),'$','__AMP_EXPLICIT__dol;')"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="value_or_default">
    <xsl:choose>
      <xsl:when test="boolean(@value)">
           <xsl:attribute name="DEFAULT">
             <xsl:value-of select="p2g:replace(string(@value),'$','__AMP_EXPLICIT__dol;')"/>
           </xsl:attribute>
      </xsl:when>
      <xsl:when test="boolean(@default)">
           <xsl:attribute name="DEFAULT">
             <xsl:value-of select="p2g:replace(string(@default),'$','__AMP_EXPLICIT__dol;')"/>
           </xsl:attribute>
      </xsl:when>
      <xsl:when test="count(descendant::SimpleFormOption[@selected='true'])>0">
        <xsl:attribute name="DEFAULT">
           <xsl:for-each select="descendant::SimpleFormOption[@selected='true'][1]">
              <xsl:if test="@selected='true'">
                 <xsl:value-of select="@value"/>
              </xsl:if>             
           </xsl:for-each>
        </xsl:attribute>
      </xsl:when>                           
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template match="SimpleFormItem" mode="tabular">    
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:variable name="keyVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>       
    <xsl:if test="not(@type='hidden') and not(@displaymode='hidden')">
      <ENTRY> 
        <xsl:if test="boolean(normalize-space($keyVar))"> 
          <xsl:attribute name="KEY">
            <xsl:value-of select="$keyVar"/>
          </xsl:attribute>
        </xsl:if>
        <xsl:call-template name="gen_markable_bookmark"/>
                <xsl:attribute name="NAME">
       
                  <xsl:value-of select="generate-id()"/>
                </xsl:attribute>
        <xsl:call-template name="gen_formitemattributes"/>
        <xsl:variable name="simpleformid" select="generate-id(parent::SimpleForm)"/>
        <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO DEST="#</xsl:text>
        <xsl:value-of select="$simpleformid"/>
        <xsl:text>main" LABEL="</xsl:text>
          <xsl:value-of select="$localOk"/>
        <xsl:text>"></xsl:text>
        <xsl:call-template name="generate_simplehref_with_button"/>
        <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
        <xsl:call-template name="gen_simpletimer"/>
           
        <xsl:call-template name="gen_headertitletextitem"/>           
        <xsl:call-template name="render-title-formitem"/>
        <xsl:call-template name="wrapmode">
          <xsl:with-param name="node" select="."/>
        </xsl:call-template>
       <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::Action) and not(self::SimpleBind) and not(self::SimpleGrammar) and not(self::SimpleDTMF)]|dollar|text()"/>
      <xsl:text> </xsl:text>
      </ENTRY>
    </xsl:if>
  </xsl:template>

  <xsl:template mode="tabular" match="SimpleFormItem[@type='signature' or @type='Signature']" priority="2"/>
  
  <xsl:template name="render-title-formitem">
    <xsl:variable name="titleVar">
      <xsl:call-template name="findTitle_FormFieldsTitle"/>
    </xsl:variable>
    <xsl:variable name="posttitlemode">
      <xsl:call-template name="posttitlemode"/>
    </xsl:variable>
    <xsl:if test="boolean(normalize-space($titleVar))">
      <xsl:call-template name="pretitlemode"/>
      <xsl:copy-of select="$titleVar"/>
        <xsl:choose><xsl:when test="boolean(normalize-space($posttitlemode))"><xsl:value-of select="$posttitlemode"/></xsl:when>
          <xsl:when test="@mode or @wrapmode or ../@mode or ../@wrapmode">
          </xsl:when>
          <xsl:otherwise>
            <xsl:if test="normalize-space(child::text()) or child::dollar or child::SimpleHelp">
              <xsl:text>__LT__BR></xsl:text>
            </xsl:if>
          </xsl:otherwise>
        </xsl:choose>
    </xsl:if>    
  </xsl:template>
  
  <xsl:template name="render-title-formselect">
    <xsl:param name="node" select="'none'"/>
    <xsl:variable name="titleVar">
      <xsl:call-template name="findTitle_FormFieldsTitle"/>
    </xsl:variable>   
    <xsl:if test="boolean(normalize-space($titleVar))">
      <xsl:if test="boolean(normalize-space($node)) and $node='SimpleMenu'">      
        <xsl:call-template name="pretitlemode"/>
      </xsl:if>
        <xsl:copy-of select="$titleVar"/>
    </xsl:if>
  </xsl:template>
    
  
  <xsl:template name="gen_formitemattributes">
        <xsl:choose>
          <xsl:when test="@format='numeric'">
            <xsl:attribute name="FORMAT">*N</xsl:attribute>
          </xsl:when>
          <xsl:when test="boolean(@format)">
            <xsl:attribute name="FORMAT">
              <xsl:value-of select="@format"/>
            </xsl:attribute>
          </xsl:when>
        </xsl:choose>
        <xsl:call-template name="value_or_default"/>
        <xsl:call-template name="gen_titleattribute"/>
        <xsl:if test="boolean(@fill)">
          <xsl:attribute name="FILL">
            <xsl:value-of select="@fill"/>
          </xsl:attribute>
        </xsl:if>
        <xsl:if test="@type='password' or @displaymode='noecho'">
          <xsl:attribute name="NOECHO">TRUE</xsl:attribute>
        </xsl:if>
        <xsl:choose>
          <xsl:when test="@emptyok='TRUE' or @emptyok='true'">
            <xsl:attribute name="EMPTYOK">TRUE</xsl:attribute>
          </xsl:when>
          <xsl:when test="@mandatory='NO' or @mandatory='no'">
            <xsl:attribute name="EMPTYOK">TRUE</xsl:attribute>
          </xsl:when>
          <xsl:when test="@mandatory='yes' or @mandatory='YES'">
            <xsl:attribute name="EMPTYOK">FALSE</xsl:attribute>
          </xsl:when>
          <xsl:otherwise/>
        </xsl:choose>
  </xsl:template>
  
  
  <xsl:template match="SimpleFormItem">     
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:variable name="keyVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>   
    <xsl:if test="not(@type='hidden') and not(@displaymode='hidden')">
      <ENTRY> 
        <xsl:if test="boolean(normalize-space($keyVar))"> 
          <xsl:attribute name="KEY">
            <xsl:value-of select="$keyVar"/>
          </xsl:attribute>
        </xsl:if>
        <xsl:call-template name="gen_markable_bookmark"/>
        <xsl:call-template name="gen_formelementname"/>         
        <xsl:call-template name="gen_formitemattributes"/>
       <xsl:if test="(../@target or ../@static_target or  ../SimpleFormSelect[@multiple='true' or @type='checkbox'] or position()!=last()) and not(count(../SimpleAction[not(@target) and not(@static_target)])>0  and  position()=last())">
       <xsl:text>__LT__ACTION TYPE="ACCEPT" TASK="GO" </xsl:text>     
      <xsl:text> LABEL="</xsl:text>
      <xsl:choose>
        <xsl:when test="position()=last()">
          <xsl:choose>
            <xsl:when test="boolean(../@submit)">
              <xsl:value-of select="../@submit"/>
               <xsl:text>" </xsl:text>
               <xsl:call-template name="gentargetforsimpleform"/>             
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="$localSubmit"/>     
              <xsl:text>" </xsl:text>        
              <xsl:call-template name="gentargetforsimpleform"/>      
            </xsl:otherwise>
          </xsl:choose>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$localNext"/>
          <xsl:text>" DEST="#</xsl:text>
          <xsl:value-of select="concat(generate-id(..),'input',position()+1)"/>
          <xsl:text>" ></xsl:text>
        </xsl:otherwise>
      </xsl:choose>
        </xsl:if>
        <xsl:call-template name="generate_simplehref_with_button"/>
        <xsl:if test="position()=last()">
          <xsl:apply-templates select="../SimpleAction|../Action|../SimpleBind"/>
        </xsl:if>
        <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
        <xsl:call-template name="gen_simpletimer"/>
           
        <xsl:if test="position()=1">
          <xsl:call-template name="gen_headertitletextitem"/>           
        </xsl:if>
        <xsl:call-template name="gen_FormTitle_initemandselect"/>
        <xsl:call-template name="render-title-formitem"/>
        <xsl:call-template name="wrapmode">
          <xsl:with-param name="node" select="."/>
        </xsl:call-template>
     
       <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::Action) and  not(self::SimpleBind) and not(self::SimpleGrammar) and not(self::SimpleDTMF)]|dollar|text()"/>
      <xsl:text> </xsl:text>
      </ENTRY>
    </xsl:if>
  </xsl:template>

  <xsl:template match="SimpleFormItem[@type='signature' or @type='Signature']" priority="2"/>
  
  
  <xsl:template name="gen_tabularformitemformselect">
    <xsl:variable name="currentId" select="generate-id()"/>
    <xsl:variable name="pos_offormelement">
      <xsl:for-each select="../SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden') and not(@type='signature')]|../SimpleFormSelect">
          <xsl:if test="generate-id()=$currentId">
            <xsl:value-of select="position()"/>
          </xsl:if>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="idVar">
    <xsl:call-template name="find_key"/>
    </xsl:variable>
    <xsl:if test="not(@type='hidden') and not(@displaymode='hidden') and not(@type='signature') and not(@type='Signature')">
    <xsl:text>__LT__CE TASK="GO"</xsl:text>
     <xsl:choose>
       <xsl:when test="self::SimpleHref or self::SimpleTextItem">
        <xsl:text> DEST="</xsl:text><xsl:call-template name="find_target"/>
        <xsl:text disable-output-escaping="yes">"></xsl:text> 
        <xsl:apply-templates/>
       </xsl:when>
       <xsl:when test="self::SimpleTextField">
        <xsl:text> DEST="</xsl:text><xsl:call-template name="find_target"/>
        <xsl:text disable-output-escaping="yes">"></xsl:text> 
        <xsl:value-of select="."/>
       </xsl:when>
       <xsl:otherwise>
     <xsl:text> LABEL="</xsl:text>
     <xsl:choose><xsl:when test="self::SimpleFormItem">
        <xsl:value-of select="$localEdit"/>
       </xsl:when> 
                 <xsl:when test="self::SimpleFormSelect">
        <xsl:value-of select="$localSelect"/>
       </xsl:when> 
                 <xsl:otherwise><xsl:text>Ok</xsl:text></xsl:otherwise>
     </xsl:choose> 
    <xsl:text>" DEST="#</xsl:text><xsl:value-of select="generate-id()"/>
    <xsl:text>">[</xsl:text>
    <xsl:choose>
      <xsl:when test="self::SimpleFormSelect and ((boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') )">
        <xsl:value-of select="concat('$','_mselect',$idVar)"/>
      </xsl:when>
      <xsl:when test="self::SimpleFormItem and (@type='password' or @displaymode='noecho')">
        <xsl:value-of select="'*****'"/>
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="concat('$',$idVar)"/></xsl:otherwise>
    </xsl:choose>
    <xsl:text>]</xsl:text>
    <xsl:apply-templates select="./SimpleTextItem/text()|text()|./SimpleTitle"/>
       </xsl:otherwise>
     </xsl:choose>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template match="SimpleForm[@layout='tabular']">   
    <xsl:variable name="formid" select="generate-id()"/>
    <NODISPLAY>
      <xsl:call-template name="gen_nameattribute_form"/>       
      <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO DEST="#</xsl:text>      
        <xsl:value-of select="concat($formid,'main')"/>
      <xsl:text>" VARS=</xsl:text>
            <xsl:for-each select="(SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect)">
              <xsl:variable name="idVarInside">
                <xsl:call-template name="find_key"/>
              </xsl:variable>
              <xsl:if test="not(@type='hidden') and not(@displaymode='hidden')">
              <xsl:if test="position() != 1">
                <xsl:text>__AMP__</xsl:text>
              </xsl:if>
              <xsl:choose>              
                <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
                  <xsl:value-of select="concat('_mselect',$idVarInside)"/>
                  <xsl:text>=</xsl:text> 
                  <xsl:variable name="val_or_default">
                     <xsl:call-template name="val_or_default"/>
                  </xsl:variable>
                  <xsl:value-of select="p2g:encode($val_or_default)"/>
                  
                </xsl:when>
                <xsl:otherwise>
                  <xsl:value-of select="$idVarInside"/>
                  <xsl:text>=</xsl:text>
                  <xsl:variable name="val_or_default">
                     <xsl:call-template name="val_or_default"/>
                  </xsl:variable>
                  <xsl:value-of select="p2g:encode($val_or_default)"/>
                  
                </xsl:otherwise>
              </xsl:choose>
              </xsl:if>
            </xsl:for-each>
      <xsl:text>></xsl:text>
    </NODISPLAY>
    <xsl:variable name="formTarget">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    
    <CHOICE NAME="{generate-id()}main">
          
          
          <xsl:call-template name="gen_simpleaction">
            <xsl:with-param name="conNode" select="."/>
          </xsl:call-template>
    
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
       <xsl:if test="(@target or @static_target or  ../SimpleFormSelect[@multiple='true' or @type='checkbox' ]) and not(count(SimpleAction[not(@target) and not(@static_target)])>0 )">
      <xsl:text>__LT__ACTION TYPE=SOFT1 TASK=GO LABEL="</xsl:text> 
      <xsl:choose>
        <xsl:when test="@submit">
          <xsl:value-of select="@submit"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$localSubmit"/>
        </xsl:otherwise>
      </xsl:choose>
    <xsl:text>" </xsl:text>
    <xsl:call-template name="render-formtarget-withvariables">
      <xsl:with-param name="formnode" select="."/>         
      <xsl:with-param name="formTarget" select="$formTarget"/>
      <xsl:with-param name="idVar" select="$idVar"/>
    </xsl:call-template>
   </xsl:if>
           
        <xsl:call-template name="gen_headertitletextitem"/>           
        <xsl:call-template name="findTitle_NeedTitle"/>
        <xsl:apply-templates select="SimpleTitle|SimpleTextItem|SimpleBreak|SimpleHelp|SimpleHref"/>
        <xsl:for-each select="(SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleTextField)">
          <xsl:choose><xsl:when test="self::SimpleFormItem or self::SimpleFormSelect">
                        <xsl:call-template name="gen_tabularformitemformselect"/>
                      </xsl:when>
                      <xsl:when test="self::SimpleHref and @layout='tabular'">
                        <xsl:call-template name="gen_tabularformitemformselect"/>
                      </xsl:when>
                      <xsl:when test="self::SimpleTextItem or self::SimpleTextField">
                        <xsl:call-template name="gen_tabularformitemformselect"/>
                      </xsl:when>
                      <xsl:otherwise><xsl:apply-templates select="."/></xsl:otherwise>
          </xsl:choose>
        </xsl:for-each>
    </CHOICE>
    <xsl:apply-templates select="(SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect)" mode="tabular"/>     
  </xsl:template>       
        
  
  <xsl:template match="SimpleFormSelect" mode="tabular">   
    <xsl:choose>
      <xsl:when test="boolean(parent::SimpleFormOption)">
      </xsl:when>
      <xsl:when test="boolean(parent::SimpleFormSelect)">
      </xsl:when>
      <xsl:otherwise>
  
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:variable name="keyVar">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
  
    
    
    <xsl:variable name="uniqueName" select="concat(generate-id(.), '_', $keyVar)"/>
  
    
    <xsl:variable name="elementName" select="generate-id()"/>
    <xsl:call-template name="render-nodisplaycard-for-select">  
      <xsl:with-param name="elementName" select="$elementName"/>
      <xsl:with-param name="uniqueName" select="$uniqueName"/>
    </xsl:call-template>      
    <CHOICE>
        <xsl:choose>
            <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
            <xsl:attribute name="IKEY">
              <xsl:value-of select="concat($keyVar,'_index')"/>
            </xsl:attribute>
          </xsl:when>
          <xsl:otherwise>
              <xsl:call-template name="gen_idefault_ikey"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:if test="boolean(normalize-space($keyVar))">
          <xsl:attribute name="KEY">
            <xsl:value-of select="$keyVar"/>
          </xsl:attribute>
        </xsl:if>
        <xsl:call-template name="gen_titleattribute"/>
        <xsl:call-template name="value_or_default"/>
        <xsl:if test="@dtmf">
          <xsl:attribute name="METHOD">
            <xsl:choose>
              <xsl:when test="@dtmf='true'">
                <xsl:text>NUMBER</xsl:text>
              </xsl:when>
              <xsl:when test="@dtmf='false'">
                <xsl:text>ALPHA</xsl:text>
              </xsl:when>
              <xsl:otherwise>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
        </xsl:if>
      <xsl:call-template name="gen_markable_bookmark"/>
      <xsl:attribute name="NAME">
        <xsl:choose>
          <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
            <xsl:value-of select="concat('orig', $elementName)"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$elementName"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>            
      <xsl:variable name="simpleformid" select="generate-id(parent::SimpleForm)"/>
      <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO DEST="#</xsl:text>
        <xsl:value-of select="$simpleformid"/>
      <xsl:text>main" LABEL="</xsl:text>
          <xsl:value-of select="$localOk"/>
      <xsl:text>" </xsl:text>
      
  
      
      
      <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
        <xsl:text> VARS="_mselect</xsl:text>
        <xsl:value-of select="concat($keyVar, '=')"/>
        <xsl:for-each select="descendant::SimpleFormOption">
          <xsl:text>$</xsl:text>
          <xsl:value-of select="concat( 'value',$uniqueName, position())"/>
          <xsl:if test="position()!=last()">
            <xsl:text>;</xsl:text>
          </xsl:if>
        </xsl:for-each>
        <xsl:text>"</xsl:text>
      </xsl:if>
      <xsl:text>></xsl:text>
      <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>
  			
      <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
        <xsl:text>__LT__ACTION TYPE=SOFT1 TASK=GO LABEL=</xsl:text>
        <xsl:value-of select="$localPick"/>
        <xsl:text> DEST="#</xsl:text>
        <xsl:value-of select="concat($uniqueName,'_select')"/>
        <xsl:text>" VARS="</xsl:text>
        <xsl:value-of select="concat($uniqueName,'_key=')"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="concat($keyVar, '_index__AMP__')"/>
        <xsl:value-of select="concat($uniqueName,'_value=')"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="$keyVar"/>
        <xsl:text>"></xsl:text>
      </xsl:if>  
           
      <xsl:call-template name="gen_headertitletextitem"/>   
      <xsl:call-template name="render-title-formselect"/>              
      
      <xsl:call-template name="generate_simplehref_with_button"/>
      <xsl:call-template name="gen_simpletimer"/>       
      <xsl:apply-templates select="descendant::SimpleFormOption|text()|dollar|SimpleTitle|SimpleFormSelect|SimpleOptGroup|SimpleHref|SimpleValue|SimpleStrong|SimpleEm|SimpleImage|SimpleHelp|SimpleTextItem">
        <xsl:with-param name="uniqueName" select="$uniqueName"/>
      </xsl:apply-templates>
    </CHOICE>    
    <xsl:call-template name="render-displaycard-for-multiselect">  
      <xsl:with-param name="elementName" select="$elementName"/>
      <xsl:with-param name="uniqueName" select="$uniqueName"/>
    </xsl:call-template>     
    </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
      
  
  <xsl:template match="SimpleFormSelect">   
    <xsl:choose>
      <xsl:when test="boolean(parent::SimpleFormOption)">
      </xsl:when>
      <xsl:when test="boolean(parent::SimpleFormSelect)">
      </xsl:when>
      <xsl:otherwise>  
        <xsl:variable name="idVar">
          <xsl:call-template name="find_name"/>
        </xsl:variable>
        <xsl:variable name="keyVar">
          <xsl:call-template name="find_key"/>
        </xsl:variable>  
    
    <xsl:variable name="uniqueName" select="concat(generate-id(),'_', $keyVar)"/>  
    
    <xsl:variable name="elementName">
      <xsl:call-template name="render-formselect-elementname"/>       
    </xsl:variable>  
    <xsl:call-template name="render-nodisplaycard-for-select">  
      <xsl:with-param name="elementName" select="$elementName"/>
      <xsl:with-param name="uniqueName" select="$uniqueName"/>
    </xsl:call-template>
    <CHOICE>
        <xsl:choose>
          <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
            <xsl:attribute name="IKEY">
              <xsl:value-of select="concat($keyVar,'_index')"/>
            </xsl:attribute>
          </xsl:when>
          <xsl:otherwise>
              <xsl:call-template name="gen_idefault_ikey"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:if test="boolean(normalize-space($keyVar))">
          <xsl:attribute name="KEY">
            <xsl:value-of select="$keyVar"/>
          </xsl:attribute>
        </xsl:if>
        <xsl:call-template name="gen_titleattribute"/>
        <xsl:call-template name="value_or_default"/>
        <xsl:if test="@dtmf">
          <xsl:attribute name="METHOD">
            <xsl:choose>
              <xsl:when test="@dtmf='true'">
                <xsl:text>NUMBER</xsl:text>
              </xsl:when>
              <xsl:when test="@dtmf='false'">
                <xsl:text>ALPHA</xsl:text>
              </xsl:when>
              <xsl:otherwise>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
        </xsl:if>
      <xsl:call-template name="gen_markable_bookmark"/>
      <xsl:attribute name="NAME">
        <xsl:choose>
          <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
            <xsl:value-of select="concat('orig', $elementName)"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$elementName"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:call-template name="render-action-for-formselect">
        <xsl:with-param name="elementName" select="$elementName"/>
        <xsl:with-param name="uniqueName" select="$uniqueName"/>
        <xsl:with-param name="keyVar" select="$keyVar"/>
      </xsl:call-template>
           
          <xsl:if test="position()=1">
          <xsl:call-template name="gen_headertitletextitem"/>           
          </xsl:if>
      <xsl:call-template name="gen_FormTitle_initemandselect"/>
      <xsl:call-template name="render-title-formselect"/>      
      
      <xsl:call-template name="generate_simplehref_with_button"/>
      <xsl:call-template name="gen_simpletimer"/>    
      <xsl:apply-templates select="descendant::SimpleFormOption|text()|dollar|SimpleTitle|SimpleFormSelect|SimpleOptGroup|SimpleHref|SimpleValue|SimpleStrong|SimpleEm|SimpleImage|SimpleHelp|SimpleTextItem">
    <xsl:with-param name="uniqueName" select="$uniqueName"/>
      </xsl:apply-templates>
    </CHOICE>
    <xsl:call-template name="render-displaycard-for-multiselect">  
      <xsl:with-param name="elementName" select="$elementName"/>
      <xsl:with-param name="uniqueName" select="$uniqueName"/>
    </xsl:call-template>
    </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  <xsl:template name="render-nodisplaycard-for-select">  
    <xsl:param name="elementName"/>
    <xsl:param name="uniqueName"/>
    <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
      
      <NODISPLAY name="{$elementName}">
        <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO DEST="#</xsl:text>
        <xsl:value-of select="concat('orig',$elementName)"/>
        <xsl:text>" VARS="</xsl:text>
        <xsl:for-each select="descendant::SimpleFormOption">
          <xsl:choose>
            <xsl:when test="boolean(@selected) and @selected='true'">
              <xsl:value-of select="concat( 'value',$uniqueName, position(),'=',@value, '__AMP__' )"/>
              <xsl:value-of select="concat( $uniqueName, '_', position(), '=*')"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="concat( $uniqueName, '_', position(), '=+')"/>
            </xsl:otherwise>
          </xsl:choose>
          <xsl:if test="not(position()=last())">
            <xsl:text>__AMP__</xsl:text>
          </xsl:if>
        </xsl:for-each>
        <xsl:text>"></xsl:text>
      </NODISPLAY>
    </xsl:if>  
  </xsl:template>
  
  <xsl:template name="render-action-for-formselect">
    <xsl:param name="elementName"/>
    <xsl:param name="uniqueName"/>
    <xsl:param name="keyVar"/>
     <xsl:if test="(../@target or ../@static_target or  ../SimpleFormSelect[@multiple='true' or @type='checkbox' ] or position()!=last()) and not(count(../SimpleAction[not(@target) and not(@static_target)])>0  and  position()=last())">
     <xsl:choose>
      <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox')">
       <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO DEST=#</xsl:text>
    <xsl:value-of select="concat(generate-id(..),'input',position()+1)"/>
      <xsl:text> LABEL=</xsl:text>
      <xsl:choose>
        <xsl:when test="position()=last()">
          <xsl:choose>
            <xsl:when test="boolean(../@submit)">
              <xsl:value-of select="../@submit"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="$localSubmit"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:when>
        <xsl:otherwise>
            <xsl:value-of select="$localNext"/>
        </xsl:otherwise>
      </xsl:choose>        
      
      
      <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
        <xsl:text> VARS="_mselect</xsl:text>
        <xsl:value-of select="concat($keyVar, '=')"/>
        <xsl:for-each select="descendant::SimpleFormOption">
          <xsl:text>$</xsl:text>
          <xsl:value-of select="concat( 'value',$uniqueName, position())"/>
          <xsl:if test="position()!=last()">
            <xsl:text>;</xsl:text>
          </xsl:if>
        </xsl:for-each>
        <xsl:text>"</xsl:text>
      </xsl:if>
      <xsl:text>></xsl:text>
      
       </xsl:when>
      <xsl:otherwise>
      <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO </xsl:text>     
      <xsl:text> LABEL="</xsl:text>
      <xsl:choose>
        <xsl:when test="position()=last()">
          <xsl:choose>
            <xsl:when test="boolean(../@submit)">
              <xsl:value-of select="../@submit"/>
               <xsl:text>" </xsl:text>
               <xsl:call-template name="gentargetforsimpleform"/>             
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="$localSubmit"/>
              <xsl:text>" </xsl:text>
              <xsl:call-template name="gentargetforsimpleform"/>      
            </xsl:otherwise>
          </xsl:choose>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$localNext"/>
          <xsl:text>" DEST="#</xsl:text>
          <xsl:value-of select="concat(generate-id(..),'input',position()+1)"/>
          <xsl:text>" ></xsl:text>
        </xsl:otherwise>
      </xsl:choose>                    
     </xsl:otherwise>
     </xsl:choose>               
      
      </xsl:if>
      <xsl:if test="position()=last()">
        <xsl:apply-templates select="../SimpleAction|../Action|../SimpleBind"/>
      </xsl:if>
      <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>
  			
      <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
        <xsl:text>__LT__ACTION TYPE=SOFT1 TASK=GO LABEL=</xsl:text>
        <xsl:value-of select="$localPick"/>
        <xsl:text> DEST="#</xsl:text>
        <xsl:value-of select="concat($uniqueName,'_select')"/>
        <xsl:text>" VARS="</xsl:text>
        <xsl:value-of select="concat($uniqueName,'_key=')"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="concat($keyVar, '_index__AMP__')"/>
        <xsl:value-of select="concat($uniqueName,'_value=')"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="$keyVar"/>
        <xsl:text>"></xsl:text>
      </xsl:if>  
  </xsl:template>
  
  <xsl:template name="render-displaycard-for-multiselect">  
    <xsl:param name="elementName"/>
    <xsl:param name="uniqueName"/>
    
    <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
      <DISPLAY name="{$uniqueName}_select">
        <xsl:call-template name="gen_markable_bookmark"/>
        <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO LABEL="</xsl:text>
        <xsl:value-of select="$localYes"/>
        <xsl:text>" </xsl:text>
        <xsl:value-of select="concat('DEST=#', 'orig', $elementName)"/>
        <xsl:text> VARS="</xsl:text>
        <xsl:value-of select="concat($uniqueName, '_')"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="concat($uniqueName, '_key', '=*__AMP__')"/>
  
        <xsl:value-of select="concat('value', $uniqueName)"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="concat($uniqueName, '_key', '=')"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="concat( $uniqueName, '_value')"/>
  
        <xsl:text>"></xsl:text>
  
        <xsl:text>__LT__ACTION TYPE=SOFT1 TASK=GO LABEL="</xsl:text>
        <xsl:value-of select="$localNo"/>
        <xsl:text>" </xsl:text>
        <xsl:value-of select="concat('DEST=#', 'orig', $elementName)"/>
        <xsl:text> VARS="</xsl:text>
        <xsl:value-of select="concat($uniqueName, '_')"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="concat($uniqueName, '_key', '=+__AMP__')"/>
  
        <xsl:value-of select="concat('value', $uniqueName)"/>
        <xsl:text>$</xsl:text>
        <xsl:value-of select="concat($uniqueName, '_key', '=')"/>
  
        <xsl:text>"></xsl:text>
        <xsl:text>__LT__LINE></xsl:text>
        <xsl:value-of select="$localselectconfirm"/>
      </DISPLAY>
    </xsl:if>  
  </xsl:template>
  
  <xsl:template name="render-formselect-elementname">
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>
    <xsl:variable name="formId" select="generate-id(..)"/>
     <xsl:variable name="posInContainer">             
      <xsl:for-each select="../../*[self::SimpleForm or self::SimpleTable or self::SimpleMenu or self::SimpleText or self::SimpleEmail or self::SimpleImage or self::SimplePhone or self::SimpleHelp or self::SimpleHref[not(@type)]]">
        <xsl:if test="$formId = generate-id(.)">
          <xsl:value-of select="position()"/>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="position()=1">
          <xsl:choose>
            <xsl:when test="$posInContainer = 1 and ancestor::SimpleContainer[@id or @name]">
            <xsl:for-each select="ancestor::SimpleContainer">
                 <xsl:call-template name="find_name"/>
            </xsl:for-each>
            </xsl:when>
            <xsl:when test="parent::SimpleForm[@id or @name]">
              <xsl:for-each select="parent::SimpleForm">
              <xsl:choose>
                <xsl:when test="@id"><xsl:value-of select="p2g:replace(string(@id), ' ', '_')"/></xsl:when>
                <xsl:when test="@name"><xsl:value-of select="p2g:replace(string(@name), ' ', '_')"/></xsl:when>
                <xsl:otherwise>ok</xsl:otherwise>
              </xsl:choose>
              </xsl:for-each>
            </xsl:when>
            <xsl:when test="boolean(normalize-space($idVar))">
              <xsl:value-of select="$idVar"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="generate-id(..)"/>
            </xsl:otherwise>
          </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
             <xsl:value-of select="concat(generate-id(..),'input', position())"/>
      </xsl:otherwise>
    </xsl:choose>  
  </xsl:template>
  
  
  <xsl:template name="gen_FormTitle_initemandselect">
    <xsl:if test="position()=1">
      <xsl:choose>
        <xsl:when test="parent::SimpleForm/SimpleTitle">
           <xsl:for-each select="../SimpleTitle">
             <xsl:apply-templates/>
           </xsl:for-each>
           <xsl:text>__LT__BR></xsl:text>
        </xsl:when>
        <xsl:when test="../@title">
          <xsl:variable name="titleVar" select="parent::SimpleForm/@title"/>
          <xsl:if test="boolean(normalize-space($titleVar)) and string-length(normalize-space($titleVar))>0 ">
            <I>
              <xsl:value-of select="../@title"/>
            </I>
            <xsl:text>__LT__BR></xsl:text>
          </xsl:if>
        </xsl:when>
        <xsl:when test="../../SimpleTitle">
         <xsl:for-each select="../SimpleTitle">
           <xsl:apply-templates/>
         </xsl:for-each>
         <xsl:text>__LT__BR></xsl:text>
        </xsl:when>
        <xsl:otherwise/>
      </xsl:choose>
    </xsl:if>
  </xsl:template>   
  
  
  <xsl:template match="Action|SimpleAction" name="SimpleAction">
    <xsl:variable name="targetVar">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    <xsl:if test="not(@type='nospeech' or  @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or @type='error' or @type='cancel' or @type='exit' or @type='submit'  or @task='reset'  or @task='refresh' )">
    <xsl:if test="not(contains($targetVar,'mailto:'))">
    <xsl:text>__LT__ACTION TYPE="</xsl:text>
        <xsl:call-template name="find_actiontype"/>
    <xsl:text>"</xsl:text>
    <xsl:call-template name="gen_common_attr_href_action"/>
    <xsl:choose>
      <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@static_target,'mailto:')">
        <xsl:text> TASK=GO DEST="mailto:</xsl:text>              
        <xsl:value-of select="substring-after(@static_target,'mailto:')"/>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="starts-with(@static_target,'callto:')>0">
        <xsl:text> NUMBER="</xsl:text>
         <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@static_target,'callto:')"/>
          </xsl:call-template>      
        <xsl:text>" TASK=CALL</xsl:text>
      </xsl:when>
      <xsl:when test="@static_target">
        <xsl:text> DEST="</xsl:text>
        <xsl:value-of select="@static_target"/>
        <xsl:text>" TASK=GO</xsl:text>
        <xsl:if test="boolean(not(@method)) or @method!='post'">
          <xsl:call-template name="gen_vars_href_action"/>
        </xsl:if>
        <xsl:if test="@method">
          <xsl:text> METHOD="</xsl:text>
          <xsl:value-of select="@method"/>
          <xsl:text>"</xsl:text>
          <xsl:if test="@method='post'">
            <xsl:call-template name="gen_postdata_href_action"/>
           </xsl:if>
        </xsl:if>
        <xsl:call-template name="gen_actionhrefimage"/>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>"</xsl:text>
        </xsl:if>
        <xsl:call-template name="gen_receive_vals"/>
        <xsl:call-template name="gen_return_task"/>
      </xsl:when>
      <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@target,'mailto:')">
        <xsl:text> TASK=GO DEST="mailto:</xsl:text>
        <xsl:value-of select="substring-after(@target,'mailto:')"/>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="string-length(@number)>0">
        <xsl:text> NUMBER="</xsl:text>
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="@number"/>
        </xsl:call-template> 
        <xsl:text>"</xsl:text>
        <xsl:text> TASK=CALL</xsl:text>
      </xsl:when>
      <xsl:when test="starts-with(@target,'callto:')>0">
        <xsl:text> NUMBER="</xsl:text> 
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@target,'callto:')"/>
          </xsl:call-template>
        <xsl:text>"</xsl:text>
        <xsl:text> TASK=CALL</xsl:text>
      </xsl:when>
      <xsl:when test="@task">
        <xsl:if test="@task!='return' and @task!='cancel' and @task!='noop' and @task!='prev'">
          <xsl:text> DEST="</xsl:text>
          <xsl:value-of select="@target"/>
          <xsl:text>"</xsl:text>
        </xsl:if>
        <xsl:text> TASK=</xsl:text>
        <xsl:choose>
          <xsl:when test="@task='reset' or @task='refresh'">
            <xsl:text>GO </xsl:text>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="@task"/>
          </xsl:otherwise>
        </xsl:choose>
          <xsl:call-template name="gen_actionhrefimage"/>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>"</xsl:text>
        </xsl:if>
        <xsl:if test="boolean(not(@method)) or @method!='post'">
          <xsl:call-template name="gen_vars_href_action"/>
        </xsl:if>
        <xsl:if test="@method">
          <xsl:text> METHOD="</xsl:text>
          <xsl:value-of select="@method"/>
          <xsl:text>"</xsl:text>
          <xsl:if test="@method='post'">
            <xsl:call-template name="gen_postdata_href_action"/>
          </xsl:if>
        </xsl:if>
        <xsl:call-template name="gen_receive_vals"/>
        <xsl:call-template name="gen_return_task"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:text> DEST="</xsl:text>
        <xsl:value-of select="@target"/>
        <xsl:text>"</xsl:text>
        <xsl:text> TASK=GO </xsl:text>
        <xsl:if test="boolean(not(@method)) or @method!='post'">
          <xsl:call-template name="gen_vars_href_action"/>
        </xsl:if>
        <xsl:if test="@method">
          <xsl:text> METHOD="</xsl:text>
          <xsl:value-of select="@method"/>
          <xsl:text>"</xsl:text>
          <xsl:if test="@method='post'">
            <xsl:call-template name="gen_postdata_href_action"/>
           </xsl:if>
        </xsl:if>
          <xsl:call-template name="gen_actionhrefimage"/>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>"</xsl:text>
        </xsl:if>
        <xsl:call-template name="gen_receive_vals"/>
        <xsl:call-template name="gen_return_task"/>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:text>></xsl:text>
    </xsl:if>
    </xsl:if>
  </xsl:template>
    
  
  <xsl:template match="SimpleAction[( @target and substring-after('@target','mailto:')) or (@static_target and substring-after('@static_target','mailto:'))]">
    <xsl:if test="not(@type='nospeech' or  @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or @type='error' or @type='cancel' or @type='exit' or @type='submit'  or @task='reset'  or @task='refresh' )">
      <xsl:if test="contains($logicalDevice,'HDML_EZMAIL')">
        <xsl:text>__LT__ACTION TYPE="</xsl:text>
          <xsl:call-template name="find_actiontype"/>
        <xsl:text>"</xsl:text>
        <xsl:call-template name="gen_common_attr_href_action"/>   
        <xsl:text> TASK=GO DEST="mailto:</xsl:text>
          <xsl:choose>
            <xsl:when test="@static_target">
              <xsl:value-of select="substring-after('@static_target','mailto:')"/>
            </xsl:when>
            <xsl:when test="@target">
              <xsl:value-of select="substring-after('@target','mailto:')"/>
            </xsl:when>
          </xsl:choose>
        <xsl:text>" </xsl:text>      
          <xsl:text>"</xsl:text>
          <xsl:call-template name="gen_actionhrefimage"/>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
          <xsl:value-of select="@icon"/>         
          <xsl:text>" </xsl:text>
        </xsl:if>
        <xsl:call-template name="gen_receive_vals"/>
        <xsl:call-template name="gen_return_task"/>
      <xsl:text>></xsl:text>
      </xsl:if>
    </xsl:if>
  </xsl:template>
  
   
  
  <xsl:template match="dollar">
    <xsl:text>__AMP_EXPLICIT__dol;</xsl:text>
     
    <xsl:apply-templates/>
  </xsl:template>
  
  
  <xsl:template match="greaterthan">
  
    <xsl:text>__AMP_EXPLICIT__gt;</xsl:text>
      
      <xsl:apply-templates/>
  </xsl:template>
  
  
  
  <xsl:template match="SimpleFormOption" name="SimpleFormOption">
    <xsl:param name="uniqueName"/>
    <xsl:variable name="multrue">
      <xsl:if test="ancestor::SimpleFormSelect[@multiple='true' or @type='checkbox' ]">
      <xsl:text>true</xsl:text>
      </xsl:if>
    </xsl:variable>
    <xsl:text>__LT__CE </xsl:text>
    <xsl:call-template name="find_labelforitemoption"/>  
    <xsl:text> VALUE="</xsl:text>
      <xsl:value-of select="@value"/>         
    <xsl:text>" </xsl:text>
    <xsl:text>></xsl:text>
    <xsl:call-template name="wrapmode">
      <xsl:with-param name="node" select="."/>
    </xsl:call-template>
    <xsl:call-template name="halign">
      <xsl:with-param name="node" select="."/>
    </xsl:call-template>
    <xsl:variable name="currentId" select="generate-id()"/>
    <xsl:variable name="pos_offormoption">
      <xsl:for-each select="ancestor::SimpleFormSelect/descendant::SimpleFormOption">
          <xsl:if test="generate-id()=$currentId">
            <xsl:value-of select="position()"/>
          </xsl:if>
      </xsl:for-each>
    </xsl:variable>
  
    <xsl:if test="boolean(normalize-space($multrue)) and $multrue='true'">
      <xsl:value-of select="concat('$', $uniqueName, '_', $pos_offormoption,' ')"/>
    </xsl:if>
    <xsl:call-template name="insert_hyphen">
      <xsl:with-param name="N">
        <xsl:value-of select="count(ancestor::SimpleFormSelect) - 1"/>
      </xsl:with-param>
    </xsl:call-template>
    <xsl:if test="parent::SimpleOptGroup">
      <xsl:value-of select="../@label"/>
    </xsl:if>   
       <xsl:choose>
         <xsl:when test="./SimpleTextItem">
           <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::SimpleBind)  and not(self::SimpleTitle)]|SimpleTitle"/>
         </xsl:when>
       <xsl:otherwise>
          <xsl:apply-templates select="text()"/>
       </xsl:otherwise>
       </xsl:choose>
  </xsl:template>   
  
  
  <xsl:template match="SimpleOptGroup"/>
  
  
  <xsl:template match="SimpleMenu">   
    <xsl:variable name="idVar">
      <xsl:call-template name="find_name"/>
    </xsl:variable>   
    <xsl:choose>
      <xsl:when test="boolean(parent::SimpleMenuItem)">
      </xsl:when>
      <xsl:when test="count(SimpleMenuItem|SimpleMenu|SimpleHref|SimplePhone)>0 or ./SimpleBind/SimpleMatch/SimpleMItem or ../SimpleBind/SimpleMatch/SimpleMItem">
        <CHOICE>  
          <xsl:call-template name="gen_idefault_ikey"/> 
           <xsl:if test="@dtmf">
            <xsl:attribute name="METHOD">
              <xsl:choose>
                <xsl:when test="@dtmf='true'">
                  <xsl:text>NUMBER</xsl:text>
                </xsl:when>
                <xsl:when test="@dtmf='false'">
                  <xsl:text>ALPHA</xsl:text>
                </xsl:when>
                <xsl:otherwise>
                </xsl:otherwise>
              </xsl:choose>
            </xsl:attribute>
          </xsl:if>  
          <xsl:call-template name="render-attributes-timer-next"/>                             
           
          <xsl:call-template name="gen_headertitletextitem"/>           
          <xsl:call-template name="render-title-formselect">
            <xsl:with-param name="node" select="'SimpleMenu'"/>
          </xsl:call-template>
      <xsl:apply-templates select="../SimpleTitle|SimpleTitle|SimpleTextItem|text()|dollar|SimpleValue|SimpleStrong|SimpleEm|SimpleImage|SimpleHelp"/>
      <xsl:apply-templates select="(descendant::SimpleMenuItem|SimpleMenu|SimplePhone|SimpleHref)|SimpleBind/SimpleMatch/SimpleMItem|../SimpleBind/SimpleMatch/SimpleMItem"/>
        </CHOICE>
      </xsl:when>
      <xsl:otherwise>
        <DISPLAY>
          <xsl:call-template name="render-attributes-timer-next"/>         
           
          <xsl:call-template name="gen_headertitletextitem"/>           
          <xsl:call-template name="render-title-formselect">
            <xsl:with-param name="node" select="'SimpleMenu'"/>
          </xsl:call-template>
          <xsl:apply-templates select="SimpleTitle|SimpleTextItem|text()|dollar|SimpleValue|SimpleStrong|SimpleEm|SimpleImage|SimpleHelp"/>
        </DISPLAY>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template match="SimpleMenuItem" name="SimpleMenuItem">
    <xsl:variable name="targetVar">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    <xsl:text>__LT__CE </xsl:text>
    <xsl:if test="@value">
      <xsl:text>VALUE="</xsl:text>
      <xsl:value-of select="@value"/>
      <xsl:text>" </xsl:text>
    </xsl:if>
    <xsl:call-template name="render-task-dest-attributes-menuitem"/>
    <xsl:text>></xsl:text>
      <xsl:call-template name="wrapmode">
        <xsl:with-param name="node" select="."/>
      </xsl:call-template>
    <xsl:call-template name="insert_star">
      <xsl:with-param name="N">
        <xsl:value-of select="count(ancestor::SimpleMenu)-1"/>
      </xsl:with-param>
    </xsl:call-template>
    <xsl:choose>
      <xsl:when test="./SimpleTextItem">
        <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::Action) and not(self::SimpleBind) and not(self::SimpleTitle) and not(self::SimpleMenuItemField)]|dollar|SimpleMenuItemField[1]|SimpleTitle" mode="menuitemrecurse"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::Action) and not(self::SimpleBind) and not(self::SimpleTitle) and not(self::SimpleMenuItemField)]|text()|dollar|SimpleMenuItemField[1]|SimpleTitle" mode="menuitemrecurse"/>        
      </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="contains($targetVar,'mailto:')">
      <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>
    </xsl:if>
  </xsl:template>
  
  <xsl:template match="*|text()" mode="menuitemrecurse">
    <xsl:choose>
      <xsl:when test="self::SimpleTextItem">
        <xsl:apply-templates/>
      </xsl:when>
      <xsl:when test="self::SimpleBreak">
      </xsl:when>
      <xsl:otherwise><xsl:apply-templates select="."/>
      </xsl:otherwise>
    </xsl:choose>      
  </xsl:template>
  
  
  
  <xsl:template match="SimpleMenuItemField" mode="menuitemrecurse">
    <xsl:for-each select="../SimpleMenuItemField">
      <xsl:value-of select="."/>
      <xsl:if test="position()!=last()">
        <xsl:text>:</xsl:text>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>
  
  
  <xsl:template name="render-task-dest-attributes-menuitem">   
    <xsl:call-template name="render-task-dest-attributes"/>     
    <xsl:choose>
      <xsl:when test="@label">
        <xsl:text> LABEL="</xsl:text>
        <xsl:value-of select="@label"/>
        <xsl:text>"</xsl:text>
      </xsl:when>
      <xsl:when test="string-length(@title)>0">
        <xsl:text> LABEL="</xsl:text>
        <xsl:value-of select="@title"/>
        <xsl:text>"</xsl:text>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
    <xsl:call-template name="gen_common_attr_href_action">
      <xsl:with-param name="needLabel" select="'false'"/>
    </xsl:call-template>      
  </xsl:template>
  
  <xsl:template name="render-task-dest-attributes">
    <xsl:choose>
      <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@static_target,'mailto:')">
        <xsl:text> TASK=GO DEST="mailto:</xsl:text>
        <xsl:value-of select="substring-after(@static_target,'mailto:')"/>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="not(contains($logicalDevice,'HDML_EZMAIL')) and starts-with(@static_target,'mailto:')">
        <xsl:text> TASK=GO DEST="" </xsl:text>        
      </xsl:when>
      <xsl:when test="starts-with(@static_target,'callto:')>0">
        <xsl:text> NUMBER="</xsl:text>
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@static_target,'callto:')"/>
        </xsl:call-template>
        <xsl:text>"</xsl:text>
        <xsl:text> TASK=CALL </xsl:text>
      </xsl:when>
      <xsl:when test="@static_target">
        <xsl:text> DEST="</xsl:text>
        <xsl:value-of select="@static_target"/>
        <xsl:text>" </xsl:text>
        <xsl:choose>
          <xsl:when test="@task">
            <xsl:text> TASK="</xsl:text>
              <xsl:value-of select="@task"/>
            <xsl:text>"</xsl:text>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text> TASK="GO" </xsl:text>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@target,'mailto:')">
        <xsl:text> TASK=GO DEST="mailto:</xsl:text>
        <xsl:value-of select="substring-after(@target,'mailto:')"/>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="not(contains($logicalDevice,'HDML_EZMAIL')) and starts-with(@target,'mailto:')">
        <xsl:text> TASK=GO DEST="" </xsl:text>        
      </xsl:when>
      <xsl:when test="string-length(@number)>0">
        <xsl:text>TASK=CALL NUMBER="</xsl:text>
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="@number"/>
          </xsl:call-template>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="starts-with(@target,'callto:')>0">
        <xsl:text>TASK=CALL NUMBER="</xsl:text>
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@target,'callto:')"/>
        </xsl:call-template>  
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="@target">
        <xsl:text> DEST="</xsl:text>
        <xsl:value-of select="@target"/>
        <xsl:text>" </xsl:text>
        <xsl:choose>
          <xsl:when test="@task">
            <xsl:text> TASK="</xsl:text>
              <xsl:value-of select="@task"/>
            <xsl:text>"</xsl:text>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text> TASK="GO" </xsl:text>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
        <xsl:choose>
          <xsl:when test="@task">
            <xsl:text> TASK="</xsl:text>
              <xsl:value-of select="@task"/>
            <xsl:text>"</xsl:text>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text> TASK="GO" </xsl:text>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:text> DEST="" </xsl:text>        
      </xsl:otherwise>
    </xsl:choose> 
  </xsl:template>
  
  
  <xsl:template match="SimpleTable">  
      
    <xsl:choose>
      <xsl:when test="parent::SimpleText">
        <xsl:apply-templates/>
      </xsl:when>
      <xsl:otherwise>
        <DISPLAY>
          <xsl:call-template name="render-attributes-timer-next"/> 
          <xsl:call-template name="gen_headertitletextitem"/>          
          <xsl:call-template name="render-title"/>
          <xsl:apply-templates select="*[not(self::SimpleAction) and not(self::Action) and not(self::SimpleBind)]|../SimpleTitle|dollar|text()"/>
        </DISPLAY>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template match="SimpleTable[@separator='true']/SimpleTableBody">
    <xsl:for-each select="SimpleRow">
      <xsl:text>__LT__LINE></xsl:text>
    <xsl:for-each select="SimpleCol">
    <xsl:apply-templates/>
    <xsl:if test="position()!=last()">
      <xsl:value-of select="@separator"/>
    </xsl:if>
    </xsl:for-each>
    <xsl:if test="position()=last()">
      <xsl:text>__LT__WRAP></xsl:text>
    </xsl:if>
    </xsl:for-each>
  </xsl:template>
  
  
  <xsl:template match="SimpleTable[@separator='true']/SimpleTableHeader">
    <xsl:text>__LT__LINE>__LT__I></xsl:text>
    <xsl:for-each select="SimpleCol">
      <xsl:apply-templates/>
      <xsl:if test="position()!=last()">
      <xsl:value-of select="@separator"/>
      </xsl:if>
    </xsl:for-each>
    <xsl:text>__LT__/I></xsl:text>
  </xsl:template>  
  
  
  <xsl:template match="SimpleTableBody">
    <xsl:apply-templates/>
  </xsl:template>
  
  
  <xsl:template match="SimpleRow | SimpleTableHeader">
    <xsl:choose>
      <xsl:when test="@mode='nowrap'">
        __LT__LINE>
      </xsl:when>
      <xsl:when test="@mode='wrap'">
        __LT__WRAP>
      </xsl:when>
      <xsl:when test="@wrapmode='nowrap'">
        __LT__LINE>
      </xsl:when>
      <xsl:when test="@wrapmode='wrap'">
        __LT__WRAP>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
    <xsl:choose>
      <xsl:when test="@halign='left'"/>
      <xsl:when test="@halign='center'">
        <xsl:text>
        __LT__CENTER>
          </xsl:text>
      </xsl:when>
      <xsl:when test="@halign='right'">
        <xsl:text disable-output-escaping="yes">
            __LT__RIGHT>
        </xsl:text>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
    <xsl:for-each select="./SimpleCol">
      <xsl:apply-templates/>
      <xsl:if test="not( position() = last() )">
        <xsl:text>__LT__TAB></xsl:text>
      </xsl:if>
    </xsl:for-each>
    <xsl:text>__LT__BR></xsl:text>
  </xsl:template>
  
  
  
  <xsl:template match="text() | @title">
   <xsl:variable name="tmpResultString">   
     <xsl:value-of select="p2g:replace(string(.), '$', '__AMP_EXPLICIT__dol;')"/>
    </xsl:variable>
    <xsl:variable name="textNode">
         <xsl:choose>
           <xsl:when test="ancestor::SimpleTextItem[@wrapmode='truncate' and @truncate_char]">        
             <xsl:value-of select="p2g:truncate(string($tmpResultString),number(normalize-space(ancestor::SimpleTextItem/@truncate_char)),boolean(''))"/>         
           </xsl:when>
           <xsl:when test="ancestor::SimpleTextItem[@wrapmode='truncate_left' and @truncate_char]">        
             <xsl:value-of select="p2g:truncate(string($tmpResultString),number(normalize-space(ancestor::SimpleTextItem/@truncate_char)),boolean('true'))"/>         
           </xsl:when>
           <xsl:otherwise>
             <xsl:value-of select="$tmpResultString"/>
           </xsl:otherwise>
         </xsl:choose>
     </xsl:variable> 
    
     <xsl:variable name="text1" select="p2g:replace($textNode,' ','')"/>
    <xsl:value-of select="p2g:replace($text1, '>', '__AMP_EXPLICIT__gt;')"/>  
  </xsl:template>
  
  
  <xsl:template match="SimpleImage">  
    <xsl:choose>
      <xsl:when test="parent::SimpleContainer or parent::SimpleResult or parent::SimpleForm">
        <DISPLAY>
          <xsl:call-template name="render-attributes-timer-next"/> 
           
          <xsl:call-template name="gen_headertitletextitem"/>           
          <xsl:call-template name="gen_SimpleImage"/>
        </DISPLAY>
      </xsl:when>
      <xsl:when test="ancestor::SimpleMenuItem or ancestor::SimpleFormOption or ancestor::SimpleDisplay">
        <xsl:call-template name="gen_SimpleImage"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="gen_SimpleImage"/>
        <xsl:if test="count(parent::SimpleText)>0">
          <xsl:text>__LT__BR></xsl:text>
        </xsl:if>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="gen_SimpleImage">
    <xsl:choose>
      <xsl:when test="boolean(@src) and boolean(@target)">
        <xsl:text>__LT__A TASK="GO" DEST="</xsl:text>
          <xsl:value-of select="@target"/>
        <xsl:text>" </xsl:text>
      
        <xsl:if test="(count(SimpleCache)>0)">
          <xsl:text> REL=NEXT</xsl:text>
        </xsl:if>
        <xsl:text>></xsl:text>
          <xsl:call-template name="gen_image">
            <xsl:with-param name="src" select="@src"/>
            <xsl:with-param name="alt" select="@alt"/>
            <xsl:with-param name="addExtension" select="@addImageExtension"/>
          </xsl:call-template>
        <xsl:text>__LT__/A></xsl:text>
        <xsl:apply-templates/>      
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="gen_image">
          <xsl:with-param name="src" select="@src"/>
          <xsl:with-param name="target" select="@target"/>
          <xsl:with-param name="alt" select="@alt"/>
          <xsl:with-param name="addExtension" select="@addImageExtension"/>
        </xsl:call-template>
        <xsl:apply-templates/>     
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  
  <xsl:template name="gen_actionhrefimage">
    <xsl:if test="@src">
      <xsl:variable name="temp">
        <xsl:value-of select="p2g:processImage(.,'bmp')"/>
      </xsl:variable> 
      <xsl:if test="not(@imagematched) or not(contains(@imagematched,'false'))">
        <xsl:text> SRC="</xsl:text>
          <xsl:value-of select="@src"/>
        <xsl:text>"</xsl:text>
      </xsl:if>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template name="gen_actionhrefimageforbind">
    <xsl:for-each select="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/SimpleImage[1]">
      <xsl:call-template name="gen_actionhrefimage"/>
    </xsl:for-each>
  </xsl:template>
  
 
  
  
  
  <xsl:template name="gen_image">
    <xsl:param name="src"/>
    <xsl:param name="target"/>
    <xsl:param name="alt"/>
    <xsl:param name="addExtension"/>
    <xsl:variable name="temp">
     <xsl:value-of select="p2g:processImage(.,'bmp')"/>
    </xsl:variable>   
    <xsl:choose>
     <xsl:when test="boolean(string(@imagematched)) and contains(@imagematched,'false')">
       <xsl:value-of select="@alt"/>
     </xsl:when>
     <xsl:otherwise>
      <xsl:text> __LT__IMG </xsl:text>
      <xsl:for-each select="@*">
       <xsl:choose>
        <xsl:when test="name()='src'">
          <xsl:text> SRC="</xsl:text>
            <xsl:value-of select="."/>
        <xsl:text>"</xsl:text>
      </xsl:when>
      <xsl:when test="name()='icon'">
        <xsl:text> ICON="</xsl:text>
        <xsl:value-of select="."/>
        <xsl:text>"</xsl:text>
      </xsl:when>
      <xsl:otherwise>
      </xsl:otherwise>
     </xsl:choose>
    </xsl:for-each>
    <xsl:if test="not(boolean(@src)) and boolean(@target)">
      <xsl:text> SRC="</xsl:text>
      <xsl:choose>
        <xsl:when test="not(boolean(normalize-space($addExtension))) or $addExtension='true'">
          <xsl:value-of select="concat($target, '.bmp')"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$target"/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:text>"</xsl:text>
    </xsl:if>
    <xsl:choose>
      <xsl:when test="boolean(normalize-space($alt))">
        <xsl:text> ALT="</xsl:text>
        <xsl:value-of select="$alt"/>
        <xsl:text>"</xsl:text>
      </xsl:when>
      <xsl:otherwise>
        <xsl:text> ALT="</xsl:text> 
        <xsl:text>"</xsl:text> 
      </xsl:otherwise>
    </xsl:choose>
    <xsl:text>></xsl:text> 
   </xsl:otherwise>
   </xsl:choose>
  </xsl:template>
       
  
  <xsl:template match="SimplePhone">   
    <xsl:variable name="phoneNum" select="p2g:cleanPhoneNumber(string(@target))"/>
    <xsl:choose>
      <xsl:when test="parent::SimpleContainer or parent::SimpleResult or parent::SimpleForm">
        <DISPLAY>
          <xsl:call-template name="render-attributes-timer-next"/> 
           
          <xsl:call-template name="gen_headertitletextitem"/>                      
          <A TASK="CALL" NUMBER="{$phoneNum}">
            <xsl:if test="boolean(@title) and string-length(@title) >0">
              <xsl:attribute name="LABEL">
                <xsl:value-of select="@title"/>
              </xsl:attribute>
            </xsl:if>
            <xsl:apply-templates/>
          </A>
        </DISPLAY>
      </xsl:when>    
      <xsl:when test="parent::SimpleMenu">
        <xsl:text>__LT__CE TASK=CALL DEST="</xsl:text>
        <xsl:value-of select="$phoneNum"/>
        <xsl:text>"</xsl:text>
        <xsl:choose>
          <xsl:when test="@label">
            <xsl:text> LABEL="</xsl:text>
            <xsl:value-of select="@label"/>
            <xsl:text>"</xsl:text>
          </xsl:when>
          <xsl:when test="boolean(@title) and string-length(@title)>0">
            <xsl:text> LABEL="</xsl:text>
            <xsl:value-of select="@title"/>
            <xsl:text>"</xsl:text>
          </xsl:when>
        </xsl:choose>
        <xsl:text>></xsl:text>
        <xsl:apply-templates/>
      </xsl:when>    
      <xsl:otherwise>
        <A TASK="CALL" NUMBER="{$phoneNum}">
          <xsl:if test="boolean(@title) and string-length(@title) >0">
            <xsl:attribute name="LABEL">
              <xsl:value-of select="@title"/>
            </xsl:attribute>
          </xsl:if>
          <xsl:apply-templates/>
        </A>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template match="Strong|SimpleStrong">
    <xsl:choose>
      <xsl:when test="ancestor::*[self::Em or self::em or self::SimpleEm or self::Emphasis or self::Strong or self::SimpleStrong]">       
          <xsl:apply-templates/>       
      </xsl:when>
      <xsl:otherwise>
        <B>
          <xsl:apply-templates/>
        </B>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template match="Emphasis|em|SimpleEm|Em">
    <xsl:choose>
       <xsl:when test="ancestor::*[self::Em or self::em or self::SimpleEm or self::Emphasis or self::Strong or self::SimpleStrong]">       
          <xsl:apply-templates/>       
      </xsl:when>
      <xsl:otherwise>
        <I>
          <xsl:apply-templates/>
        </I>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
    
  
  <xsl:template name="simpletimer" match="SimpleTimer">
        <xsl:text>__LT__BR></xsl:text>
        <A TASK="GO">
         <xsl:attribute name="DEST">
           <xsl:choose>
             <xsl:when test="@static_target">
               <xsl:value-of select="@static_target"/>
             </xsl:when>
             <xsl:when test="@target">
               <xsl:value-of select="@target"/>
             </xsl:when>
           </xsl:choose>
         </xsl:attribute>
         <xsl:text>Skip this page</xsl:text>
        </A>
        <xsl:text>__LT__BR></xsl:text>
  </xsl:template>
  
  
  <xsl:template match="SimpleEmail">   
    <xsl:choose>
      <xsl:when test="parent::SimpleContainer or parent::SimpleResult or parent::SimpleForm">
        <DISPLAY>
          <xsl:call-template name="render-attributes-timer-next"/> 
           
          <xsl:call-template name="gen_headertitletextitem"/>           
          <xsl:choose>
            <xsl:when test="contains($logicalDevice,'HDML_EZMAIL')">
              <A TASK="GO" DEST="mailto:{@target}">
                <xsl:apply-templates/>
              </A>
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates/>
            </xsl:otherwise>
          </xsl:choose>
        </DISPLAY>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="gen_common_attr_href_action">
    <xsl:param name="needLabel" select="'true'"/>
    <xsl:if test="boolean(@sendreferer)">
      <xsl:text> SENDREFERER=</xsl:text>
      <xsl:value-of select="@sendreferer"/>
    </xsl:if>
    <xsl:if test="$needLabel='true'">
      <xsl:call-template name="find_labelforactionshref"/>
    </xsl:if>
     <xsl:if test="(count(SimpleCache)>0)">
      <xsl:text> REL=NEXT</xsl:text>
    </xsl:if>
    <xsl:if test="boolean(@task) and @task!='reset' and @friend">
        <xsl:text> FRIEND=</xsl:text>
        <xsl:value-of select="@friend"/>     
    </xsl:if>
    <xsl:if test="@clear">
      <xsl:text> CLEAR=</xsl:text>
      <xsl:value-of select="@clear"/>
    </xsl:if>
    <xsl:if test="@accept-charset">
      <xsl:text> ACCEPT-CHARSET=</xsl:text>
      <xsl:value-of select="@accept-charset"/>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template name="find_actiontype">
    <xsl:choose>
      <xsl:when test="@type='help' or @type='HELP' or @type='prev' or @type='PREV' or @type='delete' or @type='DELETE' or @type='SEND' or @type='send'"><xsl:value-of select="@type"/></xsl:when>
      <xsl:when test="@type='secondary' or @type='SECONDARY' or @type='SOFT1' or @type='soft1' or @type='SOFT2' or @type='soft2' or @type='OPTION2' or @type='option2' or @type='options' or @type='OPTIONS' or @type='option1' or @type='OPTION1' or @type='options1' or @type='OPTIONS1'">SOFT1</xsl:when>
      <xsl:when test="@type='ACCEPT' or @type='accept' or @type='continue' or @type='CONTINUE' or @type='primary' or @type='PRIMARY' or @type='button' or @type='BUTTON'">ACCEPT</xsl:when>
      <xsl:when test="not(@type) and ancestor::SimpleMenu">SOFT1</xsl:when>
      <xsl:when test="not(@type)">ACCEPT</xsl:when>
      <xsl:otherwise><xsl:value-of select="@type"/></xsl:otherwise>
    </xsl:choose>      
  </xsl:template>
  
  
  <xsl:template name="gen_return_task">
  </xsl:template>
  
  
  
  <xsl:template name="gen_vars_href_action">
  </xsl:template>
  
  
  <xsl:template name="gen_postdata_href_action">
    <xsl:if test="count(./SimpleAssign) > 0">
      <xsl:text> POSTDATA=</xsl:text>
      <xsl:for-each select="SimpleAssign">
        <xsl:value-of select="@name"/>
        <xsl:text>=</xsl:text>
        <xsl:choose>
          <xsl:when test="./SimpleValue">
            <xsl:apply-templates select="SimpleValue"/>
          </xsl:when>
          <xsl:otherwise>
        
              
            <xsl:value-of select="p2g:encode(string(.))"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:if test="position() != last()">
          <xsl:text>__AMP__</xsl:text>
        </xsl:if>
      </xsl:for-each>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template name="gen_receive_vals">
  </xsl:template>
  
  
  <xsl:template name="gen_retvals">
  </xsl:template>
  
  
  <xsl:template name="render-SimpleHrefSimpleAction-attributes">
    <xsl:call-template name="render-task-dest-attributes"/>  
    <xsl:if test="boolean(@dtmf)">
      <xsl:text> ACCESSKEY="</xsl:text>
      <xsl:value-of select="@dtmf"/>
      <xsl:text>"</xsl:text>
    </xsl:if>
    <xsl:call-template name="gen_common_attr_href_action"/>
    <xsl:if test="(@task !='return' and  @task!='RETURN' and @task!='CANCEL' and @task!='cancel')">
      <xsl:call-template name="gen_vars_href_action"/>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template match="SimpleHref">    
    <xsl:if test="not(boolean(@type))">
      <xsl:variable name="targetVar">
        <xsl:call-template name="find_target"/>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="parent::SimpleContainer or parent::SimpleResult">
          <DISPLAY>
            <xsl:call-template name="render-attributes-timer-next"/>                         
              <xsl:if test="@target or @static_target">
                <xsl:text>__LT__A </xsl:text>
                <xsl:call-template name="render-SimpleHrefSimpleAction-attributes"/>
                <xsl:text>></xsl:text>
                <xsl:if test="@src">
                 <xsl:call-template name="gen_image">
                  <xsl:with-param name="src" select="@src"/>
                  <xsl:with-param name="alt" select="@alt"/>
                  <xsl:with-param name="addExtension" select="@addImageExtension"/>
                 </xsl:call-template>
                </xsl:if>
                <xsl:apply-templates/>
                <xsl:if test="contains($targetVar,'mailto:')">
                  <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>
                </xsl:if>
                <xsl:text>__LT__/A></xsl:text>
              </xsl:if>              
          </DISPLAY>
        </xsl:when>
        <xsl:when test="parent::SimpleMenu">
          <xsl:text>__LT__CE </xsl:text>
          <xsl:if test="@value">
            <xsl:text>VALUE="</xsl:text>
            <xsl:value-of select="@value"/>
            <xsl:text>" </xsl:text>
          </xsl:if>
          <xsl:call-template name="render-task-dest-attributes-menuitem"/>
          <xsl:text>></xsl:text>
          <xsl:call-template name="wrapmode">
            <xsl:with-param name="node" select="."/>
          </xsl:call-template>
          <xsl:if test="@src">
             <xsl:call-template name="gen_image">
              <xsl:with-param name="src" select="@src"/>
              <xsl:with-param name="alt" select="@alt"/>
              <xsl:with-param name="addExtension" select="@addImageExtension"/>
             </xsl:call-template>
          </xsl:if>
          <xsl:apply-templates/>
          <xsl:if test="contains($targetVar,'mailto:')">
            <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>
          </xsl:if>
        </xsl:when>
        <xsl:otherwise>
          <xsl:if test="parent::SimpleForm[@layout='tabular']">
            <xsl:if test="../@title or preceding-sibling::*[1][self::SimpleHref or self::SimpleTextItem]">
              <xsl:text>__LT__BR></xsl:text>
            </xsl:if>
          </xsl:if>
          <xsl:text>__LT__A </xsl:text>
          <xsl:call-template name="render-SimpleHrefSimpleAction-attributes"/>
          <xsl:text>></xsl:text>
          <xsl:if test="@src">
            <xsl:call-template name="gen_image">
              <xsl:with-param name="src" select="@src"/>
              <xsl:with-param name="alt" select="@alt"/>
              <xsl:with-param name="addExtension" select="@addImageExtension"/>
            </xsl:call-template>
          </xsl:if>
          <xsl:apply-templates/>
          <xsl:if test="contains($targetVar,'mailto:')">
            <xsl:value-of select="concat('(',substring-after($targetVar,'mailto:'),')')"/>
          </xsl:if>
          <xsl:text>__LT__/A></xsl:text>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template match="SimpleBreak">
    <xsl:choose>
      <xsl:when test="(ancestor::SimpleFormSelect and parent::SimpleTitle and not(parent::SimpleTitle[following-sibling::*[1][not(self::SimpleFormOption)]])) or (ancestor::SimpleMenu and parent::SimpleTitle and not(parent::SimpleTitle[following-sibling::*[1][not(self::SimpleMenuItem)]]))">
      </xsl:when>
      <xsl:when test="parent::SimpleResult or ancestor::SimpleMenuItem or ancestor::SimpleFormOption">
      </xsl:when>
      <xsl:otherwise>
        <xsl:text>__LT__BR></xsl:text>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
 
  
  <xsl:template match="SimpleValue">
    <xsl:if test="not(contains(@name,'patime'))">
      <xsl:text>$</xsl:text>
      <xsl:value-of select="@name"/>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template match="SimpleTitle">
    <xsl:choose>
      <xsl:when test="parent::SimpleMenuItem or parent::SimpleFormOption">
        <xsl:apply-templates/>
      </xsl:when>
      <xsl:otherwise>        
        <xsl:apply-templates select="dollar|SimpleAudio|SimpleSpeech|SimpleBreak|SimpleTextItem|SimpleValue|SimpleEm|em|emphasis|SimpleStrong|strong|SimpleImage|text()|SimpleSpan|SimpleUnderline"/>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="following-sibling::*[self::SimpleTextItem]">
      <xsl:text>__LT__BR></xsl:text>
    </xsl:if>
  </xsl:template>
  
  
  
  <xsl:template match="*[(boolean(@deviceclass) and not(contains(@deviceclass,'microbrowser'))) or (boolean(@modality) and @modality!='ss') or (boolean(@count) and number(@count) > 1)]|audio|SimpleAssign|SimpleReceive|SimpleCatch|SimpleMeta|SimpleGrammar|SimpleDTMF|SimpleConfirm|SimpleScript|SimpleProperty|SimpleLink|SimpleRuler|SimpleStyle|SimpleAttr|SimpleSwitch|SimpleCase|SimpleCatch|SimpleClear|SimpleDefault|SimpleDisconnect|SimpleExit|SimpleEvent|SimpleFinish|SimpleGo|SimpleKey|SimpleMatch|SimpleRefresh|SimpleReprompt|SimpleSubmit|SimpleTask" priority="2.5"/>
   
  
  <xsl:template name="findTitle_NeedTitle">     
    <xsl:variable name="titleVar">     
      <xsl:if test="@title">
        <xsl:value-of select="normalize-space(@title)"/>
      </xsl:if>     
    </xsl:variable>             
    <xsl:choose>     
      <xsl:when test="boolean(normalize-space($titleVar))">
        <xsl:text>__LT__I></xsl:text>
          <xsl:call-template name="soft_break">
          <xsl:with-param name="stringtobreak" select="$titleVar"/></xsl:call-template>
        <xsl:text>__LT__/I></xsl:text>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="findTitle_FormFieldsTitle">      
    <xsl:variable name="titleVar">      
        <xsl:if test="@title">
          <xsl:value-of select="normalize-space(@title)"/>
        </xsl:if>      
    </xsl:variable>   
        
    <xsl:choose>     
      <xsl:when test="boolean(normalize-space($titleVar))">
        <xsl:text>__LT__I></xsl:text>
          <xsl:call-template name="soft_break">
          <xsl:with-param name="stringtobreak" select="$titleVar"/></xsl:call-template>
        <xsl:text>__LT__/I></xsl:text>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template name="soft_break">
    <xsl:param name="stringtobreak"/>
    <xsl:choose>
      <xsl:when test="boolean(@softbreak) and @softbreak='true'">
        <xsl:value-of select="p2g:handleSoftBreak($stringtobreak, //_ScreenColumns,'__LT__BR>',0)"/> 
      </xsl:when>
      <xsl:otherwise>
        <xsl:copy-of select="$stringtobreak"/> 
      </xsl:otherwise>
    </xsl:choose>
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
     
  
  <xsl:template name="gen_titleattribute">
         <xsl:choose>
            <xsl:when test="@bookmarktitle">
              <xsl:attribute name="TITLE">
                <xsl:value-of select="@bookmarktitle"/>
              </xsl:attribute>
            </xsl:when>
            <xsl:otherwise>
              <xsl:for-each select="./SimpleTitle[@modality='ss'][1]">
                <xsl:attribute name="TITLE">
                  <xsl:value-of select="."/>
                </xsl:attribute>
              </xsl:for-each>
            </xsl:otherwise>
         </xsl:choose>
  </xsl:template>
    
  
  <xsl:template match="SimpleFormItem/SimpleAction|SimpleFormSelect/SimpleAction|SimpleForm/SimpleAction" name="actionInFormHelper" priority="1.5">    
     <xsl:variable name="formtargetVar">       
       <xsl:for-each select="ancestor::SimpleForm[1]">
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
    <xsl:variable name="idVar">
      <xsl:for-each select="ancestor::SimpleForm">
        <xsl:call-template name="find_name"/>
      </xsl:for-each>
    </xsl:variable>
    <xsl:if test="not(@type='nospeech' or  @type='noinput' or @type='nomatch' or @type='badnext' or @type='anyerror' or @type='error' or @type='cancel' or @type='exit'  or @task='reset'  or @task='refresh' )">  
      <xsl:choose>
         <xsl:when test="contains($targetVar,'#') or contains($targetVar,'callto:') or contains($targetVar,'mailto:')">   
           <xsl:call-template name="SimpleAction"/>     
         </xsl:when>
         <xsl:otherwise>
            <xsl:text>__LT__ACTION TYPE="</xsl:text>
              <xsl:call-template name="find_actiontype"/>
            <xsl:text>" TASK=GO </xsl:text>
           <xsl:call-template name="find_labelforactionshref"/>
           <xsl:variable name="actionNode" select="."/>
           <xsl:for-each select="ancestor::SimpleForm[1]">
             <xsl:call-template name="get_formtargetwithvariables">
               <xsl:with-param name="actionNode" select="$actionNode"/>
             </xsl:call-template>
           </xsl:for-each>      
         </xsl:otherwise>
       </xsl:choose>
    </xsl:if>
  </xsl:template>
  
  
  <xsl:template match="SimpleBind/SimpleMatch/SimpleMItem">
    <xsl:for-each select="ancestor::SimpleBind">
      <xsl:text>__LT__CE </xsl:text>
         <xsl:call-template name="gen_bindtask"/>
      <xsl:apply-templates select="./SimpleDisplay"/>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template match="SimpleDisplay">
    <xsl:choose>
      <xsl:when test="./SimpleTextItem">
    <xsl:apply-templates select="SimpleTextItem[not(@count) or number(@count) &lt; 2]"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="text()"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  
  
  <xsl:template match="SimpleBind">
   
      <xsl:if test="./SimpleMatch/SimpleKey and ./SimpleTask/*"> 
         <xsl:for-each select="./SimpleMatch/SimpleKey"> 
       <xsl:text>__LT__ACTION </xsl:text> 
           <xsl:call-template name="find_bindtype"/>
           <xsl:text> LABEL="</xsl:text>
           <xsl:choose>
             <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
             <xsl:when test="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()">
               <xsl:value-of select="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()"/>
             </xsl:when>
             <xsl:otherwise>
              <xsl:value-of select="$localOk"/>
             </xsl:otherwise>
           </xsl:choose>
           <xsl:text>" </xsl:text>
          <xsl:call-template name="gen_actionhrefimageforbind"/>
           <xsl:for-each select="ancestor::SimpleBind[1]">
             <xsl:call-template name="gen_bindtask"/>
           </xsl:for-each>
         </xsl:for-each>
      </xsl:if>
      <xsl:if test="./SimpleMatch/SimpleEvent and ./SimpleTask/*"> 
         <xsl:for-each select="./SimpleMatch/SimpleEvent"> 
           <xsl:text>__LT__ACTION TYPE="SOFT1"</xsl:text> 
           <xsl:text> LABEL="</xsl:text>
           <xsl:choose>
             <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
             <xsl:when test="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()">
               <xsl:value-of select="../../SimpleDisplay/SimpleTextItem[not(@count) or number(@count) &lt; 2][1]/text()"/>
             </xsl:when>
             <xsl:otherwise>
               <xsl:value-of select="$localOk"/>
             </xsl:otherwise>
           </xsl:choose>
           <xsl:text>" </xsl:text>
          <xsl:call-template name="gen_actionhrefimageforbind"/>
           <xsl:for-each select="ancestor::SimpleBind[1]">
             <xsl:call-template name="gen_bindtask"/>
           </xsl:for-each>
         </xsl:for-each>
      </xsl:if>  
  </xsl:template>
  
  
  <xsl:template name="find_bindtype">
      <xsl:variable name="typeVar">
        <xsl:call-template name="find_actiontype"/>       
      </xsl:variable>
      <xsl:text> TYPE="</xsl:text>
        <xsl:value-of select="$typeVar"/>
      <xsl:text>" </xsl:text>
  </xsl:template>
  
   
  <xsl:template name="gen_bindtask">
  <xsl:for-each select="./SimpleTask/*[1]"> 
    <xsl:choose> 
      <xsl:when test="self::SimpleGo"> 
          <xsl:if test="not(starts-with(@target,'callto:')) and not(starts-with(@static_target,'callto:')) and not(starts-with(@target,'mailto:')) and not(starts-with(@static_target,'mailto:'))">
            <xsl:text> TASK="GO" </xsl:text>
          </xsl:if>
          <xsl:call-template name="gen_bindattributes"/>
      </xsl:when>
      <xsl:when test="self::SimpleRefresh"> 
          <xsl:text> TASK="GOSUB" FRIEND="TRUE" DEST="#</xsl:text>
          <xsl:value-of select="generate-id()"/>
          <xsl:text>" </xsl:text>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>" </xsl:text>
        </xsl:if>
        <xsl:text>></xsl:text>
      </xsl:when>
      <xsl:when test="self::SimpleClear"> 
          <xsl:text> TASK="GOSUB" DEST="#</xsl:text>
          <xsl:value-of select="generate-id()"/>
          <xsl:text>" </xsl:text>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>" </xsl:text>
        </xsl:if>
      <xsl:text>></xsl:text>
      </xsl:when>
      <xsl:when test="self::SimplePrev"> 
        <xsl:text> TASK="PREV" </xsl:text>
          <xsl:if test="@icon">
            <xsl:text> ICON="</xsl:text>
              <xsl:value-of select="@icon"/>
            <xsl:text>" </xsl:text>
          </xsl:if>      
        <xsl:call-template name="gen_bindattributes"/>
      </xsl:when>
      <xsl:when test="self::SimpleSubmit"> 
          <xsl:if test="not(starts-with(@target,'callto:')) and not(starts-with(@static_target,'callto:')) and not(starts-with(@target,'mailto:')) and not(starts-with(@static_target,'mailto:'))">
            <xsl:text> TASK="GO" </xsl:text>
          </xsl:if>
          <xsl:if test="@icon">
            <xsl:text> ICON="</xsl:text>
              <xsl:value-of select="@icon"/>
            <xsl:text>" </xsl:text>
          </xsl:if>
          <xsl:call-template name="get_formtargetwithvariables"/> 
      </xsl:when>
      <xsl:when test="self::SimpleSwitch"> 
          <xsl:text> TASK="GO" DEST="#</xsl:text>
          <xsl:value-of select="concat(generate-id(),'sw$(',@name,':escape)')"/>
          <xsl:text>"></xsl:text>
      </xsl:when>
      <xsl:when test="self::SimpleExit or self::SimpleDisconnect"> 
          <xsl:text> TASK="GO" DEST="#</xsl:text>
          <xsl:value-of select="generate-id()"/>
          <xsl:text>" </xsl:text>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>" </xsl:text>
        </xsl:if>
      <xsl:text>></xsl:text>
      </xsl:when>
      <xsl:otherwise>
          <xsl:text> TASK="GO" DEST=""></xsl:text>
      </xsl:otherwise>
    </xsl:choose> 
  </xsl:for-each>
  </xsl:template>
  
   
  <xsl:template match="SimpleSpeech|SimpleAudio">
    <xsl:apply-templates/>
  </xsl:template>
   
  
  <xsl:template name="gen_bindattributes">
    <xsl:variable name="targetVar">
      <xsl:call-template name="find_target"/>
    </xsl:variable>
    <xsl:call-template name="gen_common_attr_href_action">
      <xsl:with-param name="needLabel" select="'false'"/>
    </xsl:call-template>    
    <xsl:choose>
      <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@static_target,'mailto:')">
        <xsl:text> TASK=GO DEST="mailto:</xsl:text>
        <xsl:value-of select="substring-after(@static_target,'mailto:')"/>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="starts-with(@static_target,'callto:')>0">
        <xsl:text> NUMBER="</xsl:text>
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@static_target,'callto:')"/>
        </xsl:call-template>
        <xsl:text>"</xsl:text>
        <xsl:text> TASK=CALL</xsl:text>
      </xsl:when>
      <xsl:when test="@static_target">
        <xsl:text> DEST="</xsl:text>
        <xsl:value-of select="@static_target"/>
        <xsl:text>"</xsl:text>
        <xsl:if test="boolean(not(@method)) or @method!='post'">
          <xsl:call-template name="gen_vars_href_action"/>
        </xsl:if>
        <xsl:if test="@method">
          <xsl:text> METHOD="</xsl:text>
          <xsl:value-of select="@method"/>
          <xsl:text>"</xsl:text>
          <xsl:if test="@method='post'">
            <xsl:call-template name="gen_postdata_href_action"/>
           </xsl:if>
        </xsl:if>
        <xsl:if test="@icon">
         <xsl:text> ICON="</xsl:text>
           <xsl:value-of select="@icon"/>
         <xsl:text>"</xsl:text>
        </xsl:if>
        <xsl:call-template name="gen_receive_vals"/>
        <xsl:call-template name="gen_return_task"/>
      </xsl:when>
      <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@target,'mailto:')">
                          <xsl:text> TASK=GO DEST="mailto:</xsl:text>
        <xsl:value-of select="substring-after(@target,'mailto:')"/>
        <xsl:text>" </xsl:text>
      </xsl:when>
      <xsl:when test="string-length(@number)>0">
        <xsl:text> NUMBER="</xsl:text>
        <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="@number"/>
        </xsl:call-template> 
        <xsl:text>"</xsl:text>
        <xsl:text> TASK=CALL</xsl:text>
      </xsl:when>
      <xsl:when test="starts-with(@target,'callto:')>0">
        <xsl:text> NUMBER="</xsl:text>
        <xsl:call-template name="cleanphonenumber">
            <xsl:with-param name="val" select="substring-after(@target,'callto:')"/>
        </xsl:call-template>
        <xsl:text>"</xsl:text>
        <xsl:text> TASK=CALL</xsl:text>
      </xsl:when>
      <xsl:otherwise>
        <xsl:text> DEST="</xsl:text>
        <xsl:value-of select="@target"/>
        <xsl:text>"</xsl:text>
        <xsl:if test="boolean(not(@method)) or @method!='post'">
          <xsl:call-template name="gen_vars_href_action"/>
        </xsl:if>
        <xsl:if test="@method">
          <xsl:text> METHOD="</xsl:text>
          <xsl:value-of select="@method"/>
          <xsl:text>"</xsl:text>
          <xsl:if test="@method='post'">
            <xsl:call-template name="gen_postdata_href_action"/>
           </xsl:if>
        </xsl:if>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>"</xsl:text>
        </xsl:if>
        <xsl:call-template name="gen_receive_vals"/>
        <xsl:call-template name="gen_return_task"/>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:text>></xsl:text>
  </xsl:template>
  
   
  <xsl:template name="gen_tasks">
    <xsl:for-each select="./*[1]"> 
    <xsl:choose> 
      <xsl:when test="self::SimpleGo"> 
          <xsl:if test="not(starts-with(@target,'callto:')) and not(starts-with(@static_target,'callto:'))">
            <xsl:text> TASK="GO" </xsl:text>
          </xsl:if>
          <xsl:call-template name="gen_actionhrefimage"/>
          <xsl:call-template name="gen_bindattributes"/>
      </xsl:when>
      <xsl:when test="self::SimpleRefresh"> 
          <xsl:text> TASK="GOSUB" DEST="#</xsl:text>
          <xsl:value-of select="generate-id()"/>
          <xsl:text>" </xsl:text>
           <xsl:call-template name="gen_actionhrefimage"/>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>" </xsl:text>
        </xsl:if>
        <xsl:text>></xsl:text>
      </xsl:when>
      <xsl:when test="self::SimpleClear"> 
          <xsl:text> TASK="GOSUB" RECEIVE=</xsl:text>
          <xsl:for-each select="./SimpleName">
            <xsl:value-of select="@name"/>
            <xsl:if test="position()!=last()">
              <xsl:text>;</xsl:text>
            </xsl:if>
          </xsl:for-each>
          <xsl:text> DEST="#</xsl:text>
          <xsl:value-of select="generate-id()"/>
          <xsl:text>" </xsl:text>
           <xsl:call-template name="gen_actionhrefimage"/>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>" </xsl:text>
        </xsl:if>
      <xsl:text>></xsl:text>
      </xsl:when>
      <xsl:when test="self::SimplePrev"> 
          <xsl:text> TASK="PREV" ></xsl:text>
      </xsl:when>
      <xsl:when test="self::SimpleSubmit"> 
          <xsl:if test="not(starts-with(@target,'callto:')) and not(starts-with(@static_target,'callto:'))">
            <xsl:text> TASK="GO" </xsl:text>
          </xsl:if>
          <xsl:call-template name="get_formtargetwithvariables"/> 
      </xsl:when>
      <xsl:when test="self::SimpleExit or self::SimpleDisconnect or self::SimpleReprompt"> 
          <xsl:text> TASK="GO" DEST="#</xsl:text>
          <xsl:value-of select="generate-id()"/>
          <xsl:text>" </xsl:text>
           <xsl:call-template name="gen_actionhrefimage"/>
        <xsl:if test="@icon">
          <xsl:text> ICON="</xsl:text>
            <xsl:value-of select="@icon"/>
          <xsl:text>" </xsl:text>
        </xsl:if>
      <xsl:text>></xsl:text>
      </xsl:when>
      <xsl:otherwise>
          <xsl:text> TASK="GO" DEST=""></xsl:text>
      </xsl:otherwise>
    </xsl:choose> 
  </xsl:for-each>
  </xsl:template>
  
  
  <xsl:template name="gen_exitdisconnectcards">
        <xsl:for-each select=".//SimpleTask/SimpleExit|.//SimpleTask/SimpleDisconnect"> 
        <DISPLAY name="{generate-id()}">
          <xsl:value-of select="$localexitmessage"/>
        </DISPLAY>
    </xsl:for-each>
  </xsl:template>
  
  
  
  <xsl:template name="gen_cardsforswitchcase">
        <xsl:for-each select=".//SimpleTask/SimpleSwitch/SimpleCase"> 
        <NODISPLAY NAME="{generate-id(..)}sw{@value}">
        <xsl:text>__LT__ACTION TYPE="ACCEPT" </xsl:text>
          <xsl:call-template name="gen_tasks"/>
        </NODISPLAY>
        </xsl:for-each>
  </xsl:template>
  
  
  <xsl:template name="gen_cardsforswitchdefault">
    <xsl:for-each select=".//SimpleTask/SimpleSwitch/SimpleDefault"> 
      <NODISPLAY NAME="{generate-id(..)}sw">
      <xsl:text>__LT__ACTION  TYPE="ACCEPT"</xsl:text>
        <xsl:call-template name="gen_tasks"/>
      </NODISPLAY>
    </xsl:for-each>
  </xsl:template>
  
  
  <xsl:template name="get_formtargetwithvariables"> 
    <xsl:param name="actionNode"/>
    <xsl:variable name="targetVar"><xsl:call-template name="find_target"/>
    </xsl:variable>
     <xsl:variable name="methodVar">
      <xsl:choose>
        <xsl:when test="@method">
          <xsl:value-of select="@method"/>
        </xsl:when>        
        <xsl:when test="ancestor-or-self::SimpleForm/@method">
          <xsl:value-of select="ancestor-or-self::SimpleForm/@method"/>
        </xsl:when>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="formTarget">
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
     <xsl:variable name="name">      
             <xsl:if test="boolean(normalize-space($actionNode)) and ($actionNode/@name)">
                 <xsl:value-of select="$actionNode/@name"/>             
             </xsl:if>           
     </xsl:variable>
     <xsl:variable name="value">      
              <xsl:choose>		     
		      <xsl:when test="boolean(normalize-space($actionNode)) and ($actionNode/@value)">
	                <xsl:value-of select="$actionNode/@value"/>  
                      </xsl:when>
                       <xsl:when test="boolean(normalize-space($actionNode)) and ($actionNode/@label)">
	                <xsl:value-of select="$actionNode/@label"/>             
		      </xsl:when>
	      </xsl:choose>            
     </xsl:variable>
     <xsl:variable name="isCached">
        <xsl:if test="boolean(string(normalize-space($name))) and boolean(string(normalize-space($value)))">
        <xsl:value-of select="p2g:reCacheURL($formTarget,$name,$value)"/>
	</xsl:if>
     </xsl:variable>     
    <xsl:variable name="namevaluepairsintarget" select="substring-after($formTarget,'?')"/>
   <xsl:choose>
      <xsl:when test="not(count(./SimpleName)>0) and boolean(ancestor-or-self::SimpleForm)">
        <xsl:text> DEST="</xsl:text>      
        <xsl:choose>
          <xsl:when test="$methodVar = 'post' or $methodVar='POST'">
            <xsl:call-template name="posttarget">
              <xsl:with-param name="formtarget" select="$formTarget"/>
            </xsl:call-template>
            <xsl:text>" METHOD=POST POSTDATA="</xsl:text>
            <xsl:if test="boolean(normalize-space($namevaluepairsintarget)) and string-length($namevaluepairsintarget)>0">
              <xsl:value-of select="$namevaluepairsintarget"/>
            </xsl:if>
            <xsl:for-each select="ancestor-or-self::SimpleForm/SimpleFormItem | ancestor-or-self::SimpleForm/SimpleFormSelect">
              <xsl:if test="position() != 1 or string-length($namevaluepairsintarget)>0">
                <xsl:text>__AMP__</xsl:text>
              </xsl:if>
              <xsl:call-template name="render-namevalues"/>
            </xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$formTarget"/>
        <xsl:choose>
          <xsl:when test="contains( $formTarget, '?' )">
            <xsl:variable name="targetTail" select="substring-after($formTarget, '?')"/>
            <xsl:for-each select="ancestor-or-self::SimpleForm/SimpleFormItem | ancestor-or-self::SimpleForm/SimpleFormSelect">             
              <xsl:if test="not((string-length($targetTail) = 0) and (position() = 1))">
                <xsl:text>__AMP__</xsl:text>
              </xsl:if>
              <xsl:call-template name="render-namevalues"/>
            </xsl:for-each>            
          </xsl:when>
          <xsl:otherwise>
            <xsl:text>?</xsl:text>
            <xsl:for-each select="ancestor-or-self::SimpleForm/SimpleFormItem | ancestor-or-self::SimpleForm/SimpleFormSelect">              
              <xsl:if test="position() != 1">
                <xsl:text>__AMP__</xsl:text>
              </xsl:if>
              <xsl:call-template name="render-namevalues"/>
            </xsl:for-each>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:text>__AMP__PAsubmit=true</xsl:text>
    <xsl:if test="not(boolean(normalize-space($isCached))) and ($actionNode and ($actionNode/@name and $actionNode/@value))">
        <xsl:value-of select="concat('__AMP__',$actionNode/@name,'=',p2g:encode(string($actionNode/@value)))"/>  
    </xsl:if>   
    <xsl:if test="count(ancestor-or-self::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
        <xsl:text>__AMP__PAMSelect=true</xsl:text>
    </xsl:if>
    <xsl:text>"></xsl:text>   
   </xsl:when> 
   <xsl:when test="count(./SimpleName)>0">
     <xsl:call-template name="render-dest-for-simplesubmit"/>     
   </xsl:when>
   <xsl:otherwise>
     <xsl:text> DEST="</xsl:text><xsl:value-of select="$formTarget"/>
     <xsl:text>"></xsl:text>
   </xsl:otherwise>
   </xsl:choose>
  </xsl:template> 
  
  <xsl:template name="render-namevalues">
    <xsl:variable name="idVarInside">
      <xsl:call-template name="find_key"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
        <xsl:value-of select="concat('_mselect', $idVarInside)"/>
        <xsl:text>=$(</xsl:text> 
        <xsl:value-of select="concat('_mselect', $idVarInside)"/>    
        <xsl:text>:esc)</xsl:text>
      </xsl:when>  
      <xsl:when test="@type = 'hidden' or @displaymode='hidden'">
        <xsl:value-of select="$idVarInside"/>
        <xsl:text>=</xsl:text>        
        <xsl:variable name="value"><xsl:call-template name="val_or_default"/></xsl:variable>
        <xsl:value-of select="p2g:encode(string($value))"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$idVarInside"/>
        <xsl:text>=$(</xsl:text>
        <xsl:value-of select="$idVarInside"/>
        <xsl:text>:esc)</xsl:text>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template> 
  
  
  <xsl:template name="render-dest-for-simplesubmit">
    <xsl:variable name="targetVar"><xsl:call-template name="find_target"/></xsl:variable>
    <xsl:variable name="formTarget">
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
    <xsl:variable name="namevaluepairsintarget" select="substring-after($formTarget,'?')"/>
    <xsl:text> DEST="</xsl:text>
       <xsl:choose>
         <xsl:when test="@method = 'post' or @method='POST'">
            <xsl:call-template name="posttarget">
              <xsl:with-param name="formtarget" select="$formTarget"/>
            </xsl:call-template>
            <xsl:text>" METHOD=POST POSTDATA="</xsl:text>
            <xsl:if test="boolean(normalize-space($namevaluepairsintarget)) and string-length($namevaluepairsintarget)>0">
              <xsl:value-of select="$namevaluepairsintarget"/>
            </xsl:if>
            <xsl:for-each select="./SimpleName">
              <xsl:if test="position() != 1 or string-length($namevaluepairsintarget)>0">
                <xsl:text>__AMP__</xsl:text>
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
         </xsl:when>
         <xsl:otherwise>
           <xsl:value-of select="$formTarget"/>
           <xsl:choose>
             <xsl:when test="contains( $formTarget, '?' )">
               <xsl:variable name="targetTail" select="substring-after($formTarget, '?')"/>
               <xsl:for-each select="SimpleName">
                 <xsl:if test="not((string-length($targetTail) = 0) and (position() = 1))">
                   <xsl:text>__AMP__</xsl:text>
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
             </xsl:when>
             <xsl:otherwise>
               <xsl:text>?</xsl:text>
               <xsl:for-each select="SimpleName">
                 <xsl:if test="position() != 1">
                  <xsl:text>__AMP__</xsl:text>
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
             </xsl:otherwise>
           </xsl:choose>
         </xsl:otherwise>
       </xsl:choose>                     
       <xsl:choose>    
      <xsl:when test="(@name and @value)">
        <xsl:text>__AMP__</xsl:text><xsl:value-of select="concat(@name,'=')"/><xsl:value-of select="p2g:encode(string(@value))"/>
      </xsl:when>
      <xsl:when test="(@name and @label)">
        <xsl:text>__AMP__</xsl:text><xsl:value-of select="concat(@name,'=')"/>        
         <xsl:value-of select="p2g:encode(string(@label))"/>        
      </xsl:when>
    </xsl:choose>    
    <xsl:if test="count(ancestor-or-self::SimpleForm/SimpleFormSelect[@multiple='true' or @type='checkbox' ])>0">
        <xsl:text>__AMP__PAMSelect=true</xsl:text>
    </xsl:if>
    <xsl:text>"></xsl:text>   
  </xsl:template>
  
  <xsl:template name="posttarget">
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
  
  <xsl:template name="cleanphonenumber">
      <xsl:param name="val"/>
      <xsl:variable name="phoneNum" select="translate($val,'    ()-.','')"/>
      <xsl:value-of select="$phoneNum"/>
  </xsl:template>


  
  
<xsl:template match="SimpleForm[@layout='serial']"> 
  <xsl:variable name="formid" select="generate-id()"/>
  <NODISPLAY>
    <xsl:call-template name="gen_nameattribute_form"/>      
    <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO DEST="#</xsl:text>      
      <xsl:value-of select="$formid"/>
    <xsl:text>" VARS=</xsl:text>
          <xsl:for-each select="(SimpleFormItem|SimpleFormSelect)[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss']">
            <xsl:variable name="idVarInside">
              <xsl:call-template name="find_key"/>
            </xsl:variable>
            <xsl:if test="not(@type='hidden') and not(@displaymode='hidden')">
            <xsl:if test="position() != 1">
              <xsl:text>__AMP__</xsl:text>
            </xsl:if>
            <xsl:choose>              
              <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox')">
                <xsl:value-of select="concat('_mselect', $idVarInside)"/>
                <xsl:text>=</xsl:text> 
                <xsl:variable name="val_or_default">
                   <xsl:call-template name="val_or_default"/>
                </xsl:variable>
                <xsl:value-of select="p2g:encode($val_or_default)"/>
                
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of select="$idVarInside"/>
                <xsl:text>=</xsl:text>
                <xsl:variable name="val_or_default">
                   <xsl:call-template name="val_or_default"/>
                </xsl:variable>
                <xsl:value-of select="p2g:encode($val_or_default)"/>
                
              </xsl:otherwise>
            </xsl:choose>
            </xsl:if>
          </xsl:for-each>
    <xsl:text>></xsl:text>
  </NODISPLAY>
  
  <DISPLAY NAME="{generate-id()}">
  
  <xsl:if test="count(SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleText|SimpleTextField) > 1">
    <xsl:text>__LT__ACTION TYPE="ACCEPT" TASK="GO" LABEL="NEXT" DEST="#input1"></xsl:text>
  </xsl:if>
  <xsl:if test="count(SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleText|SimpleTextField) &lt; 1">
    <xsl:text>__LT__ACTION TYPE="ACCEPT" LABEL="Submit" DEST="#input</xsl:text>
    <xsl:value-of select="count(SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleText|SimpleTextField)+1"/>
    <xsl:text>"></xsl:text>
  </xsl:if>
  
        <xsl:call-template name="gen_headertitletextitem"/>        
      <xsl:call-template name="findTitle_NeedTitle"/>
      <xsl:for-each select="SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleText|SimpleTextField|SimpleTextItem">
      <xsl:variable name="idVar">
       <xsl:call-template name="find_name"/>
      </xsl:variable>
        <xsl:if test="position()=1">
          <xsl:choose><xsl:when test="local-name(.)='SimpleFormItem' or local-name(.)='SimpleFormSelect'">
                    <xsl:for-each select="SimpleTextItem|text()|SimpleTitle">
                     <xsl:value-of select="."/>
                    </xsl:for-each>
                    <xsl:text>__LT__BR></xsl:text>
                    <xsl:text>__LT__A TASK="GO" DEST="#</xsl:text>      
                    <xsl:value-of select="concat('input',position())"/>
                    <xsl:text>"></xsl:text>
                     <xsl:value-of select="concat('$',$idVar)"/>
                     <xsl:text>__LT__/A></xsl:text>
                    </xsl:when>
                    <xsl:otherwise><xsl:apply-templates/></xsl:otherwise>
                    </xsl:choose>
        </xsl:if>
      </xsl:for-each>
  </DISPLAY>
  <xsl:call-template name="gen_submitnodisplaycard">
    <xsl:with-param name="node" select="."/>
  </xsl:call-template>
  <xsl:apply-templates select="SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleFormSelect|SimpleText|SimpleTextItem|SimpleTextField" mode="serial"/> 
</xsl:template>


<xsl:template match="SimpleFormItem" mode="serial">
  <xsl:variable name="idVar">
    <xsl:call-template name="find_name"/>
  </xsl:variable>
  <xsl:variable name="keyVar">
    <xsl:call-template name="find_key"/>
  </xsl:variable>
  
  
  <xsl:variable name="titleVar">
    <xsl:call-template name="findTitle_FormFieldsTitle"/>
  </xsl:variable>
  <xsl:variable name="posttitlemode">
    <xsl:call-template name="posttitlemode"/>
  </xsl:variable>
  <xsl:if test="not(@type='hidden') and not(@displaymode='hidden')">
    <ENTRY NAME="input{position()}"> 
      <xsl:if test="boolean(normalize-space($keyVar))"> 
        <xsl:attribute name="KEY">
          <xsl:value-of select="$keyVar"/>
        </xsl:attribute>
      </xsl:if>
      <xsl:call-template name="gen_markable_bookmark"/>
      <xsl:call-template name="gen_formitemattributes"/>
      <xsl:apply-templates select="SimpleAction|Action|SimpleBind"/>
        <xsl:if test="position()!=last()">
          <xsl:text>__LT__ACTION TYPE="ACCEPT" TASK="GO" LABEL="NEXT" DEST="</xsl:text>
          <xsl:value-of select="concat('#input',position()+1)"/>
          <xsl:text>"></xsl:text>
        </xsl:if>
        <xsl:if test="position()=last()">
          <xsl:text>__LT__ACTION TYPE="ACCEPT" TASK="GO" LABEL="Submit" DEST="</xsl:text>
          <xsl:value-of select="concat('#input',position()+1)"/>
          <xsl:text>"></xsl:text>
        </xsl:if>
        <xsl:if test="position()=last()">
          <xsl:apply-templates select="ancestor::SimpleForm/Action|ancestor::SimpleForm/SimpleAction|ancestor::SimpleForm/SimpleBind"/>
        </xsl:if>
      <xsl:call-template name="gen_simpletimer"/>
 
       <xsl:if test="boolean(normalize-space($titleVar))">
         <xsl:call-template name="pretitlemode"/>
         <xsl:copy-of select="$titleVar"/>
            <xsl:choose><xsl:when test="boolean(normalize-space($posttitlemode))"><xsl:value-of select="$posttitlemode"/></xsl:when>
             <xsl:when test="@mode or @wrapmode or ../@mode or ../@wrapmode">
             </xsl:when>
             <xsl:otherwise>
             <xsl:if test="normalize-space(child::text()) or child::dollar or child::SimpleHelp">
               <xsl:text>__LT__BR></xsl:text>
             </xsl:if>
             </xsl:otherwise>
            </xsl:choose>
       </xsl:if>
      <xsl:call-template name="wrapmode">
        <xsl:with-param name="node" select="."/>
      </xsl:call-template>
     <xsl:apply-templates select="*[local-name(.) !='SimpleTitle' and local-name(.) != 'SimpleAction' and local-name(.) != 'Action' and local-name(.)!='SimpleBind' and local-name(.) !='SimpleGrammar' and local-name(.) != 'SimpleDTMF']|dollar|text()"/>
    <xsl:text> </xsl:text>
    </ENTRY>
  </xsl:if>
</xsl:template>


<xsl:template match="SimpleFormSelect" mode="serial"> 
  <xsl:variable name="idVar">
    <xsl:call-template name="find_name"/>
  </xsl:variable>
  <xsl:variable name="keyVar">
    <xsl:call-template name="find_key"/>
  </xsl:variable>

  
  
  <xsl:variable name="uniqueName" select="concat(generate-id(),'_', $keyVar)"/>
  
  <xsl:variable name="elementName" select="concat('input', position())"/>
  <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
    
    <NODISPLAY name="{$elementName}">
      <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO DEST="#</xsl:text>
      <xsl:value-of select="concat('orig',$elementName)"/>
      <xsl:text>" VARS="</xsl:text>
      <xsl:for-each select="descendant::SimpleFormOption[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss']">
        <xsl:choose>
          <xsl:when test="boolean(@selected) and @selected='true'">
            <xsl:value-of select="concat( 'value',$uniqueName, position(),'=',@value, '__AMP__' )"/>
            <xsl:value-of select="concat( $uniqueName, '_', position(), '=*')"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="concat( $uniqueName, '_', position(), '=+')"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:if test="not(position()=last())">
          <xsl:text>__AMP__</xsl:text>
        </xsl:if>
      </xsl:for-each>
      <xsl:text>"></xsl:text>
    </NODISPLAY>
  </xsl:if>
  
    <xsl:variable name="titleVar">
      <xsl:call-template name="findTitle_FormFieldsTitle"/>
    </xsl:variable>
  <CHOICE>
    <xsl:choose>
      <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
        <xsl:attribute name="IKEY">
          <xsl:value-of select="concat($keyVar,'_index')"/>
        </xsl:attribute>
      </xsl:when>
      <xsl:otherwise>
         <xsl:call-template name="gen_idefault_ikey"/>
      </xsl:otherwise>
    </xsl:choose>
      <xsl:if test="boolean(normalize-space($keyVar))">
        <xsl:attribute name="KEY">
          <xsl:value-of select="$keyVar"/>
        </xsl:attribute>
      </xsl:if>
      <xsl:call-template name="gen_titleattribute"/>
      <xsl:call-template name="value_or_default"/>
      <xsl:if test="@dtmf">
        <xsl:attribute name="METHOD">
          <xsl:choose>
            <xsl:when test="@dtmf='true'">
              <xsl:text>NUMBER</xsl:text>
            </xsl:when>
            <xsl:when test="@dtmf='false'">
              <xsl:text>ALPHA</xsl:text>
            </xsl:when>
            <xsl:otherwise>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:attribute>
      </xsl:if>
    <xsl:call-template name="gen_markable_bookmark"/>
    <xsl:attribute name="NAME">
      <xsl:choose>
        <xsl:when test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
          <xsl:value-of select="concat('orig', $elementName)"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$elementName"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:attribute>
    <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO DEST="#</xsl:text>
      <xsl:value-of select="concat('input',position()+1)"/>
    <xsl:text>" LABEL="</xsl:text>
    <xsl:choose>
      <xsl:when test="position()=last()">
        <xsl:text>Submit</xsl:text>
      </xsl:when>
      <xsl:when test="position()!=last()">
        <xsl:text>NEXT</xsl:text>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$localOk"/>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:text>"</xsl:text>
    
    
    <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
      <xsl:text> VARS="_mselect</xsl:text>
      <xsl:value-of select="concat($keyVar, '=')"/>
      <xsl:for-each select="descendant::SimpleFormOption[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss']">
        <xsl:text>$</xsl:text>
        <xsl:value-of select="concat( 'value',$uniqueName, position())"/>
        <xsl:if test="position()!=last()">
          <xsl:text>;</xsl:text>
        </xsl:if>
      </xsl:for-each>
      <xsl:text>"</xsl:text>
    </xsl:if>
    <xsl:text>></xsl:text>
    <xsl:if test="position()=last()">
      <xsl:apply-templates select="ancestor::SimpleForm/Action|ancestor::SimpleForm/SimpleAction|ancestor::SimpleForm/SimpleBind"/>
    </xsl:if>
    <xsl:apply-templates select="Action|SimpleAction|SimpleBind"/>
			
    <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
      <xsl:text>__LT__ACTION TYPE=SOFT1 TASK=GO LABEL=</xsl:text>
      <xsl:value-of select="$localPick"/>
      <xsl:text> DEST="#</xsl:text>
      <xsl:value-of select="concat($uniqueName,'_select')"/>
      <xsl:text>" VARS="</xsl:text>
      <xsl:value-of select="concat($uniqueName,'_key=')"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat($keyVar, '_index__AMP__')"/>
      <xsl:value-of select="concat($uniqueName,'_value=')"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="$keyVar"/>
      <xsl:text>"></xsl:text>
    </xsl:if>
   
        <xsl:call-template name="gen_headertitletextitem"/>     
    <xsl:if test="boolean(normalize-space($titleVar))">
      <xsl:copy-of select="$titleVar"/>
    </xsl:if>
    
    <xsl:call-template name="generate_simplehref_with_button"/>
    <xsl:call-template name="gen_simpletimer"/>

    <xsl:apply-templates select="descendant::SimpleFormOption[(not(@modality) and not(@deviceclass)) or contains(@deviceclass,'microbrowser') or @modality='ss']|text()|dollar|SimpleFormSelect|SimpleOptGroup|SimpleHref|SimpleValue|SimpleStrong|SimpleEm|SimpleImage|SimpleHelp|SimpleTextItem">
  <xsl:with-param name="uniqueName" select="$uniqueName"/>
    </xsl:apply-templates>
  </CHOICE>

  
  <xsl:if test="(boolean(@multiple) and @multiple='true') or (@type and @type='checkbox') ">
    <DISPLAY name="{$uniqueName}_select">
      <xsl:call-template name="gen_markable_bookmark"/>
      <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO LABEL="</xsl:text>
      <xsl:value-of select="$localYes"/>
      <xsl:text>" </xsl:text>
      <xsl:value-of select="concat('DEST=#', 'orig', $elementName)"/>
      <xsl:text> VARS="</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_')"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_key', '=*__AMP__')"/>

      <xsl:value-of select="concat('value', $uniqueName)"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_key', '=')"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat( $uniqueName, '_value')"/>

      <xsl:text>"></xsl:text>

      <xsl:text>__LT__ACTION TYPE=SOFT1 TASK=GO LABEL="</xsl:text>
      <xsl:value-of select="$localNo"/>
      <xsl:text>" </xsl:text>
      <xsl:value-of select="concat('DEST=#', 'orig', $elementName)"/>
      <xsl:text> VARS="</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_')"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_key', '=+__AMP__')"/>

      <xsl:value-of select="concat('value', $uniqueName)"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_key', '=')"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat( $uniqueName, '_value')"/>

      <xsl:text>"></xsl:text>

      <xsl:text>__LT__ACTION TYPE=SOFT1 TASK=GO LABEL="</xsl:text>
      <xsl:value-of select="$localNo"/>
      <xsl:text>" </xsl:text>
      <xsl:value-of select="concat('DEST=#', 'orig', $elementName)"/>
      <xsl:text> VARS="</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_')"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_key', '=+__AMP__')"/>

      <xsl:value-of select="concat('value', $uniqueName)"/>
      <xsl:text>$</xsl:text>
      <xsl:value-of select="concat($uniqueName, '_key', '=')"/>

      <xsl:text>"></xsl:text>
      <xsl:text>__LT__LINE></xsl:text>
      <xsl:value-of select="$localselectconfirm"/>
    </DISPLAY>
  </xsl:if>
</xsl:template>


<xsl:template match="SimpleText|SimpleTextField|SimpleTextItem" mode="serial">
        
        <xsl:variable name="titleVar">
          <xsl:call-template name="findTitle_FormFieldsTitle"/>
        </xsl:variable>
        <xsl:variable name="posttitlemode">
          <xsl:call-template name="posttitlemode"/>
        </xsl:variable>
      <DISPLAY NAME="input{position()}">
      <xsl:call-template name="gen_titleattribute"/>
        <xsl:call-template name="gen_markable_bookmark"/>
        <xsl:apply-templates select="Action[not(@task='reset') and not(@task='refresh')]|SimpleAction[not(@task='reset') and not(@task='refresh')]|SimpleBind"/>
        <xsl:if test="position()!=last()">
          <xsl:text>__LT__ACTION TYPE="ACCEPT" TASK="GO" LABEL="NEXT" DEST="</xsl:text>
          <xsl:value-of select="concat('#input',position()+1)"/>
          <xsl:text>"></xsl:text>
        </xsl:if>
        <xsl:if test="position()=last()">
          <xsl:text>__LT__ACTION TYPE="ACCEPT" TASK="GO" LABEL="Submit" DEST="</xsl:text>
          <xsl:value-of select="concat('#input',position()+1)"/>
          <xsl:text>"></xsl:text>
        </xsl:if>
        <xsl:if test="position()=last()">
          <xsl:apply-templates select="ancestor::SimpleForm/Action|ancestor::SimpleForm/SimpleAction|ancestor::SimpleForm/SimpleBind"/>
        </xsl:if>
        <xsl:call-template name="gen_simpletimer"/>
         
        <xsl:if test="boolean(normalize-space($titleVar))">
          <xsl:call-template name="pretitlemode"/>
          <xsl:copy-of select="$titleVar"/>
            <xsl:choose><xsl:when test="boolean(normalize-space($posttitlemode))"><xsl:value-of select="$posttitlemode"/></xsl:when>
             <xsl:when test="@mode or @wrapmode">
             </xsl:when>
             <xsl:otherwise>
             <xsl:text>__LT__BR></xsl:text>
             </xsl:otherwise>
            </xsl:choose>
        </xsl:if>
        <xsl:choose>
          <xsl:when test="@mode ='nowrap'">__LT__LINE></xsl:when>
          <xsl:when test="@mode ='wrap'">__LT__WRAP></xsl:when>
          <xsl:when test="@wrapmode ='nowrap'">__LT__LINE></xsl:when>
          <xsl:when test="@wrapmode ='wrap'">__LT__WRAP></xsl:when>
          <xsl:otherwise/>
        </xsl:choose>
        <xsl:apply-templates select="SimpleTextItem|SimpleHelp|SimpleHref|SimpleImage|SimpleTable|SimplePhone|SimpleSpeech|SimpleAudio|SimpleValue|dollar|text()"/>
      </DISPLAY>      
</xsl:template>


<xsl:template name="gen_submitnodisplaycard">
  <xsl:param name="node"/>
 <xsl:for-each select="$node">
  <xsl:variable name="idVar">
    <xsl:call-template name="find_name"/>
  </xsl:variable>
  <xsl:variable name="formtarget">
    <xsl:call-template name="find_target"/>
  </xsl:variable>
 <xsl:if test="boolean(normalize-space($formtarget)) or SimpleFormSelect[@multiple='true' or @type='checkbox' ]">
  <NODISPLAY>
    <xsl:attribute name="NAME">
      <xsl:value-of select="concat('input', count(SimpleFormItem[not(@type='hidden') and not(@displaymode='hidden')]|SimpleText|SimpleFormSelect|SimpleTextItem) + 1)"/>
    </xsl:attribute>
    <xsl:text>__LT__ACTION TYPE=ACCEPT TASK=GO LABEL="</xsl:text>
    <xsl:value-of select="$localSend"/>
    <xsl:text>" </xsl:text>
    <xsl:call-template name="render-formtarget-withvariables">
      <xsl:with-param name="formnode" select="."/>         
      <xsl:with-param name="formTarget" select="$formtarget"/>
      <xsl:with-param name="idVar" select="$idVar"/>
    </xsl:call-template>
 </NODISPLAY>
 </xsl:if>
</xsl:for-each>
</xsl:template>


<xsl:template match="SimpleHeader/SimpleHref|SimpleFooter/SimpleHref">
  <xsl:text>__LT__ACTION TYPE="SOFT1" LABEL="</xsl:text>
  <xsl:choose>
    <xsl:when test="@label"><xsl:value-of select="@label"/></xsl:when>
    <xsl:when test="normalize-space(.)"><xsl:value-of select="normalize-space(.)"/></xsl:when>
    <xsl:otherwise><xsl:value-of select="$localOk"/> </xsl:otherwise>
  </xsl:choose>
  <xsl:text>" </xsl:text>
  <xsl:choose>
    <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@static_target,'mailto:')">
      <xsl:text> TASK=GO DEST="mailto:</xsl:text>
      <xsl:value-of select="substring-after(@static_target,'mailto:')"/>
      <xsl:text>" </xsl:text>
    </xsl:when>
    <xsl:when test="starts-with(@static_target,'callto:')>0">
      <xsl:text> NUMBER="</xsl:text>
      <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@static_target,'callto:')"/>
      </xsl:call-template>
      <xsl:text>" </xsl:text>
      <xsl:text> TASK=CALL </xsl:text>
    </xsl:when>
    <xsl:when test="@static_target">
      <xsl:text> DEST="</xsl:text>
      <xsl:value-of select="@static_target"/>
      <xsl:text>"</xsl:text>
      <xsl:text> TASK=GO </xsl:text>
      <xsl:if test="boolean(not(@method)) or @method!='post'">
        <xsl:call-template name="gen_vars_href_action"/>
      </xsl:if>
      <xsl:if test="@method">
        <xsl:text> METHOD="</xsl:text>
        <xsl:value-of select="@method"/>
        <xsl:text>"</xsl:text>
        <xsl:if test="@method='post'">
          <xsl:call-template name="gen_postdata_href_action"/>
         </xsl:if>
      </xsl:if>
      <xsl:call-template name="gen_receive_vals"/>
      <xsl:call-template name="gen_return_task"/>
    </xsl:when>
    <xsl:when test="contains($logicalDevice,'HDML_EZMAIL') and starts-with(@target,'mailto:')">
      <xsl:text> TASK=GO DEST="mailto:</xsl:text>
      <xsl:value-of select="substring-after(@target,'mailto:')"/>
      <xsl:text>" </xsl:text>
    </xsl:when>
    <xsl:when test="string-length(@number)>0">
      <xsl:text> NUMBER="</xsl:text>
      <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="@number"/>
      </xsl:call-template>
      <xsl:text>"</xsl:text>
      <xsl:text> TASK=CALL </xsl:text>
    </xsl:when>
    <xsl:when test="starts-with(@target,'callto:')>0">
      <xsl:text> NUMBER="</xsl:text>
      <xsl:call-template name="cleanphonenumber">
              <xsl:with-param name="val" select="substring-after(@target,'callto:')"/>
      </xsl:call-template> 
      <xsl:text>"</xsl:text>
      <xsl:text> TASK=CALL </xsl:text>
    </xsl:when>
    <xsl:when test="@task">
      <xsl:if test="@task!='return' and @task!='cancel' and @task!='noop' and @task!='prev'">
        <xsl:text> DEST="</xsl:text>
        <xsl:value-of select="@target"/>
        <xsl:text>"</xsl:text>
      </xsl:if>
      <xsl:text> TASK=</xsl:text>
      <xsl:choose>
        <xsl:when test="@task='reset' or @task='refresh'">
          <xsl:text>GO </xsl:text>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="@task"/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:if test="boolean(not(@method)) or @method!='post'">
        <xsl:call-template name="gen_vars_href_action"/>
      </xsl:if>
      <xsl:if test="@method">
        <xsl:text> METHOD="</xsl:text>
        <xsl:value-of select="@method"/>
        <xsl:text>"</xsl:text>
        <xsl:if test="@method='post'">
          <xsl:call-template name="gen_postdata_href_action"/>
        </xsl:if>
      </xsl:if>
      <xsl:call-template name="gen_receive_vals"/>
      <xsl:call-template name="gen_return_task"/>
    </xsl:when>
    <xsl:otherwise>
      <xsl:text> DEST="</xsl:text>
      <xsl:value-of select="@target"/>
      <xsl:text>"</xsl:text>
      <xsl:text> TASK=GO</xsl:text>
      <xsl:if test="boolean(not(@method)) or @method!='post'">
        <xsl:call-template name="gen_vars_href_action"/>
      </xsl:if>
      <xsl:if test="@method">
        <xsl:text> METHOD="</xsl:text>
        <xsl:value-of select="@method"/>
        <xsl:text>"</xsl:text>
        <xsl:if test="@method='post'">
          <xsl:call-template name="gen_postdata_href_action"/>
         </xsl:if>
      </xsl:if>
      <xsl:call-template name="gen_receive_vals"/>
      <xsl:call-template name="gen_return_task"/>
    </xsl:otherwise>
  </xsl:choose>
  <xsl:text>></xsl:text>
</xsl:template>




</xsl:stylesheet>
