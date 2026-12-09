"
I check Pharo methods that GToolkit-PharoBasePatch-StrictSymbol-Overrides replaces, where a name read as a String (from a file, a directory name or a signature) meets a Symbol.
With strict String/Symbol comparison the examples fail without the overrides; with strict comparison off they pass with or without them.
"
Class {
	#name : #GtStrictSymbolPharoOverridesExamples,
	#superclass : #Object,
	#traits : 'TAssertable',
	#classTraits : 'TAssertable classTrait',
	#category : #'GToolkit-Pharo-StrictSymbolComparison-Examples'
}

{ #category : #'examples - refactorings' }
GtStrictSymbolPharoOverridesExamples >> addedParameterNameAvoidsTemporaries [
	"Adding a parameter named like a temporary (temporary names are Symbols, the generated names Strings) gives a fresh name"

	<gtExample>
	<return: #ByteString>
	| aName |
	aName := RBAddParameterRefactoring new
			safeVariableNamed: 'anObject'
			for: (RBNamespace new classFor: Object)
			temporaries: #(#anObject).
	self assert: aName equals: 'anObject1'.
	^ aName
]

{ #category : #private }
GtStrictSymbolPharoOverridesExamples >> classDefinitionInFileTreePackage: aPackageName category: aCategory [
	"Answer the class definition of the class Foo of a FileTree package in a memory file system,
	as MCFileTreeStCypressReader reads it: properties.json gives the category and the type as Strings"

	| fileSystem packageDirectory |
	fileSystem := FileSystem memory.
	packageDirectory := fileSystem root / (aPackageName , '.package').
	(packageDirectory / 'Foo.class') ensureCreateDirectory.
	(packageDirectory / '.filetree')
		writeStreamDo: [ :aStream | aStream nextPutAll: '{"noMethodMetaData" : true, "separateMethodMetaAndSource" : false, "useCypressPropertiesFile" : true}' ].
	(packageDirectory / 'properties.json')
		writeStreamDo: [ :aStream | aStream nextPutAll: '{ }' ].
	(packageDirectory / 'Foo.class' / 'properties.json')
		writeStreamDo: [ :aStream | 
			aStream
				nextPutAll: '{"category" : "';
				nextPutAll: aCategory;
				nextPutAll: '", "classinstvars" : [ ], "classvars" : [ ], "commentStamp" : "", "instvars" : [ ], "name" : "Foo", "pools" : [ ], "super" : "Object", "type" : "normal" }' ].
	(packageDirectory / 'Foo.class' / 'README.md')
		writeStreamDo: [ :aStream | aStream nextPutAll: 'A class' ].
	^ (MCFileTreeStCypressReader on: fileSystem root fileName: packageDirectory basename) definitions
		detect: [ :each | each isClassDefinition ]
]

{ #category : #'examples - refactorings' }
GtStrictSymbolPharoOverridesExamples >> classVariableWriterIsAbstracted [
	"Moving code that assigns a class variable to another class (extract method object): the assigned name is a Symbol,
	the class variable names of the refactoring are Strings. The assignment must be turned into a setter"

	<gtExample>
	<return: #RBAbstractVariablesRefactoring>
	| model refactoring |
	model := RBNamespace new.
	refactoring := RBAbstractVariablesRefactoring
			model: model
			abstractVariablesIn: (RBParser parseExpression: 'Pi := 3')
			from: (model classFor: Float)
			toAll: {model classFor: Object}
			ignoring: nil.
	self assert: refactoring gtHasClassVariablesToAbstract.
	self assert: (refactoring instVarNamed: #classVarWriters) asArray equals: #(#Pi).
	^ refactoring
]

{ #category : #'examples - Iceberg' }
GtStrictSymbolPharoOverridesExamples >> commitDiffKeepsExistingPackageNode [
	"Building the tree of a commit diff, the package of a changed file is imported once:
	the package name comes from the directory name (a String), the package node has a Symbol key"

	<gtExample>
	<return: #IceNode>
	| aPackageName version importer root packageNode |
	aPackageName := self class package name.
	version := IceGitCommit new.
	version instVarNamed: #writerClass put: IceLibgitTonelWriter.
	importer := IceGitChangeImporter new
			version: version;
			yourself.
	root := IceNode value: nil.
	packageNode := root addChild: (IcePackageDefinition named: aPackageName).
	importer
		ensurePackageFromDirectory: FileSystem memory root / aPackageName
		inParentNode: root.
	self assert: root children size equals: 1.
	self assert: root children first identicalTo: packageNode.
	^ root
]

{ #category : #'examples - tools' }
GtStrictSymbolPharoOverridesExamples >> debuggerCreatesSetterForInstanceVariable [
	"The debugger's Create action for a message not understood: value: on a class with an instance variable value is a setter"

	<gtExample>
	<return: #DynamicMessageImplementor>
	| implementor |
	implementor := DynamicMessageImplementor
			for: (Message selector: #value: argument: 1)
			in: Association.
	self assert: implementor isMessageASetter.
	^ implementor
]

{ #category : #'examples - AST' }
GtStrictSymbolPharoOverridesExamples >> duplicateEmptyArgumentNamesAreReported [
	"In faulty code the missing argument names are empty Strings (parse error nodes), the other variable names Symbols:
	the semantic analysis finds the first empty name when it declares the second one"

	<gtExample>
	<return: #OCMethodNode>
	| ast |
	ast := OpalCompiler new parse: 'foo: bar: '.
	self assert: ast isFaulty.
	self assert: (ast allNotices anySatisfy: [ :each | each messageText = 'Name already defined' ]).
	^ ast
]

{ #category : #'examples - packages' }
GtStrictSymbolPharoOverridesExamples >> emptyTagNameIsTheRootTag [
	"Package>>#addClassTag: removes the package name from a category: the category 'Pkg-' gives the empty tag name #'', which is the root tag, as '' is.
	The package is not registered"

	<gtExample>
	<return: #PackageTag>
	| package tag |
	package := Package named: 'GtStrictSymbolPharoOverridesExamplesPackage'.
	tag := package addClassTag: 'GtStrictSymbolPharoOverridesExamplesPackage-'.
	self assert: tag isRoot.
	self assert: (package ensureTag: #'') identicalTo: tag.
	self assert: (package ensureTag: '') identicalTo: tag.
	self assert: package tags size equals: 1.
	^ tag
]

{ #category : #'examples - FFI' }
GtStrictSymbolPharoOverridesExamples >> ffiNullArgumentInStrictResolutionMode [
	"NULL in a literal-array signature is read as the Symbol #NULL; in strict resolution mode it is a void pointer"

	<gtExample>
	<return: #FFIVoid>
	| callout argument type |
	callout := FFICallout new
			requestor: self class;
			yourself.
	argument := ((FFIFunctionParser new requestor: callout)
			parseNamedFunction: #(long time(NULL))) arguments first.
	self assert: argument value equals: #NULL.
	type := FFIStrictResolutionMode new
			resolveUndeclaredTypeForArgument: argument
			withResolver: callout.
	self assert: type class equals: FFIVoid.
	self assert: type pointerArity equals: 1.
	^ type
]

{ #category : #'examples - FileTree' }
GtStrictSymbolPharoOverridesExamples >> fileTreeClassDefinitionWithTag [
	"The tag of a class is the rest of its category after the package name"

	<gtExample>
	<return: #MCClassDefinition>
	| definition |
	definition := self classDefinitionInFileTreePackage: 'Foo-Bar' category: 'Foo-Bar-Baz'.
	self assert: definition type equals: #normal.
	self assert: definition tagName equals: #Baz.
	self assert: definition category equals: #'Foo-Bar-Baz'.
	^ definition
]

{ #category : #'examples - FileTree' }
GtStrictSymbolPharoOverridesExamples >> fileTreeClassDefinitionWithoutTag [
	"A class whose category is the package name has no tag, and its type gives its layout"

	<gtExample>
	<return: #MCClassDefinition>
	| definition |
	definition := self classDefinitionInFileTreePackage: 'Foo-Bar' category: 'Foo-Bar'.
	self assert: definition type equals: #normal.
	self assert: (ObjectLayout layoutForType: definition type) equals: FixedLayout.
	self assert: definition tagName equals: nil.
	self assert: definition category equals: #'Foo-Bar'.
	^ definition
]

{ #category : #'examples - Iceberg' }
GtStrictSymbolPharoOverridesExamples >> jsonStylePropertiesKeepTheirFormat [
	"The .properties files of some repositories are JSON, with the String key and value 'format' : 'filetree'; Iceberg writes #format : #filetree.
	The repository keeps the FileTree writer and no second format key is added"

	<gtExample>
	<return: #IceRepositoryProperties>
	| properties |
	properties := IceRepositoryProperties new
			properties: (STON fromString: '{''format'':''filetree''}');
			ensureDefaultProperties;
			yourself.
	self assert: properties writerClass equals: IceLibgitFiletreeWriter.
	self assert: properties properties size equals: 1.
	^ properties
]

{ #category : #'examples - Iceberg' }
GtStrictSymbolPharoOverridesExamples >> pathOfAChangeFindsItsNodeInAnotherTree [
	"A merge looks up each node of one change tree in the other by its path (IceTreeMerger>>#merge:into:, IceNode>>#resolve:ifPresent:ifAbsent:):
	the path segments are Strings, the nodes of packages and classes have Symbol keys"

	<gtExample>
	<return: #IceNode>
	| root packageNode classNode found |
	root := IceNode value: nil.
	packageNode := root addChild: (IcePackageDefinition named: #'Strict-Example-Package').
	classNode := packageNode addChild: (IceClassDefinition named: #StrictExampleClass isMeta: false).
	self assert: classNode path segments asArray equals: #('Strict-Example-Package' 'StrictExampleClass').
	found := root
			resolve: classNode path
			ifPresent: [ :aValue | aValue ]
			ifAbsent: [ nil ].
	self assert: found identicalTo: classNode value.
	^ classNode
]

{ #category : #'examples - AST' }
GtStrictSymbolPharoOverridesExamples >> primitiveErrorCodeIsDefinedByThePragma [
	"The error code name of <primitive: ... error: name> is a String literal; whoDefines: passes Symbols"

	<gtExample>
	<return: #OCMethodNode>
	| ast |
	ast := OCParser parseMethod: 'foo <primitive: 60 error: ec> ^ ec'.
	self assert: (ast pragmas first defines: #ec).
	self assert: (ast defines: #ec).
	self assert: (ast body statements first value whoDefines: #ec) identicalTo: ast.
	^ ast
]

{ #category : #'examples - Iceberg' }
GtStrictSymbolPharoOverridesExamples >> projectTagsAreFoundByAStringKey [
	"The .project files of some repositories (XML-*, Microdown) name their tags with the String key 'tags', the Pharo ones with #tags"

	<gtExample>
	<return: #IceBasicProject>
	| project |
	project := IceBasicProject new
			properties: (STON fromString: '{''srcDirectory'':''src'',''tags'':[''XML'']}');
			yourself.
	self assert: project tags asArray equals: #('XML').
	project addTag: 'Extra'.
	self assert: project tags asArray equals: #('XML' 'Extra').
	self assert: project properties size equals: 2.
	^ project
]

{ #category : #'examples - refactorings' }
GtStrictSymbolPharoOverridesExamples >> reservedNamesAreNotVariableNames [
	"A typed name (a String) that is a reserved literal (Symbols) is not a valid instance variable name"

	<gtExample>
	<return: #ReIsValidInstanceVariableName>
	| condition |
	self assert: (RBCondition checkInstanceVariableName: 'self' in: Object) not.
	self assert: (RBCondition checkInstanceVariableName: 'alpha' in: Object).
	condition := ReIsValidInstanceVariableName new
			name: 'self';
			yourself.
	self assert: condition check not.
	self
		assert: (ReIsValidInstanceVariableName new
				name: 'alpha';
				yourself) check.
	^ condition
]

{ #category : #'examples - tools' }
GtStrictSymbolPharoOverridesExamples >> setterIsClassifiedAsAccessing [
	"Auto-categorize: the selector without its colon is a String, the instance variable names are Symbols"

	<gtExample>
	<return: #MethodClassifier>
	| classifier |
	classifier := MethodClassifier new.
	classifier protocolAccessorFor: Association >> #value:.
	self assert: classifier protocol equals: 'accessing'.
	^ classifier
]

{ #category : #'examples - Monticello' }
GtStrictSymbolPharoOverridesExamples >> stSnapshotWithAPostscriptIsRead [
	"MCStReader reads the scripts of a Monticello .st snapshot, such as a postscript, with the selector of the script as a String"

	<gtExample>
	<return: #OrderedCollection>
	| source definitions |
	source := String
			streamContents: [ :aStream | 
				(MCStWriter on: aStream)
					writeDefinitions: {MCPostscriptDefinition script: 'nil' packageName: 'Foo'} ].
	definitions := (MCStReader on: source readStream) definitions.
	self assert: (definitions collect: [ :each | each class ]) asArray equals: {MCPostscriptDefinition}.
	self assert: definitions first script equals: 'nil'.
	^ definitions
]

{ #category : #'examples - Metacello' }
GtStrictSymbolPharoOverridesExamples >> staleMemberMapIsBuiltAgain [
	"A packages spec whose member map was cached with Symbol keys (before the overrides were loaded): the strict setup clears it, and
	the map built again finds the package by its name"

	<gtExample>
	<return: #MetacelloPackagesSpec>
	| spec package |
	spec := MetacelloPackagesSpec new.
	package := MetacelloPackageSpec new
			name: 'Foo-Core';
			yourself.
	spec add: package.
	spec instVarNamed: #memberMap put: (Dictionary new at: #'Foo-Core' put: package; yourself).
	GtStrictSymbolInstallation new clearMetacelloMemberMaps.
	self assert: (spec instVarNamed: #memberMap) isNil.
	self assert: (spec packageNamed: 'Foo-Core' ifAbsent: [ nil ]) identicalTo: package.
	self assert: (spec packageNamed: #'Foo-Core' ifAbsent: [ nil ]) identicalTo: package.
	^ spec
]

{ #category : #'examples - tools' }
GtStrictSymbolPharoOverridesExamples >> textStyleIsFoundByAStringName [
	"Text styles are registered by Symbol names and, by FontSet class>>#installAsTextStyle, by String names;
	LogicalFontManager asks for them by String names"

	<gtExample>
	<return: #TextStyle>
	| textStyles aName textStyle |
	textStyles := TextConstants classPool at: #TextSharedInformation.
	aName := 'GtStrictSymbolPharoOverridesExamplesStyle'.
	textStyles at: aName put: TextStyle default.
	[ textStyle := TextStyle named: aName copy ]
		ensure: [ textStyles removeKey: aName ifAbsent: [  ] ].
	self assert: textStyle identicalTo: TextStyle default.
	^ textStyle
]

{ #category : #'examples - Metacello' }
GtStrictSymbolPharoOverridesExamples >> tonelPackageIsFoundByItsSymbolName [
	"A baseline names its packages with Symbols or Strings; the package directories of a Tonel repository give Strings"

	<gtExample>
	<return: #MCVersion>
	| fileSystem packageDirectory repository version |
	fileSystem := FileSystem memory.
	packageDirectory := fileSystem root / 'Foo-Core'.
	packageDirectory ensureCreateDirectory.
	(packageDirectory / 'package.st')
		writeStreamDo: [ :aStream | aStream nextPutAll: 'Package { #name : #''Foo-Core'' }' ].
	(packageDirectory / 'Foo.class.st')
		writeStreamDo: [ :aStream | aStream nextPutAll: 'Class {
	#name : #Foo,
	#superclass : #Object,
	#category : #''Foo-Core''
}
' ].
	repository := TonelRepository new directory: fileSystem root.
	version := repository
			packageNamed: #'Foo-Core'
			ifPresent: [ :aVersion | aVersion ]
			ifAbsent: [ nil ].
	self assert: version notNil.
	self assert: version package name equals: 'Foo-Core'.
	self
		assert: (repository
				packageNamed: 'Foo-Core'
				ifPresent: [ :aVersion | aVersion package name ]
				ifAbsent: [ nil ])
		equals: 'Foo-Core'.
	self
		assert: (repository
				packageNamed: #'Foo-Other'
				ifPresent: [ :aVersion | aVersion ]
				ifAbsent: [ #absent ])
		equals: #absent.
	^ version
]

{ #category : #'examples - Monticello' }
GtStrictSymbolPharoOverridesExamples >> uncategorizedTagNameIsTheRootTag [
	"Tonel and FileTree files give the tag name as a String; 'Uncategorized' is the root tag, which definitions keep as nil"

	<gtExample>
	<return: #MCClassDefinition>
	| classDefinition traitDefinition |
	classDefinition := MCClassDefinition new.
	classDefinition tagName: 'Uncategorized'.
	self assert: classDefinition tagName isNil.
	classDefinition tagName: 'Core'.
	self assert: classDefinition tagName equals: #Core.
	traitDefinition := MCClassTraitDefinition new.
	traitDefinition tagName: 'Uncategorized'.
	self assert: traitDefinition tagName isNil.
	^ classDefinition
]
