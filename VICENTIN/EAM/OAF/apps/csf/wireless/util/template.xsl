<?xml version="1.0" encoding="UTF-8"?>
<!-- $Header: template.xsl 120.0.12010000.2 2010/05/06 09:31:08 shadas noship $-->
<xsl:stylesheet version="1.1" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:fo="http://www.w3.org/1999/XSL/Format">
    <xsl:output method="xml" version="1.0" omit-xml-declaration="no" indent="yes"></xsl:output>
    <xsl:template match="/ROWSET">
        <fo:root xmlns:fo="http://www.w3.org/1999/XSL/Format">
            <xsl:variable name="colWidth" select="4"></xsl:variable>
            <fo:layout-master-set>
                <xsl:variable name="pageSize" select="concat(string((count(ROW[@num='1']/*) * $colWidth) + 4), 'cm')"></xsl:variable>
                <fo:simple-page-master master-name="simpleA4" page-height="29.7cm" page-width="{$pageSize}" margin-top="2cm" margin-bottom="2cm" margin-left="2cm" margin-right="2cm">
                    <fo:region-body></fo:region-body>
                </fo:simple-page-master>
            </fo:layout-master-set>
            <fo:page-sequence master-reference="simpleA4">
                <fo:flow flow-name="xsl-region-body">
                    <fo:block font-size="16pt" font-weight="bold" space-after="5mm">Mobile Query Result</fo:block>
                    <fo:block font-size="10pt">
                        <fo:table table-layout="fixed">
                            <xsl:for-each select="ROW [@num='1']">
                                <xsl:for-each select="./*">
                                    <fo:table-column column-width="{concat(string($colWidth), 'cm')}" wrap-option="wrap"></fo:table-column>
                                </xsl:for-each>
                            </xsl:for-each>
                            <fo:table-header>
                                <fo:table-row font-weight="bold">
                                    <xsl:for-each select="ROW [@num='1']">
                                        <xsl:for-each select="./*">
                                            <fo:table-cell background-color="#a5a9b6">
                                                <fo:block>
                                                    <xsl:value-of select="local-name()"></xsl:value-of>
                                                </fo:block>
                                            </fo:table-cell>
                                        </xsl:for-each>
                                    </xsl:for-each>
                                </fo:table-row>
                            </fo:table-header>
                            <fo:table-body>
                                <xsl:apply-templates select="ROW"></xsl:apply-templates>
                            </fo:table-body>
                        </fo:table>
                    </fo:block>
                </fo:flow>
            </fo:page-sequence>
        </fo:root>
    </xsl:template>
    <xsl:template match="ROW">
        <fo:table-row>
            <xsl:for-each select="./*">
                <fo:table-cell>
                    <fo:block>
                        <xsl:value-of select="current()"></xsl:value-of>
                    </fo:block>
                </fo:table-cell>
            </xsl:for-each>
        </fo:table-row>
    </xsl:template>
</xsl:stylesheet>
