# JATS & BITS to Schema.org JSON-LD

The goal of this project is to provide a transformation from JATS and BITS XML to Schema.org JSON-LD format. 

This transformation uses XSLT 4.0 which is efficient for transformations between XML and JSON.

The output of this transformation has been tested to pass validation using the [Schema.org Markup Validator](https://validator.schema.org/). JATS XML input produces output in JSON format that adheres to https://schema.org/ScholarlyArticle, and BITS XML input produces output in JSON format that adheres to https://schema.org/Book.

Transforming from JATS and BITS, formats which can contain rich metadata and content, to JSON-LD using the Schema.org vocabulary, a structured linked data format, is an inherently lossy conversion. Also, there are various options in how information can be represented in each of these formats. Transforming from one to another involves making reasonable choices about what information is important to include and how to present the information in a way that can be understood (by humans and machines), and utilizing best practices as much as possible.

Rich text is converted by transforming JATS/BITS elements to HTML elements and then serialized to a JSON string value. Article abstracts contain rich text more often than not, and article titles, names, etc. can also contain rich text. At present only basic formatting is supported, such as: italic, bold, superscript, subscript, external links, MathML, and paragraphs.

## Prerequisites

- Java 11+ installed
- Saxon 12+ JAR and a license for Saxon PE or EE
- oXygen XML Editor (optional)

At the present time, a paid license for Saxon PE (Professional Edition) or Saxon EE (Enterprise Edition) is required because the free Saxon HE (Home Edition) does not have support for XSLT 4.0. One option is to use oXygen XML Editor version 27+, which includes Saxon PE and Saxon EE version 12+. There is a free trial available for oXygen XML Editor. Another option is to obtain the jar files and a free 30 day license for Saxon PE or EE from https://www.saxonica.com/. Another option is to purchase a license for Saxon PE, which is very reasonably priced (£60.00).

For example, download SaxonJ-PE 12.9 from https://www.saxonica.com/ and register for a 30-day evaluation license. Then place `saxon-pe-12.9.jar` and `saxon-license.lic` in the folder `saxon` in the project folder (relative to this readme file). Then run:

`gradlew jatsBitsToSchemaOrgJsonLd -Pinput=path/to/file.xml`.

If you are using oXygen XML Editor, open the project file `jats-bits-to-schemaorg-json-ld.xpr`, open `jats-bits-to-schemaorg-json-ld.xsl` and open some JATS or BITS XML documents, and then run the XSLT using the transformation scenario `JATS/BITS to Schema.org JSON-LD`.
