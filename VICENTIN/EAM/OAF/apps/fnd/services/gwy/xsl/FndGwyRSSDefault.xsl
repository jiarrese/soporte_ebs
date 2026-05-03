<?xml version="1.0" encoding="UTF-8" ?>
<!-- $Header: FndGwyRSSDefault.xsl 120.0.12010000.1 2010/04/26 06:35:51 raghosh noship $ -->
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <!-- Root template -->
  <xsl:template match="/">
    
    <html>
        <head>
            <title>Oracle E-Business Suite External Gateway Simple RSS Aggregator</title>
        </head>
        <body>
            <table>
                <tr>
                    <td>
                        <table>
                            <xsl:for-each select="rss/channel/item">
                                <tr>
                                    <td><a href="{link}"><xsl:value-of select="title"/></a></td>
                                </tr>
                                <tr>
                                    <td><xsl:value-of select="description"/></td>
                                </tr>
                            </xsl:for-each>
                        </table>
                    </td>
                </tr>
            </table>
        </body>
    </html>

  </xsl:template>
</xsl:stylesheet>
