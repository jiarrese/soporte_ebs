 <!-- $Header: PTG.xsl 120.0.12010000.1 2009/07/24 13:31:15 htank noship $-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
   <xsl:output encoding="UTF-8"/>

  
  <xsl:template match="/">
    <xsl:apply-templates select="//SimpleResult"/>
  </xsl:template>

  
  <xsl:template match="SimpleResult">
    <xsl:copy-of select="."/>
  </xsl:template>

</xsl:stylesheet>
