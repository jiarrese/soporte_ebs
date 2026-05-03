 <!-- $Header: mxml-smil.xsl 120.0.12010000.1 2009/07/24 13:24:58 htank noship $-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:p2g="http://www.oracle.com/XSL/Transform/java/oracle.panama.core.xform.XSLJava" exclude-result-prefixes="p2g">
<xsl:output method="xml" version="1.0" indent="yes"/>

<xsl:strip-space elements="*"/>

<xsl:variable name="default-dur" select="'30s'"/>

<xsl:variable name="default-text-dur" select="'3000ms'"/>
<xsl:variable name="default-image-dur" select="'2000ms'"/>

<xsl:variable name="deviceclass" select="'micromessenger'"/>

<xsl:variable name="supported-image-types" select="'gif'"/>
<xsl:variable name="supported-audio-types" select="'amr'"/>

<xsl:variable name="table-header-prefix" select="'header'"/>
<xsl:variable name="table-row-prefix" select="'tbl'"/>
<xsl:variable name="default-text-region" select="'Text'"/>
<xsl:variable name="default-image-region" select="'Image'"/>


<xsl:template match="/">
	<xsl:apply-templates select="//SimpleResult"/>	
</xsl:template>

<xsl:template name="create-region">
	<xsl:param name="id"/>
	<xsl:param name="left"/>
	<xsl:param name="top"/>
	<xsl:param name="width"/>
	<xsl:param name="height"/>
	<xsl:element name="region">
		<xsl:attribute name="id"><xsl:value-of select="$id"/> </xsl:attribute>
		<xsl:attribute name="left"><xsl:value-of select="$left"/> </xsl:attribute>
		<xsl:attribute name="top"><xsl:value-of select="$top"/> </xsl:attribute>
		<xsl:attribute name="width"><xsl:value-of select="$width"/> </xsl:attribute>
		<xsl:attribute name="height"><xsl:value-of select="$height"/> </xsl:attribute>
	</xsl:element>
</xsl:template>

<xsl:template name="create-row-region">
	<xsl:param name="body-height"/>
	<xsl:param name="row-no"/>
	
	<xsl:for-each select="SimpleCol">
		<xsl:call-template name="create-region">
			<xsl:with-param name="id" select="concat($table-row-prefix, '-', $row-no, '-', position())"/>
			<xsl:with-param name="left" select="sum(preceding-sibling::*/@width)"/>
			<xsl:with-param name="top" select="$body-height"/>
			<xsl:with-param name="width" select="@width"/>
			<xsl:with-param name="height" select="@height"/>
		</xsl:call-template>
	</xsl:for-each>
	
</xsl:template>


<xsl:template match="SimpleTable">
	<xsl:apply-templates select="SimpleTableHeader[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
	<xsl:apply-templates select="SimpleTableBody[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
</xsl:template>

<xsl:template match="SimpleTableHeader">
	<xsl:apply-templates select="SimpleCol[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
		<xsl:with-param name="region-prefix" select="$table-header-prefix"/>
	</xsl:apply-templates>
</xsl:template>

<xsl:template match="SimpleTableBody">
	<xsl:apply-templates select="SimpleRow[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
		<xsl:with-param name="region-prefix" select="$table-row-prefix"/>
	</xsl:apply-templates>
</xsl:template>

<xsl:template match="SimpleRow">
	<xsl:param name="region-prefix" select="$table-row-prefix"/>
	
	<xsl:variable name="new-prefix"><xsl:value-of select="concat($region-prefix,'-',position())"/></xsl:variable>
	
	
	<xsl:apply-templates select="SimpleCol[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
		<xsl:with-param name="region-prefix" select="$new-prefix"/>
	</xsl:apply-templates>
</xsl:template>

<xsl:template match="SimpleCol">
	<xsl:param name="region-prefix"/>
	
	<xsl:variable name="new-prefix"><xsl:value-of select="concat($region-prefix,'-',position())"/></xsl:variable>
	
	
	<xsl:apply-templates select="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
		<xsl:with-param name="region-name" select="$new-prefix"/>
	</xsl:apply-templates>
</xsl:template>


<xsl:template match="SimpleTable" mode="gen-region">
	
	<xsl:for-each select="./SimpleTableHeader/SimpleCol">
		<xsl:call-template name="create-region">
			<xsl:with-param name="id" select="concat($table-header-prefix, '-', position())"/>
			<xsl:with-param name="left" select="sum(preceding-sibling::*/@width)"/>
			<xsl:with-param name="top" select="'0'"/>
			<xsl:with-param name="width" select="@width"/>
			<xsl:with-param name="height" select="@height"/>
		</xsl:call-template>
	</xsl:for-each>

	
	
	<xsl:variable name="header-height">
		<xsl:value-of select="./SimpleTableHeader/SimpleCol[1]/@height"/>
	</xsl:variable>

	<xsl:for-each select="./SimpleTableBody/SimpleRow">
	
		<xsl:call-template name="create-row-region">
			<xsl:with-param name="body-height" select="sum(preceding-sibling::SimpleRow/SimpleCol[1]/@height) + number($header-height)"/>		
			<xsl:with-param name="row-no" select="position()"/>
		</xsl:call-template>		
	</xsl:for-each>
</xsl:template>


<xsl:template match="SimpleResult">
<mms>

	<xsl:for-each select="// SimpleTitle | //SimpleTextItem">
		<xsl:element name="mmstext">
			
			<xsl:attribute name="text"><xsl:number level="any" count="SimpleTextItem|SimpleTitle"/>.txt</xsl:attribute><xsl:value-of select="."/>
		</xsl:element>
	</xsl:for-each>

<smil>
<head>
	<meta name="title" content="SMIL"/>
      <layout>
         <root-layout id="default" title="9iAS/Wireless MMS Message" background-color="white"/>
         <region id="Text" left="0%" top="0%" height="30%" width="100%" z-index="1"/>
         <region id="Image" left="0%" top="30%" height="70%" width="100%" z-index="2"/>
         <xsl:apply-templates select="./SimpleContainer/SimpleTable[not(@deviceclass) or contains(@deviceclass,$deviceclass)]" mode="gen-region"/>
      </layout>
</head>
<body>	
	<xsl:apply-templates select="SimpleAction[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
	
	<xsl:variable name="timer-dur">
		<xsl:apply-templates select="SimpleTimer[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
	</xsl:variable>
	
	 
	 	
	
	<xsl:if test="boolean(normalize-space($timer-dur)) and string-length($timer-dur) > 2">
		<xsl:element name="seq">
			<xsl:attribute name="dur"><xsl:value-of select="normalize-space($timer-dur)"/></xsl:attribute>
		</xsl:element>
	</xsl:if>
	
	<xsl:variable name="id">
		<xsl:apply-templates mode="get-target" select="SimpleTimer[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and (boolean(@target) or boolean(@static-target))]"/>
	</xsl:variable>
	
	<xsl:choose>
		<xsl:when test="boolean(normalize-space($id)) and string-length($id) >0">
			<xsl:variable name="start-index">
				<xsl:call-template name="get-start-index">
					<xsl:with-param name="id" select="$id"/>
				</xsl:call-template>
			</xsl:variable>
			
			<xsl:for-each select="SimpleContainer[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
				<xsl:if test="position() >= number($start-index)">
					<xsl:apply-templates select="."/>
				</xsl:if>
			</xsl:for-each>
	
		</xsl:when>
		<xsl:otherwise>
			<xsl:apply-templates select="SimpleContainer[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
		</xsl:otherwise>
	</xsl:choose>
</body>	
</smil>
</mms>
</xsl:template>
 
<xsl:template name="get-start-index">
	<xsl:param name="id"/>
	
	<xsl:for-each select="SimpleContainer[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
		<xsl:if test="$id=@name">
			<xsl:value-of select="position()"/>
		</xsl:if>
	</xsl:for-each>
</xsl:template>
		
	
<xsl:template match="SimpleContainer">
	<xsl:variable name="temp">
		<xsl:apply-templates mode="inside-container" select="SimpleTimer[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
	</xsl:variable>
	<xsl:variable name="dur">
		<xsl:value-of select="normalize-space($temp)"/>
	</xsl:variable>
	<xsl:choose>
		<xsl:when test="string-length($dur)!=0">
			<seq dur="{$dur}">	
				<xsl:apply-templates select="SimpleText[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleMenu[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleTable[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
			</seq>	
		</xsl:when>
		<xsl:otherwise>
			<seq dur="{$default-dur}"> 
				<xsl:apply-templates select="SimpleText[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleMenu[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleTable[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
			</seq>
		</xsl:otherwise>		
	</xsl:choose>
</xsl:template>


<xsl:template match="SimpleTimer" mode="get-target">
	<xsl:choose>
		<xsl:when test="boolean(@static-target)">
			<xsl:variable name="target" select="@static-target"/>
			<xsl:value-of select="substring-after($target, '#')"/>
		</xsl:when>
		<xsl:otherwise>
			<xsl:variable name="target" select="@target"/>
			<xsl:value-of select="substring-after($target, '#')"/>
		</xsl:otherwise>
	</xsl:choose>
</xsl:template>

<xsl:template match="SimpleTimer">
	<xsl:variable name="dur" select="@timer"/>
	<xsl:value-of select="$dur"/>ms
</xsl:template>

<xsl:template match="SimpleText">
	<xsl:apply-templates select="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)]">
		<xsl:with-param name="region-name"><xsl:value-of select="$default-text-region"/></xsl:with-param>
	</xsl:apply-templates>
		
	<xsl:apply-templates select="SimpleTitle[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleAction[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
</xsl:template>

<xsl:template match="SimpleMenu">
	<xsl:apply-templates select="SimpleMenuItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleTitle[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleAction[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
</xsl:template>

<xsl:template match="SimpleTitle">
	<xsl:element name="text">
		<xsl:attribute name="region">Text</xsl:attribute>
		<xsl:attribute name="dur"><xsl:value-of select="$default-text-dur"/> </xsl:attribute>
		
		
		<xsl:attribute name="src">cid:<xsl:number level="any" count="SimpleTextItem|SimpleTitle"/>.txt</xsl:attribute>
	</xsl:element>		
 	<xsl:apply-templates select="SimpleAudio[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleBreak[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
	
</xsl:template>

<xsl:template match="SimpleTextItem">
	<xsl:param name="region-name" select="$default-text-region"/>
	
	<xsl:if test="string-length(current()) > 0">
		<xsl:element name="text">
			<xsl:attribute name="region"><xsl:value-of select="$region-name"/></xsl:attribute>
			<xsl:attribute name="dur"><xsl:value-of select="$default-text-dur"/> </xsl:attribute>
			
			
			<xsl:attribute name="src">cid:<xsl:number level="any" count="SimpleTextItem|SimpleTitle"/>.txt</xsl:attribute>
		</xsl:element>		
	</xsl:if>
	
	
	<xsl:choose>
		<xsl:when test="$region-name=$default-text-region">
			<xsl:apply-templates select="SimpleImage[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and boolean(@src)]">
				<xsl:with-param name="region-name" select="$default-image-region"/>
			</xsl:apply-templates>
		</xsl:when>
		<xsl:otherwise>
			<xsl:apply-templates select="SimpleImage[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and boolean(@src)]">
				<xsl:with-param name="region-name" select="$region-name"/>
			</xsl:apply-templates>
		</xsl:otherwise>
	</xsl:choose>
	
	<xsl:apply-templates select="SimpleAudio[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/> 
	<xsl:apply-templates select="SimpleHref[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>

</xsl:template>


<xsl:template match="SimpleImage">
	<xsl:param name="region-name" select="$default-image-region"/>
	
	<xsl:variable name="imageExt">
   		<xsl:value-of select="p2g:processMultipartImage(., string($supported-image-types))"/>
 	</xsl:variable>
   	<xsl:element name="img">
		<xsl:attribute name="region"><xsl:value-of select="$region-name"/></xsl:attribute>
		<xsl:attribute name="dur"><xsl:value-of select="$default-image-dur"/> </xsl:attribute>
   		<xsl:attribute name="src">
        		<xsl:value-of select="@src"/>
        	</xsl:attribute>
   	</xsl:element>
 	<xsl:apply-templates select="SimpleAudio[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleBreak[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>

</xsl:template>


<xsl:template match="SimpleMenuItem">
	<xsl:apply-templates select="SimpleTextItem[not(@deviceclass) or contains(@deviceclass,$deviceclass)] | SimpleTitle[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
</xsl:template>

<xsl:template match="SimpleAction">
	<xsl:value-of select="@label"/>
</xsl:template>

<xsl:template match="SimpleAudio">
	<xsl:variable name="audioExt">
   		<xsl:value-of select="p2g:processMultipartAudio(., string($supported-audio-types))"/>
 	</xsl:variable>
	<xsl:element name="audio">
		<xsl:attribute name="src">
                   <xsl:value-of select="@src"/>
                </xsl:attribute>
	</xsl:element>
	<xsl:apply-templates select="SimpleBreak[not(@deviceclass) or contains(@deviceclass,$deviceclass)]"/>
</xsl:template>

<xsl:template match="SimpleBreak">
	<xsl:element name="seq">
		<xsl:attribute name="dur"><xsl:value-of select="@msec"/>ms</xsl:attribute>
	</xsl:element>
</xsl:template>


<xsl:template match="SimpleHref">
	<xsl:element name="ref">
		<xsl:attribute name="src"><xsl:value-of select="@target"/></xsl:attribute>
	</xsl:element>
	<xsl:apply-templates select="SimpleImage[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and boolean(@src)] | SimpleBreak[(not(@deviceclass) or contains(@deviceclass,$deviceclass))]"/>
	<xsl:apply-templates select="SimpleAudio[(not(@deviceclass) or contains(@deviceclass,$deviceclass)) and boolean(@src)] | SimpleStrong[(not(@deviceclass) or contains(@deviceclass,$deviceclass))]"/>
</xsl:template>


</xsl:stylesheet>
