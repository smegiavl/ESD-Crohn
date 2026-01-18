# Cargar librería SPARQL
library(SPARQL)

# Indicamos nuestro grafo de Blazegraph
endpoint <- "http://dayhoff.inf.um.es:3043/blazegraph/namespace/Crohn_ESD_SMV/sparql"


### CONSULTAS ###

# Consulta básica - comprobar nº tripletas
query0 <- "SELECT (COUNT(*) as ?tripletas) WHERE { ?s ?p ?o }"

query_result0 <- SPARQL(endpoint, query0)
View(query_result0$results)



# Consulta 1 - MUESTRA TODAS LAS PROTEÍNAS CODIFICADAS POR GENES 
# AGRUPADAS POR SUS SUBTIPOS CLÍNICOS 
query1 <- "
PREFIX crohn_r: <http://crohn_recursos.um.es/>
PREFIX crohn_o: <http://crohn_ontologia.um.es/>
PREFIX rdfs: <http://w3.org/2000/01/rdf-schema#>

SELECT ?subtipo_label (GROUP_CONCAT(DISTINCT ?protein; separator=', ') AS ?proteinas)
WHERE {
  ?subtipo a crohn_o:ClinicalSubtype .
	?subtipo rdfs:label ?subtipo_label .
	?subtipo crohn_o:hasGeneticSusceptibilityFactor ?gene .
	?gene crohn_o:encodes ?protein .
}
GROUP BY ?subtipo_label
ORDER BY ?subtipo_label
"

query_result1 <- SPARQL(endpoint, query1)
View(query_result1$results)



# Consulta 2 -PROCESOS BIOLÓGICOS DONDE PARTICIPAN PROTEINAS >700 aá IMPLICADAS EN EL SUBTIPO B1

query2 <- "
PREFIX crohn_r: <http://crohn_recursos.um.es/> 
PREFIX crohn_o: <http://crohn_ontologia.um.es/> 
PREFIX up: <http://purl.uniprot.org/core/> 
PREFIX xsd: <http://w3.org/2001/XMLSchema#0> 

SELECT DISTINCT ?protein ?process ?length
WHERE {
  crohn_r:InflammatorySubtype crohn_o:hasGeneticSusceptibilityFactor ?gene .
  ?gene crohn_o:encodes ?protein .
  ?protein crohn_o:participatesIn ?process .
  ?protein up:length ?length .
  
  FILTER(?length > 700) 
}
ORDER BY DESC(?length)
"

query_result2 <- SPARQL(endpoint, query2)
View(query_result2$results)



# Consulta 3 - CLASIFICACIÓN POR TIPO CELULAR Y CONTAJE DE PROTEÍNAS GRANDES
query3 <- "
PREFIX crohn_r: <http://crohn_recursos.um.es/> 
PREFIX crohn_o: <http://crohn_ontologia.um.es/> 
PREFIX up: <http://purl.uniprot.org/core/> 
PREFIX xsd: <http://w3.org/2001/XMLSchema#0> 

SELECT ?cellType (COUNT(DISTINCT ?protein) AS ?numProteins)
WHERE {
  crohn_r:InflammatorySubtype crohn_o:hasGeneticSusceptibilityFactor ?gene .
  crohn_r:InflammatorySubtype crohn_o:affectsCell ?cellType .
  ?gene crohn_o:encodes ?protein .
  ?protein up:length ?length .
  
  FILTER(?length > 650)
}
GROUP BY ?cellType
ORDER BY DESC(?numProteins)
"

query_result3 <- SPARQL(endpoint, query3)
View(query_result3$results)




# Consulta 4 - PROCESOS BIOLÓGICOS AFECTADOS POR FÁRMACOS Y SU DIANA MOLECULAR
query4 <- "
PREFIX crohn_o: <http://crohn_ontologia.um.es/>
  
  SELECT DISTINCT ?drug ?process ?protein
WHERE {
  ?drug crohn_o:drugInhibits ?protein .
  ?protein crohn_o:participatesIn ?process
}
"

query_result4 <- SPARQL(endpoint, query4)
View(query_result4$results)




# Consulta 5 - ¿QUÉ FÁRMACOS PUEDEN USARSE CUANDO HAY INFLAMACIÓN 
# INTESTINAL Y QUÉ PROTEÍNAS INHIBEN ?
query5 <- "
PREFIX crohn_r: <http://crohn_recursos.um.es/>
PREFIX crohn_o: <http://crohn_ontologia.um.es/>
  
SELECT DISTINCT ?drug ?protein
WHERE {
  ?subtype crohn_o:hasPhenotype crohn_r:IntestinalInflammation .
  ?subtype crohn_o:treatedWith ?drug .
  ?drug crohn_o:drugInhibits ?protein .
}
"

query_result5 <- SPARQL(endpoint, query5)
View(query_result5$results)
