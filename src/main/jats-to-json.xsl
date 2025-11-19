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
    
    <xsl:template match="article" as="map(*)">
        <xsl:map>
            <xsl:map-entry key="'@context'" select="'https://schema.org'"/>
            <xsl:apply-templates select="front/article-meta"/>
            <!--
            <xsl:map-entry key="'@graph'">
                <xsl:array>
                    <xsl:apply-templates select="front/journal-meta"/>
                    <xsl:apply-templates select="front/article-meta"/>
                </xsl:array>
            </xsl:map-entry>
            -->
        </xsl:map>
    </xsl:template>
    
    <xsl:template match="journal-meta" as="map(*)+">
        <xsl:map>
            <xsl:map-entry key="'@type'" select="'Periodical'"/>
            <xsl:apply-templates select="journal-title-group"/>
            <xsl:if test="issn">
                <xsl:map-entry key="'issn'">
                    <xsl:array select="issn/text()"/>
                </xsl:map-entry>
            </xsl:if>
            <xsl:apply-templates select="journal-id"/>
            <xsl:apply-templates select="publisher"/>
        </xsl:map>
    </xsl:template>
    
    <xsl:template match="journal-title-group" as="map(*)">
        <xsl:map-entry key="'name'" select="string-join((j:string(journal-title), j:string(journal-subtitle)), ': ')"/>
    </xsl:template>
    
    <xsl:template match="journal-id" as="map(*)" mode="contained">
        <xsl:sequence select="j:PropertyValue(string(@journal-id-type), string())"/>
    </xsl:template>
    
    <xsl:template match="journal-id[not(preceding-sibling::journal-id)]" as="map(*)">
        <xsl:map-entry key="'identifier'">
            <xsl:array>
                <xsl:apply-templates select="../journal-id" mode="contained"/>
            </xsl:array>
        </xsl:map-entry>
    </xsl:template>
    
    <xsl:template match="journal-id[preceding-sibling::journal-id]" as="empty-sequence()"/>
    
    <xsl:template match="article-meta" as="map(*)">
        <xsl:map>
            <xsl:map-entry key="'@type'" select="'ScholarlyArticle'"/>
            <j:articleIdentifiers/>
            <j:articleTitle/>
            <j:authors/>
            <j:pagination/>
            <j:abstract/>
            <j:keywords/>
            <j:articleSection/>
            <xsl:apply-templates select="counts/word-count"/>
            <xsl:apply-templates select="ancestor::article/@xml:lang"/>
            <j:permissions/>
            <j:datePublished/>
            <j:articleAdditionalProperty/>
            <j:articleIsPartOf/>
            <j:funding/>
        </xsl:map>
    </xsl:template>
    
    <xsl:template match="@xml:lang" as="map(*)">
        <xsl:map-entry key="'inLanguage'" select="string()"/>
    </xsl:template>
    
    <xsl:template name="j:articleTitle" as="map(*)*">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:apply-templates select="title-group[1]"/>
    </xsl:template>
    
    <xsl:template match="title-group" as="map(xs:string, xs:string)+">
        <xsl:variable name="combinedTitle" as="xs:string" select="string-join((
            j:string(article-title), j:string(subtitle)
            ), ': ')"/>
        <xsl:map-entry key="'headline'" select="$combinedTitle"/>
        <xsl:map-entry key="'name'" select="$combinedTitle"/>
    </xsl:template>
    
    <xsl:template name="j:pagination" as="map(*)*">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:apply-templates select="fpage, lpage, elocation-id"/>
    </xsl:template>
    
    <xsl:template match="fpage | elocation-id" as="map(xs:string, xs:string)">
        <xsl:map-entry key="'pageStart'" select="string()"/>
    </xsl:template>
    
    <xsl:template match="lpage" as="map(xs:string, xs:string)">
        <xsl:map-entry key="'pageEnd'" select="string()"/>
    </xsl:template>
    
    <xsl:template match="page-range" as="map(xs:string, xs:string)">
        <xsl:map-entry key="'pagination'" select="string()"/>
    </xsl:template>
    
    <xsl:template name="j:articleIdentifiers" as="map(*)*">
        <xsl:if test="article-id/@pub-id-type = 'doi'">
            <xsl:map-entry key="'@id'" select="'https://doi.org/' || article-id[@pub-id-type = 'doi']/text()"/>
        </xsl:if>
        <xsl:if test="article-id">
            <xsl:map-entry key="'identifier'">
                <xsl:array>
                    <xsl:apply-templates select="article-id"/>
                </xsl:array>
            </xsl:map-entry>
        </xsl:if>
    </xsl:template>
    
    <xsl:template match="article-id" as="map(*)">
        <xsl:sequence select="j:PropertyValue(string(@pub-id-type), string())"/>
    </xsl:template>
    
    <xsl:template name="j:articleSection" as="map(*)?">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:apply-templates select="article-categories/head((
            subj-group[@subj-group-type = 'heading'],
            subj-group[@subj-group-type = 'article-type']
            ))"/>
    </xsl:template>
    
    <xsl:template match="subj-group" as="map(*)">
        <xsl:map-entry key="'articleSection'" select="j:string(subject)"/>
    </xsl:template>
    
    <xsl:template match="word-count" as="map(*)">
        <xsl:map-entry key="'wordCount'" select="string(@count)"/>
    </xsl:template>
    
    <xsl:template match="page-count" as="map(*)">
        <xsl:sequence select="j:PropertyValue('pageCount', string(@count))"/>
    </xsl:template>
    
    <xsl:template match="fig-count" as="map(*)">
        <xsl:sequence select="j:PropertyValue('figureCount', string(@count))"/>
    </xsl:template>
    
    <xsl:template match="table-count" as="map(*)">
        <xsl:sequence select="j:PropertyValue('tableCount', string(@count))"/>
    </xsl:template>
    
    <xsl:template match="equation-count" as="map(*)">
        <xsl:sequence select="j:PropertyValue('equationCount', string(@count))"/>
    </xsl:template>
    
    <xsl:template match="ref-count" as="map(*)">
        <xsl:sequence select="j:PropertyValue('referenceCount', string(@count))"/>
    </xsl:template>
    
    <xsl:template match="count" as="map(*)">
        <xsl:sequence select="j:PropertyValue(@count-type || 'Count', string(@count))"/>
    </xsl:template>
    
    <xsl:template name="j:articleAdditionalProperty" as="map(*)?">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:variable name="properties" as="map(*)*">
            <j:articleType/>
            <j:articleDates/>
            <xsl:apply-templates select="counts/(* except word-count)"/>
            <j:articleOrderInIssue/>
        </xsl:variable>
        <xsl:if test="exists($properties)">
            <xsl:map-entry key="'additionalProperty'" select="array { $properties }"/>
        </xsl:if>
    </xsl:template>
    
    <xsl:template name="j:articleType" as="map(*)?">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:for-each select="head((
            article-categories/subj-group[@subj-group-type = 'article-type']/subject,
            ancestor::article/@article-type/replace(., '-', ' ')
            ))">
            <xsl:sequence select="j:PropertyValue('articleType', string())"/>
        </xsl:for-each>
    </xsl:template>
    
    <xsl:template name="j:articleOrderInIssue" as="map(*)?">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:variable name="seq" as="xs:string?" select="(fpage | elocation-id)/@seq/string()"/>
        <xsl:sequence select="if (exists($seq)) then j:PropertyValue('sequencePositionInIssue', $seq) else ()"/>
    </xsl:template>
    
    <xsl:template name="j:datePublished" as="map(*)?">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:for-each select="head(pub-date[year][(@pub-type, @date-type) = 'epub'])">
            <xsl:map-entry key="'datePublished'" select="j:dateElementsToIsoDate(.)"/>
        </xsl:for-each>
    </xsl:template>
    
    <xsl:template name="j:articleDates" as="map(*)*">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:for-each select="pub-history/event[@event-type = (
            'received', 'revised', 'accepted'
            )][date]">
            <xsl:sequence select="j:PropertyValue(string(@event-type), j:dateElementsToIsoDate(date))"/>
        </xsl:for-each>
    </xsl:template>
    
    <xsl:template name="j:articleIsPartOf" as="map(*)?">
        <xsl:context-item as="element(article-meta)"/>
        <xsl:variable name="items" as="map(*)*">
            <xsl:apply-templates select="ancestor::article/front/journal-meta"/>
            <xsl:apply-templates select="volume"/>
            <xsl:apply-templates select="issue"/>
        </xsl:variable>
        <xsl:sequence select="j:mapEntryIfExists('isPartOf', $items)"/>
    </xsl:template>
    
    <xsl:template match="article-meta/volume" as="map(*)?">
        <xsl:if test="string() ne '0'">
            <xsl:sequence select="map {
                '@type': 'PublicationVolume',
                'volumeNumber': string()
                }"/>
        </xsl:if>
    </xsl:template>
    
    <xsl:template match="article-meta/issue" as="map(*)?">
        <xsl:if test="string() ne '0'">
            <xsl:map>
                <xsl:map-entry key="'@type'" select="'PublicationIssue'"/>
                <xsl:map-entry key="'issueNumber'" select="string()"/>
                <xsl:apply-templates select="issue-title"/>
            </xsl:map>
        </xsl:if>
    </xsl:template>
    
    <xsl:template match="issue-title" as="map(*)">
        <xsl:map-entry key="'headline'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template name="j:funding" as="map(*)?">
        <!-- https://github.com/ESIPFed/science-on-schema.org/blob/feature_109_funding/guides/Dataset.md#funding -->
        <xsl:context-item as="element(article-meta)"/>
        <xsl:variable name="funding" as="map(*)*">
            <xsl:for-each select=".//award-group">
                <xsl:map>
                    <xsl:map-entry key="'@type'" select="'Grant'"/>
                    <xsl:apply-templates select="funding-source"/>
                    <xsl:sequence select="j:mapEntryIfExists('identifier', award-id/text())"/>
                </xsl:map>
            </xsl:for-each>
            <xsl:apply-templates select=".//funding-statement"/>
        </xsl:variable>
        <xsl:sequence select="j:mapEntryIfExists('funding', $funding)"/>
    </xsl:template>
    
    <xsl:template match="funding-source" as="map(*)">
        <xsl:map-entry key="'funder'">
            <xsl:map>
                <xsl:map-entry key="'@type'" select="'Organization'"/>
                <xsl:map-entry key="'name'" select="string-join(.//text()[not(parent::institution-id | parent::named-content[content-type = 'funder-identifier'])]) => normalize-space()"/>
                <xsl:variable name="identifier" as="xs:string*" select=".//institution-id/string(), .//named-content[@content-type = 'funder-identifier']/string()"/>
                <xsl:sequence select="j:mapEntryIfExists('identifier', $identifier)"/>
            </xsl:map>
        </xsl:map-entry>
    </xsl:template>
    
    <xsl:template match="funding-statement" as="map(*)">
        <xsl:sequence select="map {
            '@type': 'Grant',
            'description': j:string(.)
            }"/>
    </xsl:template>
    
</xsl:stylesheet>