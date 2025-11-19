<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    version="4.0">
    
    <!-- Transform JATS or BITS XML to JSON-LD Schema.org format -->
    <xsl:output method="json" indent="yes" escape-solidus="no" encoding="UTF-8"/>
    
    <xsl:template match="article" as="map(*)">
        <xsl:sequence select="transform(map{
            'stylesheet-location': 'jats-to-json.xsl',
            'source-node': .,
            'delivery-format': 'raw'
            })?output"/>
    </xsl:template>
    
    <xsl:template match="book" as="map(*)">
        <xsl:sequence select="transform(map{
            'stylesheet-location': 'bits-to-json.xsl',
            'source-node': .,
            'delivery-format': 'raw'
            })?output"/>
    </xsl:template>
    
</xsl:stylesheet>