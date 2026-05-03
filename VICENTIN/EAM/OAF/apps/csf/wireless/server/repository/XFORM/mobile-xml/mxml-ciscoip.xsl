 <!-- $Header: mxml-ciscoip.xsl 120.0.12010000.1 2009/07/24 13:19:40 htank noship $-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:p2g="http://www.oracle.com/XSL/Transform/java/oracle.panama.core.xform.XSLJava" version="1.0" exclude-result-prefixes="p2g">
   <xsl:output method="xml" encoding="UTF-8"/>
  <xsl:template match="*">
       <xsl:if test="preceding-sibling::*">
           <xsl:text> </xsl:text>
       </xsl:if>
       <xsl:value-of select="normalize-space(.)"/>
  </xsl:template>
  <xsl:template match="/">
        <xsl:apply-templates select="//SimpleResult"/>
  </xsl:template>
  <xsl:template match="SimpleContainer">
       <xsl:apply-templates select="SimpleText|SimpleMenu|SimpleForm|SimpleTable"/>               
  </xsl:template>
  <xsl:template match="SimpleForm">
       <CiscoIPPhoneInput>
           <xsl:call-template name="render-title"/>
           <xsl:call-template name="render-text-prompt"/>
           <xsl:call-template name="render-form-target"/>
           <xsl:call-template name="render-formitem"/>          
	   <xsl:call-template name="render-actions-form"/>
       </CiscoIPPhoneInput>                   
  </xsl:template>
  <xsl:template match="SimpleForm[not(SimpleFormItem) and not(SimpleFormSelect)]">
  </xsl:template>
  <xsl:template match="SimpleMenu">
       <xsl:choose>
           <xsl:when test="descendant::SimpleMenuItem/SimpleTextItem[@tag='phone' or @tag='name' or @tag='display' or @tag='email']">	     
	       <CiscoIPPhoneDirectory>
                   <xsl:call-template name="render-title"/>
                   <xsl:call-template name="render-text-prompt"/>
		   <xsl:call-template name="render-menuitem-as-directory"/>
		   <xsl:call-template name="render-actions-directory"/>
               </CiscoIPPhoneDirectory>
	   </xsl:when>
	   <xsl:otherwise>	   
               <CiscoIPPhoneMenu>
                   <xsl:call-template name="render-title"/>
                   <xsl:call-template name="render-text-prompt"/>
                   <xsl:call-template name="render-menuitem"/>
	           <xsl:call-template name="render-action-menuitem"/>
               </CiscoIPPhoneMenu>
           </xsl:otherwise>
       </xsl:choose>
  </xsl:template>
  <xsl:template match="SimpleMenu[@title='Setup']">
  </xsl:template>
  <xsl:template match="SimpleResult">
      <xsl:apply-templates match="SimpleContainer"/>
  </xsl:template>
  <xsl:template match="SimpleText">
       <CiscoIPPhoneText>
           <xsl:call-template name="render-title"/>
           <xsl:call-template name="render-text-prompt"/>
           <xsl:call-template name="render-text"/>
	   <xsl:call-template name="render-actions"/>
       </CiscoIPPhoneText>                   
  </xsl:template>
  <xsl:template match="text()">
       <xsl:value-of select="normalize-space(.)"/>
  </xsl:template>
  <xsl:template name="find_target">
      <xsl:variable name="targetVar">
        <xsl:choose>         
          <xsl:when test="boolean(@static_target) and string-length(@static_target)>0">
            <xsl:value-of select="@static_target"/>
          </xsl:when>          
          <xsl:otherwise>
            <xsl:value-of select="@target"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:value-of select="$targetVar"/>
  </xsl:template>
  <xsl:template name="render-action-menuitem">
        <xsl:for-each select="SimpleAction|SimpleBind">
	    <xsl:choose>
       	        <xsl:when test="self::SimpleAction">	
		    <xsl:variable name="target"><xsl:call-template name="find_target"/></xsl:variable>
		    <xsl:if test="not(contains($target,'#'))">
		        <MenuItem>
			    <Name><xsl:value-of select="@label"/></Name>
			    <URL><xsl:call-template name="find_target"/></URL>
		        </MenuItem>
		    </xsl:if>
		</xsl:when>
		<xsl:otherwise>
		    <xsl:variable name="target">
		       <xsl:for-each select="./SimpleTask/*[1]">
		           <xsl:call-template name="find_target"/>
		       </xsl:for-each>
		    </xsl:variable>
		    <xsl:if test="not(contains($target,'#'))">
        		    <MenuItem>
	        		<Name><xsl:value-of select="SimpleDisplay/SimpleTextItem"/></Name>
		        	<URL><xsl:value-of select="$target"/></URL>
        		    </MenuItem>
		    </xsl:if>
		</xsl:otherwise>
	    </xsl:choose>
        </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-actions">
        <xsl:for-each select="SimpleAction|SimpleBind|../SimpleAction|../SimpleBind">
	    <xsl:choose>
       	        <xsl:when test="self::SimpleAction">	
		    <xsl:variable name="target"><xsl:call-template name="find_target"/></xsl:variable>
		    <xsl:if test="not(contains($target,'#'))">
		        <SoftKeyItem>
			    <Name><xsl:value-of select="@label"/></Name>
			    <URL><xsl:call-template name="find_target"/></URL>
			    <Position><xsl:value-of select="position()"/></Position>
		        </SoftKeyItem>
		    </xsl:if>
		</xsl:when>
		<xsl:otherwise>
		    <xsl:variable name="target">
		       <xsl:for-each select="./SimpleTask/*[1]">
		           <xsl:call-template name="find_target"/>
		       </xsl:for-each>
		    </xsl:variable>
		    <xsl:if test="not(contains($target,'#'))">
        		    <SoftKeyItem>
	        		<Name><xsl:value-of select="SimpleDisplay/SimpleTextItem"/></Name>
		        	<URL><xsl:value-of select="$target"/></URL>
				<Position><xsl:value-of select="position()"/></Position>
        		    </SoftKeyItem>
		    </xsl:if>
		</xsl:otherwise>
	    </xsl:choose>
        </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-actions-directory">
        <SoftKeyItem>
	    <Name>Dial</Name>
	    <URL>SoftKey:Dial</URL>
	    <Position>1</Position>
        </SoftKeyItem>
	<SoftKeyItem>
	    <Name>EditDial</Name>
	    <URL>SoftKey:EditDial</URL>
	    <Position>2</Position>
        </SoftKeyItem>
	<SoftKeyItem>
	    <Name>Exit</Name>
	    <URL>SoftKey:Cancel</URL>
	    <Position>3</Position>
        </SoftKeyItem>
        <xsl:for-each select="SimpleAction|SimpleBind|../SimpleAction|../SimpleBind">
	    <xsl:choose>
       	        <xsl:when test="self::SimpleAction">	
		    <xsl:variable name="target"><xsl:call-template name="find_target"/></xsl:variable>
		    <xsl:if test="not(contains($target,'#'))">		       
	                 <SoftKeyItem>
			    <Name><xsl:value-of select="@label"/></Name>
			    <URL><xsl:call-template name="find_target"/></URL>
			    <Position><xsl:value-of select="number(position()+3)"/></Position>
                         </SoftKeyItem>
		    </xsl:if>
		</xsl:when>
		<xsl:otherwise>
		    <xsl:variable name="target">
		       <xsl:for-each select="./SimpleTask/*[1]">
		           <xsl:call-template name="find_target"/>
		       </xsl:for-each>
		    </xsl:variable>
		    <xsl:if test="not(contains($target,'#'))">		   
			    <SoftKeyItem>
	        		<Name><xsl:value-of select="SimpleDisplay/SimpleTextItem"/></Name>
		        	<URL><xsl:value-of select="$target"/></URL>
				<Position><xsl:value-of select="number(position()+3)"/></Position>
        		    </SoftKeyItem>
		    </xsl:if>
		</xsl:otherwise>
	    </xsl:choose>
        </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-actions-form">
        <SoftKeyItem>
	    <Name>Submit</Name>
	    <URL>SoftKey:Submit</URL>
	    <Position>1</Position>
        </SoftKeyItem>
	<SoftKeyItem>
	    <Name>&lt;&lt;</Name>
	    <URL>SoftKey:&lt;&lt;</URL>
	    <Position>2</Position>
        </SoftKeyItem>
	<SoftKeyItem>
	    <Name>Cancel</Name>
	    <URL>SoftKey:Cancel</URL>
	    <Position>3</Position>
        </SoftKeyItem>
        <xsl:for-each select="descendant::SimpleAction|descendant::SimpleBind|../SimpleAction|../SimpleBind">
	    <xsl:choose>
       	        <xsl:when test="self::SimpleAction">	
		    <xsl:variable name="target"><xsl:call-template name="find_target"/></xsl:variable>
		    <xsl:if test="not(contains($target,'#'))">
		        <SoftKeyItem>
			    <Name><xsl:value-of select="@label"/></Name>
			    <xsl:choose>
			        <xsl:when test="normalize-space($target)">
				    <URL><xsl:value-of select="$target"/></URL>
				</xsl:when>
				<xsl:otherwise>
				    <URL>SoftKey:Submit</URL>
				</xsl:otherwise>
			    </xsl:choose>			    
			    <Position><xsl:value-of select="number(position()+3)"/></Position>
		        </SoftKeyItem>
		    </xsl:if>
		</xsl:when>
		<xsl:otherwise>
		    <xsl:variable name="target">
		       <xsl:for-each select="./SimpleTask/*[1]">
		           <xsl:call-template name="find_target"/>
		       </xsl:for-each>
		    </xsl:variable>
		    <xsl:if test="not(contains($target,'#'))">
        		    <SoftKeyItem>
	        		<Name><xsl:value-of select="SimpleDisplay/SimpleTextItem"/></Name>
		        	<xsl:choose>
			            <xsl:when test="boolean(normalize-space($target))">
				        <URL><xsl:value-of select="$target"/></URL>
                                    </xsl:when>
				    <xsl:otherwise>
				        <URL>SoftKey:Submit</URL>
				    </xsl:otherwise>
			        </xsl:choose>			    
			        <Position><xsl:value-of select="number(position()+3)"/></Position>
        		    </SoftKeyItem>
		    </xsl:if>
		</xsl:otherwise>
	    </xsl:choose>
        </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-form-target">
        <URL><xsl:call-template name="find_target"/></URL>
  </xsl:template>
  <xsl:template name="render-formitem">
        <xsl:for-each select="SimpleFormItem">
            <InputItem>
                <DisplayName><xsl:apply-templates/></DisplayName>
                <QueryStringParam><xsl:value-of select="@name"/></QueryStringParam>    
                <DefaultValue><xsl:value-of select="@value"/></DefaultValue>   
                <xsl:call-template name="render-input-flags"/>                            
            </InputItem>
        </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-input-flags">
        <InputFlags><xsl:text>A</xsl:text>    
            <xsl:if test="@displaymode = 'noecho' or @displaymode='password'">     
                <xsl:text>P</xsl:text>           
            </xsl:if>        
            <xsl:if test="@type = 'digits'">     
                <xsl:text>N</xsl:text>           
            </xsl:if>  
            <xsl:if test="@type = 'phone'">     
                <xsl:text>T</xsl:text>           
            </xsl:if>   
        </InputFlags>                  
  </xsl:template>
  <xsl:template name="render-menuitem">
        <xsl:for-each select="descendant::SimpleMenuItem">
	    <xsl:variable name="menucontent">
	       <xsl:apply-templates/>
	    </xsl:variable>
            <MenuItem>
                <Name>
		    <xsl:choose><xsl:when test="string-length($menucontent)>24"><xsl:value-of select="concat(substring($menucontent,1,24),'...')"/></xsl:when><xsl:otherwise><xsl:value-of select="$menucontent"/></xsl:otherwise></xsl:choose></Name>
                <URL><xsl:call-template name="find_target"/></URL>
            </MenuItem>
        </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-menuitem-as-directory">
        <xsl:for-each select="descendant::SimpleMenuItem">
	    <xsl:variable name="menucontent">
               <xsl:apply-templates select="*[@tag and @tag='display']|text()"/>
	    </xsl:variable>
	    <xsl:choose>
	        <xsl:when test="SimpleTextItem[@tag='phone']">
		    <xsl:for-each select="SimpleTextItem[@tag='phone']">
		        <DirectoryEntry>	       
                            <Name>
		            <xsl:choose><xsl:when test="string-length($menucontent)>58"><xsl:value-of select="concat(substring($menucontent,1,58),'...')"/></xsl:when><xsl:otherwise><xsl:value-of select="$menucontent"/></xsl:otherwise></xsl:choose></Name>
                            <Telephone><xsl:apply-templates select="."/></Telephone>
                        </DirectoryEntry>
		    </xsl:for-each>
		</xsl:when>
		<xsl:otherwise>
		    <DirectoryEntry>	       
                        <Name>
		        <xsl:choose><xsl:when test="string-length($menucontent)>58"><xsl:value-of select="concat(substring($menucontent,1,58),'...')"/></xsl:when><xsl:otherwise><xsl:value-of select="$menucontent"/></xsl:otherwise></xsl:choose></Name>
                        <Telephone><xsl:apply-templates select="SimpleTextItem[@tag='phone']"/></Telephone>
                    </DirectoryEntry>
		</xsl:otherwise>
	    </xsl:choose>            
        </xsl:for-each>
  </xsl:template>
  <xsl:template name="render-text">
        <Text><xsl:apply-templates select="node()"/></Text>
  </xsl:template>
  <xsl:template name="render-text-prompt">
        <xsl:choose>
            <xsl:when test="count(./SimpleTextItem|text())>1">
                <Prompt><xsl:value-of select="normalize-space((./SimpleTextItem|text())[1])"/></Prompt>                
            </xsl:when>
            <xsl:otherwise/>
        </xsl:choose>
  </xsl:template>
  <xsl:template name="render-title">
        <Title><xsl:choose><xsl:when test="./SimpleTitle"><xsl:value-of select="normalize-space(./SimpleTitle)"/></xsl:when><xsl:otherwise><xsl:value-of select="normalize-space(@title)"/></xsl:otherwise></xsl:choose></Title>
  </xsl:template>
</xsl:stylesheet>
