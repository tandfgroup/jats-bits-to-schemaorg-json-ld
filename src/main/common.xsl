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
    
    <xsl:output method="json" indent="yes" escape-solidus="no" encoding="UTF-8"/>
    
    <xsl:mode name="html" on-no-match="text-only-copy"/>
    <xsl:mode name="mml" on-no-match="shallow-copy"/>
    
    <xsl:key name="j:element-by-id" match="*[@id]" use="@id"/>
    
    <xsl:function name="j:arrayIfMoreThanOne" as="item()*">
        <xsl:param name="item" as="item()*"/>
        <xsl:sequence select="if (exists($item[2])) then array { $item } else $item"/>
    </xsl:function>
    
    <xsl:function name="j:mapEntryIfExists" as="map(*)?">
        <xsl:param name="key" as="xs:string"/>
        <xsl:param name="item" as="item()*"/>
        <xsl:if test="exists($item)">
            <xsl:map-entry key="$key" select="j:arrayIfMoreThanOne($item)"/>
        </xsl:if>
    </xsl:function>
    
    <xsl:function name="j:PropertyValue" as="map(*)">
        <xsl:param name="name" as="xs:string"/>
        <xsl:param name="value" as="item()*"/>
        <xsl:param name="properties" as="map(*)*" select="()" required="no"/>
        <xsl:sequence select="map:merge((map {
            '@type': 'PropertyValue',
            'name': $name,
            'value': $value
            }, $properties))"/>
    </xsl:function>
    
    <xsl:function name="j:dateElementsToIsoDate" as="xs:date">
        <xsl:param name="date" as="element(date | pub-date)"/>
        <xsl:variable name="year" select="$date/year/text()/format-number(., '0000')"/>
        <xsl:variable name="month" select="$date/month/text()/format-number(., '00')"/>
        <xsl:variable name="day" select="$date/day/text()/format-number(., '00')"/>
        <xsl:sequence select="xs:date(string-join(($year, $month, $day), '-'))"/>
    </xsl:function>
    
    <xsl:note>Transform textual content to a string that may contain serialized HTML elements for basic formatting</xsl:note>
    <xsl:function name="j:string" as="xs:string?">
        <xsl:param name="content" as="item()*"/>
        <xsl:variable name="text" as="item()*">
            <xsl:apply-templates mode="html" select="$content"/>
        </xsl:variable>
        <xsl:sequence select="(serialize($text) => replace('^\s+|\s+$', ''))[normalize-space(.)]"/>
    </xsl:function>
    
    <xsl:template match="italic" as="element(i)" mode="html">
        <i><xsl:apply-templates mode="html"/></i>
    </xsl:template>
    
    <xsl:template match="bold" as="element(b)" mode="html">
        <b><xsl:apply-templates mode="html"/></b>
    </xsl:template>
    
    <xsl:template match="sup" as="element(sup)" mode="html">
        <sup><xsl:apply-templates mode="html"/></sup>
    </xsl:template>
    
    <xsl:template match="sub" as="element(sub)" mode="html">
        <sub><xsl:apply-templates mode="html"/></sub>
    </xsl:template>
    
    <xsl:template match="p" as="element(p)" mode="html">
        <p><xsl:apply-templates mode="html"/></p>
    </xsl:template>
    
    <xsl:template match="title" as="element(p)" mode="html">
        <p><b><xsl:apply-templates mode="html"/></b></p>
    </xsl:template>
    
    <xsl:template match="mml:*" as="element()" mode="html mml" xmlns:mml="http://www.w3.org/1998/Math/MathML">
        <xsl:element name="{local-name(.)}" xmlns="http://www.w3.org/1998/Math/MathML">
            <xsl:apply-templates select="@* | node()" mode="mml" exclude-result-prefixes="mml"/>
        </xsl:element>
    </xsl:template>
    
    <xsl:template match="ext-link" as="element(a)" mode="html">
        <a>
            <xsl:apply-templates select="@xlink:href, node()" mode="html"/>
        </a>
    </xsl:template>
    
    <xsl:template match="@xlink:href" as="attribute(href)" mode="html">
        <xsl:attribute name="href" select="."/>
    </xsl:template>
    
    <xsl:template match="publisher" as="map(*)">
        <xsl:map-entry key="'publisher'">
            <xsl:map>
                <xsl:map-entry key="'@type'" select="'Organization'"/>
                <xsl:map-entry key="'name'" select="j:string(publisher-name)"/>
            </xsl:map>
        </xsl:map-entry>
    </xsl:template>
    
    <xsl:template name="j:abstract" as="map(*)?">
        <xsl:apply-templates select="head(abstract[empty(@*)])"/>
    </xsl:template>
    
    <xsl:template match="abstract" as="map(*)">
        <xsl:map-entry key="'abstract'" select="j:string(node() except title)"/>
    </xsl:template>
    
    <xsl:template name="j:keywords" as="map(*)?">
        <xsl:apply-templates select="kwd-group[1]"/>
    </xsl:template>
    
    <xsl:template match="kwd-group" as="map(*)">
        <xsl:map-entry key="'keywords'">
            <xsl:array>
                <xsl:apply-templates select="* except title"/>
                <!-- TODO compound and nested keywords -->
            </xsl:array>
        </xsl:map-entry>
    </xsl:template>
    
    <xsl:template match="kwd" as="xs:string">
        <xsl:sequence select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template name="j:permissions" as="map(*)*">
        <xsl:context-item as="element(article-meta | book-meta)"/>
        <xsl:apply-templates select="permissions/(
            copyright-statement | copyright-year | copyright-holder
            )"/>
        <xsl:if test="permissions/license/@license-type = ('open-access', 'free')
            or exists(permissions/ali:free_to_read)">
            <xsl:map-entry key="'isAccessibleForFree'" select="true()"/> 
        </xsl:if>
        <xsl:variable name="license" as="map(*)*">
            <xsl:apply-templates select="permissions/license"/>
            <!-- TODO ali:license_ref should also be included and avoid duplicating if same URL -->
        </xsl:variable>
        <xsl:if test="exists($license)">
            <xsl:map-entry key="'license'" select="j:arrayIfMoreThanOne($license)"/>
        </xsl:if>
    </xsl:template>
    
    <xsl:template match="copyright-statement" as="map(*)">
        <xsl:map-entry key="'copyrightNotice'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="copyright-year" as="map(*)">
        <xsl:map-entry key="'copyrightYear'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="copyright-holder" as="map(*)">
        <xsl:map-entry key="'copyrightHolder'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="license" as="map(*)">
        <xsl:map>
            <xsl:map-entry key="'@type'" select="'CreativeWork'"/>
            <xsl:map-entry key="'description'" select="j:string(license-p)"/>
            <xsl:apply-templates select="@license-type, @xlink:href"/>
        </xsl:map>
    </xsl:template>
    
    <xsl:template match="@license-type" as="map(*)">
        <xsl:sequence select="map { 'additionalType': string() }"/>
    </xsl:template>
    
    <xsl:template match="license/@xlink:href" as="map(*)">
        <xsl:sequence select="map { 'url': string() }"/>
    </xsl:template>
    
    <xsl:template name="j:authors" as="map(*)*">
        <xsl:context-item as="element()"/>
        <xsl:variable name="author" as="map(*)*">
            <xsl:apply-templates select="contrib-group[1]/contrib[not(@contrib-type) or @contrib-type = 'author']"/>
        </xsl:variable>
        <xsl:variable name="otherContributors" as="map(*)*">
            <xsl:apply-templates select="contrib-group//contrib[exists(@contrib-type) and not(@contrib-type = 'author')]"/>
        </xsl:variable>
        <xsl:if test="exists($author)">
            <xsl:map-entry key="'author'" select="array {$author }"/>
        </xsl:if>
        <xsl:if test="exists($otherContributors)">
            <xsl:map-entry key="'contributor'" select="array {$otherContributors }"/>
        </xsl:if>
    </xsl:template>
    
    <xsl:template match="contrib" as="map(*)?">
        <xsl:map>
            <xsl:map-entry key="'@type'" select="'Person'"/>
            <xsl:apply-templates select="head(name | name-alternatives/name | anonymous | string-name | collab-name | collab-name-alternatives/collab-name | collab | collab-alternatives/collab)"/>
            <j:contribIdentifiers/>
            <j:contribRole/>
            <j:affiliation/>
        </xsl:map>
    </xsl:template>
    
    <xsl:template match="name" as="map(*)*">
        <xsl:map on-duplicates="->($old, $new){$old || ', ' || $new}">
            <xsl:apply-templates select="given-names | surname | prefix | suffix"/>
            <xsl:apply-templates select="following-sibling::degrees"/>
            <xsl:map-entry key="'name'">
                <xsl:choose>
                    <xsl:when test="@name-style = 'eastern'">
                        <xsl:sequence select="string-join((j:string(surname), j:string(given-names)), ' ')"/>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:sequence select="string-join((j:string(given-names), j:string(surname)), ' ')"/>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:map-entry>
        </xsl:map>
    </xsl:template>
    
    <xsl:template match="surname" as="map(*)">
        <xsl:map-entry key="'familyName'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="given-names" as="map(*)">
        <xsl:map-entry key="'givenName'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="prefix" as="map(*)">
        <xsl:map-entry key="'honorificPrefix'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="suffix | degrees" as="map(*)">
        <xsl:map-entry key="'honorificSuffix'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="anonymous" as="map(*)">
        <xsl:map-entry key="'name'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="string-name" as="map(*)">
        <xsl:map-entry key="'name'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="collab-name" as="map(*)">
        <xsl:note>Should be an 'Organization' but using 'Person' because there can be affiliations</xsl:note>
        <xsl:map-entry key="'name'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="collab" as="map(*)">
        <xsl:note>Should be an 'Organization' but using 'Person' because there can be affiliations</xsl:note>
        <xsl:map-entry key="'name'" select="j:string(text())"/>
    </xsl:template>
    
    <xsl:template name="j:contribIdentifiers" as="map(*)?">
        <xsl:variable name="identifiers" as="map(*)*">
            <xsl:apply-templates select="contrib-id"/>
        </xsl:variable>
        <xsl:if test="exists($identifiers)">
            <xsl:map-entry key="'identifier'">
                <xsl:array select="$identifiers"/>
            </xsl:map-entry>
        </xsl:if>
    </xsl:template>
    
    <xsl:template match="contrib-id[normalize-space(lower-case(@contrib-id-type)) = 'orcid']" as="map(*)">
        <xsl:variable name="uri" as="xs:string" select="if (starts-with(., 'http')) then string() else 'https://orcid.org/' || string()"/>
        <xsl:sequence select="j:PropertyValue('orcid', $uri)"/>
    </xsl:template>
    
    <xsl:template name="j:affiliation" as="map(*)?">
        <xsl:context-item as="element()"/>
        <xsl:variable name="affiliations" as="item()*">
            <xsl:note>include aff that is within the same contrib</xsl:note>
            <xsl:apply-templates select="head(ancestor-or-self::contrib)/aff"/>
            <xsl:note>include aff that is linked by xref</xsl:note>
            <xsl:apply-templates select="head(ancestor-or-self::contrib)/xref/key('j:element-by-id', tokenize(@rid, ' '))[self::aff]"/>
        </xsl:variable>
        <xsl:if test="exists($affiliations)">
            <xsl:map-entry key="'affiliation'">
                <xsl:array>
                    <xsl:sequence select="$affiliations"/>
                </xsl:array>
            </xsl:map-entry>
        </xsl:if>
    </xsl:template>
    
    <xsl:template name="j:contribRole" as="map(*)?">
        <xsl:context-item as="element(contrib)"/>
        <xsl:variable name="roles" as="item()*">
            <xsl:apply-templates select="role"/>
        </xsl:variable>
        <xsl:sequence select="j:mapEntryIfExists('jobTitle', $roles)"/>
    </xsl:template>
    
    <xsl:template match="role" as="xs:string">
        <xsl:sequence select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="role[j:isCreditRole(.)]" as="map(*)">
        <!-- TODO CRediT roles normalization of variations -->
        <xsl:sequence select="map{
            '@type': 'DefinedTerm',
            'inDefinedTermSet': 'https://credit.niso.org/',
            'termCode': string(),
            'identifier': string(@vocab-term-identifier)
            }"/>
    </xsl:template>
    
    <xsl:function name="j:isCreditRole" as="xs:boolean">
        <xsl:param name="role" as="element(role)"/>
        <xsl:variable name="patterns" as="xs:string*" select="(
            'credit\.niso\.org',
            'casrai\.org/credit/'
            )"/>
        <xsl:variable name="locations" as="xs:string*" select="(
            $role/@content-type,
            $role/@vocab-term-identifier
            )"/>
        <xsl:sequence select="some $p in $patterns, $l in $locations satisfies matches($l, $p, 'i')"/>
    </xsl:function>
    
    
    <xsl:template match="aff" as="map(*)">
        <xsl:map>
            <xsl:map-entry key="'@type'" select="'Organization'"/>
            <xsl:map-entry key="'name'" select="j:string(node() except label)"/>
            <xsl:if test=".//institution-id">
                <xsl:map-entry key="'identifier'">
                    <xsl:array>
                        <xsl:apply-templates select=".//institution-id"/>
                    </xsl:array>
                </xsl:map-entry>
            </xsl:if>
            
            <xsl:variable name="location" as="map(*)*">
                <xsl:apply-templates select="country | state | city"/>
            </xsl:variable>
            <xsl:if test="exists($location)">
                <xsl:map-entry key="'location'">
                    <xsl:map>
                        <xsl:map-entry key="'@type'" select="'PostalAddress'"/>
                        <xsl:sequence select="$location"/>
                    </xsl:map>
                </xsl:map-entry>
            </xsl:if>
        </xsl:map>
    </xsl:template>
    
    <xsl:template match="institution-id" mode="html" as="empty-sequence()"/>
    
    <xsl:template match="institution-id" as="map(*)">
        <xsl:sequence select="j:PropertyValue(string(@institution-id-type), string())"/>
    </xsl:template>
    
    <xsl:template match="country" as="map(*)">
        <xsl:map-entry key="'addressCountry'" select="head((@country, j:string(.)))"/>
    </xsl:template>
    
    <xsl:template match="state" as="map(*)">
        <xsl:map-entry key="'addressRegion'" select="j:string(.)"/>
    </xsl:template>
    
    <xsl:template match="city" as="map(*)">
        <xsl:map-entry key="'addressLocality'" select="j:string(.)"/>
    </xsl:template>
    
</xsl:stylesheet>