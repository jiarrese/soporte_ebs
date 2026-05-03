<?xml version="1.0" encoding="UTF-8" ?>
<!-- $Header: FndGwyWSDLDefault.xsl 120.0.12010000.1 2010/04/26 06:36:18 raghosh noship $ -->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:gwywsd="http://www.oracle.com/apps/fnd/gwy/">
  <!-- Root template -->
  <xsl:template match="gwywsd:root">
    
    <html>
        <head>
            <title>Oracle E-Business Suite External Gateway WSDL Parser</title>
        </head>
        <body>
            <table>
                <tr>
                    <td>
                        <table>
                            <xsl:for-each select="gwywsd:service">
                                <tr>
                                    <td><xsl:text>Service Name:&nbsp;</xsl:text></td>
                                    <td><xsl:value-of select="gwywsd:service-name"/></td>
                                </tr>
                                <tr>
                                    <td>
                                        <table>
                                            <xsl:for-each select="gwywsd:service/gwywsd:port">
                                                <tr>
                                                    <td><xsl:text>Port Name:&nbsp;</xsl:text></td>
                                                    <td><xsl:value-of select="gwywsd:port-name"/></td>
                                                </tr>
                                                <tr>
                                                    <td><xsl:text>SOAP Address:&nbsp;</xsl:text></td>
                                                    <td><xsl:value-of select="gwywsd:soap-address"/></td>
                                                </tr>
                                                <tr>
                                                    <td><xsl:text>Binding Style:&nbsp;</xsl:text></td>
                                                    <td><xsl:value-of select="gwywsd:soap-binding/gwywsd:style"/></td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <table>
                                                            <xsl:for-each select="gwywsd:operation">
                                                                <tr>
                                                                    <td><xsl:text>Operation Name:&nbsp;</xsl:text></td>
                                                                    <td><xsl:value-of select="gwywsd:name"/></td>
                                                                </tr>
                                                            </xsl:for-each>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </xsl:for-each>
                                        </table>
                                    </td>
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
