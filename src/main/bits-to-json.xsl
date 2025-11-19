<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:array="http://www.w3.org/2005/xpath-functions/array"
    xmlns:ali="http://www.niso.org/schemas/ali/1.0/"
    xmlns:xlink="http://www.w3.org/1999/xlink"
    xmlns:j="jats--bits-to-json-ld"
    exclude-result-prefixes="xs map array ali xlink j"
    extension-element-prefixes="j"
    version="4.0">
    
    <xsl:import href="common.xsl"/>
    
    <xsl:template match="book" as="map(*)">
        <xsl:map>
            <xsl:map-entry key="'@context'" select="'https://schema.org'"/>
            <xsl:map-entry key="'@type'" select="'Book'"/>
            <xsl:apply-templates select="book-meta"/>
        </xsl:map>
    </xsl:template>
    
    <xsl:template match="book-meta" as="map(*)">
        <xsl:map>
            <j:bookIdentifiers/>
            <j:bookTitle/>
            <j:authors/>
            <j:abstract/>
            <j:keywords/>
            <j:permissions/>
        </xsl:map>
    </xsl:template>
    
    <xsl:template name="j:bookTitle" as="map(*)*">
        <xsl:context-item as="element(book-meta)"/>
        <xsl:apply-templates select="book-title-group[1]"/>
    </xsl:template>
    
    <xsl:template match="book-title-group" as="map(xs:string, xs:string)+">
        <xsl:variable name="combinedTitle" as="xs:string" select="string-join((
            j:string(book-title), j:string(subtitle)
            ), ': ')"/>
        <xsl:map-entry key="'headline'" select="$combinedTitle"/>
        <xsl:map-entry key="'name'" select="$combinedTitle"/>
    </xsl:template>
    
    
    <xsl:template name="j:bookIdentifiers" as="map(*)*">
        <xsl:if test="book-id/@pub-id-type = 'doi'">
            <xsl:map-entry key="'@id'" select="'https://doi.org/' || book-id[@pub-id-type = 'doi']/text()"/>
        </xsl:if>
        <xsl:if test="book-id">
            <xsl:map-entry key="'identifier'">
                <xsl:array>
                    <xsl:apply-templates select="book-id"/>
                </xsl:array>
            </xsl:map-entry>
        </xsl:if>
    </xsl:template>
    
    <xsl:template match="book-id" as="map(*)">
        <xsl:map>
            <xsl:map-entry key="'@type'" select="'PropertyValue'"/>
            <xsl:map-entry key="'name'" select="string(@book-id-type)"/>
            <xsl:map-entry key="'value'" select="string()"/>
        </xsl:map>
    </xsl:template>

</xsl:stylesheet>