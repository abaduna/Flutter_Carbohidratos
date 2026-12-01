import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const MonosaccharidesStudyApp());
}

// ============================================================================
// MODELOS DE DOMINIO QUÍMICO
// ============================================================================

enum SugarType { aldosa, cetosa }

enum StudyMode { flashcards, quiz }

enum FlashcardDirection { nameToStructure, structureToName }

class ChiralCenter {
  final int carbonNumber;
  final bool ohOnRight; // En proyección de Fischer (serie D: último centro = true)
  final String cip; // Descriptor Cahn-Ingold-Prelog: 'R' o 'S'

  const ChiralCenter({
    required this.carbonNumber,
    required this.ohOnRight,
    required this.cip,
  });

  String get label => 'C$carbonNumber-$cip';
}

class CyclicInfo {
  final bool supportsPyranose;
  final bool supportsFuranose;
  final String predominantForm;
  final String cyclicNote;

  const CyclicInfo({
    required this.supportsPyranose,
    required this.supportsFuranose,
    required this.predominantForm,
    required this.cyclicNote,
  });

  bool get canCyclize => supportsPyranose || supportsFuranose;
}

class Monosaccharide {
  final String id;
  final String name;
  final List<String> synonyms;
  final SugarType type;
  final int carbonCount;
  final String classification;
  final String formula;
  final String molarMass;
  final List<ChiralCenter> centers;
  final CyclicInfo cyclicInfo;
  final String keyEpimerNote;
  final String biologicalRole;

  const Monosaccharide({
    required this.id,
    required this.name,
    required this.synonyms,
    required this.type,
    required this.carbonCount,
    required this.classification,
    required this.formula,
    required this.molarMass,
    required this.centers,
    required this.cyclicInfo,
    required this.keyEpimerNote,
    required this.biologicalRole,
  });

  bool get isAldose => type == SugarType.aldosa;

  String get stereochemistryNotation {
    if (centers.isEmpty) return 'Aquiral (sin estereocentros)';
    return centers.map((c) => c.label).join(', ');
  }

  String get fischerPatternSummary {
    if (centers.isEmpty) return 'Sin centros quirales';
    return centers.map((c) => 'C${c.carbonNumber}:${c.ohOnRight ? "Der" : "Izq"}').join(' · ');
  }
}

class EpimerMatch {
  final int carbonNumber;
  final Monosaccharide partner;

  const EpimerMatch({required this.carbonNumber, required this.partner});
}

// ============================================================================
// BASE DE DATOS INTERNA: MONOSACÁRIDOS DE LA SERIE D (15 ALDOSAS + 8 CETOSAS)
// ============================================================================

const List<Monosaccharide> kMonosaccharides = [
  // --- ALDOTRIOSA (3C) ---
  Monosaccharide(
    id: 'd_gliceraldehido',
    name: 'D-Gliceraldehído',
    synonyms: ['(2R)-2,3-dihidroxipropanal', 'D-glicerosa'],
    type: SugarType.aldosa,
    carbonCount: 3,
    classification: 'Aldotriosa',
    formula: 'C₃H₆O₃',
    molarMass: '90.08 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: false,
      supportsFuranose: false,
      predominantForm: 'Cadena abierta (y dímero/hidrato)',
      cyclicNote: 'Demasiado corto para formar hemiacetales cíclicos intramoleculares estables.',
    ),
    keyEpimerNote: 'Molécula de referencia de la serie D (única aldotriosa D; su enantiómero es L-gliceraldehído).',
    biologicalRole: 'El D-gliceraldehído-3-fosfato es un intermediario central en la glucólisis, gluconeogénesis y ciclo de Calvin.',
  ),

  // --- ALDOTETROSAS (4C) ---
  Monosaccharide(
    id: 'd_eritrosa',
    name: 'D-Eritrosa',
    synonyms: ['(2R,3R)-2,3,4-trihidroxibutanal'],
    type: SugarType.aldosa,
    carbonCount: 4,
    classification: 'Aldotetrosa',
    formula: 'C₄H₈O₄',
    molarMass: '120.10 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: false,
      supportsFuranose: false,
      predominantForm: 'Cadena abierta / dímero en solución',
      cyclicNote: 'Las tetrosas no forman anillos piranosa o furanosa estables por tensión estérica.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Treosa (ambos -OH a la derecha en Fischer).',
    biologicalRole: 'La D-eritrosa-4-fosfato participa en la vía de las pentosas fosfato y en la ruta del shikimato para aminoácidos aromáticos.',
  ),
  Monosaccharide(
    id: 'd_treosa',
    name: 'D-Treosa',
    synonyms: ['(2S,3R)-2,3,4-trihidroxibutanal'],
    type: SugarType.aldosa,
    carbonCount: 4,
    classification: 'Aldotetrosa',
    formula: 'C₄H₈O₄',
    molarMass: '120.10 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: false,
      supportsFuranose: false,
      predominantForm: 'Cadena abierta / dímero',
      cyclicNote: 'No forma anillos hemiacetálicos intramoleculares de 5 o 6 miembros.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Eritrosa (da nombre a la configuración "treo").',
    biologicalRole: 'Bloque quiral de referencia en síntesis orgánica; su derivado fosforilado aparece en rutas metabólicas bacterianas.',
  ),

  // --- ALDOPENTOSAS (5C) ---
  Monosaccharide(
    id: 'd_ribosa',
    name: 'D-Ribosa',
    synonyms: ['Azúcar del ARN', 'D-ribo-pentosa'],
    type: SugarType.aldosa,
    carbonCount: 5,
    classification: 'Aldopentosa',
    formula: 'C₅H₁₀O₅',
    molarMass: '150.13 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'β-D-ribopiranosa (libre) / β-D-ribofuranosa (ARN)',
      cyclicNote: 'En solución acuosa predomina como α/β-D-ribopiranosa (~79%), pero en nucleótidos adopta β-D-ribofuranosa.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Arabinosa y en C-3 de la D-Xilosa (todos los -OH a la derecha).',
    biologicalRole: 'Componente estructural esencial del ARN, ATP, NADH, FAD y múltiples coenzimas metabólicas.',
  ),
  Monosaccharide(
    id: 'd_arabinosa',
    name: 'D-Arabinosa',
    synonyms: ['Azúcar de goma arábiga', 'D-arabino-pentosa'],
    type: SugarType.aldosa,
    carbonCount: 5,
    classification: 'Aldopentosa',
    formula: 'C₅H₁₀O₅',
    molarMass: '150.13 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α/β-D-arabinopiranosa',
      cyclicNote: 'Cicla principalmente como piranosa mediante C5-OH, aunque la arabinofuranosa ocurre en micobacterias.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Ribosa y en C-3 de la D-Lixosa.',
    biologicalRole: 'Presente en polisacáridos de paredes celulares vegetales y en el arabinogalactano de micobacterias (en forma D).',
  ),
  Monosaccharide(
    id: 'd_xilosa',
    name: 'D-Xilosa',
    synonyms: ['Azúcar de madera', 'D-xilo-pentosa'],
    type: SugarType.aldosa,
    carbonCount: 5,
    classification: 'Aldopentosa',
    formula: 'C₅H₁₀O₅',
    molarMass: '150.13 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α/β-D-xilopiranosa',
      cyclicNote: 'Más del 99% en solución existe como anillo piranosa (C5-OH → C1).',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Lixosa y en C-3 de la D-Ribosa.',
    biologicalRole: 'Monómero principal de los xilanos (hemicelulosa vegetal); usada en pruebas clínicas de absorción intestinal.',
  ),
  Monosaccharide(
    id: 'd_lixosa',
    name: 'D-Lixosa',
    synonyms: ['D-lixo-pentosa'],
    type: SugarType.aldosa,
    carbonCount: 5,
    classification: 'Aldopentosa',
    formula: 'C₅H₁₀O₅',
    molarMass: '150.13 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α-D-lixopiranosa',
      cyclicNote: 'Predomina la forma α/β-D-lixopiranosa en equilibrio acuoso.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Xilosa y en C-3 de la D-Arabinosa.',
    biologicalRole: 'Poco común en la naturaleza; se encuentra en glicolípidos de la pared celular de ciertas bacterias.',
  ),

  // --- ALDOHEXOSAS (6C) ---
  Monosaccharide(
    id: 'd_alosa',
    name: 'D-Alosa',
    synonyms: ['β-D-alopiranosa (forma cristalina)'],
    type: SugarType.aldosa,
    carbonCount: 6,
    classification: 'Aldohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'β-D-alopiranosa',
      cyclicNote: 'En solución adopta mayoritariamente el anillo piranosa (C5-OH → C1), con ~10% de furanosa.',
    ),
    keyEpimerNote: 'Epímero en C-3 de la D-Glucosa, en C-2 de la D-Altrosa y en C-4 de la D-Gulosa.',
    biologicalRole: 'Azúcar raro encontrado en plantas como Protea rubropilosa; investigado como edulcorante bajo en calorías.',
  ),
  Monosaccharide(
    id: 'd_altrosa',
    name: 'D-Altrosa',
    synonyms: ['D-altro-hexosa'],
    type: SugarType.aldosa,
    carbonCount: 6,
    classification: 'Aldohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α/β-D-altropiranosa y furanosa',
      cyclicNote: 'Presenta una proporción notable de anillos furanosa (~33%) además de α/β-altropiranosa.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Alosa, en C-3 de la D-Manosa y en C-4 de la D-Idosa.',
    biologicalRole: 'Aldohexosa rara en la naturaleza; se ha aislado en cepas bacterianas como Butyrivibrio fibrisolvens.',
  ),
  Monosaccharide(
    id: 'd_glucosa',
    name: 'D-Glucosa',
    synonyms: ['Dextrosa', 'Azúcar de uva', 'Azúcar sanguíneo'],
    type: SugarType.aldosa,
    carbonCount: 6,
    classification: 'Aldohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'β-D-glucopiranosa (~64%) y α-D-glucopiranosa (~36%)',
      cyclicNote: 'La β-D-glucopiranosa tiene todos sus sustituyentes voluminosos en posición ecuatorial, otorgándole gran estabilidad.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Manosa, en C-3 de la D-Alosa y en C-4 de la D-Galactosa.',
    biologicalRole: 'Principal combustible energético celular (glucólisis y respiración), monómero de glucógeno, almidón y celulosa.',
  ),
  Monosaccharide(
    id: 'd_manosa',
    name: 'D-Manosa',
    synonyms: ['Seminosa', 'Carubinosa'],
    type: SugarType.aldosa,
    carbonCount: 6,
    classification: 'Aldohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α-D-manopiranosa (~67%) y β-D-manopiranosa (~33%)',
      cyclicNote: 'El anómero α predomina en solución debido al efecto anomérico favorable en C-2 axial.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Glucosa y en C-4 de la D-Talosa.',
    biologicalRole: 'Fundamental en la N-glicosilación de proteínas en el retículo endoplasmático y en polisacáridos de levaduras.',
  ),
  Monosaccharide(
    id: 'd_gulosa',
    name: 'D-Gulosa',
    synonyms: ['D-gulo-hexosa'],
    type: SugarType.aldosa,
    carbonCount: 6,
    classification: 'Aldohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'β-D-gulopiranosa (~78%)',
      cyclicNote: 'Predomina como anillo piranosa (C5-OH → C1) en equilibrio acuoso.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Idosa, en C-3 de la D-Galactosa y en C-4 de la D-Alosa.',
    biologicalRole: 'Monosacárido poco frecuente; aparece en lípidos de arqueas halófilas y en el antibiótico bleomicina.',
  ),
  Monosaccharide(
    id: 'd_idosa',
    name: 'D-Idosa',
    synonyms: ['D-ido-hexosa'],
    type: SugarType.aldosa,
    carbonCount: 6,
    classification: 'Aldohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α/β-D-idopiranosa (~75%) y furanosa (~25%)',
      cyclicNote: 'Muestra equilibrio apreciable entre formas piranosa y furanosa en solución.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Gulosa, en C-3 de la D-Talosa y en C-4 de la D-Altrosa.',
    biologicalRole: 'No se halla libre comúnmente; su derivado epimérico L-idurónico es vital en glicosaminoglicanos como la heparina.',
  ),
  Monosaccharide(
    id: 'd_galactosa',
    name: 'D-Galactosa',
    synonyms: ['Azúcar cerebral', 'Cerebrosa'],
    type: SugarType.aldosa,
    carbonCount: 6,
    classification: 'Aldohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'β-D-galactopiranosa (~64%) y α-D-galactopiranosa (~30%)',
      cyclicNote: 'En la lactosa está unida como β-D-galactopiranosa mediante enlace β(1→4) a la glucosa.',
    ),
    keyEpimerNote: 'Epímero en C-4 de la D-Glucosa y en C-2 de la D-Talosa.',
    biologicalRole: 'Constituyente de la lactosa, glicolípidos del sistema nervioso (cerebrósidos) y antígenos de grupos sanguíneos.',
  ),
  Monosaccharide(
    id: 'd_talosa',
    name: 'D-Talosa',
    synonyms: ['D-talo-hexosa'],
    type: SugarType.aldosa,
    carbonCount: 6,
    classification: 'Aldohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 2, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α-D-talopiranosa (~40%) y β-D-talopiranosa (~29%)',
      cyclicNote: 'Presenta una fracción significativa de furanosas (~31%) en equilibrio acuoso.',
    ),
    keyEpimerNote: 'Epímero en C-2 de la D-Galactosa, en C-3 de la D-Idosa y en C-4 de la D-Manosa.',
    biologicalRole: 'Azúcar raro presente en algunos antibióticos aminoglucósidos y polisacáridos bacterianos.',
  ),

  // --- CETOTRIOSA (3C) ---
  Monosaccharide(
    id: 'd_dihidroxiacetona',
    name: 'D-Dihidroxiacetona',
    synonyms: ['DHA', '1,3-dihidroxipropan-2-ona', 'Glicerona'],
    type: SugarType.cetosa,
    carbonCount: 3,
    classification: 'Cetotriosa',
    formula: 'C₃H₆O₃',
    molarMass: '90.08 g/mol',
    centers: [],
    cyclicInfo: CyclicInfo(
      supportsPyranose: false,
      supportsFuranose: false,
      predominantForm: 'Cadena abierta (aquiral)',
      cyclicNote: 'Único monosacárido sin carbonos quirales ni formas cíclicas intramoleculares.',
    ),
    keyEpimerNote: 'Aquiral (se agrupa como referencia base de las cetosas de la serie D).',
    biologicalRole: 'Su éster fosfato (DHAP) participa en la glucólisis y la lanzadera del glicerol-3-fosfato; se usa en cosmética autobronceadora.',
  ),

  // --- CETOTETROSA (4C) ---
  Monosaccharide(
    id: 'd_eritrulosa',
    name: 'D-Eritrulosa',
    synonyms: ['D-glicero-tetrulosa'],
    type: SugarType.cetosa,
    carbonCount: 4,
    classification: 'Cetotetrosa',
    formula: 'C₄H₈O₄',
    molarMass: '120.10 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: false,
      supportsFuranose: false,
      predominantForm: 'Cadena abierta',
      cyclicNote: 'Con solo 4 carbonos y cetona en C-2, no forma hemicetales cíclicos estables.',
    ),
    keyEpimerNote: 'Única cetotetrosa de la serie D (isómero funcional de D-Eritrosa y D-Treosa).',
    biologicalRole: 'Intermediario en rutas de degradación de pentosas y empleada en formulaciones cosméticas junto a la DHA.',
  ),

  // --- CETOPENTOSAS (5C) ---
  Monosaccharide(
    id: 'd_ribulosa',
    name: 'D-Ribulosa',
    synonyms: ['D-eritro-2-pentulosa'],
    type: SugarType.cetosa,
    carbonCount: 5,
    classification: 'Cetopentosa',
    formula: 'C₅H₁₀O₅',
    molarMass: '150.13 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: false,
      supportsFuranose: true,
      predominantForm: 'Cadena abierta / α,β-D-ribulofuranosa',
      cyclicNote: 'Al tener 5 carbonos y cetona en C-2, solo puede formar anillo furanosa (C5-OH → C2).',
    ),
    keyEpimerNote: 'Epímero en C-3 de la D-Xilulosa.',
    biologicalRole: 'La D-ribulosa-1,5-bisfosfato (RuBP) es el aceptor de CO₂ catalizado por RuBisCO en el ciclo de Calvin de la fotosíntesis.',
  ),
  Monosaccharide(
    id: 'd_xilulosa',
    name: 'D-Xilulosa',
    synonyms: ['D-treo-2-pentulosa'],
    type: SugarType.cetosa,
    carbonCount: 5,
    classification: 'Cetopentosa',
    formula: 'C₅H₁₀O₅',
    molarMass: '150.13 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: false,
      supportsFuranose: true,
      predominantForm: 'Cadena abierta / α,β-D-xilulofuranosa',
      cyclicNote: 'Forma exclusivamente anillos furanosa de 5 miembros mediante ataque de C5-OH a C2=O.',
    ),
    keyEpimerNote: 'Epímero en C-3 de la D-Ribulosa.',
    biologicalRole: 'La D-xilulosa-5-fosfato es intermediario clave de la vía de las pentosas fosfato y activador de la lipogénesis hepática.',
  ),

  // --- CETOHEXOSAS (6C) ---
  Monosaccharide(
    id: 'd_psicosa',
    name: 'D-Psicosa',
    synonyms: ['D-alulosa', 'D-ribo-2-hexulosa'],
    type: SugarType.cetosa,
    carbonCount: 6,
    classification: 'Cetohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α-D-psicofuranosa y α/β-D-psicopiranosa',
      cyclicNote: 'En equilibrio presenta ~39% α-furanosa, ~24% α-piranosa, ~22% β-piranosa y ~15% β-furanosa.',
    ),
    keyEpimerNote: 'Epímero en C-3 de la D-Fructosa y en C-4 de la D-Sorbosa.',
    biologicalRole: 'Azúcar raro natural presente en trazas de trigo e higos; posee ~70% del dulzor de la sacarosa con aporte calórico mínimo.',
  ),
  Monosaccharide(
    id: 'd_fructosa',
    name: 'D-Fructosa',
    synonyms: ['Levulosa', 'Azúcar de la fruta'],
    type: SugarType.cetosa,
    carbonCount: 6,
    classification: 'Cetohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'β-D-fructopiranosa (libre ~70%) / β-D-fructofuranosa (sacarosa)',
      cyclicNote: 'Libre en solución fría predomina como β-D-fructopiranosa; en disacáridos como la sacarosa forma anillo β-furanosa.',
    ),
    keyEpimerNote: 'Epímero en C-3 de la D-Psicosa y en C-4 de la D-Tagatosa (comparte C3–C5 con D-Glucosa).',
    biologicalRole: 'Monosacárido de frutas y miel; parte de la sacarosa e inulina, y fuente energética clave en espermatozoides y metabolismo hepático.',
  ),
  Monosaccharide(
    id: 'd_sorbosa',
    name: 'D-Sorbosa',
    synonyms: ['D-xilo-2-hexulosa'],
    type: SugarType.cetosa,
    carbonCount: 6,
    classification: 'Cetohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 3, ohOnRight: true, cip: 'R'),
      ChiralCenter(carbonNumber: 4, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α-D-sorbopiranosa (~98%)',
      cyclicNote: 'Cicla casi exclusivamente como α-D-sorbopiranosa (C6-OH → C2=O) en solución acuosa.',
    ),
    keyEpimerNote: 'Epímero en C-3 de la D-Tagatosa y en C-4 de la D-Psicosa.',
    biologicalRole: 'Isómero D de la sorbosa (su enantiómero L-sorbosa es el precursor industrial clave de la vitamina C / ácido ascórbico).',
  ),
  Monosaccharide(
    id: 'd_tagatosa',
    name: 'D-Tagatosa',
    synonyms: ['D-lixo-2-hexulosa'],
    type: SugarType.cetosa,
    carbonCount: 6,
    classification: 'Cetohexosa',
    formula: 'C₆H₁₂O₆',
    molarMass: '180.16 g/mol',
    centers: [
      ChiralCenter(carbonNumber: 3, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 4, ohOnRight: false, cip: 'S'),
      ChiralCenter(carbonNumber: 5, ohOnRight: true, cip: 'R'),
    ],
    cyclicInfo: CyclicInfo(
      supportsPyranose: true,
      supportsFuranose: true,
      predominantForm: 'α-D-tagatopiranosa (~79%) y β-D-tagatopiranosa (~16%)',
      cyclicNote: 'Predomina claramente como piranosa en solución; el anómero α estabiliza el efecto anomérico.',
    ),
    keyEpimerNote: 'Epímero en C-4 de la D-Fructosa y en C-3 de la D-Sorbosa.',
    biologicalRole: 'Presente en pequeñas cantidades en productos lácteos calentados; se usa como edulcorante prebiótico de bajo índice glucémico.',
  ),
];

List<EpimerMatch> findEpimers(Monosaccharide sugar) {
  if (sugar.centers.isEmpty) return const [];
  final matches = <EpimerMatch>[];
  for (final other in kMonosaccharides) {
    if (other.id == sugar.id) continue;
    if (other.type != sugar.type || other.carbonCount != sugar.carbonCount) {
      continue;
    }
    int diffCount = 0;
    int diffCarbon = -1;
    for (int i = 0; i < sugar.centers.length; i++) {
      if (sugar.centers[i].ohOnRight != other.centers[i].ohOnRight) {
        diffCount++;
        diffCarbon = sugar.centers[i].carbonNumber;
      }
    }
    if (diffCount == 1) {
      matches.add(EpimerMatch(carbonNumber: diffCarbon, partner: other));
    }
  }
  matches.sort((a, b) => a.carbonNumber.compareTo(b.carbonNumber));
  return matches;
}

// ============================================================================
// GESTIÓN DE ESTADO GLOBAL (ChangeNotifier)
// ============================================================================

class StudyController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  final Set<String> _selectedIds = {
    'd_ribosa',
    'd_glucosa',
    'd_manosa',
    'd_galactosa',
    'd_fructosa',
  };
  StudyMode _activeMode = StudyMode.flashcards;
  FlashcardDirection _flashcardDirection = FlashcardDirection.nameToStructure;
  int _currentTab = 0;

  ThemeMode get themeMode => _themeMode;
  Set<String> get selectedIds => Set.unmodifiable(_selectedIds);
  StudyMode get activeMode => _activeMode;
  FlashcardDirection get flashcardDirection => _flashcardDirection;
  int get currentTab => _currentTab;

  List<Monosaccharide> get selectedSugars =>
      kMonosaccharides.where((s) => _selectedIds.contains(s.id)).toList();

  void toggleThemeMode() {
    if (_themeMode == ThemeMode.dark) {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.dark;
    }
    notifyListeners();
  }

  void setTab(int index) {
    _currentTab = index;
    notifyListeners();
  }

  void setStudyMode(StudyMode mode) {
    _activeMode = mode;
    notifyListeners();
  }

  void setFlashcardDirection(FlashcardDirection dir) {
    _flashcardDirection = dir;
    notifyListeners();
  }

  void toggleSugar(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void selectAll() {
    _selectedIds
      ..clear()
      ..addAll(kMonosaccharides.map((s) => s.id));
    notifyListeners();
  }

  void deselectAll() {
    _selectedIds.clear();
    notifyListeners();
  }

  void selectOnlyAldoses() {
    _selectedIds
      ..clear()
      ..addAll(kMonosaccharides.where((s) => s.isAldose).map((s) => s.id));
    notifyListeners();
  }

  void selectOnlyKetoses() {
    _selectedIds
      ..clear()
      ..addAll(kMonosaccharides.where((s) => !s.isAldose).map((s) => s.id));
    notifyListeners();
  }

  void selectOnlyHexoses() {
    _selectedIds
      ..clear()
      ..addAll(kMonosaccharides.where((s) => s.carbonCount == 6).map((s) => s.id));
    notifyListeners();
  }
}

// ============================================================================
// APLICACIÓN PRINCIPAL Y TEMA MATERIAL 3 ("LABORATORIO MODERNO")
// ============================================================================

class MonosaccharidesStudyApp extends StatefulWidget {
  const MonosaccharidesStudyApp({super.key});

  @override
  State<MonosaccharidesStudyApp> createState() => _MonosaccharidesStudyAppState();
}

class _MonosaccharidesStudyAppState extends State<MonosaccharidesStudyApp> {
  final StudyController _controller = StudyController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF0A6C7A);

    final lightScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'D-Sacáridos Lab',
          debugShowCheckedModeBanner: false,
          themeMode: _controller.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: lightScheme,
            scaffoldBackgroundColor: const Color(0xFFF4F8F9),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: darkScheme,
            scaffoldBackgroundColor: const Color(0xFF0E1517),
          ),
          home: MainShell(controller: _controller),
        );
      },
    );
  }
}

class MainShell extends StatelessWidget {
  final StudyController controller;

  const MainShell({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedCount = controller.selectedIds.length;

    final screens = [
      StudySetupScreen(controller: controller),
      FlashcardsScreen(controller: controller),
      QuizScreen(controller: controller),
      LibraryScreen(controller: controller),
      const EpimerComparatorScreen(),
    ];

    const titles = [
      'Configuración de Estudio',
      'Flashcards D-Serie',
      'Quiz Bioquímico',
      'Biblioteca & Glosario',
      'Comparador de Epímeros',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.hexagon_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                titles[controller.currentTab],
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Chip(
              visualDensity: VisualDensity.compact,
              avatar: Icon(
                Icons.check_circle_outline,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: Text('$selectedCount/23'),
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: controller.toggleThemeMode,
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: controller.currentTab,
          children: screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.currentTab,
        onDestinationSelected: controller.setTab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'Estudio',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style),
            label: 'Flashcards',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz),
            label: 'Quiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Biblioteca',
          ),
          NavigationDestination(
            icon: Icon(Icons.compare_arrows_outlined),
            selectedIcon: Icon(Icons.compare_arrows),
            label: 'Epímeros',
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CUSTOM PAINTERS QUÍMICOS: PROYECCIÓN DE FISCHER Y PROYECCIÓN DE HAWORTH
// ============================================================================

class FischerPainter extends CustomPainter {
  final Monosaccharide sugar;
  final ColorScheme colorScheme;
  final bool showCipBadges;
  final Set<int> highlightedCarbons;

  FischerPainter({
    required this.sugar,
    required this.colorScheme,
    this.showCipBadges = true,
    this.highlightedCarbons = const {},
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color lineColor = isDark ? const Color(0xFFB8CDD1) : const Color(0xFF284146);
    final Color ohColor = isDark ? const Color(0xFF4DD0E1) : const Color(0xFF006978);
    final Color hColor = colorScheme.onSurfaceVariant;
    final Color carbonylColor = isDark ? const Color(0xFFFFB74D) : const Color(0xFFB25A00);
    final Color highlightBg = isDark
        ? const Color(0xFF5D4037).withAlpha(110)
        : const Color(0xFFFFE0B2).withAlpha(160);
    final Color highlightBorder = isDark ? const Color(0xFFFFB74D) : const Color(0xFFE65100);

    final bondPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final double cx = size.width * 0.50;
    final double hArm = math.min(size.width * 0.22, 62.0);

    // Calcular nodos verticales:
    // Aldosas: [C1(CHO), ...centers(C2..Cn-1), Cn(CH2OH)]
    // Cetosas: [C1(CH2OH), C2(C=O), ...centers(C3..Cn-1), Cn(CH2OH)]
    final int topFixedNodes = sugar.isAldose ? 1 : 2;
    final int totalRows = topFixedNodes + sugar.centers.length + 1;
    final double topMargin = 22.0;
    final double bottomMargin = 22.0;
    final double stepY = (size.height - topMargin - bottomMargin) / math.max(1, totalRows - 1);

    final List<double> rowYs = List.generate(totalRows, (i) => topMargin + i * stepY);

    // Dibujar bandas de resaltado para epímeros comparados
    for (int i = 0; i < sugar.centers.length; i++) {
      final center = sugar.centers[i];
      if (highlightedCarbons.contains(center.carbonNumber)) {
        final double y = rowYs[topFixedNodes + i];
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, y),
            width: size.width - 12,
            height: math.min(stepY * 0.78, 34),
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(rect, Paint()..color = highlightBg);
        canvas.drawRRect(
          rect,
          Paint()
            ..color = highlightBorder
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }
    }

    // Columna vertebral vertical (saltando las etiquetas de extremos y C=O)
    final double topEndY = rowYs.first + 11;
    final double bottomEndY = rowYs.last - 11;
    if (sugar.isAldose) {
      canvas.drawLine(Offset(cx, topEndY), Offset(cx, bottomEndY), bondPaint);
    } else {
      // C1(CH2OH) -> C2(C=O) -> resto
      final double c2y = rowYs[1];
      canvas.drawLine(Offset(cx, topEndY), Offset(cx, c2y - 11), bondPaint);
      canvas.drawLine(Offset(cx, c2y + 11), Offset(cx, bottomEndY), bondPaint);
    }

    // Etiqueta superior (C1)
    _drawCenteredText(
      canvas,
      sugar.isAldose ? 'CHO' : 'CH₂OH',
      Offset(cx, rowYs[0]),
      TextStyle(
        color: sugar.isAldose ? carbonylColor : lineColor,
        fontWeight: FontWeight.bold,
        fontSize: 13.5,
      ),
    );
    _drawCarbonBadge(canvas, 'C1', Offset(18, rowYs[0]), hColor);

    // Si es cetosa, dibujar C2 = C=O
    if (!sugar.isAldose) {
      _drawCenteredText(
        canvas,
        'C=O',
        Offset(cx, rowYs[1]),
        TextStyle(
          color: carbonylColor,
          fontWeight: FontWeight.bold,
          fontSize: 13.5,
        ),
      );
      _drawCarbonBadge(canvas, 'C2', Offset(18, rowYs[1]), carbonylColor);
    }

    // Centros quirales
    for (int i = 0; i < sugar.centers.length; i++) {
      final center = sugar.centers[i];
      final double y = rowYs[topFixedNodes + i];
      final bool isHighlighted = highlightedCarbons.contains(center.carbonNumber);

      // Línea horizontal de enlace Fischer
      canvas.drawLine(Offset(cx - hArm, y), Offset(cx + hArm, y), bondPaint);

      // Pequeño punto sutil en el carbono quiral
      canvas.drawCircle(
        Offset(cx, y),
        3.2,
        Paint()..color = isHighlighted ? highlightBorder : colorScheme.primary,
      );

      final String leftText = center.ohOnRight ? 'H' : 'HO';
      final String rightText = center.ohOnRight ? 'OH' : 'H';
      final Color leftColor = center.ohOnRight ? hColor : ohColor;
      final Color rightColor = center.ohOnRight ? ohColor : hColor;

      _drawCenteredText(
        canvas,
        leftText,
        Offset(cx - hArm - 16, y),
        TextStyle(
          color: leftColor,
          fontWeight: center.ohOnRight ? FontWeight.w500 : FontWeight.w800,
          fontSize: 13.5,
        ),
      );

      _drawCenteredText(
        canvas,
        rightText,
        Offset(cx + hArm + 16, y),
        TextStyle(
          color: rightColor,
          fontWeight: center.ohOnRight ? FontWeight.w800 : FontWeight.w500,
          fontSize: 13.5,
        ),
      );

      // Número de carbono a la izquierda
      _drawCarbonBadge(
        canvas,
        'C${center.carbonNumber}',
        Offset(18, y),
        isHighlighted ? highlightBorder : hColor,
        bold: isHighlighted,
      );

      // Descriptor (R)/(S) a la derecha
      if (showCipBadges) {
        final bool isR = center.cip == 'R';
        final Color cipColor = isR ? colorScheme.primary : colorScheme.tertiary;
        _drawPillBadge(
          canvas,
          '(${center.cip})',
          Offset(size.width - 20, y),
          cipColor.withAlpha(isDark ? 48 : 28),
          cipColor,
        );
      }
    }

    // Etiqueta inferior (Cn = CH2OH)
    _drawCenteredText(
      canvas,
      'CH₂OH',
      Offset(cx, rowYs.last),
      TextStyle(
        color: lineColor,
        fontWeight: FontWeight.bold,
        fontSize: 13.5,
      ),
    );
    _drawCarbonBadge(canvas, 'C${sugar.carbonCount}', Offset(18, rowYs.last), hColor);
  }

  void _drawCenteredText(Canvas canvas, String text, Offset center, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  void _drawCarbonBadge(
    Canvas canvas,
    String label,
    Offset center,
    Color color, {
    bool bold = false,
  }) {
    _drawCenteredText(
      canvas,
      label,
      center,
      TextStyle(
        color: color,
        fontSize: 10.5,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
      ),
    );
  }

  void _drawPillBadge(
    Canvas canvas,
    String text,
    Offset center,
    Color bg,
    Color fg,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: fg, fontSize: 10.5, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: tp.width + 10, height: tp.height + 4),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = bg);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant FischerPainter oldDelegate) {
    return oldDelegate.sugar.id != sugar.id ||
        oldDelegate.colorScheme != colorScheme ||
        oldDelegate.showCipBadges != showCipBadges ||
        oldDelegate.highlightedCarbons != highlightedCarbons;
  }
}

class _HaworthSubstituents {
  final int carbonNumber;
  final String up;
  final String down;

  const _HaworthSubstituents({
    required this.carbonNumber,
    required this.up,
    required this.down,
  });
}

class HaworthPainter extends CustomPainter {
  final Monosaccharide sugar;
  final bool isBeta;
  final bool isFuranose;
  final ColorScheme colorScheme;

  HaworthPainter({
    required this.sugar,
    required this.isBeta,
    required this.isFuranose,
    required this.colorScheme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!sugar.cyclicInfo.canCyclize) return;

    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color ringColor = isDark ? const Color(0xFFC5DCE0) : const Color(0xFF1F383D);
    final Color ohColor = isDark ? const Color(0xFF4DD0E1) : const Color(0xFF006978);
    final Color ch2ohColor = isDark ? const Color(0xFFFFB74D) : const Color(0xFF9E4F00);
    final Color hColor = colorScheme.onSurfaceVariant;
    final Color oxygenColor = isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828);

    final double cx = size.width * 0.50;
    final double cy = size.height * 0.50;
    final double rx = size.width * 0.27;
    final double ry = size.height * 0.20;
    final double stickLen = size.height * 0.16;

    if (isFuranose) {
      _paintFuranose(
        canvas,
        cx,
        cy,
        rx,
        ry,
        stickLen,
        ringColor,
        ohColor,
        ch2ohColor,
        hColor,
        oxygenColor,
      );
    } else {
      _paintPyranose(
        canvas,
        cx,
        cy,
        rx,
        ry,
        stickLen,
        ringColor,
        ohColor,
        ch2ohColor,
        hColor,
        oxygenColor,
      );
    }
  }

  List<_HaworthSubstituents> _buildPyranoseSubstituents() {
    // Orden de vértices del anillo (desde carbono anomérico en sentido horario):
    // [C_anom(der), C_b1(abajo-der), C_b2(abajo-izq), C_left(izq), C_topLeft(arriba-izq)]
    if (sugar.isAldose) {
      final c1 = _HaworthSubstituents(
        carbonNumber: 1,
        up: isBeta ? 'OH' : 'H',
        down: isBeta ? 'H' : 'OH',
      );
      final c2 = _fromCenter(sugar.centers[0]);
      final c3 = _fromCenter(sugar.centers[1]);
      final c4 = _fromCenter(sugar.centers[2]);
      final c5 = sugar.carbonCount == 6
          ? const _HaworthSubstituents(carbonNumber: 5, up: 'CH₂OH', down: 'H')
          : const _HaworthSubstituents(carbonNumber: 5, up: 'H', down: 'H');
      return [c1, c2, c3, c4, c5];
    } else {
      // Cetohexopiranosa (anillo C2..C6 + O)
      final c2 = _HaworthSubstituents(
        carbonNumber: 2,
        up: isBeta ? 'OH' : 'CH₂OH',
        down: isBeta ? 'CH₂OH' : 'OH',
      );
      final c3 = _fromCenter(sugar.centers[0]);
      final c4 = _fromCenter(sugar.centers[1]);
      final c5 = _fromCenter(sugar.centers[2]);
      const c6 = _HaworthSubstituents(carbonNumber: 6, up: 'H', down: 'H');
      return [c2, c3, c4, c5, c6];
    }
  }

  List<_HaworthSubstituents> _buildFuranoseSubstituents() {
    // Orden de vértices del pentágono (desde carbono anomérico en sentido horario):
    // [C_anom(der), C_b1(abajo-der), C_b2(abajo-izq), C_left(izq)]
    if (sugar.isAldose) {
      final c1 = _HaworthSubstituents(
        carbonNumber: 1,
        up: isBeta ? 'OH' : 'H',
        down: isBeta ? 'H' : 'OH',
      );
      final c2 = _fromCenter(sugar.centers[0]);
      final c3 = _fromCenter(sugar.centers[1]);
      late final _HaworthSubstituents c4;
      if (sugar.carbonCount == 5) {
        // Serie D: C4-OH estaba a la derecha -> CH2OH arriba
        c4 = const _HaworthSubstituents(carbonNumber: 4, up: 'CH₂OH', down: 'H');
      } else {
        // Aldohexofuranosa: depende de C4-OH
        final c4Right = sugar.centers[2].ohOnRight;
        c4 = _HaworthSubstituents(
          carbonNumber: 4,
          up: c4Right ? 'CH(OH)CH₂OH' : 'H',
          down: c4Right ? 'H' : 'CH(OH)CH₂OH',
        );
      }
      return [c1, c2, c3, c4];
    } else {
      // Cetofuranosa: pentosa (C2..C5+O) o hexosa (C2..C5+O con C6 arriba)
      final c2 = _HaworthSubstituents(
        carbonNumber: 2,
        up: isBeta ? 'OH' : 'CH₂OH',
        down: isBeta ? 'CH₂OH' : 'OH',
      );
      final c3 = _fromCenter(sugar.centers[0]);
      final c4 = _fromCenter(sugar.centers[1]);
      final c5 = sugar.carbonCount == 6
          ? const _HaworthSubstituents(carbonNumber: 5, up: 'CH₂OH', down: 'H')
          : const _HaworthSubstituents(carbonNumber: 5, up: 'H', down: 'H');
      return [c2, c3, c4, c5];
    }
  }

  _HaworthSubstituents _fromCenter(ChiralCenter c) {
    // Regla de Haworth: Derecha en Fischer -> Abajo en Haworth; Izquierda -> Arriba
    return _HaworthSubstituents(
      carbonNumber: c.carbonNumber,
      up: c.ohOnRight ? 'H' : 'OH',
      down: c.ohOnRight ? 'OH' : 'H',
    );
  }

  void _paintPyranose(
    Canvas canvas,
    double cx,
    double cy,
    double rx,
    double ry,
    double stickLen,
    Color ringColor,
    Color ohColor,
    Color ch2ohColor,
    Color hColor,
    Color oxygenColor,
  ) {
    final oPos = Offset(cx + rx * 0.48, cy - ry * 0.72);
    final cAnom = Offset(cx + rx * 0.96, cy + ry * 0.04);
    final cB1 = Offset(cx + rx * 0.48, cy + ry * 0.74);
    final cB2 = Offset(cx - rx * 0.48, cy + ry * 0.74);
    final cLeft = Offset(cx - rx * 0.96, cy + ry * 0.04);
    final cTopLeft = Offset(cx - rx * 0.48, cy - ry * 0.72);

    // Enlaces traseros
    _drawBond(canvas, cTopLeft, oPos, ringColor, 1.7);
    _drawBond(canvas, oPos, cAnom, ringColor, 1.7);
    _drawBond(canvas, cLeft, cTopLeft, ringColor, 1.9);
    // Enlaces frontales con perspectiva Haworth
    _drawBond(canvas, cLeft, cB2, ringColor, 2.5);
    _drawBond(canvas, cB2, cB1, ringColor, 3.6);
    _drawBond(canvas, cB1, cAnom, ringColor, 2.5);

    // Átomo de oxígeno del anillo
    _drawRingOxygen(canvas, oPos, oxygenColor);

    final pts = [cAnom, cB1, cB2, cLeft, cTopLeft];
    final subs = _buildPyranoseSubstituents();

    for (int i = 0; i < pts.length; i++) {
      _drawVerticalSubstituents(
        canvas,
        pts[i],
        subs[i],
        stickLen,
        ringColor,
        ohColor,
        ch2ohColor,
        hColor,
        labelInsideOffset: _insideDirection(pts[i], Offset(cx, cy)),
      );
    }
  }

  void _paintFuranose(
    Canvas canvas,
    double cx,
    double cy,
    double rx,
    double ry,
    double stickLen,
    Color ringColor,
    Color ohColor,
    Color ch2ohColor,
    Color hColor,
    Color oxygenColor,
  ) {
    final oPos = Offset(cx, cy - ry * 0.80);
    final cAnom = Offset(cx + rx * 0.92, cy - ry * 0.04);
    final cB1 = Offset(cx + rx * 0.56, cy + ry * 0.74);
    final cB2 = Offset(cx - rx * 0.56, cy + ry * 0.74);
    final cLeft = Offset(cx - rx * 0.92, cy - ry * 0.04);

    // Enlaces traseros hacia O
    _drawBond(canvas, cLeft, oPos, ringColor, 1.7);
    _drawBond(canvas, oPos, cAnom, ringColor, 1.7);
    // Enlaces frontales
    _drawBond(canvas, cLeft, cB2, ringColor, 2.5);
    _drawBond(canvas, cB2, cB1, ringColor, 3.6);
    _drawBond(canvas, cB1, cAnom, ringColor, 2.5);

    _drawRingOxygen(canvas, oPos, oxygenColor);

    final pts = [cAnom, cB1, cB2, cLeft];
    final subs = _buildFuranoseSubstituents();

    for (int i = 0; i < pts.length; i++) {
      _drawVerticalSubstituents(
        canvas,
        pts[i],
        subs[i],
        stickLen,
        ringColor,
        ohColor,
        ch2ohColor,
        hColor,
        labelInsideOffset: _insideDirection(pts[i], Offset(cx, cy + 4)),
      );
    }
  }

  Offset _insideDirection(Offset vertex, Offset center) {
    final dx = center.dx - vertex.dx;
    final dy = center.dy - vertex.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) return Offset.zero;
    return Offset((dx / len) * 14, (dy / len) * 14);
  }

  void _drawBond(Canvas canvas, Offset a, Offset b, Color color, double width) {
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawRingOxygen(Canvas canvas, Offset pos, Color oxygenColor) {
    canvas.drawCircle(
      pos,
      11,
      Paint()..color = colorScheme.surface,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: 'O',
        style: TextStyle(
          color: oxygenColor,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  void _drawVerticalSubstituents(
    Canvas canvas,
    Offset vertex,
    _HaworthSubstituents sub,
    double stickLen,
    Color ringColor,
    Color ohColor,
    Color ch2ohColor,
    Color hColor, {
    required Offset labelInsideOffset,
  }) {
    final upEnd = Offset(vertex.dx, vertex.dy - stickLen);
    final downEnd = Offset(vertex.dx, vertex.dy + stickLen);

    _drawBond(canvas, vertex, upEnd, ringColor.withAlpha(200), 1.6);
    _drawBond(canvas, vertex, downEnd, ringColor.withAlpha(200), 1.6);

    _drawGroupLabel(
      canvas,
      sub.up,
      Offset(upEnd.dx, upEnd.dy - 11),
      _colorForGroup(sub.up, ohColor, ch2ohColor, hColor),
      sub.up != 'H',
    );
    _drawGroupLabel(
      canvas,
      sub.down,
      Offset(downEnd.dx, downEnd.dy + 11),
      _colorForGroup(sub.down, ohColor, ch2ohColor, hColor),
      sub.down != 'H',
    );

    // Número de carbono sutil en el interior del anillo
    final cTp = TextPainter(
      text: TextSpan(
        text: '${sub.carbonNumber}',
        style: TextStyle(
          color: colorScheme.onSurfaceVariant.withAlpha(175),
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final cCenter = vertex + labelInsideOffset;
    cTp.paint(canvas, Offset(cCenter.dx - cTp.width / 2, cCenter.dy - cTp.height / 2));
  }

  Color _colorForGroup(String g, Color oh, Color ch2oh, Color h) {
    if (g == 'OH') return oh;
    if (g == 'H') return h;
    return ch2oh;
  }

  void _drawGroupLabel(
    Canvas canvas,
    String text,
    Offset center,
    Color color,
    bool bold,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: text.length > 6 ? 10.5 : 12.5,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant HaworthPainter oldDelegate) {
    return oldDelegate.sugar.id != sugar.id ||
        oldDelegate.isBeta != isBeta ||
        oldDelegate.isFuranose != isFuranose ||
        oldDelegate.colorScheme != colorScheme;
  }
}

// ============================================================================
// WIDGET REUTILIZABLE: VISOR DE ESTRUCTURAS (FISCHER + HAWORTH INTERACTIVO)
// ============================================================================

class StructureViewer extends StatefulWidget {
  final Monosaccharide sugar;
  final bool showCipBadges;
  final double height;
  final bool allowToggle;

  const StructureViewer({
    super.key,
    required this.sugar,
    this.showCipBadges = true,
    this.height = 240,
    this.allowToggle = true,
  });

  @override
  State<StructureViewer> createState() => _StructureViewerState();
}

class _StructureViewerState extends State<StructureViewer> {
  bool _showHaworth = false;
  bool _isBeta = true;
  bool _isFuranose = false;

  @override
  void initState() {
    super.initState();
    _syncDefaults();
  }

  @override
  void didUpdateWidget(covariant StructureViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sugar.id != widget.sugar.id) {
      _syncDefaults();
    }
  }

  void _syncDefaults() {
    final info = widget.sugar.cyclicInfo;
    if (!info.canCyclize) {
      _showHaworth = false;
      _isFuranose = false;
    } else if (!info.supportsPyranose && info.supportsFuranose) {
      _isFuranose = true;
    } else {
      _isFuranose = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final info = widget.sugar.cyclicInfo;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.allowToggle) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('Proyección de Fischer'),
                  selected: !_showHaworth,
                  onSelected: (_) => setState(() => _showHaworth = false),
                ),
                ChoiceChip(
                  label: const Text('Proyección de Haworth'),
                  selected: _showHaworth,
                  onSelected: info.canCyclize
                      ? (_) => setState(() => _showHaworth = true)
                      : null,
                ),
              ],
            ),
            if (_showHaworth && info.canCyclize) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  FilterChip(
                    label: const Text('α (OH abajo)'),
                    selected: !_isBeta,
                    onSelected: (_) => setState(() => _isBeta = false),
                  ),
                  FilterChip(
                    label: const Text('β (OH arriba)'),
                    selected: _isBeta,
                    onSelected: (_) => setState(() => _isBeta = true),
                  ),
                  if (info.supportsPyranose && info.supportsFuranose) ...[
                    FilterChip(
                      label: const Text('Piranosa (6)'),
                      selected: !_isFuranose,
                      onSelected: (_) => setState(() => _isFuranose = false),
                    ),
                    FilterChip(
                      label: const Text('Furanosa (5)'),
                      selected: _isFuranose,
                      onSelected: (_) => setState(() => _isFuranose = true),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: 8),
          ],
          SizedBox(
            height: widget.height,
            width: double.infinity,
            child: _showHaworth && info.canCyclize
                ? CustomPaint(
                    painter: HaworthPainter(
                      sugar: widget.sugar,
                      isBeta: _isBeta,
                      isFuranose: _isFuranose,
                      colorScheme: scheme,
                    ),
                  )
                : CustomPaint(
                    painter: FischerPainter(
                      sugar: widget.sugar,
                      colorScheme: scheme,
                      showCipBadges: widget.showCipBadges,
                    ),
                  ),
          ),
          if (_showHaworth && info.canCyclize)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${_isBeta ? "β" : "α"}-${widget.sugar.name.replaceFirst("D-", "D-")}'
                ' (${_isFuranose ? "furanosa" : "piranosa"})',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            )
          else if (!info.canCyclize)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                info.cyclicNote,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================================
// 1. PANTALLA DE CONFIGURACIÓN / SELECCIÓN DE ESTUDIO
// ============================================================================

class StudySetupScreen extends StatelessWidget {
  final StudyController controller;

  const StudySetupScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selectedCount = controller.selectedIds.length;
    final aldoses = kMonosaccharides.where((s) => s.isAldose).toList();
    final ketoses = kMonosaccharides.where((s) => !s.isAldose).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Tarjeta de resumen y lanzamiento de sesión
        Card(
          elevation: 0,
          color: scheme.primaryContainer.withAlpha(90),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: scheme.primary.withAlpha(70)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      child: const Icon(Icons.biotech),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Configura tu sesión de estudio',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            '$selectedCount monosacáridos seleccionados de la serie D',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SegmentedButton<StudyMode>(
                  segments: const [
                    ButtonSegment(
                      value: StudyMode.flashcards,
                      icon: Icon(Icons.style_outlined),
                      label: Text('Flashcards'),
                    ),
                    ButtonSegment(
                      value: StudyMode.quiz,
                      icon: Icon(Icons.quiz_outlined),
                      label: Text('Quiz'),
                    ),
                  ],
                  selected: {controller.activeMode},
                  onSelectionChanged: (set) => controller.setStudyMode(set.first),
                ),
                if (controller.activeMode == StudyMode.flashcards) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Frente de tarjeta:',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      ChoiceChip(
                        label: const Text('Nombre → Estructura'),
                        selected: controller.flashcardDirection ==
                            FlashcardDirection.nameToStructure,
                        onSelected: (_) => controller.setFlashcardDirection(
                          FlashcardDirection.nameToStructure,
                        ),
                      ),
                      ChoiceChip(
                        label: const Text('Estructura → Nombre'),
                        selected: controller.flashcardDirection ==
                            FlashcardDirection.structureToName,
                        onSelected: (_) => controller.setFlashcardDirection(
                          FlashcardDirection.structureToName,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: selectedCount == 0
                        ? null
                        : () {
                            controller.setTab(
                              controller.activeMode == StudyMode.flashcards ? 1 : 2,
                            );
                          },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      selectedCount == 0
                          ? 'Selecciona al menos 1 carbohidrato'
                          : controller.activeMode == StudyMode.flashcards
                              ? 'Iniciar Flashcards ($selectedCount)'
                              : 'Iniciar Quiz ($selectedCount)',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Filtros rápidos solicitados
        Text(
          'Filtros rápidos de selección',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.done_all, size: 18),
              label: const Text('Todos (23)'),
              onPressed: controller.selectAll,
            ),
            ActionChip(
              avatar: const Icon(Icons.remove_done, size: 18),
              label: const Text('Desmarcar todos'),
              onPressed: controller.deselectAll,
            ),
            ActionChip(
              avatar: const Icon(Icons.science_outlined, size: 18),
              label: const Text('Solo Aldosas (15)'),
              onPressed: controller.selectOnlyAldoses,
            ),
            ActionChip(
              avatar: const Icon(Icons.hub_outlined, size: 18),
              label: const Text('Solo Cetosas (8)'),
              onPressed: controller.selectOnlyKetoses,
            ),
            ActionChip(
              avatar: const Icon(Icons.hexagon_outlined, size: 18),
              label: const Text('Solo Hexosas (12)'),
              onPressed: controller.selectOnlyHexoses,
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Sección Aldosas D
        _SectionHeader(
          title: 'Aldosas de la serie D',
          subtitle: 'Grupo aldehído (-CHO) en C-1 · ${aldoses.length} compuestos',
          color: scheme.primary,
        ),
        const SizedBox(height: 6),
        ...aldoses.map((s) => _SugarCheckboxTile(sugar: s, controller: controller)),
        const SizedBox(height: 18),

        // Sección Cetosas D
        _SectionHeader(
          title: 'Cetosas de la serie D',
          subtitle: 'Grupo cetona (C=O) en C-2 · ${ketoses.length} compuestos',
          color: scheme.tertiary,
        ),
        const SizedBox(height: 6),
        ...ketoses.map((s) => _SugarCheckboxTile(sugar: s, controller: controller)),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 28,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SugarCheckboxTile extends StatelessWidget {
  final Monosaccharide sugar;
  final StudyController controller;

  const _SugarCheckboxTile({required this.sugar, required this.controller});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final checked = controller.selectedIds.contains(sugar.id);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: checked ? scheme.primary.withAlpha(140) : scheme.outlineVariant,
        ),
      ),
      child: CheckboxListTile(
        value: checked,
        onChanged: (_) => controller.toggleSugar(sugar.id),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            Expanded(
              child: Text(
                sugar.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (sugar.isAldose ? scheme.primary : scheme.tertiary)
                    .withAlpha(28),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                sugar.classification,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: sugar.isAldose ? scheme.primary : scheme.tertiary,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${sugar.formula} · ${sugar.fischerPatternSummary}',
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

// ============================================================================
// 2. MÓDULO DE FLASHCARDS (TARJETAS CON GIRO 3D Y REENCOLADO)
// ============================================================================

class FlashcardsScreen extends StatefulWidget {
  final StudyController controller;

  const FlashcardsScreen({super.key, required this.controller});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipCtrl;
  List<Monosaccharide> _queue = [];
  int _totalUnique = 0;
  int _masteredCount = 0;
  int _reviewCount = 0;
  bool _isFront = true;
  String _lastSelectionSignature = '';

  @override
  void initState() {
    super.initState();
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _rebuildDeck(shuffle: false);
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    super.dispose();
  }

  String get _currentSignature =>
      widget.controller.selectedSugars.map((e) => e.id).join(',');

  void _rebuildDeck({required bool shuffle}) {
    final list = List<Monosaccharide>.from(widget.controller.selectedSugars);
    if (shuffle) {
      list.shuffle(math.Random());
    }
    _queue = list;
    _totalUnique = list.length;
    _masteredCount = 0;
    _reviewCount = 0;
    _isFront = true;
    _flipCtrl.value = 0;
    _lastSelectionSignature = _currentSignature;
  }

  void _flipCard() {
    if (_isFront) {
      _flipCtrl.forward();
    } else {
      _flipCtrl.reverse();
    }
    setState(() => _isFront = !_isFront);
  }

  void _markMastered() {
    if (_queue.isEmpty) return;
    setState(() {
      _queue.removeAt(0);
      _masteredCount++;
      _isFront = true;
      _flipCtrl.value = 0;
    });
  }

  void _markForReview() {
    if (_queue.isEmpty) return;
    setState(() {
      final current = _queue.removeAt(0);
      _queue.add(current);
      _reviewCount++;
      _isFront = true;
      _flipCtrl.value = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentSignature != _lastSelectionSignature) {
      _rebuildDeck(shuffle: false);
    }

    final scheme = Theme.of(context).colorScheme;

    if (_totalUnique == 0) {
      return _EmptySelectionState(
        message: 'No hay monosacáridos seleccionados para las flashcards.',
        onGoToSetup: () => widget.controller.setTab(0),
      );
    }

    if (_queue.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events_outlined, size: 56, color: scheme.primary),
                  const SizedBox(height: 12),
                  Text(
                    '¡Mazo completado!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Dominaste los $_totalUnique monosacáridos seleccionados'
                    '${_reviewCount > 0 ? " (con $_reviewCount repasos previos)." : "."}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () => setState(() => _rebuildDeck(shuffle: true)),
                        icon: const Icon(Icons.shuffle),
                        label: const Text('Barajar y repetir'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => widget.controller.setTab(0),
                        icon: const Icon(Icons.tune),
                        label: const Text('Cambiar selección'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final sugar = _queue.first;
    final progress = _masteredCount / _totalUnique;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: [
          // Barra superior: progreso, dirección y barajar
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dominados: $_masteredCount / $_totalUnique  ·  En cola: ${_queue.length}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(value: progress, minHeight: 7),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Invertir frente (Nombre ↔ Estructura)',
                icon: const Icon(Icons.swap_horiz),
                onPressed: () {
                  final next = widget.controller.flashcardDirection ==
                          FlashcardDirection.nameToStructure
                      ? FlashcardDirection.structureToName
                      : FlashcardDirection.nameToStructure;
                  widget.controller.setFlashcardDirection(next);
                },
              ),
              const SizedBox(width: 4),
              IconButton.filledTonal(
                tooltip: 'Barajar mazo',
                icon: const Icon(Icons.shuffle),
                onPressed: () => setState(() => _rebuildDeck(shuffle: true)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tarjeta con animación de giro 3D
          Expanded(
            child: GestureDetector(
              onTap: _flipCard,
              child: AnimatedBuilder(
                animation: _flipCtrl,
                builder: (context, _) {
                  final value = _flipCtrl.value;
                  final showBack = value >= 0.5;
                  final angle = showBack ? (value - 1.0) * math.pi : value * math.pi;

                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: showBack
                        ? _buildCardBack(context, sugar)
                        : _buildCardFront(context, sugar),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Botones de acción
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _markForReview,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Repasar'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _markMastered,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Dominado'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardFront(BuildContext context, Monosaccharide sugar) {
    final scheme = Theme.of(context).colorScheme;
    final byStructure =
        widget.controller.flashcardDirection == FlashcardDirection.structureToName;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Chip(
                    label: Text(sugar.classification),
                    visualDensity: VisualDensity.compact,
                  ),
                  Text(
                    byStructure ? 'Estructura → Nombre' : 'Nombre → Estructura',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (byStructure) ...[
                Text(
                  '¿Qué monosacárido corresponde a esta proyección de Fischer?',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: CustomPaint(
                    painter: FischerPainter(
                      sugar: sugar,
                      colorScheme: scheme,
                      showCipBadges: false,
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 28),
                Icon(
                  Icons.science_outlined,
                  size: 46,
                  color: scheme.primary.withAlpha(180),
                ),
                const SizedBox(height: 14),
                Text(
                  sugar.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  sugar.synonyms.join(' · '),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.tag, size: 16),
                      label: Text(sugar.formula),
                    ),
                    Chip(
                      avatar: const Icon(Icons.scale_outlined, size: 16),
                      label: Text(sugar.molarMass),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app_outlined, size: 16, color: scheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Toca la tarjeta para girar y ver el dorso',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardBack(BuildContext context, Monosaccharide sugar) {
    final scheme = Theme.of(context).colorScheme;
    final epimers = findEpimers(sugar);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.primary.withAlpha(120)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sugar.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Chip(
                    label: Text(sugar.classification),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Girar al frente',
                    icon: const Icon(Icons.flip_to_front_outlined),
                    onPressed: _flipCard,
                  ),
                ],
              ),
              Text(
                '${sugar.formula} · ${sugar.molarMass} · ${sugar.stereochemistryNotation}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              StructureViewer(sugar: sugar, height: 220),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.compare_arrows,
                title: 'Epímeros clave',
                body: epimers.isEmpty
                    ? sugar.keyEpimerNote
                    : '${sugar.keyEpimerNote}\nPares directos: ${epimers.map((e) => "C-${e.carbonNumber}: ${e.partner.name}").join(" · ")}',
              ),
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.autorenew,
                title: 'Formas cíclicas',
                body: '${sugar.cyclicInfo.predominantForm}. ${sugar.cyclicInfo.cyclicNote}',
              ),
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.eco_outlined,
                title: 'Función biológica',
                body: sugar.biologicalRole,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 3. MÓDULO DE QUIZ / AUTOEVALUACIÓN (OPCIÓN MÚLTIPLE + EXPLICACIÓN)
// ============================================================================

enum _QuestionKind { fischerId, epimer, classification, biologicalRole }

class _QuizQuestion {
  final _QuestionKind kind;
  final String prompt;
  final Monosaccharide? fischerSugar;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const _QuizQuestion({
    required this.kind,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.fischerSugar,
  });
}

class _MissedRecord {
  final _QuizQuestion question;
  final String chosenAnswer;

  const _MissedRecord({required this.question, required this.chosenAnswer});
}

class QuizScreen extends StatefulWidget {
  final StudyController controller;

  const QuizScreen({super.key, required this.controller});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final math.Random _rng = math.Random();
  List<_QuizQuestion> _questions = [];
  int _currentIdx = 0;
  int? _selectedOption;
  int _score = 0;
  final List<_MissedRecord> _missed = [];
  String _lastSignature = '';

  @override
  void initState() {
    super.initState();
    _generateQuiz();
  }

  String get _signature =>
      widget.controller.selectedSugars.map((e) => e.id).join(',');

  void _generateQuiz() {
    final pool = widget.controller.selectedSugars;
    _lastSignature = _signature;
    _currentIdx = 0;
    _selectedOption = null;
    _score = 0;
    _missed.clear();

    if (pool.isEmpty) {
      _questions = [];
      return;
    }

    final generated = <_QuizQuestion>[];
    final shuffledPool = List<Monosaccharide>.from(pool)..shuffle(_rng);
    final int targetCount = math.min(math.max(pool.length, 5), 12);

    int cursor = 0;
    int safety = 0;
    while (generated.length < targetCount && safety < 60) {
      safety++;
      final target = shuffledPool[cursor % shuffledPool.length];
      cursor++;
      final kind = _QuestionKind.values[safety % _QuestionKind.values.length];
      final q = _buildQuestion(target, kind, pool);
      if (q != null && !generated.any((existing) => existing.prompt == q.prompt)) {
        generated.add(q);
      }
    }

    _questions = generated;
  }

  _QuizQuestion? _buildQuestion(
    Monosaccharide target,
    _QuestionKind kind,
    List<Monosaccharide> selectedPool,
  ) {
    final List<Monosaccharide> distractorSource =
        selectedPool.length >= 4 ? selectedPool : kMonosaccharides;

    switch (kind) {
      case _QuestionKind.fischerId:
        final distractors = _pickNameDistractors(target, distractorSource, 3);
        final options = [target.name, ...distractors]..shuffle(_rng);
        return _QuizQuestion(
          kind: kind,
          prompt: 'Identifica el monosacárido correspondiente a esta proyección de Fischer:',
          fischerSugar: target,
          options: options,
          correctIndex: options.indexOf(target.name),
          explanation:
              '${target.name} es una ${target.classification.toLowerCase()} (${target.stereochemistryNotation}). ${target.keyEpimerNote}',
        );

      case _QuestionKind.epimer:
        final epimers = findEpimers(target);
        if (epimers.isEmpty) return null;
        final match = epimers[_rng.nextInt(epimers.length)];
        final distractors = _pickNameDistractors(
          match.partner,
          kMonosaccharides.where((s) => s.id != target.id).toList(),
          3,
        );
        final options = [match.partner.name, ...distractors]..shuffle(_rng);
        return _QuizQuestion(
          kind: kind,
          prompt:
              '¿Cuál es el epímero en C-${match.carbonNumber} de la ${target.name}?',
          options: options,
          correctIndex: options.indexOf(match.partner.name),
          explanation:
              '${target.name} y ${match.partner.name} difieren únicamente en la configuración del carbono C-${match.carbonNumber}.',
        );

      case _QuestionKind.classification:
        final allClasses = [
          'Aldotriosa',
          'Aldotetrosa',
          'Aldopentosa',
          'Aldohexosa',
          'Cetotriosa',
          'Cetotetrosa',
          'Cetopentosa',
          'Cetohexosa',
        ]..remove(target.classification);
        allClasses.shuffle(_rng);
        final options = [target.classification, ...allClasses.take(3)]..shuffle(_rng);
        return _QuizQuestion(
          kind: kind,
          prompt: '¿Cuál es la clasificación química correcta de la ${target.name}?',
          options: options,
          correctIndex: options.indexOf(target.classification),
          explanation:
              '${target.name} posee ${target.carbonCount} carbonos (${target.formula}) y grupo funcional ${target.isAldose ? "aldehído en C-1" : "cetona en C-2"}, por lo que es una ${target.classification.toLowerCase()}.',
        );

      case _QuestionKind.biologicalRole:
        final distractors = _pickNameDistractors(target, distractorSource, 3);
        final options = [target.name, ...distractors]..shuffle(_rng);
        return _QuizQuestion(
          kind: kind,
          prompt:
              '¿Qué monosacárido cumple la siguiente función biológica?\n"${target.biologicalRole}"',
          options: options,
          correctIndex: options.indexOf(target.name),
          explanation:
              'Corresponde a ${target.name} (${target.classification}, ${target.formula}).',
        );
    }
  }

  List<String> _pickNameDistractors(
    Monosaccharide exclude,
    List<Monosaccharide> source,
    int count,
  ) {
    final sameFamily = source
        .where((s) => s.id != exclude.id && s.carbonCount == exclude.carbonCount)
        .map((s) => s.name)
        .toList()
      ..shuffle(_rng);
    final others = source
        .where((s) => s.id != exclude.id && s.carbonCount != exclude.carbonCount)
        .map((s) => s.name)
        .toList()
      ..shuffle(_rng);

    final result = <String>[];
    for (final name in [...sameFamily, ...others]) {
      if (result.length >= count) break;
      if (!result.contains(name)) result.add(name);
    }
    return result;
  }

  void _selectAnswer(int index) {
    if (_selectedOption != null) return;
    final q = _questions[_currentIdx];
    setState(() {
      _selectedOption = index;
      if (index == q.correctIndex) {
        _score++;
      } else {
        _missed.add(_MissedRecord(question: q, chosenAnswer: q.options[index]));
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _currentIdx++;
      _selectedOption = null;
    });
  }

  String _kindLabel(_QuestionKind kind) {
    switch (kind) {
      case _QuestionKind.fischerId:
        return 'Identificación · Fischer';
      case _QuestionKind.epimer:
        return 'Relación de epímeros';
      case _QuestionKind.classification:
        return 'Clasificación química';
      case _QuestionKind.biologicalRole:
        return 'Función biológica';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_signature != _lastSignature) {
      _generateQuiz();
    }

    final scheme = Theme.of(context).colorScheme;
    final selectedCount = widget.controller.selectedIds.length;

    if (selectedCount == 0 || _questions.isEmpty) {
      return _EmptySelectionState(
        message: 'Selecciona al menos 1 monosacárido para generar un Quiz.',
        onGoToSetup: () => widget.controller.setTab(0),
      );
    }

    // Pantalla de resultados finales
    if (_currentIdx >= _questions.length) {
      final double pct = (_score / _questions.length) * 100;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            color: scheme.primaryContainer.withAlpha(85),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: scheme.primary.withAlpha(80)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Icon(
                    pct >= 70 ? Icons.verified_outlined : Icons.school_outlined,
                    size: 56,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Resultado del Quiz',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$_score / ${_questions.length} aciertos (${pct.toStringAsFixed(0)}%)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () => setState(_generateQuiz),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Nuevo Quiz'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => widget.controller.setTab(0),
                        icon: const Icon(Icons.tune),
                        label: const Text('Ajustar selección'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_missed.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'Repaso de preguntas falladas (${_missed.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ..._missed.map((m) {
              return Card(
                elevation: 0,
                margin: const EdgeInsets.symmetric(vertical: 5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.question.prompt,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tu respuesta: ${m.chosenAnswer}',
                        style: TextStyle(color: scheme.error, fontSize: 13),
                      ),
                      Text(
                        'Correcta: ${m.question.options[m.question.correctIndex]}',
                        style: const TextStyle(
                          color: Color(0xFF1B8A5A),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        m.question.explanation,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      );
    }

    final q = _questions[_currentIdx];
    final answered = _selectedOption != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (selectedCount < 4)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer.withAlpha(110),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Seleccionaste $selectedCount compuesto(s): se usan distractores del catálogo general para completar las 4 opciones.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pregunta ${_currentIdx + 1} de ${_questions.length}',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Chip(
              visualDensity: VisualDensity.compact,
              label: Text('Aciertos: $_score'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_currentIdx + 1) / _questions.length,
            minHeight: 7,
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _kindLabel(q.kind),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          q.prompt,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        if (q.fischerSugar != null) ...[
          const SizedBox(height: 12),
          Container(
            height: 230,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outlineVariant),
            ),
            padding: const EdgeInsets.all(10),
            child: CustomPaint(
              painter: FischerPainter(
                sugar: q.fischerSugar!,
                colorScheme: scheme,
                showCipBadges: false,
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),

        // Alternativas de respuesta
        ...List.generate(q.options.length, (i) {
          final isCorrect = i == q.correctIndex;
          final isChosen = i == _selectedOption;
          Color? bg;
          Color border = scheme.outlineVariant;
          IconData? trailing;

          if (answered) {
            if (isCorrect) {
              bg = const Color(0xFF1B8A5A).withAlpha(32);
              border = const Color(0xFF1B8A5A);
              trailing = Icons.check_circle;
            } else if (isChosen) {
              bg = scheme.errorContainer.withAlpha(130);
              border = scheme.error;
              trailing = Icons.cancel;
            }
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: answered ? null : () => _selectAnswer(i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: bg ?? scheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border, width: answered && (isCorrect || isChosen) ? 1.8 : 1.0),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: scheme.surfaceContainerHighest,
                      child: Text(
                        String.fromCharCode(65 + i),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        q.options[i],
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ),
                    if (trailing != null)
                      Icon(
                        trailing,
                        color: isCorrect ? const Color(0xFF1B8A5A) : scheme.error,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),

        // Retroalimentación inmediata
        if (answered) ...[
          const SizedBox(height: 6),
          Card(
            elevation: 0,
            color: (_selectedOption == q.correctIndex
                    ? const Color(0xFF1B8A5A)
                    : scheme.error)
                .withAlpha(24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: (_selectedOption == q.correctIndex
                        ? const Color(0xFF1B8A5A)
                        : scheme.error)
                    .withAlpha(100),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedOption == q.correctIndex
                        ? '¡Correcto!'
                        : 'Incorrecto · Respuesta: ${q.options[q.correctIndex]}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(q.explanation),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _nextQuestion,
            icon: Icon(
              _currentIdx + 1 == _questions.length
                  ? Icons.assessment_outlined
                  : Icons.arrow_forward,
            ),
            label: Text(
              _currentIdx + 1 == _questions.length
                  ? 'Ver puntuación final'
                  : 'Siguiente pregunta',
            ),
          ),
        ],
      ],
    );
  }
}

// ============================================================================
// 4. BIBLIOTECA / GLOSARIO CON BUSCADOR Y FICHA COMPLETA
// ============================================================================

class LibraryScreen extends StatefulWidget {
  final StudyController controller;

  const LibraryScreen({super.key, required this.controller});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';
  String _filter = 'Todos';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();

    final filtered = kMonosaccharides.where((s) {
      if (_filter == 'Aldosas' && !s.isAldose) return false;
      if (_filter == 'Cetosas' && s.isAldose) return false;
      if (_filter == '3C-4C' && s.carbonCount > 4) return false;
      if (_filter == '5C' && s.carbonCount != 5) return false;
      if (_filter == '6C' && s.carbonCount != 6) return false;

      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          s.classification.toLowerCase().contains(q) ||
          s.synonyms.any((syn) => syn.toLowerCase().contains(q)) ||
          s.keyEpimerNote.toLowerCase().contains(q) ||
          s.biologicalRole.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar por nombre, sinónimo, epímero o función...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _query = ''),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              isDense: true,
            ),
            onChanged: (val) => setState(() => _query = val),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: ['Todos', 'Aldosas', 'Cetosas', '3C-4C', '5C', '6C']
                .map((label) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: _filter == label,
                  onSelected: (_) => setState(() => _filter = label),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No se encontraron monosacáridos con "$_query".',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final s = filtered[index];
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: scheme.outlineVariant),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: (s.isAldose
                                  ? scheme.primary
                                  : scheme.tertiary)
                              .withAlpha(32),
                          foregroundColor:
                              s.isAldose ? scheme.primary : scheme.tertiary,
                          child: Text(
                            '${s.carbonCount}C',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        title: Text(
                          s.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${s.classification} · ${s.formula} · ${s.synonyms.first}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openSugarDetail(context, s),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _openSugarDetail(BuildContext context, Monosaccharide sugar) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MonosaccharideDetailPage(sugar: sugar),
      ),
    );
  }
}

class MonosaccharideDetailPage extends StatelessWidget {
  final Monosaccharide sugar;

  const MonosaccharideDetailPage({super.key, required this.sugar});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final epimers = findEpimers(sugar);

    return Scaffold(
      appBar: AppBar(title: Text(sugar.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.category_outlined, size: 16),
                label: Text(sugar.classification),
              ),
              Chip(
                avatar: const Icon(Icons.tag, size: 16),
                label: Text(sugar.formula),
              ),
              Chip(
                avatar: const Icon(Icons.scale_outlined, size: 16),
                label: Text(sugar.molarMass),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Sinónimos: ${sugar.synonyms.join(", ")}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 14),
          StructureViewer(sugar: sugar, height: 250),
          const SizedBox(height: 14),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(
                    icon: Icons.account_tree_outlined,
                    title: 'Estereocentros (CIP)',
                    body: '${sugar.stereochemistryNotation}\nDisposición en Fischer: ${sugar.fischerPatternSummary}',
                  ),
                  const Divider(height: 22),
                  _InfoRow(
                    icon: Icons.autorenew,
                    title: 'Ciclación y anómeros (Haworth)',
                    body: '${sugar.cyclicInfo.predominantForm}\n${sugar.cyclicInfo.cyclicNote}',
                  ),
                  const Divider(height: 22),
                  _InfoRow(
                    icon: Icons.compare_arrows,
                    title: 'Epímeros',
                    body: sugar.keyEpimerNote,
                  ),
                  if (epimers.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: epimers.map((e) {
                        return ActionChip(
                          avatar: const Icon(Icons.arrow_forward, size: 16),
                          label: Text('C-${e.carbonNumber}: ${e.partner.name}'),
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => MonosaccharideDetailPage(
                                  sugar: e.partner,
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const Divider(height: 22),
                  _InfoRow(
                    icon: Icons.eco_outlined,
                    title: 'Función biológica',
                    body: sugar.biologicalRole,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 5. COMPARADOR DE EPÍMEROS LADO A LADO (HERRAMIENTA EDUCATIVA ADICIONAL)
// ============================================================================

class EpimerComparatorScreen extends StatefulWidget {
  const EpimerComparatorScreen({super.key});

  @override
  State<EpimerComparatorScreen> createState() => _EpimerComparatorScreenState();
}

class _EpimerComparatorScreenState extends State<EpimerComparatorScreen> {
  Monosaccharide _left = kMonosaccharides.firstWhere((s) => s.id == 'd_glucosa');
  Monosaccharide _right = kMonosaccharides.firstWhere((s) => s.id == 'd_galactosa');

  void _loadPreset(String leftId, String rightId) {
    setState(() {
      _left = kMonosaccharides.firstWhere((s) => s.id == leftId);
      _right = kMonosaccharides.firstWhere((s) => s.id == rightId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final analysis = _analyzePair(_left, _right);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          'Pares clásicos para comparar',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              label: const Text('Glucosa vs Galactosa (C-4)'),
              onPressed: () => _loadPreset('d_glucosa', 'd_galactosa'),
            ),
            ActionChip(
              label: const Text('Glucosa vs Manosa (C-2)'),
              onPressed: () => _loadPreset('d_glucosa', 'd_manosa'),
            ),
            ActionChip(
              label: const Text('Ribosa vs Arabinosa (C-2)'),
              onPressed: () => _loadPreset('d_ribosa', 'd_arabinosa'),
            ),
            ActionChip(
              label: const Text('Fructosa vs Tagatosa (C-4)'),
              onPressed: () => _loadPreset('d_fructosa', 'd_tagatosa'),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Selectores A y B
        Row(
          children: [
            Expanded(
              child: _SugarDropdown(
                label: 'Monosacárido A',
                value: _left,
                onChanged: (val) => setState(() => _left = val),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SugarDropdown(
                label: 'Monosacárido B',
                value: _right,
                onChanged: (val) => setState(() => _right = val),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Banner de diagnóstico químico
        Card(
          elevation: 0,
          color: analysis.accentColor(scheme).withAlpha(28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: analysis.accentColor(scheme).withAlpha(110)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(analysis.icon, color: analysis.accentColor(scheme)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        analysis.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        analysis.subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Diagramas de Fischer lado a lado
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ComparisonFischerCard(
                sugar: _left,
                highlightedCarbons: analysis.differingCarbons,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ComparisonFischerCard(
                sugar: _right,
                highlightedCarbons: analysis.differingCarbons,
              ),
            ),
          ],
        ),
      ],
    );
  }

  _ComparisonResult _analyzePair(Monosaccharide a, Monosaccharide b) {
    if (a.id == b.id) {
      return const _ComparisonResult(
        title: 'Mismo monosacárido',
        subtitle: 'Selecciona dos monosacáridos distintos para comparar sus centros quirales.',
        differingCarbons: {},
        isEpimer: false,
        icon: Icons.check_circle_outline,
      );
    }

    if (a.carbonCount != b.carbonCount) {
      return _ComparisonResult(
        title: 'Distinta longitud de cadena',
        subtitle:
            '${a.name} tiene ${a.carbonCount} carbonos (${a.classification}) y ${b.name} tiene ${b.carbonCount} (${b.classification}).',
        differingCarbons: const {},
        isEpimer: false,
        icon: Icons.straighten,
      );
    }

    if (a.type != b.type) {
      final bool shareTail = a.centers.length >= 2 &&
          b.centers.length >= 1 &&
          _tailMatches(a, b);
      return _ComparisonResult(
        title: 'Isómeros estructurales (aldosa vs. cetosa)',
        subtitle: shareTail
            ? '${a.name} y ${b.name} comparten la misma configuración en C-3..C-${a.carbonCount - 1} (forman la misma osazona).'
            : '${a.name} es ${a.classification.toLowerCase()} y ${b.name} es ${b.classification.toLowerCase()}.',
        differingCarbons: const {},
        isEpimer: false,
        icon: Icons.alt_route,
      );
    }

    final diffCarbons = <int>{};
    for (int i = 0; i < a.centers.length; i++) {
      if (a.centers[i].ohOnRight != b.centers[i].ohOnRight) {
        diffCarbons.add(a.centers[i].carbonNumber);
      }
    }

    if (diffCarbons.length == 1) {
      final c = diffCarbons.first;
      return _ComparisonResult(
        title: '¡Son epímeros en C-$c!',
        subtitle:
            '${a.name} y ${b.name} tienen idéntica configuración en todos sus estereocentros excepto en el carbono C-$c (resaltado abajo).',
        differingCarbons: diffCarbons,
        isEpimer: true,
        icon: Icons.compare_arrows,
      );
    }

    final listText = diffCarbons.map((c) => 'C-$c').join(', ');
    return _ComparisonResult(
      title: 'Diastereómeros (no epímeros)',
      subtitle:
          'Difieren en ${diffCarbons.length} centros estereogénicos ($listText). Para ser epímeros deben diferir en exactamente 1 carbono.',
      differingCarbons: diffCarbons,
      isEpimer: false,
      icon: Icons.difference_outlined,
    );
  }

  bool _tailMatches(Monosaccharide aldoseOrKetoseA, Monosaccharide other) {
    final aldose = aldoseOrKetoseA.isAldose ? aldoseOrKetoseA : other;
    final ketose = aldoseOrKetoseA.isAldose ? other : aldoseOrKetoseA;
    // En aldohexosa (C2..C5) vs cetohexosa (C3..C5): comparamos desde C3 en adelante
    if (aldose.centers.length != ketose.centers.length + 1) return false;
    for (int i = 0; i < ketose.centers.length; i++) {
      if (aldose.centers[i + 1].ohOnRight != ketose.centers[i].ohOnRight) {
        return false;
      }
    }
    return true;
  }
}

class _ComparisonResult {
  final String title;
  final String subtitle;
  final Set<int> differingCarbons;
  final bool isEpimer;
  final IconData icon;

  const _ComparisonResult({
    required this.title,
    required this.subtitle,
    required this.differingCarbons,
    required this.isEpimer,
    required this.icon,
  });

  Color accentColor(ColorScheme scheme) {
    if (isEpimer) return const Color(0xFFD97706);
    return scheme.primary;
  }
}

class _SugarDropdown extends StatelessWidget {
  final String label;
  final Monosaccharide value;
  final ValueChanged<Monosaccharide> onChanged;

  const _SugarDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Monosaccharide>(
          isExpanded: true,
          value: value,
          items: kMonosaccharides.map((s) {
            return DropdownMenuItem(
              value: s,
              child: Text(
                s.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ),
    );
  }
}

class _ComparisonFischerCard extends StatelessWidget {
  final Monosaccharide sugar;
  final Set<int> highlightedCarbons;

  const _ComparisonFischerCard({
    required this.sugar,
    required this.highlightedCarbons,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(
              sugar.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            Text(
              sugar.classification,
              style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 245,
              width: double.infinity,
              child: CustomPaint(
                painter: FischerPainter(
                  sugar: sugar,
                  colorScheme: scheme,
                  showCipBadges: false,
                  highlightedCarbons: highlightedCarbons,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// COMPONENTES AUXILIARES DE INTERFAZ
// ============================================================================

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: scheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.35,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptySelectionState extends StatelessWidget {
  final String message;
  final VoidCallback onGoToSetup;

  const _EmptySelectionState({
    required this.message,
    required this.onGoToSetup,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_rtl, size: 54, color: scheme.primary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onGoToSetup,
              icon: const Icon(Icons.tune),
              label: const Text('Ir a Configuración'),
            ),
          ],
        ),
      ),
    );
  }
}
