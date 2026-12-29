Class {
	#name : #GtPharoMethodCoderByScripterExamples,
	#superclass : #Object,
	#traits : 'TCoderByScripterExamples',
	#classTraits : 'TCoderByScripterExamples classTrait',
	#instVars : [
		'environment'
	],
	#category : #'GToolkit-Pharo-Coder-Examples-Coder - Method'
}

{ #category : #accessing }
GtPharoMethodCoderByScripterExamples class >> dummyMethod: arg [
	self foo: arg
]

{ #category : #'example method' }
GtPharoMethodCoderByScripterExamples class >> writeOn: aStream with: anObject [
	"sample method to refactor"
	aStream print: self superclass name.
	aStream cr.
	aStream print: self name.
	aStream cr.
	aStream print: anObject
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> abstractClassVariableExecute [
	<gtExample>
	| scripter class |
	scripter := self abstractClassVariableStartRefactoring.
	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check source updated';
				// GtSourceCoderEditorId;
				do: [ :each | 
					self
						assert: (RBParser parseMethod: each text asString)
						equals: (RBParser parseMethod: 'method1 ^ self class classVar isNil') ] ].
	self assert: (class class includesSelector: #classVar).
	self assert: (class class includesSelector: #classVar:).
	^ scripter
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> abstractClassVariableOpenMenu [
	<gtExample>
	| scripter |
	scripter := self createAccessorsForClassVariableSetup.
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the assignment node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 13 to: 14;
						select ];
				id: GtSourceCoderEditorId ].
	scripter := self openContextMenu: scripter.

	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover abstract';
				onSpaceRoot;
				id: #'context-menu--abstract-variable' ].

	^ scripter
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> abstractClassVariableStartRefactoring [
	<gtExample>
	| scripter |
	scripter := self abstractClassVariableOpenMenu.


	scripter
		clickStep: [ :s | 
			s
				label: 'Click menu item';
				onSpaceRoot;
				id: #'context-menu--abstract-variable' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: ' isNil'.
						index - 1 to: index - 1 ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].

	^ scripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> add16thParameterError [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: ': a b:b c:c d:d e:e f:f g:g h:h i:i j:j k:k l:l m:m n:n o:o
	^ self printString' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 0 to: 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click add parameter';
				onSpaceRoot;
				id: #'context-menu--add-parameter' ].

	(scripter type: 'p') play.
	(scripter keyPress: BlKeyboardKey return) play.
	(scripter keyPress: BlKeyboardKey return) play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// #refactoringException;
				block: [ :each | self assert: each visibility equals: BlVisibility visible ] ].
	^ scripter
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> assertFor: aStep expectedElementIds: expectedElementIds labeled: aLabel [
	"Create an assertion step that checks that an element has all expected children in its children tree."

	^ aStep assert
		referenceSender;
		label: aLabel;
		satisfies: [ :anElement | 
				| missingIds tooManyOccurrences |
				missingIds := OrderedCollection new.
				tooManyOccurrences := OrderedCollection new.
				expectedElementIds
					do: [ :eachActionId | 
						| aQuery |
						aQuery := anElement query // eachActionId asBlocElementId.
						aQuery isEmpty
							ifTrue: [ missingIds add: eachActionId ]
							ifFalse: [ aQuery result size > 1
									ifTrue: [ tooManyOccurrences add: eachActionId -> aQuery result ] ] ].
				missingIds
					ifNotEmpty: [ anElement userData at: #missingIds put: missingIds ].
				tooManyOccurrences
					ifNotEmpty: [ anElement userData at: #tooManyOccurrences put: tooManyOccurrences ].
				missingIds isEmpty and: [ tooManyOccurrences isEmpty ] ]
			description: [ :anElement | 
				String
					streamContents: [ :aStream | 
						aStream nextPutAll: 'Expected the following element IDs: '.
						expectedElementIds
							do: [ :eachId | aStream print: eachId ]
							separatedBy: [ aStream nextPutAll: ', ' ].
						aStream nextPutAll: '. '.
						anElement userData
							at: #missingIds
							ifPresent: [ :missingIds | 
								aStream
									cr;
									nextPutAll: 'The following IDs are missing: '.

								missingIds
									do: [ :eachId | aStream print: eachId ]
									separatedBy: [ aStream nextPutAll: ', ' ].
								aStream nextPutAll: '. ' ]
							ifAbsent: [  ].
						anElement userData
							at: #tooManyOccurrences
							ifPresent: [ :tooManyOccurrences | 
								aStream
									cr;
									nextPutAll: 'The following IDs have too many occurrences: '.
								tooManyOccurrences
									do: [ :eachAssoc | 
										'{1}x {2}'
											format: {eachAssoc value size.
													eachAssoc key} ]
									separatedBy: [ aStream nextPutAll: ', ' ].
								aStream nextPutAll: '. ' ]
							ifAbsent: [  ] ] ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> assertFor: aStep unexpectedElementIds: unexpectedElementIds labeled: aLabel [
	"Create an assertion step that checks that an element has non of a given children in its children tree."

	^ aStep assert
		referenceSender;
		label: aLabel;
		satisfies: [ :anElement | 
				| shouldNotExistIds |
				shouldNotExistIds := OrderedCollection new.
				unexpectedElementIds
					do: [ :eachActionId | 
						| aQuery |
						aQuery := anElement query // eachActionId asBlocElementId.
						aQuery isEmpty
							ifFalse: [ shouldNotExistIds add: eachActionId -> aQuery result ] ].
				shouldNotExistIds
					ifNotEmpty: [ anElement userData at: #shouldNotExistIds put: shouldNotExistIds ].
				shouldNotExistIds isEmpty ]
			description: [ :anElement | 
				String
					streamContents: [ :aStream | 
						aStream nextPutAll: 'The following element IDs should not exist: '.
						unexpectedElementIds
							do: [ :eachId | aStream print: eachId ]
							separatedBy: [ aStream nextPutAll: ', ' ].
						aStream nextPutAll: '. '.
						anElement userData
							at: #shouldNotExistIds
							ifPresent: [ :shouldNotExistIds | 
								aStream
									cr;
									nextPutAll: 'But some of them exist: '.

								shouldNotExistIds
									do: [ :eachAssoc | 
										aStream
											print: eachAssoc value size;
											nextPutAll: 'x ';
											print: eachAssoc key ]
									separatedBy: [ aStream nextPutAll: ', ' ].
								aStream nextPutAll: '. ' ]
							ifAbsent: [  ] ] ]
]

{ #category : #'examples - reference highlighter' }
GtPharoMethodCoderByScripterExamples >> astMatchesHasUnderlineAttribute [
	<gtExample>
	| filter aScripter |

	filter := GtSearchIntersectionFilter new
		filter: (GtSearchFixedMethodsFilter new methods:  { thisContext method })
		filter: '`@a asCoder' gtASTMatches.

	aScripter := self scripterForBlock: [ filter asCoder allCoders first ].

	self
		checkFor: aScripter
		textAttributesAt: (thisContext method sourceCode indexOfSubCollection: 'filter asCoder')
		anySatisfies: [ :aTextAttribute | aTextAttribute class = BlTextDecorationAttribute ].

	self
		checkFor: aScripter
		numberfOfTextAttributes: 13
		ofType: BlTextDecorationAttribute.

	^ aScripter
]

{ #category : #accessing }
GtPharoMethodCoderByScripterExamples >> basicExpectedMainActions [
	^ {GtMethodCoderSaveActionId.
		GtMethodCoderRemoveActionId.
		GtMethodCoderInspectActionId.
		GtMethodCoderCopyActionId.
		GtCoderSearchActionId}
]

{ #category : #'examples - basic' }
GtPharoMethodCoderByScripterExamples >> basicMethodCoder [
	<gtExample>
	| aCoder |
	aCoder := GtPharoMethodCoder new.
	self assert: aCoder selector isNil.
	self assert: aCoder behavior equals: UndefinedObject.
	self assert: aCoder protocol isNil.
	self assert: aCoder currentSourceString isString.
	self assert: aCoder currentSourceString isEmpty.
	^ aCoder
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethod [
	<gtExample>

	^ GtPharoMethodCoderExamples >> #?
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := self binaryMethod.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI [
	<gtExample>
	| aScripter |

	aScripter := self scripterForBlock: [ self binaryMethodCoder ].
	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_CollapsedFromUI [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI.
	aScripter
		substep: 'Collapse and Check Coder'
		do: [ :aStep | 
			aStep
				clickStep: [ :s | 
					s
						label: 'Click on Expander';
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Coder Editor Text';
						value: [ :label | label text asString ] equals: '?';
						id: GtSourceCoderCollapsedTextId ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Coder UI Is Collapsed';
						satisfies: [ :aCoderElement | aCoderElement isExpanded not ] ] ].

	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_Collapsed_BreadcrumbContent [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI_CollapsedFromUI.

	aScripter
		checks: 'Check Breadcrumb'
		do: [ :aStep | 
			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Breadcrumb Package Name';
						value: [ :aButton | aButton label asString ]
							equals: [ GtPharoMethodCoderExamples package name asString ];
						onBreadthFirstChildOfClass: GtPharoMethodCoderHeaderElement;
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Breadcrumb Class Name';
						value: [ :aButton | aButton label asString ]
							equals: [ GtPharoMethodCoderExamples name asString ];
						onBreadthFirstChildOfClass: GtPharoMethodCoderHeaderElement;
						onChildAt: 3 ] ].

	^ aScripter
]

{ #category : #examples }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_Collapsed_BreadcrumbHover [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := self binaryMethodCoderUI_Collapsed_BreadcrumbContent.
	{GtPharoHeaderPackageId.
		GtPharoHeaderMethodReceiverBehaviorId}
		do: [ :anId | 
			aScripter
				assertStep: [ :aStep | 
					aStep
						label: 'Check the breadcrumb border before hover';
						// anId;
						value: [ :aButton | aButton border ] equals: BlBorder empty ].
			aScripter
				mouseMoveOverStep: [ :aStep | 
					aStep
						label: 'Hover the breadcrumb';
						// anId ].
			aScripter
				assertStep: [ :aStep | 
					aStep
						label: 'Check the breadcrumb hover border';
						// anId;
						value: [ :aButton | aButton border paint color ]
							equals: [ :aButton | aButton theme button hoveredBorderColor ] ] ].
	aScripter
		assertStep: [ :aStep | 
			aStep
				label: 'Check that leaving the package breadcrumb clears its border';
				// GtPharoHeaderPackageId;
				value: [ :aButton | aButton border ] equals: BlBorder empty ].
	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_Collapsed_BreadcrumbOnClassNameClick [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI_CollapsedFromUI.
	aScripter
		substeps: 'Click On Breadcrumb'
		do: [ :aStep | 
			aStep
				clickStep: [ :s | 
					s
						label: 'Click On Class Name';
						onBreadthFirstChildOfClass: GtPharoMethodCoderHeaderElement;
						onChildAt: 3 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Triggered Spawn Object Event';
						satisfies: [ :theScripter | 
							theScripter events reversed
								detectEventOfClass: GtPhlowObjectToSpawn
								ifFound: [ :theEvent | 
									theEvent object = self binaryMethod
										and: [ theEvent tool isKindOf: GtMethodCoderTool ] ]
								ifNone: [ AssertionFailure
										signal: GtPhlowObjectToSpawn name , ' event was not found' ] ];
						onScripter ] ].

	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_Collapsed_BreadcrumbOnPackageClick [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI_CollapsedFromUI.
	aScripter
		substeps: 'Click On Breadcrumb'
		do: [ :aStep | 
			aStep
				clickStep: [ :s | 
					s
						label: 'Click On Package Name';
						onBreadthFirstChildOfClass: GtPharoMethodCoderHeaderElement;
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Triggered Spawn Object Event';
						satisfies: [ :theScripter | 
							theScripter events reversed
								detectEventOfClass: GtPhlowObjectToSpawn
								ifFound: [ :theEvent | 
									theEvent object isPharoPackageModel
										and: [ theEvent object name = self class package name ] ]
								ifNone: [ AssertionFailure
										signal: GtPhlowObjectToSpawn name , ' event was not found' ] ];
						onScripter ] ].

	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_ExpandedFromUI [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI_CollapsedFromUI.
	self expandFromUI: aScripter method: self binaryMethod.

	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_ExpandedFromUI_CheckActionButtons [
	<gtExample>
	| aScripter |

	aScripter := self binaryMethodCoderUI_ExpandedFromUI.
	"self 
		checkFor: aScripter 
		numberOfMainActions: 4
		contextAction: 0."
	self checkFor: aScripter absenceOfContextActionNamed: 'Play'.

	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_ExpandedFromUI_CodeStyle [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI_ExpandedFromUI.
	aScripter
		checks: 'Check Expanded Source Code Style'
		do: [ :aStep | 
			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Method Name Attributes';
						anySatisfy: [ :aTextAttribute | aTextAttribute = BlFontWeightAttribute bold ];
						id: GtSourceCoderEditorId;
						onBrTextEditor;
						onBrTextEditorText;
						onTextAttributesAt: 1 ].
			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Comment Attributes';
						anySatisfy: [ :aTextAttribute | aTextAttribute = (BlTextForegroundAttribute new paint: BlTheme default editor pharoCommentForeground) ];
						id: GtSourceCoderEditorId;
						onBrTextEditor;
						onBrTextEditorText;
						onTextAttributesAt: 13 ] ].

	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_Expanded_BreadcrumbContent [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI.
	aScripter
		checks: 'Check Breadcrumb'
		do: [ :aStep | 
			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Breadcrumb Package Name';
						value: [ :aButton | aButton label asString ]
							equals: [ GtPharoMethodCoderExamples package name asString ];
						onBreadthFirstChildOfClass: GtPharoMethodCoderHeaderElement;
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Breadcrumb Class Name';
						value: [ :aButton | aButton label asString ]
							equals: [ GtPharoMethodCoderExamples name asString ];
						onBreadthFirstChildOfClass: GtPharoMethodCoderHeaderElement;
						onChildAt: 3 ] ].

	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_Expanded_BreadcrumbOnClassNameClick [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI.
	aScripter
		substeps: 'Click On Breadcrumb'
		do: [ :aStep | 
			aStep
				clickStep: [ :s | 
					s
						label: 'Click On Class Name';
						onBreadthFirstChildOfClass: GtPharoMethodCoderHeaderElement;
						onChildAt: 3 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Triggered Spawn Object Event';
						satisfies: [ :theScripter | 
							theScripter events reversed
								detectEventOfClass: GtPhlowObjectToSpawn
								ifFound: [ :theEvent | 
									theEvent object = self binaryMethod
										and: [ theEvent tool isKindOf: GtMethodCoderTool ] ]
								ifNone: [ AssertionFailure
										signal: GtPhlowObjectToSpawn name , ' event was not found' ] ];
						onScripter ] ].
	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_Expanded_BreadcrumbOnPackageClick [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI.
	aScripter
		substeps: 'Click On Breadcrumb'
		do: [ :aStep | 
			aStep
				clickStep: [ :s | 
					s
						label: 'Click On Package Name';
						onBreadthFirstChildOfClass: GtPharoMethodCoderHeaderElement;
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Triggered Spawn Object Event';
						satisfies: [ :theScripter | 
							theScripter events reversed
								detectEventOfClass: GtPhlowObjectToSpawn
								ifFound: [ :theEvent | 
									theEvent object isPharoPackageModel
										and: [ theEvent object name = self class package name ] ]
								ifNone: [ AssertionFailure
										signal: GtPhlowObjectToSpawn name , ' event was not found' ] ];
						onScripter ] ].

	^ aScripter
]

{ #category : #'examples - binary method' }
GtPharoMethodCoderByScripterExamples >> binaryMethodCoderUI_WithoutExampleActions [
	<gtExample>
	| aScripter |
	aScripter := self binaryMethodCoderUI_ExpandedFromUI.
	"self 
		checkFor: aScripter 
		numberOfMainActions: 4
		contextAction: 0."
	self checkFor: aScripter absenceOfContextActionNamed: 'Play'.

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> changeKeywordOrderIn: scripter [
	scripter mouseMoveOverStep: [ :s | s on: GtRenameEditor index: 2 ].
	scripter clickStep: [ :s | s // #'move-keyword-and-parameter-right-2' ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 3 ].
	scripter mouseMoveOverStep: [ :s | s on: GtRenameEditor index: 2 ].
	scripter clickStep: [ :s | s // #'move-keyword-and-parameter-left-2' ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 1 ].
	self
		performRefactoringAndCheckSelector: #ifNone:detect:ifFound:
		permutation: #(3 1 2)
		in: scripter.
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> changeOrderIn: scripter [
	scripter mouseMoveOverStep: [ :s | s on: GtRenameEditor index: 1 ].
	scripter clickStep: [ :s | s // #'move-parameter-right-1' ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 2 ].
	scripter mouseMoveOverStep: [ :s | s on: GtRenameEditor index: 3 ].
	scripter clickStep: [ :s | s // #'move-parameter-left-3' ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 2 ].
	self
		performRefactoringAndCheckSelector: #detect:ifFound:ifNone:
		permutation: #(2 3 1)
		in: scripter.
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> changeSelectorAndOrderIn: scripter [
	scripter typeStep: [ :s | s text: 'a' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter typeStep: [ :s | s text: 'b' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter typeStep: [ :s | s text: 'c' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter mouseMoveOverStep: [ :s | s on: GtRenameEditor index: 1 ].
	scripter clickStep: [ :s | s // #'move-parameter-right-1' ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 2 ].
	scripter clickStep: [ :s | s // #'move-keyword-and-parameter-right-2' ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 3 ].
	scripter mouseMoveOverStep: [ :s | s on: GtRenameEditor index: 2 ].
	scripter clickStep: [ :s | s // #'move-parameter-left-2' ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 1 ].
	scripter mouseMoveOverStep: [ :s | s on: GtRenameEditor index: 2 ].
	scripter clickStep: [ :s | s // #'move-keyword-and-parameter-left-2' ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 1 ].
	self
		performRefactoringAndCheckSelector: #c:a:b:
		permutation: #(2 3 1)
		in: scripter.
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> changeSelectorIn: scripter [
	scripter typeStep: [ :s | s text: 'a' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter typeStep: [ :s | s text: 'b' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter typeStep: [ :s | s text: 'c' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	self
		performRefactoringAndCheckSelector: #a:b:c:
		permutation: #(1 2 3)
		in: scripter.
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> checkButtonVisibility: aCollection in: scripter [
	1
		to: 3
		do: [ :i | 
			i = 1
				ifFalse: [ scripter
						checkStep: [ :s | 
							s
								label: 'Check left parameter visibility';
								exists;
								// ('move-parameter-left-' , i printString) asSymbol;
								@ [ :each | each isVisible = (aCollection includes: i) ] ].
					scripter
						checkStep: [ :s | 
							s
								label: 'Check left keyword visibility';
								exists;
								// ('move-keyword-and-parameter-left-' , i printString) asSymbol;
								@ [ :each | each isVisible = (aCollection includes: i) ] ] ].
			i = 3
				ifFalse: [ scripter
						checkStep: [ :s | 
							s
								label: 'Check right parameter visibility';
								exists;
								// ('move-parameter-right-' , i printString) asSymbol;
								@ [ :each | each isVisible = (aCollection includes: i) ] ].
					scripter
						checkStep: [ :s | 
							s
								label: 'Check right keyword visibility';
								exists;
								// ('move-keyword-and-parameter-right-' , i printString) asSymbol;
								@ [ :each | each isVisible = (aCollection includes: i) ] ] ] ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripter absenceOfContextActionNamed: anActionName [
	<gtExample>
	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert Context Action Existence Named ' , anActionName asString;
				nonSatisfies: [ :aContextActions | 
					aContextActions title = anActionName translated
						and: [ aContextActions action method = (GtPharoMethodCoder >> #exampleAstFor:into:viewModel:) ] ];
				onModel;
				onChildFromMessage: #contextActions ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep discardButtonExists: doesExist [
	<gtExample>
	| aCheck |

	aCheck := aScripterOrStep check
		id: GtMethodCoderDiscardChangesActionId.

	doesExist
		ifTrue: [
			aCheck
				exists;
				label: 'Check discard button exists' ]
		ifFalse: [
			aCheck
				notExists;
				label: 'Check discard button does not exist' ].

	aCheck play
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripter existenceOfContextActionNamed: anActionName [
	<gtExample>
	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert Context Action Existence Named ' , anActionName asString;
				anySatisfy: [ :aContextActions | 
					aContextActions title = anActionName translated
						and: [ aContextActions action blocDefiningMethod
								= (GtPharoMethodCoder >> #exampleAstFor:into:viewModel:) ] ];
				onModel;
				onChildFromMessage: #contextActions ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripter expectedMainActions: expectedMainActionIds expectedContextActions: expectedContextActionIds unexpectedMainActions: unexpectedMainActionIds unexpectedContextActions: unexpectedContextActionIds [
	<gtExample>
	aScripter
		substeps: 'Check Available Action Buttons'
		do: [ :aStep | 
			expectedMainActionIds
				ifNotEmpty: [ (self
						assertFor: aStep
						expectedElementIds: expectedMainActionIds
						labeled: ('Assert {1} expected main actions exist'
								format: {expectedMainActionIds size}))
						onBreadthFirstChildOfClass: GtSourceCoderActionsElement;
						onChildAt: 1;
						play ].

			unexpectedMainActionIds
				ifNotEmpty: [ (self
						assertFor: aStep
						unexpectedElementIds: unexpectedMainActionIds
						labeled: ('Assert {1} unexpected main actions do not exist'
								format: {unexpectedMainActionIds size}))
						onBreadthFirstChildOfClass: GtSourceCoderActionsElement;
						onChildAt: 1;
						play ].

			expectedContextActionIds
				ifNotEmpty: [ (self
						assertFor: aStep
						expectedElementIds: expectedContextActionIds
						labeled: ('Assert {1} expected context actions exist'
								format: {expectedContextActionIds size}))
						onBreadthFirstChildOfClass: GtSourceCoderActionsElement;
						onChildAt: 3;
						play ].

			unexpectedContextActionIds
				ifNotEmpty: [ (self
						assertFor: aStep
						unexpectedElementIds: unexpectedContextActionIds
						labeled: ('Assert {1} unexpected context actions do not exist'
								format: {unexpectedContextActionIds size}))
						onBreadthFirstChildOfClass: GtSourceCoderActionsElement;
						onChildAt: 3;
						play ] ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripter numberOfMainActions: aMainActionsCount contextAction: anAddonsActionsCount [
	<gtExample>
	aScripter
		substeps: 'Check Available Action Buttons'
		do: [ :aStep | 
			aStep
				assertStep: [ :s | 
					s
						label: 'Assert number of main actions';
						childrenCount: aMainActionsCount;
						onBreadthFirstChildOfClass: GtSourceCoderActionsElement;
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert number of addons actions';
						childrenCount: anAddonsActionsCount;
						onBreadthFirstChildOfClass: GtSourceCoderActionsElement;
						onChildAt: 3 ] ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripter numberOfMainActions: aMainActionsCount contextActionAtLeast: anAddonsActionsCount [
	<gtExample>
	aScripter
		substeps: 'Check Available Action Buttons'
		do: [ :aStep | 
			aStep
				assertStep: [ :s | 
					s
						label: 'Assert number of main actions';
						childrenCount: aMainActionsCount;
						onBreadthFirstChildOfClass: GtSourceCoderActionsElement;
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert number of addons actions';
						satisfies: [ :anElement | anElement childrenCount >= anAddonsActionsCount ] 
							description: [ :anElement | 'Element must have at least {1}, but have {2}: {3}' format: { anAddonsActionsCount. anElement childrenCount. anElement } ];
						onBreadthFirstChildOfClass: GtSourceCoderActionsElement;
						onChildAt: 3 ] ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep numberfOfTextAttributes: aNumber ofType: aClass [
	aScripterOrStep
		assertStep: [ :s | 
			s
				label: 'Assert Editor Text Attributes Count';
				value: [ :aText | 
						| anIterator aCounter |
						aCounter := 0.
						anIterator := aText iterator.
						[ anIterator hasNext ]
							whileTrue: [ (anIterator attributes
									anySatisfy: [ :eachAttribute | eachAttribute class = aClass ])
									ifTrue: [ aCounter := aCounter + 1 ].
								anIterator next ].
						aCounter ]
					equals: aNumber;
				id: GtSourceCoderEditorId;
				onBrTextEditor;
				onBrTextEditorText ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep refactoringPreviewButtonExists: doesExist [
	<gtExample>
	doesExist
		ifTrue: [ (aScripterOrStep check
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRefactoringsInDropdownPreviewElement)
				exists;
				label: 'Check refactoring preview button exists';
				play.

			GtPharoCoderSettings displayNewRenameImplementationContextMenuItem
				ifTrue: [ aScripterOrStep check
						id: GtSourceCoderEditorId;
						// #'variable-refactorings-preview';
						satisfies: [ :anElement | anElement visibility isVisible ];
						label: 'Check refactoring preview button is visible';
						play ] ]
		ifFalse: [ GtPharoCoderSettings displayNewRenameImplementationContextMenuItem
				ifTrue: [ (aScripterOrStep check
						id: GtSourceCoderEditorId;
						onBreadthFirstChildOfClass: GtRefactoringsInDropdownPreviewElement)
						exists;
						label: 'Check refactoring preview button does not exist';
						play.
					aScripterOrStep check
						id: GtSourceCoderEditorId;
						// #'variable-refactorings-preview';
						satisfies: [ :anElement | anElement visibility isHidden ];
						label: 'Check refactoring preview button is hidden';
						play ]
				ifFalse: [ (aScripterOrStep check
						id: GtSourceCoderEditorId;
						onBreadthFirstChildOfClass: GtRefactoringsInDropdownPreviewElement)
						notExists;
						label: 'Check refactoring preview button does not exist';
						play ] ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep renameEditorExists: doesExist [
	| aCheck anEditorClass |

	anEditorClass := GtPharoCoderSettings displayNewRenameImplementationContextMenuItem 
		ifTrue: [ GtPharoRenameVariableEditorElement ] 
		ifFalse: [ GtRenameEditor ].
	
	aCheck := aScripterOrStep check
		id: GtSourceCoderEditorId;
		onBreadthFirstChildOfClass: anEditorClass.

	doesExist
		ifTrue: [
			aCheck
				exists;
				label: 'Check rename editor exists' ]
		ifFalse: [
			aCheck
				notExists;
				label: 'Check rename editor does not exist' ].

	aCheck play
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep saveButtonEnabled: isEnabled [
	| aCheck |

	aCheck := aScripterOrStep check
		id: GtMethodCoderSaveActionId.

	isEnabled
		ifTrue: [
			aCheck
				satisfies: [ :aButton | aButton isEnabled ];
				label: 'Check save button is enabled' ]
		ifFalse: [
			aCheck
				satisfies: [ :aButton | aButton isDisabled ];
				label: 'Check save button is disbled' ].

	aCheck play
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep sourceCodeIsModified: isModified [
	| anAssertion |

	anAssertion := aScripterOrStep assert
		id: GtSourceCoderEditorId.

	isModified
		ifTrue: [
			anAssertion
				satisfies: [ :anElement | anElement textualCoderViewModel isModified ];
				label: 'Assert source code is modified' ]
		ifFalse: [
			anAssertion
				satisfies: [ :anElement | anElement textualCoderViewModel isModified not ];
				label: 'Assert source code is not modified' ].

	anAssertion play
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep textAttributesAt: anIndex anySatisfies: aBlock [
	<gtExample>
	aScripterOrStep
		assertStep: [ :s | 
			s
				label: 'Assert Any Editor Text Attribute Satisfaction';
				anySatisfy: aBlock;
				id: GtSourceCoderEditorId;
				onBrTextEditor;
				onBrTextEditorText;
				onTextAttributesAt: anIndex ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep textAttributesAt: anIndex nonSatisfies: aBlock [
	<gtExample>
	aScripterOrStep
		assertStep: [ :s | 
			s
				label: 'Assert Editor Text Attributes';
				nonSatisfies: aBlock;
				id: GtSourceCoderEditorId;
				onBrTextEditor;
				onBrTextEditorText;
				onTextAttributesAt: anIndex ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep textExampleStatusAttributeAt: anIndex [
	<gtExample>
	self 
		checkFor: aScripterOrStep 
		textAttributesAt: anIndex 
		anySatisfies: [ :aTextAttribute | aTextAttribute class = GtCoderExampleStatusAttribute ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> checkFor: aScripterOrStep textExpandAttributeAt: anIndex [
	self 
		checkFor: aScripterOrStep 
		textAttributesAt: anIndex 
		anySatisfies: [ :aTextAttribute | aTextAttribute isKindOf: BrGlamorousTriangleExpanderTextAttributeV2 ]
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> checkHasReceiverAttribute: aScripter [
	aScripter
		checkStep: [ :s | 
			s
				label: 'Check receiver attribute';
				value: [ :aCoderEditor | 
						| count |
						count := 0.
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtMessageReceiverAttribute ]
							indicesDo: [ :aStart :anEnd | count := count + 1 ].
						count ]
					equals: [ :aCoderEditor | 1 ];
				id: GtSourceCoderEditorId ]
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> checkHasTwoReorderAttributes: aScripter [
	<gtExample>
	aScripter
		checkStep: [ :s | 
			s
				label: 'Check reorder attributes';
				value: [ :aCoderEditor | 
						| count |
						count := 0.
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtReorderParametersAttribute ]
							indicesDo: [ :aStart :anEnd | count := count + 1 ].
						count ]
					equals: [ :aCoderEditor | 2 ];
				id: GtSourceCoderEditorId ]
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> checkHighlighted: aParameterIndex includeKeyword: includeKeyword in: aScripter [
	| checkBorderAt focusedEditorIndex |
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Check highlighted source text';
				block: [ :anEditor | 
					| aText aPattern hasHighlight |
					aText := anEditor editor text.
					aPattern := (GtPharoParser parse: aText asString) pattern.
					hasHighlight := false.
					aText
						findAttributesSuchThat: [ :anAttribute | 
							anAttribute class = BlTextHighlightAttribute
								and: [ anAttribute paint = GtSmalltalkSourceCoder nodeHighlightColor ] ]
						indicesDo: [ :start :end :anAttribute | 
							| anArgument aFirstNode aHighlightRange |
							anArgument := aPattern arguments at: aParameterIndex.
							aFirstNode := includeKeyword
									ifTrue: [ aPattern selectorParts at: aParameterIndex ]
									ifFalse: [ anArgument ].
							aHighlightRange := aFirstNode startPosition to: anArgument stopPosition.
							self assert: (aHighlightRange includes: start).
							self assert: (aHighlightRange includes: end).
							hasHighlight := true ].
					self assert: (hasHighlight or: [ aParameterIndex isNil ]) ];
				id: GtSourceCoderEditorId ].

	includeKeyword ifFalse: [ ^ self ].
	checkBorderAt := [ :anEditorIndex :aLabel :anExpectedColorBlock | 
		aScripter
			checkStep: [ :aStep | 
				aStep
					label: aLabel , ' - ' , anEditorIndex printString;
					on: GtRenameEditor index: anEditorIndex;
					value: [ :anEditor | anEditor border paint color blocResolveColorForTheme: anEditor theme ]
						equals: [ :anEditor | 
							| aTheme |
							aTheme := anEditor theme.
							(anExpectedColorBlock cull: aTheme) blocResolveColorForTheme: aTheme ] ] ].

	aParameterIndex
		ifNotNil: [ checkBorderAt
				value: aParameterIndex
				value: 'Check highlighted rename editor border'
				value: [ BrGlamorousColors textHighlightColor ] ].	"The tab cycle in renameMethodPattern leaves the first editor focused."
	focusedEditorIndex := 1.
	focusedEditorIndex = aParameterIndex
		ifFalse: [ checkBorderAt
				value: focusedEditorIndex
				value: 'Check focused rename editor border'
				value: [ :aTheme | aTheme button pressedBorderColor ] ].

	((1 to: 3)
		reject: [ :anEditorIndex | anEditorIndex = focusedEditorIndex or: [ anEditorIndex = aParameterIndex ] ])
		do: [ :anEditorIndex | 
			checkBorderAt
				value: anEditorIndex
				value: 'Check unfocused rename editor border'
				value: [ BrGlamorousColors editorBorderColor ] ]
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> checkKeywordRenameEditor: aScripter [
	| selectorParts |
	aScripter
		checkStep: [ :s | 
			s
				label: 'Check rename editor attribute';
				do: [ :aCoderEditor | 
					| intervals ast found |
					intervals := OrderedCollection new.
					aCoderEditor text
						findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
						indicesDo: [ :aStart :anEnd | intervals add: (aStart to: anEnd) ].
					self assert: intervals notEmpty.
					ast := GtPharoParser parse: aCoderEditor text asString.
					found := false.
					ast
						allNodesOfType: GtPharoKeywordMessageNode
						do: [ :each | 
							each selectorParts first startPosition = intervals first first
								ifTrue: [ found := true.
									selectorParts := each selectorParts.
									each selectorParts
										with: intervals
										do: [ :part :interval | self assert: part sourceInterval equals: interval ] ] ].
					self assert: found ];
				id: GtSourceCoderEditorId ].

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check source editor has focus';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check method name editor source code';
				do: [ :aNameEditor | 
					self
						assert: (selectorParts
								anySatisfy: [ :e | e source beginsWith: aNameEditor text asString ]) ];
				onChildFromBlock: [ :element | 
					element
						allChildrenBreadthFirstDetect: [ :each | (each isKindOf: GtRenameEditor) and: [ each isFocused ] ]
						ifFound: [ :each | each ] ] ].

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check method name editor selected text';
				do: [ :aNameEditor | 
					self
						assert: aNameEditor editor selectedText asString
						equals: aNameEditor editor text asString ];
				onChildFromBlock: [ :element | 
					element
						allChildrenBreadthFirstDetect: [ :each | (each isKindOf: GtRenameEditor) and: [ each isFocused ] ]
						ifFound: [ :each | each ] ] ]
]

{ #category : #'examples - rename variable' }
GtPharoMethodCoderByScripterExamples >> checkRefactoringAttributesForRenamingInstVar [
	<gtExample>
	| scripter |
	[ environment printString ] value.
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: thisContext method method ].

	scripter click
		label: 'Click on the coder editor to give it focus';
		id: GtSourceCoderEditorId;
		play.

	scripter shortcut
		combination: BlKeyCombination arrowUp;
		id: GtSourceCoderEditorId;
		play.

	scripter do
		label: 'Position cursor';
		id: GtSourceCoderEditorId;
		block: [ :each | 
			each editor
				moveCursorTo: (thisContext method method sourceCode indexOfSubCollection: 'environment') + 1 ];
		play.

	scripter shortcut
		combination: BlKeyCombination primaryR;
		id: GtSourceCoderEditorId;
		// GtSourceCoderEditorInnerId;
		play.


	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: false.
	self checkFor: scripter saveButtonEnabled: false.

	(scripter type: 'env') play.

	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: true.
	self checkFor: scripter saveButtonEnabled: false.

	(scripter type: 'ironment') play.

	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: false.
	self checkFor: scripter saveButtonEnabled: false.

	(scripter type: '1') play.

	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: true.
	self checkFor: scripter saveButtonEnabled: false.

	^ scripter
]

{ #category : #'examples - remove parameter' }
GtPharoMethodCoderByScripterExamples >> checkRemoveParameterDisabled [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type-in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: ': arg
	^ arg' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the parameter node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 10 to: 11;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover remove parameter';
				onSpaceRoot;
				id: #'context-menu--remove-parameter' ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check remove parameter disabled';
				onSpaceRoot;
				id: #'context-menu--remove-parameter';
				value: [ :anElement | anElement isDisabled ] equals: true ].

	^ scripter
]

{ #category : #'examples - rename variable' }
GtPharoMethodCoderByScripterExamples >> checkRenamePragmasExecuted [
	<gtExample>
	| scripter |
	GtRenameInstanceVariableRefactoring
		compile: '___example <gtRename> self refactoringError: ''Rename pragma was executed'''
		classified: #examples.
	[ scripter := self checkRefactoringAttributesForRenamingInstVar.
	scripter
		keyPressStep: [ :s | 
			s
				label: 'Open preview';
				key: BlKeyboardKey return ].
	scripter
		checkStep: [ :s | 
			s
				onSpaceRoot;
				exists;
				// BrEditor;
				@ [ :each | each text asString = 'Rename pragma was executed' ] ] ]
		ensure: [ GtRenameInstanceVariableRefactoring removeSelector: #___example ].

	^ scripter
]

{ #category : #'examples - reference highlighter' }
GtPharoMethodCoderByScripterExamples >> classReferenceHasUnderlineAttribute [
	<gtExample>
	| filter aScripter |

	filter := GtSearchIntersectionFilter new
		 filter: (GtSearchFixedMethodsFilter new methods: { thisContext method })
		filter: OrderedCollection gtReferences.
	aScripter := self scripterForBlock: [ filter asCoder allCoders first ].

	aScripter checks: 'Check OrderedCollection highlighted' do: [ :aStep |
		self checkFor: aStep textAttributesAt: (thisContext method sourceCode indexOfSubCollection: 'OrderedCollection') anySatisfies: [ :aTextAttribute | aTextAttribute class = BlTextDecorationAttribute ].
		self checkFor: aStep numberfOfTextAttributes: 17 ofType: BlTextDecorationAttribute ].

	^ aScripter
]

{ #category : #'examples - referenced example' }
GtPharoMethodCoderByScripterExamples >> classSideExtractToComponent [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ (self coderOnMethod: self class class >> #dummyMethod:) asCoderViewModel ].
	aScripter requestFocus
		id: GtSourceCoderEditorId;
		play.
	aScripter
		keyPressStep: [ :s | 
			s
				label: 'Goto next line';
				key: BlKeyboardKey arrowDown ].
	aScripter keyDown
		key: BlKeyboardKey shiftLeft;
		play.
	aScripter
		keyPressStep: [ :s | 
			s
				label: 'Goto next line';
				key: BlKeyboardKey arrowDown ].
	aScripter keyUp
		key: BlKeyboardKey shiftLeft;
		play.
	aScripter keyDown
		key: BlKeyboardKey primaryLeft;
		play.
	aScripter
		keyPressStep: [ :s | 
			s
				label: 'Extract';
				key: BlKeyboardKey e ].
	aScripter keyUp
		key: BlKeyboardKey primaryLeft;
		play.
	aScripter
		clickStep: [ :s | 
			s
				id: GtSourceCoderEditorId;
				onChildFromBlock: [ :element | 
					element
						allChildrenBreadthFirstDetect: [ :each | each isKindOf: BrButton ]
						ifFound: [ :each | each ] ] ].
	aScripter
		clickStep: [ :s | 
			s
				onChildFromBlock: [ :element | 
					element parent
						allChildrenBreadthFirstDetect: [ :each | each isKindOf: BrSimpleList ]
						ifFound: [ :each | each children first children at: 2 ]
						ifNone: [ self error: 'Drop down not found' ] ] ].
	aScripter
		checkStep: [ :s | 
			s
				label: 'Should have two rename editors (receiver type & selector)';
				id: GtSourceCoderEditorId;
				value: [ :each | 
						| count |
						count := 0.
						each
							allChildrenDepthFirstDo: [ :child | (child isKindOf: GtRenameEditor) ifTrue: [ count := count + 1 ] ].
						count ]
					equals: 2 ].
	^ aScripter
]

{ #category : #'examples - browse references' }
GtPharoMethodCoderByScripterExamples >> classVariableBrowseReferencesClickMenu [
	<gtExample>
	| scripter aCoder aPosition anExpectedFilter |
	scripter := self classVariableBrowseReferencesOpenMenu.	"the menu item must spawn the same filter as the browse references shortcut"
	aCoder := scripter model.
	aPosition := (aCoder currentSourceString indexOfSubCollection: 'ClassVar isNil')
			+ 1.
	anExpectedFilter := aCoder
			detectReferencesFilterAt: aPosition
			ifFound: [ :aFilter :aNode | aFilter ]
			ifNone: [ nil ].
	self assert: anExpectedFilter notNil.
	self assert: anExpectedFilter class equals: GtSearchReferencesFilter.
	self
		assert: anExpectedFilter object
		equals: (aCoder behavior classVariableNamed: #ClassVar).

	scripter
		clickStep: [ :s | 
			s
				label: 'Click Browse references';
				onSpaceRoot;
				// #'menu--label';
				@ [ :each | each text asString beginsWith: 'Browse references' ] ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert a second pager pane was spawned';
				value: [ :aPager | aPager pages size ] equals: 2;
				onSelf ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert the second pane shows the class variable references filter';
				value: [ :aToolElement | aToolElement searchFilter ]
					equals: anExpectedFilter;
				onPagerPaneWithIndex: 2;
				// GtPhlowSearchFilterToolElement ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert the references include the method using the class variable';
				satisfies: [ :aToolElement | 
					aToolElement searchFilter contents
						anySatisfy: [ :aMethod | 
							aMethod methodClass = aCoder behavior
								and: [ aMethod selector = aCoder selector ] ] ];
				onPagerPaneWithIndex: 2;
				// GtPhlowSearchFilterToolElement ].

	^ scripter
]

{ #category : #'examples - browse references' }
GtPharoMethodCoderByScripterExamples >> classVariableBrowseReferencesOpenMenu [
	<gtExample>
	| scripter |
	scripter := self classVariableBrowseReferencesSetup.
	scripter
		doStep: [ :s | 
			s
				label: 'Move cursor inside the class variable';
				action: [ :aSourceEditor | 
					aSourceEditor navigator
						moveTo: (aSourceEditor text asString indexOfSubCollection: 'ClassVar isNil') + 1;
						apply ];
				id: GtSourceCoderEditorId ].
	scripter := self openContextMenu: scripter.

	scripter
		checkStep: [ :s | 
			s
				label: 'Check Browse references menu item exists';
				exists;
				onSpaceRoot;
				// #'menu--label';
				@ [ :each | each text asString beginsWith: 'Browse references' ] ].

	^ scripter
]

{ #category : #'examples - browse references' }
GtPharoMethodCoderByScripterExamples >> classVariableBrowseReferencesSetup [
	"Same as #createAccessorsForClassVariableSetup, but the coder is wrapped in a pager
	so that browsing references can spawn a new pane"

	<gtExample>
	| scripter |
	scripter := self
			scripterInPagerForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				aCoder behavior addClassVarNamed: 'ClassVar'.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method referencing a class variable';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ ClassVar isNil' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save the method';
				action: [ :aCoder | aCoder save ];
				onModel ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert one pager pane';
				satisfies: [ :aPager | aPager pages size = 1 ];
				onSelf ].

	^ scripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> cleanDummyOneObject [
	GtPharoDummyOneObject instA: nil.
	GtPharoDummyOneObject varA: nil
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> cleanUp [
	environment ifNotNil: [ :anEnvironment | anEnvironment removeFromSystem ]
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> clickFixItActionFor: aScripter id: aBlElementId [
	"An utility method to open and click on the fixIt action with id.
	I assume that the fixit menu already exists"

	<gtExample>
	aScripter
		clickStep: [ :s | 
			s
				onSpaceRoot;
				id: aBlElementId ]
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> clickFixItFor: aScripter [
	"An utility method to click on the fixIt button to open a context menu"

	"there is no context menu before clicking on the fixit button"

	<gtExample>
	aScripter
		checkStep: [ :s | 
			s
				onSpaceRoot;
				onBreadthFirstChildOfClass: GtCoderContextMenuContent;
				notExists ].

	aScripter
		clickStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtFixItButton ].	"now it appeared"
	aScripter
		checkStep: [ :s | 
			s
				onSpaceRoot;
				onBreadthFirstChildOfClass: GtCoderContextMenuContent;
				exists ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> clickReorderParameter: aScripter variables: variableNames [
	| text |
	aScripter
		checkStep: [ :s | 
			s
				label: 'Check selected text';
				elementSatisfies: [ :aSourceEditor | 
					text := aSourceEditor text asString.
					(('*: <1s> *: <2s>*' expandMacrosWithArguments: variableNames) match: text)
						or: [ ('*: <2s> *: <1s>*' expandMacrosWithArguments: variableNames) match: text ] ];
				id: GtSourceCoderEditorId ].
	aScripter
		clickStep: [ :s | 
			s
				label: 'Open context menu';
				id: #'reorder-parameter-button' ].

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check selected text';
				elementSatisfies: [ :aSourceEditor | 
					| string |
					string := aSourceEditor text asString.
					text ~= string
						and: [ (('*: <1s> *: <2s>*' expandMacrosWithArguments: variableNames) match: text)
								or: [ ('*: <2s> *: <1s>*' expandMacrosWithArguments: variableNames) match: text ] ] ];
				id: GtSourceCoderEditorId ].

	self checkHasTwoReorderAttributes: aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> coderCollapseProgrammatically [
	<gtExample>
	| aScripter |
	aScripter := self coderExpandedByDefault.

	aScripter
		doStep: [ :s | 
			s
				action: [ :aCoderViewModel | aCoderViewModel collapse ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert view model is not expanded';
				satisfies: [ :aCoderViewModel | aCoderViewModel expanded not ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert view model is not focused';
				satisfies: [ :aCoderViewModel | aCoderViewModel focused not ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert element is collapsed';
				satisfies: [ :anExpandableCoderElement | anExpandableCoderElement isCollapsed ];
				onSelf ].

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> coderElementWithSelfObject [
	<gtExample>
	| aScripter anObject |
	anObject := GtPharoDummyOneObject new.
	
	aScripter := self
			scripterForBlock: [ self methodCoderWithSelfCalls asCoderViewModel selfObject: anObject ].
	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert view model has self object';
				value: [ :aCoderViewModel | aCoderViewModel selfObject ] equals: anObject;
				onModel ].
	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert element has play and inspect button';
				exists;
				// GtPharoMethodPlayAndInspectActionId ].
	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert element has method two expander';
				exists;
				// GtSourceCoderEditorId;
				// (GtPharoMethodExpanderId indexed: 1) ].
	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert element has method one expander';
				exists;
				// GtSourceCoderEditorId;
				// (GtPharoMethodExpanderId indexed: 2) ].
	aScripter
		clickStep: [ :s | 
			s
				label: 'Click on method two expander';
				// GtSourceCoderEditorId;
				// (GtPharoMethodExpanderId indexed: 1) ].
	aScripter
		mouseMoveOverStep: [ :s | 
			s
				// GtSourceCoderEditorId;
				// GtSourceCoderExpandedContentElement].
	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert embeded method has play and inspect button';
				exists;
				// GtSourceCoderEditorId;
				// GtSourceCoderExpandedContentElement;
				// GtPharoMethodPlayAndInspectActionId ].
	aScripter
		clickStep: [ :s | 
			s
				label: 'Click embeded method play and inspect button';
				// GtSourceCoderEditorId;
				// GtSourceCoderExpandedContentElement;
				// GtPharoMethodPlayAndInspectActionId ].
	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> coderExpandClickingOnExpander [
	<gtExample>
	| aScripter |
	aScripter := self coderCollapseProgrammatically.
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the collapsed expander segments';
				id: GtSourceCoderExpanderToggleId;
				do: [ :aToggle | 
					| aMainBar aSecondBar |
					self assert: aToggle children size equals: 2.
					self
						assert: (aToggle children
								allSatisfy: [ :aBar | aBar isVisible and: [ aBar width = aToggle width ] ]).
					aMainBar := aToggle childNamed: #mainBar.
					aSecondBar := aToggle children second.
					self assert: aMainBar position equals: 0 @ 0.
					self assert: aSecondBar height equals: 2.
					self assert: aSecondBar position y - aMainBar height equals: 1.
					self
						assert: aSecondBar position y + aSecondBar height
						equals: aToggle height ] ].
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Click the gap between the segments';
				id: GtSourceCoderExpanderToggleId;
				block: [ :aToggle | 
					| aMainBar aSecondBar aGap |
					aMainBar := aToggle childNamed: #mainBar.
					aSecondBar := aToggle children second.
					aGap := aToggle bounds inSpace center x
							@ ((aMainBar bounds inSpace bottom + aSecondBar bounds inSpace top) / 2).
					BlSpace simulateMouseDownOn: aToggle at: aGap.
					BlSpace simulateMouseUpOn: aToggle at: aGap ] ].
	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :aCoderViewModel | aCoderViewModel expanded ];
				onModel ].
	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :aCoderViewModel | aCoderViewModel focused not ];
				onModel ].
	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :anExpandableCoderElement | anExpandableCoderElement isExpanded ];
				onSelf ].
	aScripter
		checkStep: [ :aStep | 
			aStep
				label: 'Check the solid expanded expander bar';
				id: GtSourceCoderExpanderToggleId;
				do: [ :aToggle | 
					| aMainBar |
					aMainBar := aToggle childNamed: #mainBar.
					self assert: aMainBar position equals: 0 @ 0.
					self assert: aMainBar size equals: aToggle size.
					self
						assert: (aToggle children select: [ :aBar | aBar isVisible ]) asArray
						equals: {aMainBar} ] ].
	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> coderExpandClickingOnHeader [
	<gtExample>
	| aScripter |
	aScripter := self coderCollapseProgrammatically.

	aScripter
		clickStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtSourceCoderCollapsedContentElement ].

	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :aCoderViewModel | aCoderViewModel expanded ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :aCoderViewModel | aCoderViewModel focused ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :anExpandableCoderElement | anExpandableCoderElement isExpanded ];
				onSelf ].

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> coderExpandProgrammatically [
	<gtExample>
	| aScripter |
	aScripter := self coderCollapseProgrammatically.

	aScripter
		doStep: [ :s | 
			s
				label: 'Expand view model';
				action: [ :aCoderViewModel | aCoderViewModel expand ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert view model is expanded';
				satisfies: [ :aCoderViewModel | aCoderViewModel expanded ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert view model is not focused';
				satisfies: [ :aCoderViewModel | aCoderViewModel focused not ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert element is expanded';
				satisfies: [ :anExpandableCoderElement | anExpandableCoderElement isExpanded ];
				onSelf ].

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> coderExpandedByDefault [
	<gtExample>
	| aScripter |
	aScripter := self scripterForBlock: [ self binaryMethodCoder asCoderViewModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert view model is expanded';
				satisfies: [ :aCoderViewModel | aCoderViewModel expanded ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert view model is not focused';
				satisfies: [ :aCoderViewModel | aCoderViewModel focused not ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert element is expanded';
				satisfies: [ :anExpandableCoderElement | anExpandableCoderElement isExpanded ];
				onSelf ].

	^ aScripter
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> coderOnMethod: aMethod [
	<gtExample>
	| aCoder |
	aCoder := self basicMethodCoder.
	aCoder forMethod: aMethod.
	self assert: aCoder selector equals: aMethod selector.
	self assert: aCoder behavior equals: aMethod methodClass.
	self assert: aCoder protocolName equals: aMethod protocolName.

	"a coder is not displayed and its source text is not initialized"
	self assert: aCoder sourceCode hasSourceText not.
	^ aCoder
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> coderOnMethod: aMethod in: aBehavior [
	<gtExample>
	| aCoder |
	aCoder := self basicMethodCoder.
	aCoder forMethod: aMethod in: aBehavior.
	self assert: aCoder selector equals: aMethod selector.
	self assert: aCoder behavior equals: aMethod methodClass.
	self assert: aCoder protocolName equals: aMethod protocolName.

	"a coder is not displayed and its source text is not initialized"
	self assert: aCoder sourceCode hasSourceText not.
	^ aCoder
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> collapseFromUI: aScripter method: aMethod [
	<gtExample>
	aScripter
		substep: 'Collapse and Check Coder'
		do: [ :aStep | 
			aStep
				clickStep: [ :s | 
					s
						label: 'Click on Expander';
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Coder UI is Expanded';
						satisfies: [ :aCoderElement | aCoderElement isExpanded not ] ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Coder Collapsed Label Text';
						value: [ :aLabelElement | aLabelElement text asString ]
							equals: [ aMethod selector asString ];
						id: GtSourceCoderCollapsedTextId ] ].

	^ aScripter
]

{ #category : #'examples - compiler errors' }
GtPharoMethodCoderByScripterExamples >> compileShadowedVariableError [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoder forMethod: thisContext method method.
				aCoder
					currentSourceText: 'method: temp
	^temp collect: [:temp | temp * 2]' asRopedText.
				aCoder ].


	aScripter
		clickStep: [ :s | 
			s
				label: 'Click on the coder editor to give it focus';
				id: GtSourceCoderEditorId ].

	aScripter shortcut
		combination: BlKeyCombination primaryS;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check shadowed error';
				exists;
				onSpaceRoot;
				// GtSourceCoderErrorContentElementId ].

	aScripter shortcut
		combination: BlKeyCombination escape;
		onSpaceRoot;
		// GtSourceCoderErrorContentElementId;
		play.

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check popup dismissed';
				notExists;
				onSpaceRoot;
				// GtSourceCoderErrorContentElementId ].

	^ aScripter
]

{ #category : #'examples - compiler errors' }
GtPharoMethodCoderByScripterExamples >> compileUndeclaredLocalError [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoder forMethod: thisContext method method.
				aCoder
					currentSourceText: 'method
	| temp |
	tmp := #().
	^temp' asRopedText.
				aCoder ].


	aScripter
		clickStep: [ :s | 
			s
				label: 'Click on the coder editor to give it focus';
				id: GtSourceCoderEditorId ].

	aScripter shortcut
		combination: BlKeyCombination primaryS;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check has add temp option';
				exists;
				onSpaceRoot;
				// (GtDefineTemporaryVariableFixItActionElementId indexed: 1) ].

	aScripter shortcut
		combination: BlKeyCombination escape;
		onSpaceRoot;
		// #'error-fix-it';
		play.

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check popup dismissed';
				notExists;
				onSpaceRoot;
				// (GtDefineTemporaryVariableFixItActionElementId indexed: 1) ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> compilerErrorFixItContinuesSave [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | coder |
				coder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := coder attributeNamed: #dummyEnvironment.
				coder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	a := #(1 2).
	b := a size.
	^ a sum + b' ];
				onModel ].

	scripter shortcut
		combination: BlKeyCombination primaryS;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	scripter
		checkStep: [ :s | 
			s
				exists;
				onSpaceRoot;
				// (GtDefineTemporaryVariableFixItActionElementId indexed: 1) ].

	scripter shortcut
		combination: BlKeyCombination enter;
		onSpaceRoot;
		// (GtDefineTemporaryVariableFixItActionElementId indexed: 1);
		play.

	scripter
		checkStep: [ :s | 
			s
				exists;
				onSpaceRoot;
				// (GtDefineTemporaryVariableFixItActionElementId indexed: 1) ].

	scripter shortcut
		combination: BlKeyCombination enter;
		onSpaceRoot;
		// (GtDefineTemporaryVariableFixItActionElementId indexed: 1);
		play.

	scripter
		checkStep: [ :s | 
			s
				notExists;
				onSpaceRoot;
				// (GtDefineTemporaryVariableFixItActionElementId indexed: 1) ].

	self
		assert: (RBParser
				parseMethod: (scripter model behavior sourceCodeAt: scripter model selector))
		equals: (RBParser
				parseMethod: scripter model selector , '|a b | a := #(1 2). b := a size. ^a sum + b').

	^ scripter
]

{ #category : #'examples - context menu' }
GtPharoMethodCoderByScripterExamples >> contextMenuCopy [
	<gtExample>
	| aScripter expectedCopiedString |

	aScripter := self scripterForBlock: [
		| aCoder |
		aCoder := GtPharoMethodCoderExamples new coderOnClassUnaryMethodThatCreatesPoint.
		environment := aCoder attributeNamed: #dummyEnvironment.
		aCoder ].
	
	expectedCopiedString := '	| aPoint |
	
	aPoint := 196@400'.
	self selectTextFor: aScripter from: 13 to: 45 andCheck: expectedCopiedString.
	
	Clipboard clipboardText: ''.
	self openAndClickOnContextMenuItemFor: aScripter id: GtTextualCoderCopyContextMenuItemId.
	self 
		assert: Clipboard clipboardText asString withInternalLineEndings
		equals: expectedCopiedString.
	
	^ aScripter
]

{ #category : #'examples - context menu' }
GtPharoMethodCoderByScripterExamples >> contextMenuCut [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new
						coderOnClassUnaryMethodThatCreatesPoint.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].
	self
		selectTextFor: aScripter
		from: 38
		to: 45
		andCheck: '196@400'.

	Clipboard clipboardText: ''.
	self
		openAndClickOnContextMenuItemFor: aScripter
		id: GtTextualCoderCutContextMenuItemId.
	self assert: Clipboard clipboardText asString equals: '196@400'.

	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :aCoder | (aCoder currentSourceString includesSubstring: '196@400') not ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - context menu' }
GtPharoMethodCoderByScripterExamples >> contextMenuPaste [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new
						coderOnClassUnaryMethodThatCreatesPoint.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	self
		selectTextFor: aScripter
		from: 38
		to: 45
		andCheck: '196@400'.

	Clipboard clipboardText: '400@196'.
	self
		openAndClickOnContextMenuItemFor: aScripter
		id: GtTextualCoderPasteContextMenuItemId.
	self assert: Clipboard clipboardText asString equals: '400@196'.

	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :aCoder | (aCoder currentSourceString includesSubstring: '196@400') not ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				satisfies: [ :aCoder | aCoder currentSourceString includesSubstring: '400@196' ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - cascades' }
GtPharoMethodCoderByScripterExamples >> convertCascadeToStatements [
	<gtExample>
	| scripter |
	scripter := self convertToCascadeStatement.
	scripter
		doStep: [ :s | 
			s
				label: 'Position the cursor';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOf: $O.
					aSourceEditor selecter
						from: index to: (aSourceEditor text asString lastIndexOf: $.) - 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover menu item';
				onSpaceRoot;
				id: #'context-menu--cascades-to-statements' ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Click menu item';
				onSpaceRoot;
				id: #'context-menu--cascades-to-statements' ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | RBParser parseMethod: aCoder currentSourceString ]
					equals: [ :aCoder | 
						RBParser
							parseMethod: 'method1
								| oc | 
								oc := OrderedCollection new. oc add: 1. oc add: 2.
								^oc' ];
				onModel ].
	^ scripter
]

{ #category : #'examples - cascades' }
GtPharoMethodCoderByScripterExamples >> convertToCascadeStatement [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].
	scripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	| oc |
	oc := OrderedCollection new.
	oc add: 1.
	oc add: 2.
	^oc' ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Position the cursor';
				action: [ :aSourceEditor | 
					| index |
					index := (aSourceEditor text asString lastIndexOf: $|) + 2.
					aSourceEditor selecter
						from: index to: (aSourceEditor text asString lastIndexOf: $.);
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover menu item';
				onSpaceRoot;
				id: #'context-menu--statements-to-cascade' ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Click menu item';
				onSpaceRoot;
				id: #'context-menu--statements-to-cascade' ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | RBParser parseMethod: aCoder currentSourceString ]
					equals: [ :aCoder | 
						RBParser
							parseMethod: 'method1
								| oc | 
								oc := OrderedCollection new add: 1; add: 2; yourself.
								^oc' ];
				onModel ].
	^ scripter
]

{ #category : #'examples - create accessors' }
GtPharoMethodCoderByScripterExamples >> createAccessorsForClassVariableExecute [
	<gtExample>
	| scripter class |
	scripter := self createAccessorsForClassVariableStartRefactoring.
	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check source updated';
				// GtSourceCoderEditorId;
				do: [ :each | 
					self
						assert: (RBParser parseMethod: each text asString)
						equals: (RBParser parseMethod: 'method1 ^ ClassVar isNil') ] ].
	self assert: (class class includesSelector: #classVar).
	self assert: (class class includesSelector: #classVar:).
	^ scripter
]

{ #category : #'examples - create accessors' }
GtPharoMethodCoderByScripterExamples >> createAccessorsForClassVariableOpenMenu [
	<gtExample>
	| scripter |
	scripter := self createAccessorsForClassVariableSetup.
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the assignment node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 13 to: 14;
						select ];
				id: GtSourceCoderEditorId ].
	scripter := self openContextMenu: scripter.

	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover menu item';
				onSpaceRoot;
				id: #'context-menu--create-accessors' ].

	^ scripter
]

{ #category : #'examples - create accessors' }
GtPharoMethodCoderByScripterExamples >> createAccessorsForClassVariableSetup [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				aCoder behavior addClassVarNamed: 'ClassVar'.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ ClassVar isNil' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ scripter
]

{ #category : #'examples - create accessors' }
GtPharoMethodCoderByScripterExamples >> createAccessorsForClassVariableStartRefactoring [
	<gtExample>
	| scripter |
	scripter := self createAccessorsForClassVariableOpenMenu.


	scripter
		clickStep: [ :s | 
			s
				label: 'Click menu item';
				onSpaceRoot;
				id: #'context-menu--create-accessors' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: ' isNil'.
						index - 1 to: index - 1 ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].

	^ scripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> createdClassThatDoesntExist [
	^ 'ClassThatDoesNotExist6561'
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> createdMethodThatIsNotImplemented [
	^ 'messageThatIsNotImplmented6561'
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> doNotAbstractClassVariablesInSuperclassLoop [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: Behavior >> #ensureProperties ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the assignment node';
				action: [ :editor | 
					| index |
					index := editor text asString indexOfSubCollection: 'ClassProperties'.
					editor selecter
						from: index to: index + 1;
						select ];
				id: GtSourceCoderEditorId ].
	scripter := self openContextMenu: scripter.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click menu item';
				onSpaceRoot;
				id: #'context-menu--abstract-variable' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].

	scripter refactorings assertErrorMessagesAreVisible.

	^ scripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> dummyOneObject [
	^ GtPharoDummyOneObject new instA: 12
]

{ #category : #'examples - complete method name' }
GtPharoMethodCoderByScripterExamples >> emptyBodyMethod [
	<gtExample>
	^ GtPharoMethodCoderExamples >> #emptyBody
]

{ #category : #'examples - complete method name' }
GtPharoMethodCoderByScripterExamples >> emptyBodyMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := self emptyBodyMethod.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - complete method name' }
GtPharoMethodCoderByScripterExamples >> emptyBodyMethodCoderUI [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ self emptyBodyMethodCoder asCoderViewModel ].

	^ aScripter
]

{ #category : #'examples - complete method name' }
GtPharoMethodCoderByScripterExamples >> emptyBodyMethodCoderUI_ModifySourceCode [
	"Check https://github.com/feenkcom/gtoolkit/issues/2289"

	<gtExample>
	| aScripter |
	aScripter := self emptyBodyMethodCoderUI.

	aScripter
		substeps: 'Open method completer'
		do: [ :aStep | 
			aStep
				doStep: [ :s | 
					s
						label: 'Append class name and a selector part';
						action: [ :anEditor | 
							anEditor inserter
								atEnd;
								string: ' ' , GtPharoMethodCoderExamples name , ' new '
										, ((GtPharoMethodCoderExamples >> #many:many:many:many:many:many:arguments:)
												selector first: 4);
								insert.

							anEditor editor moveCursorTo: anEditor text size.

							self assert: anEditor editor hasCursors ];
						id: GtSourceCoderEditorId ].

			aStep shortcut
				label: 'Trigger completer pop-up';
				combination: BlKeyCombination builder control space build;
				id: GtSourceCoderEditorId;
				id: GtSourceCoderEditorInnerId;
				play.

			aStep wait
				forEnqueuedSpaceTaskTimeout: 0.5 seconds;
				play.
			aStep wait
				forEmptySpaceTaskQueueTimeout: 5 seconds;
				play ].

	^ aScripter
]

{ #category : #'examples - complete method name' }
GtPharoMethodCoderByScripterExamples >> emptyBodyMethodCoderUI_SelectMethodNameFromCompleterPopUp [
	<gtExample>
	| aScripter |
	aScripter := self emptyBodyMethodCoderUI_ModifySourceCode.

	aScripter
		substeps: 'Select and insert method'
		do: [ :aStep | 
			aStep
				doStep: [ :s | 
					s
						label: 'Select method with many arguments';
						block: [ :element | 
							| items item i text |
							i := 1.
							text := (GtPharoMethodCoderExamples
									>> #many:many:many:many:many:many:arguments:) selector asString.
							items := element items.
							[ item isNil and: [ i <= items size ] ]
								whileTrue: [ (items at: i) label = text
										ifTrue: [ item := items at: i ]
										ifFalse: [ i := i + 1 ] ].
							self
								assert: item notNil
								description: [ 'Cannot find completer selector: {1}' format: {text} ].
							element selectOne: i ];
						onSpaceRoot;
						id: #'completion-list' ].

			aStep shortcut
				label: 'Complete with TAB key';
				combination: BlKeyCombination tab;
				id: GtSourceCoderEditorId;
				id: GtSourceCoderEditorInnerId;
				play ].

	^ aScripter
]

{ #category : #'examples - complete method name' }
GtPharoMethodCoderByScripterExamples >> emptyBodyMethodCoderUI_TypeAllArguments [
	<gtExample>
	| aScripter |
	aScripter := self emptyBodyMethodCoderUI_SelectMethodNameFromCompleterPopUp.

	aScripter
		substeps: 'Insert argument values'
		do: [ :aStep | 
			| aNumArgs |
			aNumArgs := (GtPharoMethodCoderExamples
					>> #many:many:many:many:many:many:arguments:) numArgs.



			(1 to: aNumArgs)
				do: [ :anIndex | 
					aStep
						typeStep: [ :s | 
							s
								text: '''arg' , anIndex asString , '''';
								id: GtSourceCoderEditorId;
								// GtSourceCoderEditorInnerId ] ]
				separatedBy: [ aStep shortcut
						label: 'Complete with TAB key';
						combination: BlKeyCombination tab;
						id: GtSourceCoderEditorId;
						id: GtSourceCoderEditorInnerId;
						play ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert method source code content';
						value: [ :anEditor | anEditor text characters ]
							equals: self finalCompleterSourceCode;
						id: GtSourceCoderEditorId ] ].

	^ aScripter
]

{ #category : #'examples - big method' }
GtPharoMethodCoderByScripterExamples >> exampleBigMethod [
	<gtExample>
	| method coder scripter |

	method := GtBigMethodTestClass >> #reduceTable.
	self assert: method isBigMethod
		description: 'Test method is no longer big'.
	coder := self coderOnMethod: method.
	scripter := self scripterForBlock: [ coder asCoderViewModel ].
	coder sourceCode.
	^ scripter
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethod [
	<gtExample>

	^ GtPharoMethodCoderExamples >> #sumMethod
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := self exampleMethod.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethodCoderUI [
	<gtExample>
	| aScripter |
	
	aScripter := self scripterForBlock: [ self exampleMethodCoder asCoderViewModel ].
	
	^ aScripter
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethodCoderUI_CollapsedFromUI [
	<gtExample>
	| aScripter |
	aScripter := self exampleMethodCoderUI.
	self collapseFromUI: aScripter method: self exampleMethod.

	^ aScripter
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethodCoderUI_ExpandedFromUI [
	<gtExample>
	| aScripter |
	aScripter := self exampleMethodCoderUI_CollapsedFromUI.
	self expandFromUI: aScripter method: self exampleMethod.

	^ aScripter
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethodCoderUI_ExpandedFromUI_CheckActionButtons [
	<gtExample>
	| aScripter |
	aScripter := self exampleMethodCoderUI_ExpandedFromUI.

	self
		checkFor: aScripter
		expectedMainActions: self basicExpectedMainActions
		expectedContextActions: self exampleMethodContextActions
		unexpectedMainActions: #()
		unexpectedContextActions: #().

	self checkFor: aScripter existenceOfContextActionNamed: 'Evaluate example'.
	self
		checkFor: aScripter
		existenceOfContextActionNamed: 'Evaluate and inspect example result'.

	^ aScripter
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethodCoderUI_ExpandedFromUI_PlayAndInspect [
	<gtExample>
	| aScripter |
	aScripter := self exampleMethodCoderUI_ExpandedFromUI_CheckActionButtons.

	aScripter mouseMoveOver
		// GtSourceCoderEditorId;
		play.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click evaluate and inspect';
				id: GtMethodCoderPlayAndInspectExampleActionId ].

	^ aScripter
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethodCoderUI_ExpandedFromUI_RemovePragma [
	<gtExample>
	| aScripter |
	aScripter := self exampleMethodCoderUI_ExpandedFromUI.

	aScripter
		substeps: 'Remove Pragma'
		do: [ :aStep | 
			aStep
				doStep: [ :s | 
					s
						label: 'Delete e character from <gtExample>
	<noTest>';
						action: [ :anEditor | 
							anEditor deleter
								from: 20 to: 21;
								delete ];
						id: GtSourceCoderEditorId ].

			self
				checkFor: aStep
				expectedMainActions: self modifiedCodeExpectedMainActions
				expectedContextActions: #()
				unexpectedMainActions: #()
				unexpectedContextActions: self exampleMethodContextActions.

			self checkFor: aStep absenceOfContextActionNamed: 'Play Example' ].

	^ aScripter
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> exampleMethodCoderUI_PlayExampleKeepsPromiseAlive [
	"Playing an example in a method coder runs it without the clean up of managed example runs (GtExample>>#runUnmanaged):
	a promise it started is still pending after the play, so the user can keep working with the returned object"

	<gtExample>
	| aScripter aMethod |
	aMethod := self class >> #examplePendingPromise.
	aScripter := self
			scripterForBlock: [ (self coderOnMethod: aMethod) asCoderViewModel ].
	self collapseFromUI: aScripter method: aMethod.
	self expandFromUI: aScripter method: aMethod.

	aScripter mouseMoveOver
		// GtSourceCoderEditorId;
		play.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click evaluate example';
				id: GtMethodCoderPlayExampleActionId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert the promise of the example is still pending';
				satisfies: [ :aCoderViewModel | 
					aCoderViewModel coderModel exampleResult isSuccess
						and: [ (aCoderViewModel coderModel exampleResult returnValue at: #promise) isSettled
								not ] ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Release the promise';
				block: [ :aCoderViewModel | (aCoderViewModel coderModel exampleResult returnValue at: #release) signal ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert the promise is fulfilled';
				satisfies: [ :aCoderViewModel | 
					| aPromise aSemaphore |
					aPromise := aCoderViewModel coderModel exampleResult returnValue
							at: #promise.
					aSemaphore := Semaphore new.
					aPromise
						then: [ :aValue | aSemaphore signal ]
						otherwise: [ :anError | aSemaphore signal ].
					(aSemaphore waitTimeoutSeconds: 30) not and: [ aPromise isFulfilled ] ];
				onModel ].

	^ aScripter
]

{ #category : #accessing }
GtPharoMethodCoderByScripterExamples >> exampleMethodContextActions [
	^ {GtMethodCoderPlayExampleActionId.
		GtMethodCoderPlayAndInspectExampleActionId.
		GtMethodCoderDebugExampleActionId.
		GtMethodCoderExtractPlaygroundActionId}
]

{ #category : #'examples - example method' }
GtPharoMethodCoderByScripterExamples >> examplePendingPromise [
	"This example is a noTest as it is only played from #exampleMethodCoderUI_PlayExampleKeepsPromiseAlive.
	It answers a promise that stays pending until its release semaphore is signalled"

	<gtExample>
	<noTest>
	| aReleaseSemaphore |
	aReleaseSemaphore := Semaphore new.
	^ Dictionary new
		at: #promise
			put: [ aReleaseSemaphore wait.
				42 ] asAsyncPromise;
		at: #release put: aReleaseSemaphore;
		yourself
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> expandFromUI: aScripter method: aMethod [
	<gtExample>
	aScripter
		substep: 'Expand and Check Coder'
		do: [ :aStep | 
			aStep
				clickStep: [ :s | 
					s
						label: 'Click on Expander';
						onChildAt: 1 ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Coder UI is Expanded';
						satisfies: [ :aCoderElement | aCoderElement isExpanded ] ].

			aStep
				assertStep: [ :s | 
					s
						label: 'Assert Coder Editor Text';
						value: [ :anEditorElement | anEditorElement editor text asString ]
							equals: [ aMethod sourceCode ];
						id: GtSourceCoderEditorId ] ].

	^ aScripter
]

{ #category : #'examples - extract literal' }
GtPharoMethodCoderByScripterExamples >> extractLiteralToClassVariable [
	<gtExample>
	| scripter coder |
	scripter := self
			scripterForBlock: [ coder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := coder attributeNamed: #dummyEnvironment.
				coder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method';
				action: [ :each | 
					each
						appendString: '
	^ #(1)' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save changed method';
				action: [ :each | each save ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOfSubCollection: '#('.
					aSourceEditor selecter
						from: index to: index + 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Start refactoring';
				onSpaceRoot;
				// #'context-menu--extract-literal-to-class-variable' ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: '_'.
						index to: index ];
				id: GtSourceCoderEditorId ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Variable class has focus';
				hasFocus;
				// #classEditor ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert getter editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].
	(scripter type: 'myClassVar') play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check save button exists';
				exists;
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Perform refactoring';
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				notExists;
				// GtRenameEditor ].
	self
		assert: (RBParser parseMethod: coder currentSourceString)
		equals: (RBParser parseMethod: coder selector , ' ^ self class myClassVar').
	self assert: (coder behavior classVarNames includes: #MyClassVar).
	self
		assert: (coder behavior class >> #myClassVar) ast
		equals: (RBParser parseMethod: 'myClassVar ^ MyClassVar ifNil: [MyClassVar := #(1)]').
	self
		assert: ((coder behavior class >> #myClassVar:) ast
				equalTo: (RBParser parseMethod: 'myClassVar: anObject MyClassVar := anObject')
				exceptForVariables: #()).
	^ scripter
]

{ #category : #'examples - extract literal' }
GtPharoMethodCoderByScripterExamples >> extractLiteralToClassVariableInAnotherClass [
	<gtExample>
	| scripter coder extractToClass |
	scripter := self
			scripterForBlock: [ coder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := coder attributeNamed: #dummyEnvironment.
				coder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :each | 
					each
						appendString: '
	^ #(1)' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :each | each save ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOfSubCollection: '#('.
					aSourceEditor selecter
						from: index to: index + 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Start refactoring';
				onSpaceRoot;
				// #'context-menu--extract-literal-to-class-variable' ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: '_'.
						index to: index ];
				id: GtSourceCoderEditorId ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Variable class has focus';
				hasFocus;
				// #classEditor ].
	extractToClass := environment dummyPackages last dummyClasses last realClass.
	(scripter type: extractToClass name) play.
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert variable name editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].
	(scripter type: 'myClassVar') play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check save button exists';
				exists;
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Perform refactoring';
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				notExists;
				// GtRenameEditor ].
	self
		assert: (RBParser parseMethod: coder currentSourceString)
		equals: (RBParser
				parseMethod: coder selector , ' ^ ' , extractToClass name , ' myClassVar').
	self assert: (extractToClass classVarNames includes: #MyClassVar).
	self
		assert: (extractToClass class >> #myClassVar) ast
		equals: (RBParser parseMethod: 'myClassVar ^ MyClassVar ifNil: [MyClassVar := #(1)]').
	self
		assert: ((extractToClass class >> #myClassVar:) ast
				equalTo: (RBParser parseMethod: 'myClassVar: anObject MyClassVar := anObject')
				exceptForVariables: #()).
	^ scripter
]

{ #category : #'examples - extract literal' }
GtPharoMethodCoderByScripterExamples >> extractLiteralToClassVariableOnClassSide [
	<gtExample>
	| scripter coder |
	scripter := self
			scripterForBlock: [ coder := GtPharoMethodCoderExamples new forUnaryClassMethod.
				environment := coder attributeNamed: #dummyEnvironment.
				coder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :each | 
					each
						appendString: '
	^ #(1)' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :each | each save ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOfSubCollection: '#('.
					aSourceEditor selecter
						from: index to: index + 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Start refactoring';
				onSpaceRoot;
				// #'context-menu--extract-literal-to-class-variable' ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: '_'.
						index to: index ];
				id: GtSourceCoderEditorId ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	scripter
		checkStep: [ :s | 
			s
				label: 'Variable class has focus';
				hasFocus;
				// #classEditor ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert getter editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].
	(scripter type: 'myClassVar') play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check save button exists';
				exists;
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Perform refactoring';
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				notExists;
				// GtRenameEditor ].
	self
		assert: (RBParser parseMethod: coder currentSourceString)
		equals: (RBParser parseMethod: coder selector , ' ^ self myClassVar').
	self assert: (coder behavior classVarNames includes: #MyClassVar).
	self
		assert: (coder behavior >> #myClassVar) ast
		equals: (RBParser parseMethod: 'myClassVar ^ MyClassVar ifNil: [MyClassVar := #(1)]').
	self
		assert: ((coder behavior >> #myClassVar:) ast
				equalTo: (RBParser parseMethod: 'myClassVar: anObject MyClassVar := anObject')
				exceptForVariables: #()).
	^ scripter
]

{ #category : #'examples - extract method object' }
GtPharoMethodCoderByScripterExamples >> extractMethodObjectUpdatesSource [
	<gtExample>
	| scripter newName changes change |
	newName := #MethodObjectUpdatesSource.
	self assert: (Smalltalk globals includesKey: newName) not.
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	scripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ BlElement new background: Color red' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select code';
				action: [ :editor | 
					editor selecter
						from: (editor text asString indexOf: $^) + 1 to: editor text size;
						select ];
				id: GtSourceCoderEditorId ].

	self openContextMenu: scripter.

	scripter
		clickStep: [ :s | 
			s
				label: 'Start extract method object';
				onSpaceRoot;
				// #'menu--label';
				@ [ :each | each text asString = 'Extract method object' ] ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Has rename editors';
				exists;
				// GtRenameEditor ].
	scripter
		keyPressStep: [ :s | 
			s
				label: 'Switch to class label';
				key: BlKeyboardKey tab ].

	(scripter type: newName) play.
	scripter
		keyPressStep: [ :s | 
			s
				label: 'Switch to class label';
				key: BlKeyboardKey tab ].

	(scripter type: 'create') play.
	scripter
		keyPressStep: [ :s | 
			s
				label: 'Perform rename';
				key: BlKeyboardKey return ].

	(Delay forMilliseconds: 100) wait.
	scripter pulse.
"	scripter
		clickStep: [ :s | 
			s
				label: 'Expand preview';
				onSpaceRoot;
				// GtChangesElement;
				// #triangle ]."
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// GtChangesElement;
				block: [ :each | changes := each changes ] ].
	change := changes gtAllChanges
			detect: [ :each | (each isKindOf: RBAddMethodChange) and: [ each changeClassName = newName ] ]
			ifNone: [ self error: 'change not found' ].

	self
		assert: change parseTree
		equals: (RBParser parseMethod: 'create ^ BlElement new background: Color red').

	[ scripter
		clickStep: [ :s | 
			s
				label: 'Check save button exists';
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].

	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	self
		assert: ((Smalltalk at: newName) parseTreeForSelector: #create)
		equals: (RBParser parseMethod: 'create ^ BlElement new background: Color red') ]
		ensure: [ Smalltalk at: newName ifPresent: [ :cls | cls removeFromSystem ] ].
	^ scripter
]

{ #category : #'examples - extract method object' }
GtPharoMethodCoderByScripterExamples >> extractMethodObjectWhenHasNewClass [
	<gtExample>
	| scripter hasNewClass ast method |
	method := thisContext method method.
	ast := method ast.
	hasNewClass := Smalltalk includesKey: #NewClass.
	scripter := self scripterForBlock: [ GtPharoMethodCoder forMethod: method ].
	[ hasNewClass ifFalse: [ Smalltalk at: #NewClass put: 1 ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select all code to extract';
				action: [ :editor | 
					editor selecter
						from: ast body statements first start - 1 to: ast stop;
						select ];
				id: GtSourceCoderEditorId ].


	self openContextMenu: scripter.

	scripter
		clickStep: [ :s | 
			s
				label: 'Start extract method object';
				onSpaceRoot;
				// #'menu--label';
				@ [ :each | each text asString = 'Extract method object' ] ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Has rename editors';
				exists;
				// GtRenameEditor ].
	self checkFor: scripter refactoringPreviewButtonExists: true ]
		ensure: [ hasNewClass ifFalse: [ Smalltalk globals removeKey: #NewClass ifAbsent: [  ] ] ].
	^ scripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> extractToComponent [
	<gtExample>
	| scripter source count found stillFocused changes change |
	source := self class sourceCodeAt: #sampleMethod.
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: self class >> #sampleMethod ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method to extract';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: (source indexOf: $.) + 1 to: source size;
						select ];
				id: GtSourceCoderEditorId ].

	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click extract method';
				onSpaceRoot;
				id: GtMethodCoderExtractMethodContextMenuItemId ].

	scripter
		checkStep: [ :s | 
			s
				label: 'Selector has focus';
				hasFocus;
				// GtRenameEditor ].

	scripter keyDown
		key: BlKeyboardKey shiftLeft;
		play.
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter keyUp
		key: BlKeyboardKey shiftLeft;
		play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Receiver has focus';
				hasFocus;
				// #receiverDropDown ].

	(scripter keyPress: BlKeyboardKey return) play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Selector has focus';
				hasFocus;
				// GtRenameEditor ].

	scripter keyDown
		key: BlKeyboardKey shiftLeft;
		play.
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter keyUp
		key: BlKeyboardKey shiftLeft;
		play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Receiver has focus';
				hasFocus;
				// #receiverDropDown ].

	(scripter keyPress: BlKeyboardKey arrowDown) play.

	count := 0.
	found := false.

	[ found or: [ count > 20 ] ]
		whileFalse: [ scripter
				doStep: [ :s | 
					s
						onSpaceRoot;
						// #receiverList;
						block: [ :list | found := list selectedItems first = 'oc' ] ].
			found ifFalse: [ (scripter keyPress: BlKeyboardKey arrowDown) play ].
			count := count + 1 ].

	(scripter keyPress: BlKeyboardKey return) play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Class type has focus';
				hasFocus;
				// #editableLabel ].

	(scripter type: 'OrderedCollection') play.

	(scripter keyPress: BlKeyboardKey return) play.

	scripter
		doStep: [ :s | 
			s
				block: [ :editor | stillFocused := editor hasFocus ];
				// #editableLabel ].

	stillFocused ifTrue: [ (scripter keyPress: BlKeyboardKey return) play ].

	(scripter type: 'someNewMethodName') play.

	(scripter keyPress: BlKeyboardKey return) play.
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	"scripter
		clickStep: [ :s | 
			s
				label: 'Expand preview';
				onSpaceRoot;
				// GtChangesElement;
				// #triangle ]."
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// GtChangesElement;
				block: [ :each | changes := each changes ] ].
	change := changes gtAllChanges
			detect: [ :each | 
				(each isKindOf: RBAddMethodChange)
					and: [ each changeClassName = #OrderedCollection ] ].
	self
		assert: (RBParser parseMethod: change source) formattedCode
		equals: (RBParser
				parseMethod: 'someNewMethodName: aGtPharoMethodCoderByScripterExamples self add: aGtPharoMethodCoderByScripterExamples. self add: Object. ^self')
				formattedCode.

	^ scripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> extractToComponentWithClassReceiver [
	"Extract code that reads a class and choose the class as the receiver: the receiver is the class, there is no receiver type to edit"

	<gtExample>
	| scripter source count found |
	source := self class sourceCodeAt: #sampleMethod.
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: self class >> #sampleMethod ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method to extract';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: (source indexOf: $.) + 1 to: source size;
						select ];
				id: GtSourceCoderEditorId ].

	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click extract method';
				onSpaceRoot;
				id: GtMethodCoderExtractMethodContextMenuItemId ].

	scripter
		checkStep: [ :s | 
			s
				label: 'Selector has focus';
				hasFocus;
				// GtRenameEditor ].

	scripter keyDown
		key: BlKeyboardKey shiftLeft;
		play.
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter keyUp
		key: BlKeyboardKey shiftLeft;
		play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Receiver has focus';
				hasFocus;
				// #receiverDropDown ].

	(scripter keyPress: BlKeyboardKey arrowDown) play.

	count := 0.
	found := false.
	[ found or: [ count > 20 ] ]
		whileFalse: [ scripter
				doStep: [ :s | 
					s
						onSpaceRoot;
						// #receiverList;
						block: [ :list | found := list selectedItems first sameContentAs: 'Object' ] ].
			found ifFalse: [ (scripter keyPress: BlKeyboardKey arrowDown) play ].
			count := count + 1 ].
	self assert: found.

	(scripter keyPress: BlKeyboardKey return) play.

	scripter
		assertStep: [ :s | 
			s
				label: 'No receiver type to edit';
				value: [ :anElement | (anElement query // #editableLabel) all size ] equals: 0 ].

	^ scripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> extractToExisting [
	<gtExample>
	| scripter source |
	source := self class sourceCodeAt: #sampleMethod2.
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: self class >> #sampleMethod2 ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method to extract';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: (source indexOf: $[) to: (source indexOf: $]) - 1;
						select ];
				id: GtSourceCoderEditorId ].

	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click extract method';
				onSpaceRoot;
				id: GtMethodCoderExtractMethodContextMenuItemId ].

	scripter
		checkStep: [ :s | 
			s
				label: 'Check selected text';
				elementSatisfies: [ :aSourceEditor | 
					| string |
					string := aSourceEditor text asString.
					(RBParser parseMethod: string)
						= (RBParser parseMethod: 'sampleMethod2 ^ [self sampleMethod] value') ];
				id: GtSourceCoderEditorId ].

	^ scripter
]

{ #category : #'examples - extract method object' }
GtPharoMethodCoderByScripterExamples >> extractWrappedMethodObjectArgumentsInSameOrder [
	<gtExample>
	| scripter method ast changes methodChanges constructorChange setChange constructorArgs setArgs |
	method := self class class >> #writeOn:with:.
	ast := method ast.
	scripter := self scripterForBlock: [ GtPharoMethodCoder forMethod: method ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select all code to extract';
				action: [ :editor | 
					editor selecter
						from: ast body statements first start - 1 to: ast stop;
						select ];
				id: GtSourceCoderEditorId ].
	scripter
		doStep: [ :s | 
			s
				label: 'Start extract wrapped method object';
				action: [ :each | 
					(GtExtractToWrappedMethodObjectRefactoringController new
						sourceCoderViewModel: each textualCoderViewModel;
						documentId: each textualCoderViewModel documentId;
						infect: 'wrappedMethodSelectorFor: methodName in: aRefactoring ^#write:';
						infect: 'methodObjectSelectorFor: methodName in: ref ^#doWrite:' yourself)
						executeIn: each ];
				// GtSourceCoderExpandedContentElement ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Has rename editors';
				exists;
				// GtRenameEditor ].
	self checkFor: scripter refactoringPreviewButtonExists: true.
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 1 ].
	scripter
		typeStep: [ :s | 
			s
				label: 'Enter new class name';
				text: 'MyNewClass' ].
	scripter keyPressStep: [ :s | s key: BlKeyboardKey return ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 2 ].
	scripter
		typeStep: [ :s | 
			s
				label: 'Enter new selector name';
				text: 'foo' ].
	scripter keyPressStep: [ :s | s key: BlKeyboardKey return ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 3 ].
	scripter
		typeStep: [ :s | 
			s
				label: 'Enter new selector name';
				text: 'bar' ].
	scripter keyPressStep: [ :s | s key: BlKeyboardKey return ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check save button exists';
				exists;
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	self clickReorderParameter: scripter variables: #('anObject' 'self').
	scripter
		substep: 'Click preview'
		do: [ :aStep | 
			aStep
				clickStep: [ :s | 
					s
						label: 'Click preview button';
						// #previewCheckButton ] ].
	"scripter
		clickStep: [ :s | 
			s
				label: 'Expand the refactoring preview dropdown';
				onSpaceRoot;
				onDropdown: true;
				// GtChangesElement;
				// BrInlineExpanderElement ]."
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// GtChangesElement;
				block: [ :each | changes := each changes ] ].
	methodChanges := changes gtAllChanges
			select: [ :each | each isKindOf: RBAddMethodChange ].
	methodChanges
		do: [ :each | 
			each selector = #foo:bar: ifTrue: [ constructorChange := each ].
			each selector = #setFoo:bar: ifTrue: [ setChange := each ] ].
	constructorArgs := (RBParser parseMethod: constructorChange source) arguments
			collect: #name.
	setArgs := (RBParser parseMethod: setChange source) arguments collect: #name.
	self
		assert: (setArgs collect: [ :e | (e first = $_ ifTrue: [ e allButFirst ] ifFalse: [ e ]) asSymbol ])
		equals: constructorArgs.
	scripter
		clickStep: [ :s | 
			s
				label: 'Expanding setFoo:bar: change';
				onSpaceRoot;
				// GtUserActivatableChangeWithExpanderElement;
				@ [ :each | each activatableChange change = setChange ];
				// GtSourceCoderExpanderToggleId ].
	^ scripter
]

{ #category : #'examples - extract method object' }
GtPharoMethodCoderByScripterExamples >> extractWrappedMethodObjectWhenHasNewClass [
	<gtExample>
	| scripter hasNewClass ast method |
	method := thisContext method method.
	ast := method ast.
	hasNewClass := Smalltalk includesKey: #NewClass.
	scripter := self scripterForBlock: [ GtPharoMethodCoder forMethod: method ].
	[ hasNewClass ifFalse: [ Smalltalk at: #NewClass put: 1 ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select all code to extract';
				action: [ :editor | 
					editor selecter
						from: ast body statements first start - 1 to: ast stop;
						select ];
				id: GtSourceCoderEditorId ].
	scripter
		doStep: [ :s | 
			s
				label: 'Start extract wrapped method object';
				action: [ :each | 
					GtExtractToWrappedMethodObjectRefactoringController new
						sourceCoderViewModel: each textualCoderViewModel;
						documentId: each textualCoderViewModel documentId;
						executeIn: each ];
				// GtSourceCoderExpandedContentElement ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Has rename editors';
				exists;
				// GtRenameEditor ].
	self checkFor: scripter refactoringPreviewButtonExists: true ]
		ensure: [ hasNewClass ifFalse: [ Smalltalk globals removeKey: #NewClass ifAbsent: [  ] ] ].
	^ scripter
]

{ #category : #'examples - extract method object' }
GtPharoMethodCoderByScripterExamples >> extractWrappedMethodObjectWhenPassingSelf [
	<gtExample>
	| scripter method ast changes methodChanges count setChange |
	method := ArrayedCollection >> #writeOn:.
	ast := method ast.
	scripter := self scripterForBlock: [ GtPharoMethodCoder forMethod: method ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select all code to extract';
				action: [ :editor | 
					editor selecter
						from: ast body statements first start - 1 to: ast stop;
						select ];
				id: GtSourceCoderEditorId ].
	scripter
		doStep: [ :s | 
			s
				label: 'Start extract wrapped method object';
				action: [ :each | 
					(GtExtractToWrappedMethodObjectRefactoringController new
						sourceCoderViewModel: each textualCoderViewModel;
						documentId: each textualCoderViewModel documentId;
						infect: 'wrappedMethodSelectorFor: methodName in: aRefactoring ^#write:';
						infect: 'methodObjectSelectorFor: methodName in: ref ^#doWrite:' yourself)
						executeIn: each ];
				// GtSourceCoderExpandedContentElement ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Has rename editors';
				exists;
				// GtRenameEditor ].
	self checkFor: scripter refactoringPreviewButtonExists: true.
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 1 ].
	scripter
		typeStep: [ :s | 
			s
				label: 'Enter new class name';
				text: 'MyNewClass' ].
	scripter keyPressStep: [ :s | s key: BlKeyboardKey return ].
	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				on: GtRenameEditor index: 2 ].
	scripter
		typeStep: [ :s | 
			s
				label: 'Enter new selector name';
				text: 'foo' ].
	scripter keyPressStep: [ :s | s key: BlKeyboardKey return ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check save button exists';
				exists;
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	"scripter
		clickStep: [ :s | 
			s
				label: 'Expand the refactoring preview dropdown';
				onSpaceRoot;
				onDropdown: true;
				// GtChangesElement;
				// BrInlineExpanderElement ]."
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// GtChangesElement;
				block: [ :each | changes := each changes ] ].
	methodChanges := changes gtAllChanges
			select: [ :each | each isKindOf: RBAddMethodChange ].
	count := 0.
	methodChanges
		do: [ :each | 
			each selector = #foo:
				ifTrue: [ count := count + 1.
					self
						assert: (RBParser parseMethod: each source)
						equals: (RBParser
								parseMethod: 'foo: anArrayedCollection
																	^ self new
																		setFoo: anArrayedCollection;
																		yourself') ].
			each selector = #writeOn:
				ifTrue: [ count := count + 1.
					self
						assert: (RBParser parseMethod: each source)
						equals: (RBParser
								parseMethod: 'writeOn: aStream
																	aStream write: (MyNewClass foo: self)') ].
			each selector = #doWrite:
				ifTrue: [ count := count + 1.
					self
						assert: (RBParser parseMethod: each source)
						equals: (RBParser
								parseMethod: 'doWrite: aStream
																	(arrayedCollection class isPointers or: [ arrayedCollection class isWords not ])
																		ifTrue: [ ^ arrayedCollection ].
																	aStream nextInt32Put: arrayedCollection basicSize.
																	aStream nextWordsPutAll: arrayedCollection.
																	^ arrayedCollection') ].
			each selector = #setFoo:
				ifTrue: [ count := count + 1.
					setChange := each.
					self
						assert: (RBParser parseMethod: each source)
						equals: (RBParser
								parseMethod: 'setFoo: anArrayedCollection
																	arrayedCollection := anArrayedCollection') ] ].
	self assert: count equals: 4.
	scripter
		clickStep: [ :s | 
			s
				label: 'Expanding setFoo: change';
				onSpaceRoot;
				// GtUserActivatableChangeWithExpanderElement;
				@ [ :each | each activatableChange change = setChange ];
				// GtSourceCoderExpanderToggleId ].
	^ scripter
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> extractedUnaryMethodNameFor: aMethodCoder [
	^ 'sub', (aMethodCoder attributeNamed: #dummyMethod) selector capitalized
]

{ #category : #'examples - complete method name' }
GtPharoMethodCoderByScripterExamples >> finalCompleterSourceCode [

	^ 'emptyBody GtPharoMethodCoderExamples new many: ''arg1'' many: ''arg2'' many: ''arg3'' many: ''arg4'' many: ''arg5'' many: ''arg6'' arguments: ''arg7'''
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixFromUndeclaredVariable [
	<gtExample>
	| scripter source |
	source := 'foo12345
	^arry'.

	[ scripter := self
			scripterForBlock: [ GtPharoMethodCoder forClass: OrderedCollection source: source ].

	scripter shortcut
		combination: BlKeyCombination primaryS;
		id: GtSourceCoderEditorInnerId;
		play.

	scripter
		checkStep: [ :s | 
			s exists
				onSpaceRoot;
				// #'error-fix-it' ].

	scripter
		clickStep: [ :s | 
			s
				onSpaceRoot;
				// #'error-fix-it';
				// BrLabel;
				@ [ :each | 'Use array instead of arry' = each text asString ] ].

	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				id: GtSourceCoderEditorId ].

	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				value: [ :each | each text asString ]
					equals: (source copyReplaceAll: 'arry' with: 'array');
				id: GtSourceCoderEditorId ] ]
		ensure: [ OrderedCollection removeSelector: #foo12345 ].

	^ scripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateClassInInspectorPlayground_click_define_class [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ ((GtPharoSnippetCoder forSource: 'Foo1234')
					behavior: self class;
					yourself) asCoderViewModel
					selfObject: self;
					yourself ].
	self clickFixItFor: aScripter.
	aScripter
		assertStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtCreationFormWidget;
				notExists ].

	aScripter
		clickStep: [ :s | 
			s
				onSpaceRoot;
				id: (GtDefineClassFixItActionElementId indexed: 1) ].
	aScripter
		assertStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtCreationFormWidget;
				exists ].
	aScripter
		assertStep: [ :s | 
			s
				onSpaceRoot;
				onBreadthFirstChildOfClass: GtCoderContextMenuContent;
				notExists ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Check package name';
				// #package;
				value: [ :e | e text asString ] equals: self class package name asString ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Check tag name';
				// #tag;
				value: [ :e | e text asString ]
					equals: self class packageTag name asString ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateClassInPlayground_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self scripterForBlock: [ GtPharoSnippetCoder new ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a class that does not exist';
				action: [ :aCoder | aCoder appendString: String cr , String tab , self createdClassThatDoesntExist ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateClassInPlayground_02_click_fixit [
	<gtExample>
	| aScripter |

	aScripter := self fixitCreateClassInPlayground_01_setup.
	self clickFixItFor: aScripter.
	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateClassInPlayground_03_click_define_class [
	<gtExample>
	| aScripter |
	aScripter := self fixitCreateClassInPlayground_02_click_fixit.	"there is no create behavior element before clicking on the menu"
	aScripter
		assertStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtCreationFormWidget;
				notExists ].

	aScripter
		clickStep: [ :s | 
			s
				onSpaceRoot;
				id: (GtDefineClassFixItActionElementId indexed: 1) ].	"now it appeared"
	aScripter
		assertStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtCreationFormWidget;
				exists ].	"and it should be saveable"
	aScripter
		assertStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtCreationFormWidget;
				id: #toolbar;
				onChildAt: 1;
				value: #isEnabled equals: false ].	"context menu should disappear"
	aScripter
		assertStep: [ :s | 
			s
				onSpaceRoot;
				onBreadthFirstChildOfClass: GtCoderContextMenuContent;
				notExists ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Check package name';
				// #package;
				value: [ :e | e text asString ] equals: '' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Check tag name';
				// #tag;
				value: [ :e | e text asString ] equals: '' ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateClassVarAndUndo [
	"Adding a class variable with the fix-it is undoable. After the undo the variable is undeclared again"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager |
			| aScripter aClass |
			aScripter := self
					scripterForBlock: [ | aCoder |
						aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
						environment := aCoder attributeNamed: #dummyEnvironment.
						aClass := (aCoder attributeNamed: #dummyMethod) realClass.
						aCoder asCoderViewModel ].
			aScripter
				doStep: [ :s |
					s
						label: 'Type in a class variable that does not exist';
						action: [ :aCoderViewModel | aCoderViewModel coderModel appendString: String cr , String tab , 'SharedValue' ];
						onModel ].
			self clickFixItFor: aScripter.
			self
				clickFixItActionFor: aScripter
				id: (GtDefineClassVariableFixItActionElementId indexed: 1).
			aScripter
				assertStep: [ :s |
					s
						label: 'Assert the class variable is added';
						satisfies: [ :anElement | aClass classVarNames includes: #SharedValue ] ].
			aScripter
				checkStep: [ :s |
					s
						label: 'Check the fix-it is gone';
						onBreadthFirstChildOfClass: GtFixItButton;
						notExists ].

			aScripter
				doStep: [ :s |
					s
						label: 'Undo adding the class variable';
						action: [ :anElement | aChangeManager undoChange ] ].
			aScripter
				assertStep: [ :s |
					s
						label: 'Assert the class variable is removed';
						satisfies: [ :anElement | (aClass classVarNames includes: #SharedValue) not ] ].
			aScripter ]
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateClass_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoder forMethod: thisContext method method.
				aCoder currentSourceText: 'method' asRopedText.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a class that does not exist';
				action: [ :aCoder | aCoder appendString: String cr , String tab , self createdClassThatDoesntExist ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateClass_02_click_fixit [
	<gtExample>
	| aScripter |

	aScripter := self fixitCreateClass_01_setup.
	self clickFixItFor: aScripter.
	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateClass_03_click_define_class [
	<gtExample>
	| aScripter |
	aScripter := self fixitCreateClass_02_click_fixit.	"there is no create behavior element before clicking on the menu"
	aScripter
		assertStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtCreationFormWidget;
				notExists ].

	aScripter
		clickStep: [ :s | 
			s
				onSpaceRoot;
				id: (GtDefineClassFixItActionElementId indexed: 1) ].	"now it appeared"
	aScripter
		assertStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtCreationFormWidget;
				exists ].	"and it should be saveable"
	aScripter
		assertStep: [ :s | 
			s
				onBreadthFirstChildOfClass: GtCreationFormWidget;
				id: #toolbar;
				onChildAt: 1;
				satisfies: #isEnabled ].	"context menu should disappear"
	aScripter
		assertStep: [ :s | 
			s
				onSpaceRoot;
				onBreadthFirstChildOfClass: GtCoderContextMenuContent;
				notExists ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Check package name';
				// #package;
				value: [ :e | e text asString ] equals: self class package name asString ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Check tag name';
				// #tag;
				value: [ :e | e text asString ]
					equals: self class packageTag name asString ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateInstVarAndUndo [
	"Adding a slot with the fix-it is undoable. After the undo the variable is undeclared again"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager |
			| aScripter |
			aScripter := self fixitCreateInstVar_01_setup.
			self
				clickFixItActionFor: aScripter
				id: (GtDefineInstanceVariableFixItActionElementId indexed: 1).
			aScripter
				assertStep: [ :s |
					s
						label: 'Assert the slot is added';
						satisfies: [ :aCoderViewModel |
							(aCoderViewModel coderModel attributeNamed: #dummyMethod) realClass
								hasSlotNamed: #instance ];
						onModel ].
			aScripter
				checkStep: [ :s |
					s
						label: 'Check the fix-it is gone';
						onBreadthFirstChildOfClass: GtFixItButton;
						notExists ].

			aScripter
				doStep: [ :s |
					s
						label: 'Undo adding the slot';
						action: [ :anElement | aChangeManager undoChange ] ].
			aScripter
				assertStep: [ :s |
					s
						label: 'Assert the slot is removed';
						satisfies: [ :aCoderViewModel |
							((aCoderViewModel coderModel attributeNamed: #dummyMethod) realClass
								hasSlotNamed: #instance) not ];
						onModel ].
			aScripter
				checkStep: [ :s |
					s
						label: 'Check the fix-it is shown again';
						onBreadthFirstChildOfClass: GtFixItButton;
						exists ].

			aScripter ]
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateInstVar_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder asCoderViewModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a variable that does not exist';
				action: [ :aCoderViewModel | aCoderViewModel coderModel appendString: String cr , String tab , 'instance' ];
				onModel ].

	self
		selectTextFor: aScripter
		from: 9
		to: 17
		andCheck: 'instance'.
	self clickFixItFor: aScripter.

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateInstVar_02_add [
	<gtExample>
	| aScripter |
	aScripter := self fixitCreateInstVar_01_setup.

	self
		clickFixItActionFor: aScripter
		id: (GtDefineInstanceVariableFixItActionElementId indexed: 1).

	aScripter
		assertStep: [ :s | 
			s
				value: [ :aCoderViewModel | aCoderViewModel coderModel currentSourceString ]
					equals: [ :aCoderViewModel | 
						String
							streamContents: [ :aStream | 
								aStream
									nextPutAll: (aCoderViewModel coderModel attributeNamed: #dummyMethod) selector;
									cr;
									tab;
									nextPutAll: 'instance' ] ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Make sure the instance variable was created';
				satisfies: [ :aCoderViewModel | 
					(aCoderViewModel coderModel attributeNamed: #dummyMethod) realClass
						hasSlotNamed: #instance ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Make sure the method still mofied';
				satisfies: [ :aCoderViewModel | aCoderViewModel coderModel isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Make sure the method is not saved/recompiled after adding a temporary variable';
				value: [ :aCoderViewModel | 
						(aCoderViewModel coderModel attributeNamed: #dummyMethod) systemMethod
							sourceCode ]
					equals: [ :aCoderViewModel | (aCoderViewModel coderModel attributeNamed: #dummyMethod) realMethod sourceCode ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Make sure the text was deselected';
				satisfies: [ :aCoderViewModel | aCoderViewModel hasSelection not ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateMethodAndUndo [
	"Defining a missing method with the fix-it is undoable. After the undo the method is missing again"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager |
			| aScripter aClass |
			aScripter := self
					scripterForBlock: [ | aCoder |
						aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
						environment := aCoder attributeNamed: #dummyEnvironment.
						aClass := (aCoder attributeNamed: #dummyMethod) realClass.
						aCoder asCoderViewModel ].
			aScripter
				doStep: [ :s |
					s
						label: 'Type in a message that is not implemented';
						action: [ :aCoderViewModel | aCoderViewModel coderModel appendString: String cr , String tab , 'self definedByFixIt' ];
						onModel ].
			self clickFixItFor: aScripter.
			self
				clickFixItActionFor: aScripter
				id: (GtDefineMethodFixItActionElementId indexed: 1).
			aScripter
				assertStep: [ :s |
					s
						label: 'Assert the method is defined';
						satisfies: [ :anElement | aClass includesSelector: #definedByFixIt ] ].

			aScripter
				doStep: [ :s |
					s
						label: 'Undo defining the method';
						action: [ :anElement | aChangeManager undoChange ] ].
			aScripter
				assertStep: [ :s |
					s
						label: 'Assert the method is removed';
						satisfies: [ :anElement | (aClass includesSelector: #definedByFixIt) not ] ].
			aScripter ]
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateMethodInPlayground_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self scripterForBlock: [ GtPharoSnippetCoder new ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method that does not exist';
				action: [ :aCoder | aCoder appendString: 'Object new ', self createdMethodThatIsNotImplemented ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateMethodInPlayground_02_click_fixit [
	<gtExample>
	| aScripter |

	aScripter := self fixitCreateMethodInPlayground_01_setup.
	self clickFixItFor: aScripter.
	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateTempVarDoesNotReformat [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder asCoderViewModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a variable that does not exist';
				action: [ :aCoderViewModel | 
					aCoderViewModel coderModel
						appendString: '\	temporary := 3.\^temporary +\4' withCRs ];
				onModel ].

	self
		selectTextFor: aScripter
		from: 9
		to: 18
		andCheck: 'temporary'.
	self clickFixItFor: aScripter.

	self
		clickFixItActionFor: aScripter
		id: (GtDefineTemporaryVariableFixItActionElementId indexed: 1).

	aScripter
		assertStep: [ :s | 
			s
				value: [ :aCoderViewModel | aCoderViewModel coderModel currentSourceString ]
					equals: [ :aCoderViewModel | 
						(aCoderViewModel coderModel attributeNamed: #dummyMethod) selector asString
							, '\	| temporary |\	temporary := 3.\^temporary +\4' withCRs ];
				onModel ].
	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateTempVarDoesNotReformatWithExistingTemps [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder asCoderViewModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a variable that does not exist';
				action: [ :aCoderViewModel | 
					aCoderViewModel coderModel
						appendString: '|a|\	temporary := a := 3.\^temporary +\a' withCRs ];
				onModel ].

	self
		selectTextFor: aScripter
		from: 12
		to: 21
		andCheck: 'temporary'.
	self clickFixItFor: aScripter.

	self
		clickFixItActionFor: aScripter
		id: (GtDefineTemporaryVariableFixItActionElementId indexed: 1).

	aScripter
		assertStep: [ :s | 
			s
				value: [ :aCoderViewModel | aCoderViewModel coderModel currentSourceString ]
					equals: [ :aCoderViewModel | 
						(aCoderViewModel coderModel attributeNamed: #dummyMethod) selector asString
							, '|a temporary|\	temporary := a := 3.\^temporary +\a' withCRs ];
				onModel ].
	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateTempVar_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder asCoderViewModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a variable that does not exist';
				action: [ :aCoderViewModel | aCoderViewModel coderModel appendString: String cr , String tab , 'temporary' ];
				onModel ].

	self
		selectTextFor: aScripter
		from: 9
		to: 18
		andCheck: 'temporary'.
	self clickFixItFor: aScripter.

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitCreateTempVar_02_add [
	<gtExample>
	| aScripter |
	aScripter := self fixitCreateTempVar_01_setup.

	self
		clickFixItActionFor: aScripter
		id: (GtDefineTemporaryVariableFixItActionElementId indexed: 1).

	aScripter
		assertStep: [ :s | 
			s
				value: [ :aCoderViewModel | aCoderViewModel coderModel currentSourceString ]
					equals: [ :aCoderViewModel | 
						String
							streamContents: [ :aStream | 
								aStream
									nextPutAll: (aCoderViewModel coderModel attributeNamed: #dummyMethod) selector;
									cr;
									tab;
									nextPutAll: '| temporary |';
									cr;
									tab;
									nextPutAll: 'temporary' ] ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Make sure the method still modified';
				satisfies: [ :aCoderViewModel | aCoderViewModel coderModel isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Make sure the method is not saved/recompiled after adding a temporary variable';
				value: [ :aCoderViewModel | 
						(aCoderViewModel coderModel attributeNamed: #dummyMethod) systemMethod
							sourceCode ]
					equals: [ :aCoderViewModel | (aCoderViewModel coderModel attributeNamed: #dummyMethod) realMethod sourceCode ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Make sure the text was deselected';
				satisfies: [ :aCoderViewModel | aCoderViewModel hasSelection not ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitDefineHashAndUndo [
	"Defining #hash from #= with the fix-it is undoable"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager |
			| aScripter aClass |
			aScripter := self
					scripterForBlock: [ environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 1.
						aClass := environment anyDummyRootClass realClass.
						aClass addInstVarNamed: 'hashedValue'.
						aClass compile: 'hashedValue ^ hashedValue' classified: 'accessing'.
						aClass
							compile: '= anObject
	^ self class = anObject class and: [ hashedValue = anObject hashedValue ]'
							classified: 'comparing'.
						(GtPharoMethodCoder forMethod: aClass >> #=) asCoderViewModel ].
			self clickFixItFor: aScripter.
			self
				clickFixItActionFor: aScripter
				id: (GtDefineHashFunctionFixItActionElementId indexed: 1).
			aScripter
				assertStep: [ :s |
					s
						label: 'Assert #hash is defined';
						satisfies: [ :anElement |
							(aClass includesSelector: #hash)
								and: [ (aClass >> #hash) protocolName = #comparing ] ] ].
			aScripter
				checkStep: [ :s |
					s
						label: 'Check the fix-it is gone';
						onBreadthFirstChildOfClass: GtFixItButton;
						notExists ].

			aScripter
				doStep: [ :s |
					s
						label: 'Undo defining #hash';
						action: [ :anElement | aChangeManager undoChange ] ].
			aScripter
				assertStep: [ :s |
					s
						label: 'Assert #hash is removed';
						satisfies: [ :anElement | (aClass includesSelector: #hash) not ] ].

			aScripter ]
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> fixitRemoveUnusedMethodAndUndo [
	"Removing a method that has no senders with the fix-it is undoable.
	The advice that offers the fix-it is not active by default"

	<gtExample>
	^ self
		isolatedChangeManagerDuring: [ :aChangeManager |
			self
				withActiveMethodAdvice: GtMethodNotUsedAdvice new
				during: [ | aScripter aClass aSelector aSource |
					aSource := 'notSentByAnyoneForUndo
	^ 42'.
					"Not a literal symbol, so that this example is not a sender"
					aSelector := aSource lines first asSymbol.
					aScripter := self
							scripterForBlock: [ environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 1.
								aClass := environment anyDummyRootClass realClass.
								aClass compile: aSource classified: 'accessing'.
								(GtPharoMethodCoder forMethod: aClass >> aSelector) asCoderViewModel ].
					self clickFixItFor: aScripter.
					self
						clickFixItActionFor: aScripter
						id: (GtRemoveMessageFixItActionElementId indexed: 1).
					aScripter
						assertStep: [ :s |
							s
								label: 'Assert the method is removed';
								satisfies: [ :anElement | (aClass includesSelector: aSelector) not ] ].

					aScripter
						doStep: [ :s |
							s
								label: 'Undo removing the method';
								action: [ :anElement | aChangeManager undoChange ] ].
					aScripter
						assertStep: [ :s |
							s
								label: 'Assert the method is restored';
								satisfies: [ :anElement |
									(aClass includesSelector: aSelector)
										and: [ (aClass sourceCodeAt: aSelector) asString = aSource
												and: [ (aClass >> aSelector) protocolName = #accessing ] ] ] ].
					aScripter
						checkStep: [ :s |
							s
								label: 'Check the fix-it is shown again';
								onBreadthFirstChildOfClass: GtFixItButton;
								exists ].

					aScripter ] ]
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> forAbstactInstVar_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: ('
	^ {1} isNil' format: {(aCoder attributeNamed: #dummyMethod) anyInstVarName}) ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> forAbstractInstVar_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forAbstactInstVar_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the assignment node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 13 to: 14;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> forAbstractInstVar_03_hover_abstract_variable [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forAbstractInstVar_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover abstract';
				onSpaceRoot;
				id: #'context-menu--abstract-variable' ].

	^ aScripter
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> forAbstractInstVar_04_click_abstract_variable [
	<gtExample>
	| scripter |
	scripter := self forAbstractInstVar_03_hover_abstract_variable.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click abstract variable';
				onSpaceRoot;
				id: #'context-menu--abstract-variable' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: ' isNil'.
						index - 1 to: index - 1 ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].
	^ scripter
]

{ #category : #'examples - abstract var' }
GtPharoMethodCoderByScripterExamples >> forAbstractInstVar_05_execute_abstract_variable [
	<gtExample>
	| scripter class |
	scripter := self forAbstractInstVar_04_click_abstract_variable.
	class := scripter model behavior.
	self
		assert: (class
				includesSelector: (scripter model attributeNamed: #dummyMethod) anyInstVarName asSymbol)
				not.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check source updated';
				// GtSourceCoderEditorId;
				do: [ :each | 
					self
						assert: (RBParser parseMethod: each text asString)
						equals: (RBParser parseMethod: 'method1 ^ self instVar1 isNil') ] ].
	self
		assert: (class
				includesSelector: (scripter model attributeNamed: #dummyMethod) anyInstVarName asSymbol).
	^ scripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddAnotherParameterFromLiteral [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].
	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'Unique: anObject
	^ OrderedCollection with: anObject with: nil' ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOfSubCollection: 'nil'.
					aSourceEditor selecter
						from: index to: index + 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click add parameter';
				onSpaceRoot;
				id: #'context-menu--add-parameter' ].
	(scripter keyPress: BlKeyboardKey return) play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// #refactoringException;
				block: [ :each | self assert: each visibility equals: BlVisibility gone ] ].
"	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self
		assert: (scripter model behavior >> ('method1' , 'Unique:') asSymbol) ast
		equals: (RBParser
				parseMethod: 'method1Unique: anObject ^ anObject printString , #[1] printString')."
	^ scripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameterFromLiteralAlsoInByteArray [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].
	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'Unique
	^ 1 printString , #[1] printString' ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOfSubCollection: ' 1'.
					aSourceEditor selecter
						from: index to: index + 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click add parameter';
				onSpaceRoot;
				id: #'context-menu--add-parameter' ].
	(scripter keyPress: BlKeyboardKey return) play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// #refactoringException;
				block: [ :each | self assert: each visibility equals: BlVisibility gone ] ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self
		assert: (scripter model behavior >> ('method1' , 'Unique:') asSymbol) ast
		equals: (RBParser
				parseMethod: 'method1Unique: anObject ^ anObject printString , #[1] printString').
	^ scripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameterFromValue_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'Unique
	^ (1 to: self items size) detect: [:each | (self items at: each) notNil]' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameterFromValue_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forAddParameterFromValue_01_setup.

	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOfSubCollection: '(1'.
					aSourceEditor selecter
						from: index to: index + 1;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameterFromValue_03_hover_add_parameter [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forAddParameterFromValue_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover add parameter';
				onSpaceRoot;
				id: #'context-menu--add-parameter' ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameterFromValue_04_click_add_parameter [
	<gtExample>
	| aScripter |
	aScripter := self forAddParameterFromValue_03_hover_add_parameter.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click add parameter';
				onSpaceRoot;
				id: #'context-menu--add-parameter' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'{1}Unique: anObject
	^ (1 to: self items size) detect: [:each | (self items at: each) notNil]'
							format: {(aCoder attributeNamed: #dummyMethod) selector} ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| interval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | interval ifNil: [ interval := aStart to: anEnd ] ].
						interval ]
					equals: [ :aCoderEditor | 1 to: (aCoderEditor text asString indexOf: $:) ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := (aCoderEditor text asString indexOf: Character cr) - 1.
						index to: index ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor has focus';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameterFromValue_05_enter_method_name [
	<gtExample>
	| aScripter |
	aScripter := self forAddParameterFromValue_04_click_add_parameter.

	(aScripter type: 'someOtherMethodName:') play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := (aCoderEditor text asString indexOf: Character cr) - 1.
						index to: index ];
				id: GtSourceCoderEditorId ].

	(aScripter keyPress: BlKeyboardKey return) play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := (aCoderEditor text asString indexOf: Character cr) - 1.
						index to: index ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameterFromValue_06_enter_method_name [
	<gtExample>
	| scripter |
	scripter := self forAddParameterFromValue_05_enter_method_name.
	(scripter type: 'parameter') play.

	(scripter keyPress: BlKeyboardKey return) play.

	scripter
		assertStep: [ :s | 
			s
				onChildFromBlock: [ :element | 
					element parent
						allChildrenBreadthFirstDetect: [ :each | each id = GtRefactoringsPreviewAcceptId uniqueInstance ]
						ifFound: [ :each | each ]
						ifNone: [ self error: 'Apply button not found' ] ];
				value: [ :button | button isVisible ] equals: true ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self
		assert: (scripter model behavior includesSelector: ('method1' , 'Unique') asSymbol) not.
	self assert: (scripter model behavior includesSelector: #someOtherMethodName:).
	self
		assert: (RBParser
				parseMethod: (scripter model behavior sourceCodeAt: #someOtherMethodName:))
		equals: (RBParser
				parseMethod: 'someOtherMethodName: parameter 	^ (parameter to: self items size) detect: [:each | (self items at: each) notNil]').
	^ scripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameter_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'Unique
	^ self printString' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameter_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forAddParameter_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 0 to: 1;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameter_03_hover_add_parameter [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forAddParameter_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover add parameter';
				onSpaceRoot;
				id: #'context-menu--add-parameter' ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameter_04_click_add_parameter [
	<gtExample>
	| aScripter |
	aScripter := self forAddParameter_03_hover_add_parameter.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click add parameter';
				onSpaceRoot;
				id: #'context-menu--add-parameter' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'{1}Unique: anObject
	^ self printString' format: {(aCoder attributeNamed: #dummyMethod) selector} ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| interval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | interval ifNil: [ interval := aStart to: anEnd ] ].
						interval ]
					equals: [ :aCoderEditor | 1 to: (aCoderEditor text asString indexOf: $:) ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := (aCoderEditor text asString indexOf: Character cr) - 1.
						index to: index ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor has focus';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameter_05_enter_method_name [
	<gtExample>
	| aScripter |
	aScripter := self forAddParameter_04_click_add_parameter.

	(aScripter type: 'someOtherMethodName:') play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := (aCoderEditor text asString indexOf: Character cr) - 1.
						index to: index ];
				id: GtSourceCoderEditorId ].

	(aScripter keyPress: BlKeyboardKey return) play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := (aCoderEditor text asString indexOf: Character cr) - 1.
						index to: index ];
				id: GtSourceCoderEditorId ].

	(aScripter type: 'parameter') play.

	(aScripter keyPress: BlKeyboardKey return) play.

	(aScripter type: '#()') play.

	(aScripter keyPress: BlKeyboardKey return) play.

	aScripter
		assertStep: [ :s | 
			s
				onChildFromBlock: [ :element | 
					element parent
						allChildrenBreadthFirstDetect: [ :each | each id = GtRefactoringsPreviewAcceptId uniqueInstance ]
						ifFound: [ :each | each ]
						ifNone: [ self error: 'Apply button not found' ] ];
				value: [ :button | button isVisible ] equals: true ].

	^ aScripter
]

{ #category : #'examples - add parameter' }
GtPharoMethodCoderByScripterExamples >> forAddParameter_06_execute [
	<gtExample>
	| scripter |
	scripter := self forAddParameter_05_enter_method_name.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	"(Delay forMilliseconds: 100) wait.
	scripter pulse."
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self assert: (scripter model behavior includesSelector: ('method1' , 'Unique') asSymbol) not.
	self assert: (scripter model behavior includesSelector: #someOtherMethodName:).
	self
		assert: (RBParser
				parseMethod: (scripter model behavior sourceCodeAt: #someOtherMethodName:))
		equals: (RBParser
				parseMethod: 'someOtherMethodName: parameter ^ self printString').
	^ scripter
]

{ #category : #'examples - convert temporary to instance variable' }
GtPharoMethodCoderByScripterExamples >> forConvertTempToInst_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	| cache |
	cache := IdentityDictionary new.
	^ cache' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - convert temporary to instance variable' }
GtPharoMethodCoderByScripterExamples >> forConvertTempToInst_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forConvertTempToInst_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the variable node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 11 to: 12;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - convert temporary to instance variable' }
GtPharoMethodCoderByScripterExamples >> forConvertTempToInst_03_hover_convert_temporary_to_instance_variable [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forConvertTempToInst_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover convert';
				onSpaceRoot;
				id: #'context-menu--convert-temp-to-inst-var' ].

	^ aScripter
]

{ #category : #'examples - convert temporary to instance variable' }
GtPharoMethodCoderByScripterExamples >> forConvertTempToInst_04_click_convert [
	<gtExample>
	| scripter |
	scripter := self
			forConvertTempToInst_03_hover_convert_temporary_to_instance_variable.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click convert';
				onSpaceRoot;
				id: #'context-menu--convert-temp-to-inst-var' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: 'cache'.
						index + 4 to: index + 4 ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].
	^ scripter
]

{ #category : #'examples - convert temporary to instance variable' }
GtPharoMethodCoderByScripterExamples >> forConvertTempToInst_05_execute_convert [
	<gtExample>
	| scripter class |
	scripter := self forConvertTempToInst_04_click_convert.
	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check source updated';
				// GtSourceCoderEditorId;
				do: [ :each | 
					self
						assert: (RBParser parseMethod: each text asString)
						equals: (RBParser parseMethod: 'method1 cache := IdentityDictionary new. ^ cache') ] ].
	self assert: (class instVarNames includes: #cache).
	^ scripter
]

{ #category : #'examples - create accessors' }
GtPharoMethodCoderByScripterExamples >> forCreateAccessors_03_hover_create_accessors [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forAbstractInstVar_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover abstract';
				onSpaceRoot;
				id: #'context-menu--create-accessors' ].

	^ aScripter
]

{ #category : #'examples - create accessors' }
GtPharoMethodCoderByScripterExamples >> forCreateAccessors_04_click_create_accessors [
	<gtExample>
	| aScripter |
	aScripter := self forCreateAccessors_03_hover_create_accessors.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click create accessors';
				onSpaceRoot;
				id: #'context-menu--create-accessors' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: ' isNil'.
						index - 1 to: index - 1 ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract temp' }
GtPharoMethodCoderByScripterExamples >> forExtractTemp_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ self printString size' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - extract temp' }
GtPharoMethodCoderByScripterExamples >> forExtractTemp_02_select [
	<gtExample>
	| aScripter |
	aScripter := self forExtractTemp_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method to extract';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 11 to: 27;
						select ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert selected text';
				value: [ :aSourceEditor | aSourceEditor editor selectedText asString ]
					equals: [ 'self printString' ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract temp' }
GtPharoMethodCoderByScripterExamples >> forExtractTemp_03_context_menu [
	<gtExample>
	
	^ self openContextMenu: self forExtractTemp_02_select
]

{ #category : #'examples - extract temp' }
GtPharoMethodCoderByScripterExamples >> forExtractTemp_04_hover_extract_temp [
	<gtExample>
	| aScripter |
	aScripter := self forExtractTemp_03_context_menu.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover extract temp';
				onSpaceRoot;
				id: GtSourceCoderExtractTempVarContextMenuItemId ].

	^ aScripter
]

{ #category : #'examples - extract temp' }
GtPharoMethodCoderByScripterExamples >> forExtractTemp_05_click_extract_temp [
	<gtExample>
	| aScripter |
	aScripter := self forExtractTemp_04_hover_extract_temp.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click extract temp';
				onSpaceRoot;
				id: GtSourceCoderExtractTempVarContextMenuItemId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'method1
	| _ |
	_ := self printString.
	^ _ size' ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: '_ :='.
						index to: index ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor has focus';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert variable name editor source code';
				value: [ :aNameEditor | aNameEditor text asString ] equals: '_';
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert variable name editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - extract temp' }
GtPharoMethodCoderByScripterExamples >> forExtractTemp_06_type_variable_name [
	<gtExample>
	| aScripter |

	aScripter := self forExtractTemp_05_click_extract_temp.

	(aScripter keyPress: BlKeyboardKey delete) play.
	(aScripter keyPress: BlKeyboardKey backspace) play.
	(aScripter type: 'a') play.
	(aScripter keyPress: BlKeyboardKey return) play.

	^ aScripter
]

{ #category : #'examples - extract temp' }
GtPharoMethodCoderByScripterExamples >> forExtractTemp_07_verify_source [
	<gtExample>
	| aScripter |
	aScripter := self forExtractTemp_06_type_variable_name.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'method1
	| a |
	a := self printString.
	^ a size' ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						aCoderEditor text
							hasAttributeSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ] ]
					equals: false;
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is focused';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forExtraction_02_method_parameter_cannot_be_extracted [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method to extract';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 9 to: 17;
						select ];
				id: GtSourceCoderEditorId ].

	self openContextMenu: aScripter.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert extract method doesn''t exist';
				onSpaceRoot;
				notExists;
				id: GtMethodCoderExtractMethodContextMenuItemId ].

	^ aScripter
]

{ #category : #'examples - inline all self sends' }
GtPharoMethodCoderByScripterExamples >> forInlineAllSelfSendsWithReturnsThatCannotBeInlined [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | coder |
				coder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := coder attributeNamed: #dummyEnvironment.
				coder behavior compile: 'aaaaa self ' , coder selector classified: #testing.
				coder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	true ifTrue: [ ^ self ].
	true ifTrue: [ true ifTrue: [ ^ self ] ].
	^ false' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 1 to: 2;
						select ];
				id: GtSourceCoderEditorId ].

	self openContextMenu: scripter.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click inline temp';
				onSpaceRoot;
				id: #'context-menu--inline-self-sends' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString lines first size.
						index to: index ];
				id: GtSourceCoderEditorId ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].

	scripter
		checkStep: [ :s | 
			s
				label: 'Check save button exists';
				exists;
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].
	^ scripter
]

{ #category : #'examples - inline all self sends' }
GtPharoMethodCoderByScripterExamples >> forInlineAllSelfSends_01_setup [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | coder |
				coder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := coder attributeNamed: #dummyEnvironment.
				coder behavior compile: 'aaaaa ^self ' , coder selector classified: #testing.
				coder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ self isNil' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ scripter
]

{ #category : #'examples - inline all self sends' }
GtPharoMethodCoderByScripterExamples >> forInlineAllSelfSends_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forInlineAllSelfSends_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 1 to: 2;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - inline all self sends' }
GtPharoMethodCoderByScripterExamples >> forInlineAllSelfSends_03_hover_inline_message_send [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forInlineAllSelfSends_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover inline self send';
				onSpaceRoot;
				id: #'context-menu--inline-self-sends' ].

	^ aScripter
]

{ #category : #'examples - inline all self sends' }
GtPharoMethodCoderByScripterExamples >> forInlineAllSelfSends_04_click_inline_send [
	<gtExample>
	| scripter |
	scripter := self forInlineAllSelfSends_03_hover_inline_message_send.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click inline temp';
				onSpaceRoot;
				id: #'context-menu--inline-self-sends' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString lines first size.
						index to: index ];
				id: GtSourceCoderEditorId ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].
	^ scripter
]

{ #category : #'examples - inline all self sends' }
GtPharoMethodCoderByScripterExamples >> forInlineAllSelfSends_05_execute_inline_send [
	<gtExample>
	| scripter class |
	scripter := self forInlineAllSelfSends_04_click_inline_send.
	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self
		assert: (RBParser parseMethod: (class sourceCodeAt: 'aaaaa' asSymbol))
		equals: (RBParser parseMethod: 'aaaaa ^self isNil').
	^ scripter
]

{ #category : #'examples - inline message send' }
GtPharoMethodCoderByScripterExamples >> forInlineMessageSend_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ self isNil' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - inline message send' }
GtPharoMethodCoderByScripterExamples >> forInlineMessageSend_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forInlineMessageSend_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the message node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 13 to: 14;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - inline message send' }
GtPharoMethodCoderByScripterExamples >> forInlineMessageSend_03_hover_inline_message_send [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forInlineMessageSend_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover inline message send';
				onSpaceRoot;
				id: #'context-menu--inline-message' ].

	^ aScripter
]

{ #category : #'examples - inline message send' }
GtPharoMethodCoderByScripterExamples >> forInlineMessageSend_04_click_inline_message_send [
	<gtExample>
	| aScripter |
	aScripter := self forInlineMessageSend_03_hover_inline_message_send.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click inline message';
				onSpaceRoot;
				id: #'context-menu--inline-message' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'method1
	^ false' ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - inline parameter' }
GtPharoMethodCoderByScripterExamples >> forInlineParameter_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				aCoder behavior
					compile: 'aaaaa ^self ' , aCoder selector , 'Unique: #()'
					classified: #testing.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'Unique: arg
	^ arg printString' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - inline parameter' }
GtPharoMethodCoderByScripterExamples >> forInlineParameter_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forInlineParameter_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method arg';
				action: [ :aSourceEditor | 
					| index |
					index := (aSourceEditor text asString indexOfSubCollection: 'arg') - 1.
					aSourceEditor selecter
						from: index to: index + 3;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - inline parameter' }
GtPharoMethodCoderByScripterExamples >> forInlineParameter_03_hover_inline_parameter [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forInlineParameter_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover inline parameter';
				onSpaceRoot;
				id: #'context-menu--inline-parameter' ].

	^ aScripter
]

{ #category : #'examples - inline parameter' }
GtPharoMethodCoderByScripterExamples >> forInlineParameter_04_click_inline_parameter [
	<gtExample>
	| scripter |
	scripter := self forInlineParameter_03_hover_inline_parameter.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click inline parameter';
				onSpaceRoot;
				id: #'context-menu--inline-parameter' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := (aCoderEditor text asString indexOf: Character cr) - 1.
						index to: index ];
				id: GtSourceCoderEditorId ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].
	^ scripter
]

{ #category : #'examples - inline parameter' }
GtPharoMethodCoderByScripterExamples >> forInlineParameter_05_execute_inline_parameter [
	<gtExample>
	| scripter selector class |
	scripter := self forInlineParameter_04_click_inline_parameter.
	selector := scripter model selector.
	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self assert: (class includesSelector: selector allButLast asSymbol).
	self
		assert: (RBParser parseMethod: (class sourceCodeAt: selector allButLast asSymbol))
		equals: (RBParser
				parseMethod: selector allButLast asSymbol , ' | arg | arg := #(). ^ arg printString').
	^ scripter
]

{ #category : #'examples - inline temp' }
GtPharoMethodCoderByScripterExamples >> forInlineTemp_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	| str |
	str := self printString.
	^ str size' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - inline temp' }
GtPharoMethodCoderByScripterExamples >> forInlineTemp_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forInlineTemp_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the assignment node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 22 to: 24;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - inline temp' }
GtPharoMethodCoderByScripterExamples >> forInlineTemp_03_hover_inline_temp [
	<gtExample>
	| scripter |
	scripter := self openContextMenu: self forInlineTemp_02_cursor.

	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover inline temp';
				onSpaceRoot;
				id: #'context-menu--inline-temp' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert assignment node highlighted';
				value: [ :editor | 
						| intervals |
						intervals := OrderedCollection new.
						editor text
							findAttributesSuchThat: [ :each | self isNodeHighlight: each ]
							indicesDo: [ :start :end | 
								(intervals notEmpty and: [ intervals last last + 1 = start ])
									ifTrue: [ intervals at: intervals size put: (intervals last first to: end) ]
									ifFalse: [ intervals add: (start to: end) ] ].
						intervals detect: [ :each | each size > 3 ] ]
					equals: [ :aCoderEditor | 
						(aCoderEditor text asString indexOfSubCollection: 'str :=')
							to: (aCoderEditor text asString indexOf: $.) - 1 ];
				id: GtSourceCoderEditorId ].

	^ scripter
]

{ #category : #'examples - inline temp' }
GtPharoMethodCoderByScripterExamples >> forInlineTemp_04_click_inline_temp [
	<gtExample>
	| aScripter |
	aScripter := self forInlineTemp_03_hover_inline_temp.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click inline temp';
				onSpaceRoot;
				id: #'context-menu--inline-temp' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'method1
	^ self printString size' ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forKeywordExtraction_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: ': anObject
	| temp |
	temp := 42.
	^ temp factorial printString , anObject printString' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forKeywordExtraction_02_select [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordExtraction_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method to extract';
				action: [ :aSourceEditor | 
					| index |
					index := (aSourceEditor text asString indexOf: $^) + 1.
					aSourceEditor selecter
						from: index to: aSourceEditor text size;
						select ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert selected text';
				value: [ :aSourceEditor | aSourceEditor editor selectedText asString ]
					equals: [ 'temp factorial printString , anObject printString' ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forKeywordExtraction_03_context_menu [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordExtraction_02_select.
	aScripter
		secondaryClickStep: [ :s | 
			s
				label: 'Open context menu';
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forKeywordExtraction_04_hover_extract_method [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordExtraction_03_context_menu.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover extract method';
				onSpaceRoot;
				id: GtMethodCoderExtractMethodContextMenuItemId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forKeywordExtraction_05_click_extract_method [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordExtraction_04_hover_extract_method.
	
	self checkFor: aScripter saveButtonEnabled: true.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click extract method';
				onSpaceRoot;
				id: GtMethodCoderExtractMethodContextMenuItemId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	self checkHasReceiverAttribute: aScripter.
	self checkHasTwoReorderAttributes: aScripter.
	self checkKeywordRenameEditor: aScripter.
	
	self checkFor: aScripter saveButtonEnabled: false.

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forKeywordExtraction_06_cancel_enables_save [
	<gtExample>
	| scripter |
	scripter := self forKeywordExtraction_05_click_extract_method.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click cancel button';
				id: #'refactoring--cancelButton' ].

	self checkFor: scripter saveButtonEnabled: true.

	^ scripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forKeywordExtraction_06_reorder_parameters_and_enter_keywords [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordExtraction_05_click_extract_method.

	self clickReorderParameter: aScripter variables: #('temp' 'anObject').
	self checkKeywordRenameEditor: aScripter.
	self checkHasReceiverAttribute: aScripter.

	(aScripter type: 'a:') play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	self clickReorderParameter: aScripter variables: #('temp' 'anObject').

	(aScripter keyPress: BlKeyboardKey tab) play.
	self checkKeywordRenameEditor: aScripter.

	(aScripter type: 'b:') play.
	(aScripter keyPress: BlKeyboardKey return) play.

	self clickReorderParameter: aScripter variables: #('temp' 'anObject').

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forKeywordMoveMethod_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].
	aScripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: ': anObject
	| temp |
	temp := 42.
	^ OrderedCollection with: self with: anObject with: temp factorial printString , anObject printString' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forKeywordMoveMethod_02_select [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordMoveMethod_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select the variable';
				action: [ :aSourceEditor | 
					| index |
					index := (aSourceEditor text asString
							indexOfSubCollection: 'OrderedCollection') - 1.
					aSourceEditor selecter
						from: index to: index + 'OrderedCollection' size;
						select ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert selected text';
				value: [ :aSourceEditor | aSourceEditor editor selectedText asString ]
					equals: [ 'OrderedCollection' ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forKeywordMoveMethod_03_context_menu_move_method [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordMoveMethod_02_select.
	aScripter
		secondaryClickStep: [ :s | 
			s
				label: 'Open context menu';
				id: GtSourceCoderEditorId ].

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click move method';
				onSpaceRoot;
				id: #'context-menu--move-method' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	self checkHasTwoReorderAttributes: aScripter.
	self checkKeywordRenameEditor: aScripter.

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forKeywordMoveMethod_04_reorder_parameters_and_enter_keywords [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordMoveMethod_03_context_menu_move_method.

	self clickReorderParameter: aScripter variables: #('self' 'anObject').
	self checkKeywordRenameEditor: aScripter.

	(aScripter type: 'a:') play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	self clickReorderParameter: aScripter variables: #('self' 'anObject').
	(aScripter keyPress: BlKeyboardKey tab) play.
	self checkKeywordRenameEditor: aScripter.

	(aScripter type: 'b:') play.
	(aScripter keyPress: BlKeyboardKey return) play.

	self clickReorderParameter: aScripter variables: #('self' 'anObject').

	^ aScripter
]

{ #category : #'examples - rename variable' }
GtPharoMethodCoderByScripterExamples >> forKeywordRenameLocalVariableParens [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: thisContext method method ].
	[ (scripter) yourself ] argumentCount.	"leave parens around variable"

	scripter click
		label: 'Click on the coder editor to give it focus';
		id: GtSourceCoderEditorInnerId;
		play.

	scripter shortcut
		combination: BlKeyCombination arrowUp;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	scripter assert
		label: 'Assert editor is focused';
		satisfies: [ :anEditorElement | anEditorElement hasFocus ];
		id: GtSourceCoderEditorInnerId;
		play.

	scripter do
		label: 'Position cursor';
		id: GtSourceCoderEditorInnerId;
		block: [ :each | 
			each editor
				moveCursorTo: (thisContext method method sourceCode indexOfSubCollection: 'scripter') + 1 ];
		play.

	scripter shortcut
		combination: BlKeyCombination primaryR;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	self checkFor: scripter renameEditorExists: true.

	scripter
		typeStep: [ :s | 
			s
				label: 'Enter _ as variable name';
				text: '_temp_' ].
	scripter
		keyPressStep: [ :s | 
			s
				label: 'Perform rename';
				key: BlKeyboardKey return ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Editor has new text';
				satisfies: [ :anEditorElement | (anEditorElement text asString lines collect: #trim) includes: '| _temp_ |' ];
				id: GtSourceCoderEditorId ].

	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRenameWithReorderArgs [
	<gtExample>
	| scripter |
	[ self ifNil: [ 1 ] ifNotNil: [ 2 ] ] value.
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: thisContext method method ].

	scripter click
		label: 'Click on the coder editor to give it focus';
		id: GtSourceCoderEditorId;
		play.

	scripter shortcut
		combination: BlKeyCombination arrowUp;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	scripter assert
		label: 'Assert editor is focused';
		satisfies: [ :anEditorElement | anEditorElement hasFocus ];
		id: GtSourceCoderEditorId;
		play.

	scripter do
		label: 'Position cursor';
		id: GtSourceCoderEditorId;
		block: [ :each | 
			each editor
				moveCursorTo: (thisContext method method sourceCode indexOfSubCollection: 'ifNil') + 1 ];
		play.

	scripter shortcut
		combination: BlKeyCombination primaryR;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: false.

	scripter click
		id: #'move-parameter-right-1';
		play.

	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: true.

	scripter click
		id: #'move-parameter-left-2';
		play.

	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: false.

	scripter click
		id: #'move-parameter-right-1';
		play.

	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: true.

	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRename_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forKeywordMethodInPackagedClass.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click on the coder editor to give it focus';
				id: GtSourceCoderEditorId ].

	aScripter shortcut
		combination: BlKeyCombination arrowUp;
		// GtSourceCoderEditorId;
		// GtSourceCoderEditorInnerId;
		play.

	self checkFor: aScripter saveButtonEnabled: true.
	self checkFor: aScripter discardButtonExists: false.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert editor is focused';
				satisfies: [ :anEditorElement | anEditorElement hasFocus ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert cursor position';
				value: [ :anEditorElement | anEditorElement editor cursors positions ]
					equals: [ #(0) ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRename_02_menu [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordRename_01_setup.

	aScripter
		secondaryClickStep: [ :s | 
			s
				label: 'Open menu';
				id: GtSourceCoderEditorId ].
	aScripter menuStep
		hoverMenuItemWithId: #'coder--refactoring-rename-message';
		onPopover;
		play.

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check node is highlighted';
				id: GtSourceCoderEditorId;
				do: [ :each | 
					self
						assert: ((each editor text attributesAt: 1)
								anySatisfy: [ :attr | self isNodeHighlight: attr ]) ] ].

	aScripter menuStep
		clickMenuItemWithId: #'coder--refactoring-rename-message';
		onPopover;
		play.

	aScripter
		checkStep: [ :s | 
			s
				label: 'Check rename editor does not contain highlight';
				// GtRenameEditor;
				do: [ :each | 
					self
						assert: ((each editor text attributesAt: 1)
								noneSatisfy: [ :attr | self isNodeHighlight: attr ]) ] ].

	self checkFor: aScripter saveButtonEnabled: false.
	self checkFor: aScripter renameEditorExists: true.
	self checkFor: aScripter discardButtonExists: false.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor all selected';
				value: [ :anEditor | anEditor editor selectedText asString ]
					equals: [ (aScripter model attributeNamed: #dummyMethod) selector allButLast ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRename_02_shortcut [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordRename_01_setup.

	aScripter shortcut
		combination: BlKeyCombination primaryR;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	self checkFor: aScripter saveButtonEnabled: false.
	self checkFor: aScripter renameEditorExists: true.
	self checkFor: aScripter discardButtonExists: false.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor all selected';
				value: [ :anEditor | anEditor editor selectedText asString ]
					equals: [ (aScripter model attributeNamed: #dummyMethod) selector allButLast ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRename_03_move_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordRename_02_shortcut.	"this positions the cursor before `:`"
	(aScripter keyPress: BlKeyboardKey arrowLeft) play.
	(aScripter keyPress: BlKeyboardKey arrowRight) play.

	self checkFor: aScripter refactoringPreviewButtonExists: false.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert cursor position';
				value: [ :anEditor | anEditor editor cursors positions ]
					equals: [ {(aScripter model attributeNamed: #dummyMethod) selector size - 1} ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor all selected';
				value: [ :anEditor | anEditor editor selectedText asString ] equals: [ '' ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRename_04_type [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordRename_03_move_cursor.

	(aScripter type: 'New') play.

	self checkFor: aScripter renameEditorExists: true.
	self checkFor: aScripter refactoringPreviewButtonExists: true.
	self checkFor: aScripter saveButtonEnabled: false.
	self checkFor: aScripter discardButtonExists: false.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert text';
				value: [ :anEditor | anEditor text asString ]
					equals: [ (aScripter model attributeNamed: #dummyMethod) selector allButLast , 'New' ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRename_05_click_preview [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordRename_04_type.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click refactoring preview button';
				id: GtSourceCoderEditorId;
				id: #previewCheckButton ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert that refactorings preview appeared';
				exists;
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRename_06_click_apply [
	<gtExample>
	| aScripter |
	aScripter := self forKeywordRename_05_click_preview.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click refactorings apply button';
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].

	self checkFor: aScripter renameEditorExists: false.
	self checkFor: aScripter refactoringPreviewButtonExists: false.
	self checkFor: aScripter sourceCodeIsModified: false.
	self checkFor: aScripter saveButtonEnabled: true.
	self checkFor: aScripter discardButtonExists: false.

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forKeywordRename_06_click_cancel [
	<gtExample>
	| scripter source method |
	scripter := self forKeywordRename_05_click_preview.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click cancel button';
				id: #'refactoring--cancelButton' ].

	self checkFor: scripter renameEditorExists: false.
	self checkFor: scripter refactoringPreviewButtonExists: false.
	self checkFor: scripter sourceCodeIsModified: false.
	self checkFor: scripter saveButtonEnabled: true.
	self checkFor: scripter discardButtonExists: false.

	scripter
		doStep: [ :s | 
			s
				id: GtSourceCoderEditorId;
				block: [ :each | 
					method := each textualCoderViewModel compiledMethod.
					source := each textualCoderViewModel sourceText asString.
					each scrollToPosition: source size ] ].
	4
		timesRepeat: [ scripter keyPress
				key: BlKeyboardKey arrowDown;
				play ].
	(scripter type: '""') play.

	scripter clickStep: [ :s | s id: GtMethodCoderSaveActionId ].

	self
		assert: (method methodClass >> method selector) sourceCode
		equals: source , '""'.

	^ scripter
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> forMoveVariableScope_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: (self moveVariableSource
								format: {'|temp|'.
										''}) ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> forMoveVariableScope_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forMoveVariableScope_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the variable node';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOfSubCollection: 'temp'.
					aSourceEditor selecter
						from: index - 1 to: index + 3;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> forMoveVariableScope_03_hover_move_variable_declaration [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forMoveVariableScope_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover protect';
				onSpaceRoot;
				id: #'context-menu--move-variable-declaration' ].

	^ aScripter
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> forMoveVariableScope_04_click_move_variable_declaration [
	<gtExample>
	| aScripter |
	aScripter := self forMoveVariableScope_03_hover_move_variable_declaration.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click move variable';
				onSpaceRoot;
				id: #'context-menu--move-variable-declaration' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | (GtPharoParser parse: aCoder currentSourceString) body ]
					equals: [ :aCoder | 
						GtPharoParser
							parse: (self moveVariableSource
									format: {''.
											'|temp|'})
							startingAt: GtPharoParser startingStateForMethodSequence ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> forMoveVariableToOuterScope_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: (self moveVariableSource
								format: {''.
										'|temp|'}) ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> forMoveVariableToOuterScope_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forMoveVariableToOuterScope_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the variable node';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOfSubCollection: 'temp'.
					aSourceEditor selecter
						from: index - 1 to: index + 3;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> forMoveVariableToOuterScope_03_hover_move_variable_declaration [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forMoveVariableToOuterScope_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover protect';
				onSpaceRoot;
				id: #'context-menu--move-to-outer-scope' ].

	^ aScripter
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> forMoveVariableToOuterScope_04_click_move_variable_declaration [
	<gtExample>
	| aScripter |
	aScripter := self forMoveVariableToOuterScope_03_hover_move_variable_declaration.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click move variable';
				onSpaceRoot;
				id: #'context-menu--move-to-outer-scope' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | (GtPharoParser parse: aCoder currentSourceString) body ]
					equals: [ :aCoder | 
						GtPharoParser
							parse: (self moveVariableSource
									format: {'|temp|'.
											''})
							startingAt: GtPharoParser startingStateForMethodSequence ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - protect inst var' }
GtPharoMethodCoderByScripterExamples >> forProtectInstVar_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				aCoder behavior realClass compile: 'foo ^self method1' classified: #testing.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: ('
	^ {1}' format: {(aCoder attributeNamed: #dummyMethod) anyInstVarName}) ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - protect inst var' }
GtPharoMethodCoderByScripterExamples >> forProtectInstVar_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forProtectInstVar_01_setup.

	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the variable node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 11 to: 12;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - protect inst var' }
GtPharoMethodCoderByScripterExamples >> forProtectInstVar_03_hover_protect_variable [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forProtectInstVar_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover protect';
				onSpaceRoot;
				id: #'context-menu--protect-variable' ].

	^ aScripter
]

{ #category : #'examples - protect inst var' }
GtPharoMethodCoderByScripterExamples >> forProtectInstVar_04_click_Protect_variable [
	<gtExample>
	| scripter |
	scripter := self forProtectInstVar_03_hover_protect_variable.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click protect variable';
				onSpaceRoot;
				id: #'context-menu--protect-variable' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].

	^ scripter
]

{ #category : #'examples - protect inst var' }
GtPharoMethodCoderByScripterExamples >> forProtectInstVar_05_execute_Protect_variable [
	<gtExample>
	| scripter class |
	scripter := self forProtectInstVar_04_click_Protect_variable.

	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self
		assert: (RBParser parseMethod: (class sourceCodeAt: #foo))
		equals: (RBParser parseMethod: 'foo ^instVar1').
	^ scripter
]

{ #category : #'examples - pull down variable' }
GtPharoMethodCoderByScripterExamples >> forPullDownVariable_01_setup [
	<gtExample>
	| aScripter rootClass |
	aScripter := self
			scripterForBlock: [ | method coder |
				environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 3.
				rootClass := environment anyDummyLeafClass.
				method := rootClass anyDummyUnaryMethod realMethod.

				coder := GtPharoMethodCoder forMethod: method.
				coder attributeNamed: #dummyEnvironment put: environment.
				coder attributeNamed: #dummyMethod put: rootClass anyDummyUnaryMethod.
				coder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method';
				action: [ :aCoder | 
					aCoder
						appendString: ('
	^ {1}' format: {rootClass realClass superclass allInstVarNames last}) ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - pull down variable' }
GtPharoMethodCoderByScripterExamples >> forPullDownVariable_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forPullDownVariable_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the variable';
				action: [ :aSourceEditor | 
					| index |
					index := (aSourceEditor text asString indexOfSubCollection: '^ ') + 1.
					aSourceEditor selecter
						from: index to: index + 8;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - pull down variable' }
GtPharoMethodCoderByScripterExamples >> forPullDownVariable_03_hover_pull_down [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forPullDownVariable_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover pull down variable';
				onSpaceRoot;
				id: #'context-menu--pull-down-variable' ].

	^ aScripter
]

{ #category : #'examples - pull down variable' }
GtPharoMethodCoderByScripterExamples >> forPullDownVariable_04_click_pull_down [
	<gtExample>
	| scripter |
	scripter := self forPullDownVariable_03_hover_pull_down.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click pull down variable';
				onSpaceRoot;
				id: #'context-menu--pull-down-variable' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString size.
						index to: index ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].

	^ scripter
]

{ #category : #'examples - pull down variable' }
GtPharoMethodCoderByScripterExamples >> forPullDownVariable_04_click_pull_down_when_another_method_has_reference [
	<gtExample>
	| scripter |
	scripter := self forPullDownVariable_03_hover_pull_down.

	scripter
		doStep: [ :s | 
			s
				label: 'Save another method';
				action: [ :aCoder | 
					aCoder behavior superclass
						compile: 'asdf ^ ' , aCoder behavior superclass allInstVarNames last
						classified: #accessing ];
				onModel ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Click pull down variable';
				onSpaceRoot;
				id: #'context-menu--pull-down-variable' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString size.
						index to: index ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].

	"Check error message exists"
	scripter
		checkStep: [ :s | 
			s
				exists;
				onSpaceRoot;
				// #refactoringMessages ].

	^ scripter
]

{ #category : #'examples - pull down variable' }
GtPharoMethodCoderByScripterExamples >> forPullDownVariable_05_execute_pull_down [
	<gtExample>
	| scripter class var |
	scripter := self forPullDownVariable_04_click_pull_down.
	class := scripter model behavior.
	var := class superclass instVarNames last.
	self assert: (class instVarNames includes: var) not.
	self assert: (class superclass instVarNames includes: var).
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self assert: (class instVarNames includes: var).
	self assert: (class superclass instVarNames includes: var) not.
	^ scripter
]

{ #category : #'examples - push down method' }
GtPharoMethodCoderByScripterExamples >> forPushDownMethod_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | rootClass method coder |
				environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 3.
				rootClass := environment anyDummyRootClass.
				method := rootClass anyDummyUnaryMethod realMethod.

				coder := GtPharoMethodCoder forMethod: method.
				coder attributeNamed: #dummyEnvironment put: environment.
				coder attributeNamed: #dummyMethod put: rootClass anyDummyUnaryMethod.
				coder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'Unique
	^ self printString' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - push down method' }
GtPharoMethodCoderByScripterExamples >> forPushDownMethod_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forPushDownMethod_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 0 to: 1;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - push down method' }
GtPharoMethodCoderByScripterExamples >> forPushDownMethod_03_hover_push_down_method [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forPushDownMethod_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover push down method';
				onSpaceRoot;
				id: #'context-menu--push-down-method' ].

	^ aScripter
]

{ #category : #'examples - push down method' }
GtPharoMethodCoderByScripterExamples >> forPushDownMethod_04_click_push_down_method [
	<gtExample>
	| aScripter |
	aScripter := self forPushDownMethod_03_hover_push_down_method.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click push up method';
				onSpaceRoot;
				id: #'context-menu--push-down-method' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString lines first size.
						index to: index ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - push down method' }
GtPharoMethodCoderByScripterExamples >> forPushDownMethod_05_execute_push_down_method [
	<gtExample>
	| scripter selector class |
	scripter := self forPushDownMethod_04_click_push_down_method.

	selector := scripter model selector.
	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self assert: (class includesSelector: selector) not.
	self assert: (class subclasses first includesSelector: selector).
	^ scripter
]

{ #category : #'examples - push up method' }
GtPharoMethodCoderByScripterExamples >> forPushUpMethodReferencesInstVars [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: OrderedCollection >> #find: ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 0 to: 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click push up method';
				onSpaceRoot;
				id: #'context-menu--push-up-method' ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Has warning message';
				onSpaceRoot;
				// BrMenuSteppedElement;
				// BrEditor;
				@ [ :each | '*Continuing will push up*' match: each text asString ] ].
	^ scripter
]

{ #category : #'examples - push up method' }
GtPharoMethodCoderByScripterExamples >> forPushUpMethod_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | coder dummyMethod method |
				environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 2.
				dummyMethod := environment anyDummyLeafClass anyDummyUnaryMethod.
				method := dummyMethod realMethod.
				coder := GtPharoMethodCoder forMethod: method.
				coder attributeNamed: #dummyEnvironment put: environment.
				coder attributeNamed: #dummyMethod put: dummyMethod.
				coder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ self printString' ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - push up method' }
GtPharoMethodCoderByScripterExamples >> forPushUpMethod_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forPushUpMethod_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 0 to: 7;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - push up method' }
GtPharoMethodCoderByScripterExamples >> forPushUpMethod_03_hover_push_up_method [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forPushUpMethod_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover push up method';
				onSpaceRoot;
				id: #'context-menu--push-up-method' ].

	^ aScripter
]

{ #category : #'examples - push up method' }
GtPharoMethodCoderByScripterExamples >> forPushUpMethod_04_click_push_up_method [
	<gtExample>
	| aScripter |
	aScripter := self forPushUpMethod_03_hover_push_up_method.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click push up method';
				onSpaceRoot;
				id: #'context-menu--push-up-method' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString lines first size.
						index to: index ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - push up method' }
GtPharoMethodCoderByScripterExamples >> forPushUpMethod_05_execute_push_up_method [
	<gtExample>
	| scripter selector class |
	scripter := self forPushUpMethod_04_click_push_up_method.
	selector := scripter model selector.
	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self assert: (class includesSelector: selector) not.
	self assert: (class superclass includesSelector: selector).
	^ scripter
]

{ #category : #'examples - push up variable' }
GtPharoMethodCoderByScripterExamples >> forPushUpVariable_01_setup [
	<gtExample>
	| aScripter rootClass |
	aScripter := self
			scripterForBlock: [ | env method coder |
				env := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 3.
				rootClass := env anyDummyLeafClass.
				method := rootClass anyDummyUnaryMethod realMethod.

				coder := GtPharoMethodCoder forMethod: method.
				coder attributeNamed: #dummyEnvironment put: env.
				coder attributeNamed: #dummyMethod put: rootClass anyDummyUnaryMethod.
				coder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type in a method';
				action: [ :aCoder | 
					aCoder
						appendString: ('
	^ {1}' format: {rootClass realClass allInstVarNames last}) ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - push up variable' }
GtPharoMethodCoderByScripterExamples >> forPushUpVariable_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forPushUpVariable_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the variable';
				action: [ :aSourceEditor | 
					| index |
					index := (aSourceEditor text asString indexOfSubCollection: '^ ') + 1.
					aSourceEditor selecter
						from: index to: index + 8;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - push up variable' }
GtPharoMethodCoderByScripterExamples >> forPushUpVariable_03_hover_push_up [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forPushUpVariable_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover push up variable';
				onSpaceRoot;
				id: #'context-menu--push-up-variable' ].

	^ aScripter
]

{ #category : #'examples - push up variable' }
GtPharoMethodCoderByScripterExamples >> forPushUpVariable_04_click_push_up [
	<gtExample>
	| scripter |
	scripter := self forPushUpVariable_03_hover_push_up.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click push up variable';
				onSpaceRoot;
				id: #'context-menu--push-up-variable' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString size.
						index to: index ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].

	^ scripter
]

{ #category : #'examples - push up variable' }
GtPharoMethodCoderByScripterExamples >> forPushUpVariable_05_execute_push_up [
	<gtExample>
	| scripter class var |
	scripter := self forPushUpVariable_04_click_push_up.

	class := scripter model behavior.
	var := class instVarNames last.
	self assert: (class instVarNames includes: var).
	self assert: (class superclass instVarNames includes: var) not.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self assert: (class instVarNames includes: var) not.
	self assert: (class superclass instVarNames includes: var).
	^ scripter
]

{ #category : #'examples - remove parameter' }
GtPharoMethodCoderByScripterExamples >> forRemoveParameter_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Type-in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: ('_Unique: unusedArg
	{1} := Set new' format: {(aCoder attributeNamed: #dummyMethod) anyInstVarName}) ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - remove parameter' }
GtPharoMethodCoderByScripterExamples >> forRemoveParameter_02_cursor [
	<gtExample>
	| aScripter |
	aScripter := self forRemoveParameter_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the parameter node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 18 to: 19;
						select ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - remove parameter' }
GtPharoMethodCoderByScripterExamples >> forRemoveParameter_03_hover_remove_parameter [
	<gtExample>
	| aScripter |
	aScripter := self openContextMenu: self forRemoveParameter_02_cursor.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover remove parameter';
				onSpaceRoot;
				id: #'context-menu--remove-parameter' ].
	aScripter
		checkStep: [ :s | 
			s
				label: 'Check remove parameter enabled';
				onSpaceRoot;
				id: #'context-menu--remove-parameter';
				value: [ :anElement | anElement isDisabled ] equals: false ].

	^ aScripter
]

{ #category : #'examples - remove parameter' }
GtPharoMethodCoderByScripterExamples >> forRemoveParameter_04_click_remove_parameter [
	<gtExample>
	| scripter |
	scripter := self forRemoveParameter_03_hover_remove_parameter.

	scripter
		clickStep: [ :s | 
			s
				label: 'Click remove parameter';
				onSpaceRoot;
				id: #'context-menu--remove-parameter' ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert there is no selected text';
				value: [ :aSourceEditor | aSourceEditor editor hasSelection ]
					equals: [ false ];
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := (aCoderEditor text asString indexOfSubCollection: 'unusedArg')
								+ 8.
						index to: index ];
				id: GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Open preview';
				// #previewCheckButton ].
	scripter
		assertStep: [ :s | 
			s
				onChildFromBlock: [ :element | 
					element parent
						allChildrenBreadthFirstDetect: [ :each | each id = GtRefactoringsPreviewAcceptId uniqueInstance ]
						ifFound: [ :each | each ]
						ifNone: [ self error: 'Apply button not found' ] ];
				value: [ :button | button isVisible ] equals: true ].

	^ scripter
]

{ #category : #'examples - remove parameter' }
GtPharoMethodCoderByScripterExamples >> forRemoveParameter_05_execute_remove_parameter [
	<gtExample>
	| scripter class selector |
	scripter := self forRemoveParameter_04_click_remove_parameter.
	selector := 'method1_Unique' asSymbol.
	class := scripter model behavior.
	self assert: (class includesSelector: selector) not.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self assert: (class includesSelector: selector).
	self assert: (class includesSelector: (selector , ':') asSymbol) not.
	^ scripter
]

{ #category : #'examples - split cascade' }
GtPharoMethodCoderByScripterExamples >> forSplitCascade_01_setup [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].
	scripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ (WriteStream on: String new) print: self; space; print: self identityHash; cr; print: self class; space; print: self class identityHash; contents' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Position the cursor';
				action: [ :aSourceEditor | 
					| index |
					index := (aSourceEditor text asString indexOfSubCollection: 'cr;') + 3.
					aSourceEditor selecter
						from: index to: index + 1;
						select ];
				id: GtSourceCoderEditorId ].

	^ scripter
]

{ #category : #'examples - split cascade' }
GtPharoMethodCoderByScripterExamples >> forSplitCascade_02_start [
	<gtExample>
	| scripter |
	scripter := self forSplitCascade_01_setup.
	self openContextMenu: scripter.
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover split cascade';
				onSpaceRoot;
				id: #'context-menu--split-cascade' ].
	scripter
		clickStep: [ :s | 
			s
				label: 'Click split cascade';
				onSpaceRoot;
				id: #'context-menu--split-cascade' ].
	^ scripter
]

{ #category : #'examples - split cascade' }
GtPharoMethodCoderByScripterExamples >> forSplitCascade_03_enter_variable [
	<gtExample>
	| scripter |
	scripter := self forSplitCascade_02_start.

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | 
						| index |
						index := aCoderEditor text asString indexOfSubCollection: '_ :='.
						index to: index ];
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor has focus';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert variable name editor source code';
				value: [ :aNameEditor | aNameEditor text asString ] equals: '_';
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert variable name editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	(scripter keyPress: BlKeyboardKey delete) play.
	(scripter keyPress: BlKeyboardKey backspace) play.
	(scripter type: 'temp') play.
	(scripter keyPress: BlKeyboardKey return) play.
	^ scripter
]

{ #category : #'examples - split cascade' }
GtPharoMethodCoderByScripterExamples >> forSplitCascade_04_check_results [
	<gtExample>
	| scripter |
	scripter := self forSplitCascade_03_enter_variable.


	scripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | RBParser parseMethod: aCoder currentSourceString ]
					equals: [ :aCoder | 
						RBParser
							parseMethod: 'method1
								| temp | 
								temp := WriteStream on: String new.
								temp print: self; space; print: self identityHash; cr.
								^temp print: self class; space; print: self class identityHash; contents' ];
				onModel ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						aCoderEditor text
							hasAttributeSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ] ]
					equals: false;
				id: GtSourceCoderEditorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is focused';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].
	^ scripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: (': anObject
	{1} := anObject.
	{1} := {1} + 42.'
								format: {(aCoder attributeNamed: #dummyMethod) anyInstVarName}) ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_02_select [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select part of the method to extract';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 42 to: 67;
						select ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert selected text';
				value: [ :aSourceEditor | aSourceEditor editor selectedText asString ]
					equals: [ '{1} := {1} + 42'
							format: {(aScripter model attributeNamed: #dummyMethod) anyInstVarName} ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_03_context_menu [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_02_select.
	aScripter
		secondaryClickStep: [ :s | 
			s
				label: 'Open context menu';
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_04_hover_extract_method [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_03_context_menu.

	aScripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover extract method';
				onSpaceRoot;
				id: GtMethodCoderExtractMethodContextMenuItemId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_05_click_extract_method [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_04_hover_extract_method.

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click extract method';
				onSpaceRoot;
				id: GtMethodCoderExtractMethodContextMenuItemId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'{1}: anObject
	{2} := anObject.
	self _'
							format: {(aCoder attributeNamed: #dummyMethod) selector.
									(aCoder attributeNamed: #dummyMethod) anyInstVarName} ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor has focus';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor source code';
				value: [ :aNameEditor | aNameEditor text asString ] equals: '_';
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor selected text';
				value: [ :aNameEditor | aNameEditor editor selectedText asString ]
					equals: '_';
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_06_type_method_name [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_05_click_extract_method.

	aScripter
		typeStep: [ :s | 
			s
				text: (self extractedUnaryMethodNameFor: aScripter model) ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_07_01_accept_with_enter [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_06_type_method_name.

	aScripter
		keyPressStep: [ :s | 
			s
				key: BlKeyboardKey return ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_08_preview_refactoring [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_07_01_accept_with_enter.	"Enter opens the preview"
	aScripter
		assertStep: [ :s | 
			s
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId;
				exists ].

	aScripter
		clickStep: [ :s | 
			s
				id: #previewCheckButton ].	"Click should close the preview"
	aScripter
		assertStep: [ :s | 
			s
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId;
				notExists ].

	aScripter
		clickStep: [ :s | 
			s
				id: #previewCheckButton ].

	aScripter
		assertStep: [ :s | 
			s
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId;
				exists ].

	^ aScripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> forUnaryExtraction_09_apply_refactoring [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryExtraction_08_preview_refactoring.

	aScripter refactorings
		assertInlinedRefactoringButtonWithDropdownPreviewExists;
		play.

	aScripter
		clickStep: [ :s | 
			s
				onSpaceRoot;
				id: GtRefactoringsPreviewAcceptId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute does not exist';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute class = GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ nil ];
				id: GtSourceCoderEditorId ].

	aScripter refactorings
		assertInlinedRefactoringButtonWithDropdownPreviewNotExists;
		play.

	self checkFor: aScripter sourceCodeIsModified: false.
	self checkFor: aScripter saveButtonEnabled: true.
	self checkFor: aScripter discardButtonExists: false.

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forUnaryMoveMethod_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: ': anObject
	^ anObject ' , thisContext method selector ];
				onModel ].

	aScripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forUnaryMoveMethod_02_select [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryMoveMethod_01_setup.
	aScripter
		doStep: [ :s | 
			s
				label: 'Select the variable';
				action: [ :aSourceEditor | 
					| index |
					index := (aSourceEditor text asString indexOfSubCollection: 'anObject') - 1.
					aSourceEditor selecter
						from: index to: index + 'anObject' size;
						select ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert selected text';
				value: [ :aSourceEditor | aSourceEditor editor selectedText asString ]
					equals: [ 'anObject' ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forUnaryMoveMethod_03_context_menu_move_method [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryMoveMethod_02_select.
	aScripter
		secondaryClickStep: [ :s | 
			s
				label: 'Open context menu';
				id: GtSourceCoderEditorId ].

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click move method';
				onSpaceRoot;
				id: #'context-menu--move-method' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'{1}: anObject
	^ anObject _' format: {(aCoder attributeNamed: #dummyMethod) selector} ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor has focus';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor source code';
				value: [ :aNameEditor | aNameEditor text asString ] equals: '_';
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor selected text';
				value: [ :aNameEditor | aNameEditor editor selectedText asString ]
					equals: '_';
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forUnaryMoveMethod_03_context_menu_move_method_and_enter_name [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryMoveMethod_02_select.
	aScripter
		secondaryClickStep: [ :s | 
			s
				label: 'Open context menu';
				id: GtSourceCoderEditorId ].

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click move method';
				onSpaceRoot;
				id: #'context-menu--move-method' ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert current source in coder model';
				value: [ :aCoder | aCoder currentSourceString gtRemoveEmptyLines ]
					equals: [ :aCoder | 
						'{1}: anObject
	^ anObject _' format: {(aCoder attributeNamed: #dummyMethod) selector} ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source code modified';
				satisfies: [ :aCoder | aCoder isModified ];
				onModel ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRenameEditorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor is not focused';
				satisfies: [ :aCoderEditor | aCoderEditor isFocused not ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert source editor has focus';
				satisfies: [ :aCoderEditor | aCoderEditor hasFocus ];
				id: GtSourceCoderEditorId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor source code';
				value: [ :aNameEditor | aNameEditor text asString ] equals: '_';
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor selected text';
				value: [ :aNameEditor | aNameEditor editor selectedText asString ]
					equals: '_';
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert method name editor has focus';
				satisfies: [ :aNameEditor | aNameEditor isFocused ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	(aScripter type: 'someNewMethodName') play.
	(aScripter keyPress: BlKeyboardKey return) play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert refactoring changes attribute';
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtRefactoringChangesAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | aCoderEditor text size to: aCoderEditor text size ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - move method' }
GtPharoMethodCoderByScripterExamples >> forUnaryMoveMethod_04_execute_move_method [
	<gtExample>
	| scripter |
	scripter := self forUnaryMoveMethod_03_context_menu_move_method_and_enter_name.
	[ scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check source updated';
				// GtSourceCoderEditorId;
				do: [ :each | 
					self
						assert: (RBParser parseMethod: each text asString)
						equals: (RBParser parseMethod: 'method1: anObject ^ anObject someNewMethodName') ] ].
	self assert: (self class includesSelector: #someNewMethodName) ]
		ensure: [ self class removeSelector: #someNewMethodName ].
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forUnaryRename_01_setup [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	aScripter
		clickStep: [ :s | 
			s
				label: 'Click on the coder editor to give it focus';
				id: GtSourceCoderEditorInnerId ].

	aScripter shortcut
		combination: BlKeyCombination arrowUp;
		id: GtSourceCoderEditorInnerId;
		play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert editor is focused';
				satisfies: [ :anEditorElement | anEditorElement isFocused ];
				id: GtSourceCoderEditorInnerId ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert cursor position';
				value: [ :anEditorElement | anEditorElement editor cursors positions ]
					equals: [ #(0) ];
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> forUnaryRename_02_shortcut [
	<gtExample>
	| aScripter |
	aScripter := self forUnaryRename_01_setup.

	aScripter shortcut
		combination: BlKeyCombination primaryR;
		id: GtSourceCoderEditorInnerId;
		play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor exists';
				exists;
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert rename editor all selected';
				value: [ :anEditor | anEditor editor selectedText asString ]
					equals: [ (aScripter model attributeNamed: #dummyMethod) selector ];
				id: GtSourceCoderEditorId;
				onBreadthFirstChildOfClass: GtRenameEditor ].

	^ aScripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_01_setup [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder
					forClass: Object
					source: 'exampleMethod
	| x |
	x:=1+2.
	^x' ].
	scripter
		checkStep: [ :s |
			s
				label: 'Check initial source';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ]
					equals: [ 'exampleMethod
	| x |
	x:=1+2.
	^x' ] ].
	^ scripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_02_select [
	<gtExample>
	| scripter |
	scripter := self formatMethodCoder_01_setup.
	scripter
		doStep: [ :s |
			s
				label: 'Select x:=1+2';
				id: GtSourceCoderEditorId;
				action: [ :aSourceEditor | aSourceEditor editor select: 22 to: 28 ] ].
	scripter
		assertStep: [ :s |
			s
				label: 'Assert selected text is x:=1+2';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: 'x:=1+2' ].
	^ scripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_03_format [
	<gtExample>
	| scripter |
	scripter := self formatMethodCoder_02_select.
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftF;
		play.
	scripter
		assertStep: [ :s |
			s
				label: 'Assert selection adapted to formatted text';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: 'x := 1 + 2' ].
	^ scripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_04_formatWithoutSelection [
	<gtExample>
	| scripter |
	scripter := self formatMethodCoder_01_setup.
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftF;
		play.
	scripter
		assertStep: [ :s |
			s
				label: 'Assert no selection after format without selection';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor hasSelection ] equals: false ].
	scripter
		assertStep: [ :s |
			s
				label: 'Assert source is formatted';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ]
					equals: 'exampleMethod
	| x |
	x := 1 + 2.
	^ x' ].
	^ scripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_05_formatAlreadyFormatted [
	<gtExample>
	| scripter formattedSource |
	formattedSource := (RBParser
			parseMethod: 'exampleMethod
	| x |
	x:=1+2.
	^x') formattedCode.
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forClass: Object source: formattedSource ].
	scripter
		doStep: [ :s |
			s
				label: 'Select x := 1 + 2';
				id: GtSourceCoderEditorId;
				action: [ :aSourceEditor | aSourceEditor editor select: 22 to: 32 ] ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftF;
		play.
	scripter
		assertStep: [ :s |
			s
				label: 'Assert selection unchanged after formatting already-formatted code';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: 'x := 1 + 2' ].
	^ scripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_06_formatWithPartialSelection [
	<gtExample>
	| scripter |
	scripter := self formatMethodCoder_01_setup.
	scripter
		doStep: [ :s |
			s
				label: 'Select +2';
				id: GtSourceCoderEditorId;
				action: [ :aSourceEditor | aSourceEditor editor select: 26 to: 28 ] ].
	scripter
		assertStep: [ :s |
			s
				label: 'Assert selected text before format';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: '+2' ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftF;
		play.
	scripter
		assertStep: [ :s |
			s
				label: 'Assert selection snaps to message node after format';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: '+ 2' ].
	^ scripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_07_formatWithMidTokenSelection [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder
					forClass: Object
					source: 'exampleMethod
    | test1 test2 test3 test4 test5a test6 |
    test1 := 1. test2 := 2.  test3 := 3.   test4 := 4.    test5a := 5.    test6 := 6' ].
	scripter
		doStep: [ :s |
			s
				label: 'Select est5 (5th)';
				id: GtSourceCoderEditorId;
				action: [ :aSourceEditor | aSourceEditor editor select: 118 to: 122 ] ].
	scripter
		assertStep: [ :s |
			s
				label: 'Assert selected text before format';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: 'est5' ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftF;
		play.
	scripter
		assertStep: [ :s |
			s
				label: 'Assert selection snaps to same "est5" after format';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: 'est5' ].
	^ scripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_08_formatAddsTokens [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder
					forClass: Object
					source: 'exampleMethod
			^ #||' ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select 2nd |';
				id: GtSourceCoderEditorId;
				action: [ :aSourceEditor | aSourceEditor editor select: 21 to: 22 ] ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert selected text before format';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: '|' ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftF;
		play.
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert selection snaps around the now added '' between # and |';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: '|' ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert selection snaps around the |';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: '|' ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert selection is around the second |';
				id: GtSourceCoderEditorId;
				value: [ :each | 
						| index |
						index := each editor selection indices first.
						(each editor text at: index - 1) asString ]
					equals: '|' ].
	^ scripter
]

{ #category : #'examples - format selection' }
GtPharoMethodCoderByScripterExamples >> formatMethodCoder_09_formatRemovesTokens [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder
					forClass: Object
					source: 'exampleMethod
			^ (1 + 2) + 3' ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select 2)';
				id: GtSourceCoderEditorId;
				action: [ :aSourceEditor | aSourceEditor editor select: 24 to: 26 ] ].
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert selected text before format';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: '2)' ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftF;
		play.
	scripter
		assertStep: [ :s | 
			s
				label: 'Assert selection reduces only to the 2, since the ) disappeared';
				id: GtSourceCoderEditorId;
				value: [ :each | each editor selectedText asString ] equals: '2' ].
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> hoverButton: aString index: anInteger in: scripter [
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover editor';
				on: GtRenameEditor index: anInteger ].
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover move button ' , aString;
				// (aString , '-' , anInteger printString) asSymbol ].
	self
		checkHighlighted: anInteger
		includeKeyword: (aString includesSubstring: 'keyword')
		in: scripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> initializeDummyOneObject [
	GtPharoDummyOneObject instA: 72.
	GtPharoDummyOneObject varA: 144
]

{ #category : #'examples - inline forward view' }
GtPharoMethodCoderByScripterExamples >> inlineForwardView [
	<gtExample>
	| scripter count found changes |
	scripter := self
			scripterForBlock: [ | aCoder |
				aCoder := GtPharoMethodCoderExamples new forUnaryInstanceMethod.
				environment := aCoder attributeNamed: #dummyEnvironment.
				aCoder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'For: aView
	<gtView>
	^ aView forward
		title: ''Contents'';
		priority: 15;
		object: [ GtPharoParser parse: ''seven ^ 3 + 4'' ];
		view: #gtParentsFor:' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the assignment node';
				action: [ :aSourceEditor | 
					| size |
					size := aSourceEditor text size.
					aSourceEditor selecter
						from: size - 1 to: size;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click inline temp';
				onSpaceRoot;
				id: #'context-menu--inline-gtView' ].

	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				// #classPicker ].


	(scripter keyPress: BlKeyboardKey arrowDown) play.

	count := 0.
	found := false.

	[ found or: [ count > 20 ] ]
		whileFalse: [ scripter
				doStep: [ :s | 
					s
						onSpaceRoot;
						// #classList;
						block: [ :list | found := list selectedItems first = SmaCCParseNode ] ].
			found ifFalse: [ (scripter keyPress: BlKeyboardKey arrowDown) play ].
			count := count + 1 ].

	(scripter keyPress: BlKeyboardKey return) play.

	scripter
		clickStep: [ :s | 
			s
				label: 'Open refactoring';
				// #previewCheckButton ].

	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// #refactoringException;
				block: [ :each | self assert: each visibility equals: BlVisibility gone ] ].
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// GtChangesElement;
				block: [ :each | changes := each changes ] ].
	changes gtAllChanges
		detect: [ :each | each isKindOf: RBAddMethodChange ]
		ifNone: [ self error: 'change not found' ].

	^ scripter
]

{ #category : #'examples - inline message send' }
GtPharoMethodCoderByScripterExamples >> inlineMessageFromComponentEnterOpensPreview [
	<gtExample>
	| scripter |
	scripter := self startInlineMessageFromComponent.

	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				// #classPicker ].


	(scripter keyPress: BlKeyboardKey return) play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Check preview is showing';
				exists;
				onSpaceRoot;
				// GtRefactoringsElement ].
	^ scripter
]

{ #category : #'examples - inline message send' }
GtPharoMethodCoderByScripterExamples >> inlineMessageFromComponentExecution [
	<gtExample>
	| scripter found count changes |
	scripter := self startInlineMessageFromComponent.

	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				// #classPicker ].


	(scripter keyPress: BlKeyboardKey arrowDown) play.

	count := 0.
	found := false.

	[ found or: [ count > 20 ] ]
		whileFalse: [ scripter
				doStep: [ :s | 
					s
						onSpaceRoot;
						// #classList;
						block: [ :list | found := list selectedItems first = OrderedCollection ] ].
			found ifFalse: [ (scripter keyPress: BlKeyboardKey arrowDown) play ].
			count := count + 1 ].

	(scripter keyPress: BlKeyboardKey return) play.

	scripter
		clickStep: [ :s | 
			s
				label: 'Open refactoring';
				// #previewCheckButton ].

	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	"scripter
		clickStep: [ :s | 
			s
				label: 'Expand preview';
				onSpaceRoot;
				// GtChangesElement;
				// #triangle ]."
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// GtChangesElement;
				block: [ :each | changes := each changes ] ].
	changes gtAllChanges
		detect: [ :each | 
			(each isKindOf: RBAddMethodChange)
				and: [ each changeClassName = #OrderedCollection ] ]
		ifNone: [ self error: 'change not found' ].

	^ scripter
]

{ #category : #'examples - inline message send' }
GtPharoMethodCoderByScripterExamples >> inlineMessageFromComponentInteraction [
	<gtExample>
	| scripter selectionIndex |
	scripter := self startInlineMessageFromComponent.

	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				// #classPicker ].


	(scripter keyPress: BlKeyboardKey arrowDown) play.

	scripter
		checkStep: [ :s | 
			s
				exists;
				onSpaceRoot;
				// #classList ].

	(scripter keyPress: BlKeyboardKey escape) play.

	scripter
		checkStep: [ :s | 
			s
				notExists;
				onSpaceRoot;
				// #classList ].

	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				// #classPicker ].

	(scripter keyPress: BlKeyboardKey arrowDown) play.

	scripter
		checkStep: [ :s | 
			s
				exists;
				onSpaceRoot;
				// #classList ].

	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// #classList;
				block: [ :list | selectionIndex := list selectedIndices first ] ].

	(scripter keyPress: BlKeyboardKey arrowDown) play.
	(scripter keyPress: BlKeyboardKey return) play.
	selectionIndex := selectionIndex + 1.

	scripter
		checkStep: [ :s | 
			s
				notExists;
				onSpaceRoot;
				// #classList ].

	(scripter keyPress: BlKeyboardKey arrowDown) play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Check initial selection';
				onSpaceRoot;
				// #classList;
				do: [ :list | self assert: list selectedIndices first equals: selectionIndex ] ].

	(scripter keyPress: BlKeyboardKey arrowDown) play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Check initial selection';
				onSpaceRoot;
				// #classList;
				do: [ :list | self assert: list selectedIndices first equals: selectionIndex + 1 ] ].

	(scripter keyPress: BlKeyboardKey escape) play.

	(scripter keyPress: BlKeyboardKey arrowDown) play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Check selection did not change';
				onSpaceRoot;
				// #classList;
				do: [ :list | self assert: list selectedIndices first equals: selectionIndex ] ].

	(scripter keyPress: BlKeyboardKey escape) play.

	scripter
		checkStep: [ :s | 
			s
				notExists;
				onSpaceRoot;
				// #classList ].

	scripter
		checkStep: [ :s | 
			s
				hasFocus;
				// #classPicker ].

	(scripter keyPress: BlKeyboardKey escape) play.

	scripter
		checkStep: [ :s | 
			s
				notExists;
				onSpaceRoot;
				// #classPicker ].

	^ scripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> insertedText [
	<gtExample>
	^ String
		streamContents: [ :aStream | 
			1
				to: 12
				do: [ :anIndex | 
					aStream
						nextPutAll: OSPlatform current lineEnding;
						print: anIndex;
						nextPutAll: '.' ] ]
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> isNodeHighlight: anAttribute [
	"Answer whether anAttribute is the highlight that coders add to the selected AST node"

	^ anAttribute class = BlTextHighlightAttribute
		and: [ anAttribute paint = GtSmalltalkSourceCoder nodeHighlightColor ]
]

{ #category : #'examples - support' }
GtPharoMethodCoderByScripterExamples >> isolatedChangeManagerDuring: aBlock [
	"Evaluate aBlock with an isolated change manager.
	The dummy environment is removed before the global change manager is restored,
	so that neither the example nor its clean up affects the global undo/redo history"

	^ GtRefactoryChangeManager
		isolatedInstanceDuring: [ :aChangeManager |
			[ aBlock cull: aChangeManager ]
				ensure: [ self cleanUp.
					environment := nil ] ]
]

{ #category : #'examples - basic' }
GtPharoMethodCoderByScripterExamples >> methodCoder [
	<gtExample>
	| aScripter |
	aScripter := self scripter.
	aScripter set
		model: [ self basicMethodCoder ];
		play.
	^ aScripter
]

{ #category : #'coder - method' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementInMethodsCoderSpawnReceiverBehavior [
	"A methods coder over explicit methods has no object. Clicking the receiver behavior in one of its method coders should spawn the method, not UndefinedObject, and the spawned tool should build."

	<gtExample>
	| aScripter aMethod |
	aMethod := self methodWithTwoObjectMethodOne.
	aScripter := self
			scripterForBlock: [ (GtPharoMethodsCoder forItems: { aMethod }) asCoderViewModel coderUIModels first ].

	aScripter methodCoder
		clickOnHeaderMethodReceiverBehavior;
		play.

	aScripter assertStep: [ :s |
		s
			label: 'Assert spawn event contained a method coder tool on the method, and the tool builds';
			satisfies: [ :theScripter |
				theScripter events reversed
					detectEventOfClass: GtPhlowObjectToSpawn
					ifFound: [ :theEvent |
						theEvent object == aMethod
							and: [ (theEvent tool isKindOf: GtMethodCoderTool)
								and: [ theEvent tool asElement notNil ] ] ]
					ifNone: [ false ] ];
			onScripter ].

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithAnotherExampleCallingSuperclassExample [
	"See https://github.com/feenkcom/gtoolkit/issues/4306.
	Ensure expanded embedded example is executable."

	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithAnotherExampleCallingSuperclassExample ].

	aScripter methodCoder
		mouseMoveOver;
		assertCompiledMethodIs: GtPharoDummyTwoObject >> #anotherExampleCallingSuperclassExample;
		assertExplicitReceiverClassIs: GtPharoDummyTwoObject;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertSelfObjectIs: nil;
		assertMethodExpandersCountIs: 1;
		coderModelDo: [ :aCoder | 
			| anExample |
			anExample := aCoder example.
			self assert: anExample receiverClass equals: GtPharoDummyTwoObject.
			self assert: anExample methodClass equals: GtPharoDummyTwoObject ];
		clickOnMethodCoderExpander: 1
			insideDo: [ :aStep | 
				aStep
					mouseMoveOver;
					assertCompiledMethodIs: GtPharoDummyOneObject >> #successfulExample;
					assertSelfObjectIs: nil;
					assertExplicitReceiverClassIs: GtPharoDummyTwoObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
					assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
					assertMethodExpandersCountIs: 2;
					coderModelDo: [ :aCoder | 
						| anExample |
						aCoder methodBehavior
							ifRealSubclassBehaviorSameAsRealBehaviorDo: [ :aSubclassBehavior :aMethodBehavior | self assert: aSubclassBehavior equals: GtPharoDummyOneObject ]
							ifDifferentDo: [ :aSubclassBehavior :aMethodBehavior | 
								AssertionFailure
									signal: ('Subclass behavior must not be different from the method behavior: {1} ~= {2}'
											format: {aSubclassBehavior.
													aMethodBehavior}) ]
							ifAbsent: [ AssertionFailure signal: 'Real method behavior must exist' ].

						anExample := aCoder example.
						self assert: anExample receiverClass equals: GtPharoDummyTwoObject.
						self assert: anExample methodClass equals: GtPharoDummyOneObject.
						self assert: anExample run returnValue equals: 4.4 ];
					clickOnPlayAndInspectExampleButton;
					coderModelDo: [ :aCoder | 
						self
							assert: aCoder example hasResult
							description: [ 'Coder example must have result' ].
						self assert: aCoder example result returnValue equals: 4.4 ] ];
		play.

	^ aScripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithClassSideMethodInstA [
	<gtExample>
	<after: #cleanDummyOneObject>
	| aScripter |
	aScripter := self
			scripterForBlock: [ self methodCoderWithClassSideMethodInstA asCoderViewModel ].

	self initializeDummyOneObject.

	aScripter methodCoder
		assertSelfObjectIs: nil;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject class;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertPlayAndInspectActionExists;
		assertPlayAndInspectExampleActionNotExists;
		select: 'instA' from: 9 to: 14;
		printIt;
		assertPrintItString: GtPharoDummyOneObject instA printString;
		play.
		
	^ aScripter
]

{ #category : #'coder - method' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithClassSideMethodInstA_SelfObjectSpawnReceiverBehavior [
	<gtExample>
	| aScripter anObject |
	anObject := GtPharoDummyOneObject new.
	aScripter := self methodCoderElementWithClassSideMethodInstA.

	aScripter doStep: [ :s |
		s
			label: 'Add self object to coder view model';
			action: [ :aCoderViewModel | aCoderViewModel selfObject: anObject ];
			onModel ].

	aScripter methodCoder
		assertSelfObjectIs: anObject;
		clickOnHeaderMethodReceiverBehavior;
		play.

	aScripter assertStep: [ :s |
			s
				label: 'Assert spawn event contained method coder tool';
				satisfies: [ :theScripter |
					| expectedMethod |
					expectedMethod := self methodWithClassSideMethodInstA.
					theScripter events reversed
						detectEventOfClass: GtPhlowObjectToSpawn
						ifFound: [ :theEvent |
							(theEvent object == expectedMethod) and: [ theEvent tool isKindOf: GtMethodCoderTool ] ]
						ifNone: [ false ] ];
				onScripter ].

	^ aScripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithClassSideMethodVarA [
	<gtExample>
	<noTest>
	<after: #cleanDummyOneObject>
	| aScripter |
	aScripter := self
			scripterForBlock: [ self methodCoderWithClassSideMethodVarA asCoderViewModel ].

	self initializeDummyOneObject.

	aScripter methodCoder
		assertSelfObjectIs: nil;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject class;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertPlayAndInspectActionExists;
		assertPlayAndInspectExampleActionNotExists;
		select: 'VarA' from: 8 to: 12;
		printIt;
		assertPrintItString: GtPharoDummyOneObject varA printString;
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithFailingExample [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ self methodCoderWithFailingExample asCoderViewModel ].

	aScripter 
		unfoldedInitialStylingPlay: [ :aStep |
			aStep methodCoder
				mouseMoveOver;
				assertSelfObjectIs: nil;
				assertExplicitReceiverClassIs: GtPharoDummyTwoObject;
				assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
				assertHeaderMethodDefiningBehaviorIsNotVisible;
				assertPlayAndInspectActionNotExists;
				assertPlayAndInspectExampleActionExists;
				assertMethodExpandersCountIs: 1;
				clickOnPlayAndInspectExampleButton;
				assertExampleReturnValueIsKindOf: AssertionFailure;
				assertExampleAssertionHighlightFrom: 94 to: 112;
				clickOnMethodCoderExpander: 1
					insideDo: [ :stepA | 
						stepA
							assertSelfObjectIs: nil;
							assertExplicitReceiverClassIs: GtPharoDummyTwoObject;
							assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
							assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
							assertParentExampleValueIsKindOf: AssertionFailure;
							assertExampleAssertionHighlightFrom: 174 to: 238;
							assertMethodExpandersCountIs: 4;
							assertBindingIsNotDefined: #aValue;
							assertPlayAndInspectActionNotExists;
							assertPlayAndInspectExampleActionNotExists ] ].

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithFiveObjectSum21Reference [
	"See https://github.com/feenkcom/gtoolkit/issues/4306#issuecomment-2663548829.
	Ensure expanded methods have meanigful compile behaviors."
	
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithFiveObjectSum21Reference. ].

	aScripter methodCoder
		assertCompiledMethodIs: GtPharoDummyFiveObject class>>#sum21Reference;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyFiveObject class;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertSelfObjectIs: nil;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :aStep | 
				aStep
					assertCompiledMethodIs: GtPharoDummyTwoObject class>>#sum21Reference;
					assertSelfObjectIs: GtPharoDummyTwoObject;
					assertExplicitReceiverClassIs: GtPharoDummyTwoObject class;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject class;
					assertHeaderMethodDefiningBehaviorIsNotVisible;
					assertMethodExpandersCountIs: 1;
					coderModelDo: [ :aCoder | 
						aCoder methodBehavior 
							ifRealSubclassBehaviorSameAsRealBehaviorDo: [ :aSubclassBehavior :aMethodBehavior | 
								self assert: aSubclassBehavior equals: GtPharoDummyTwoObject class ]
							ifDifferentDo: [ :aSubclassBehavior :aMethodBehavior | 
								AssertionFailure signal: (
									'Subclass behavior must not be different from the method behavior: {1} ~= {2}' 
										format: { aSubclassBehavior. aMethodBehavior } ) ]
							ifAbsent: [ 
								AssertionFailure signal: 'Real method behavior must exist' ] ];
					coderViewModelDo: [ :aCoder | 
						| someBehaviors |
						someBehaviors := aCoder availableCompilationBehaviorSources toArray wait.
						self assert: someBehaviors size equals: 1.
						self assert: someBehaviors first behavior equals: GtPharoDummyTwoObject class ] ];
		play.

	^ aScripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithInstanceSideMethodInstA [
	<gtExample>
	<noTest>
	<after: #cleanDummyOneObject>
	| aScripter |
	self initializeDummyOneObject.

	aScripter := self
			scripterForBlock: [ | aCoderViewModel |
				aCoderViewModel := self methodCoderWithInstanceSideMethodInstA asCoderViewModel.
				aCoderViewModel ].
				
	aScripter methodCoder
		assertSelfObjectIs: nil;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertPlayAndInspectActionNotExists;
		assertPlayAndInspectExampleActionNotExists;
		select: 'instA' from: 9 to: 14;
		printIt;
		flag: 'The print-it value should be either nil or undeclared temp error. The existing behavior is not correct.';
		assertPrintItString: GtPharoDummyOneObject instA printString;
		play.

	^ aScripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithInstanceSideMethodInstA_SelfObject [
	<gtExample>
	<after: #cleanDummyOneObject>
	| aScripter anObject |
	anObject := self dummyOneObject.
	self initializeDummyOneObject.

	aScripter := self
			scripterForBlock: [ | aCoderViewModel |
				aCoderViewModel := self methodCoderWithInstanceSideMethodInstA asCoderViewModel.
				aCoderViewModel selfObject: anObject.
				aCoderViewModel ].
				
	aScripter methodCoder
		assertSelfObjectIs: anObject;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertPlayAndInspectActionExists;
		assertPlayAndInspectExampleActionNotExists;
		select: 'instA'
			from: 9
			to: 14;
		printIt;
		assertPrintItString: 12 printString;
		play.

	^ aScripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithInstanceSideMethodVarA [
	<gtExample>
	<noTest>
	<after: #cleanDummyOneObject>
	| aScripter |
	self initializeDummyOneObject.

	aScripter := self
			scripterForBlock: [ | aCoderViewModel |
				aCoderViewModel := self methodCoderWithInstanceSideMethodVarA asCoderViewModel.
				aCoderViewModel ].
				
	aScripter methodCoder
		assertSelfObjectIs: nil;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertPlayAndInspectActionNotExists;
		assertPlayAndInspectExampleActionNotExists;
		select: 'VarA' from: 8 to: 12;
		printIt;
		assertPrintItString: GtPharoDummyOneObject varA printString;
		play.

	^ aScripter
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithInstanceSideMethodVarA_SelfObject [
	<gtExample>
	<noTest>
	<after: #cleanDummyOneObject>
	| aScripter anObject |
	anObject := self dummyOneObject.
	self initializeDummyOneObject.

	aScripter := self
			scripterForBlock: [ | aCoderViewModel |
				aCoderViewModel := self methodCoderWithInstanceSideMethodVarA asCoderViewModel.
				aCoderViewModel selfObject: anObject.
				aCoderViewModel ].
				
	aScripter methodCoder
		assertSelfObjectIs: anObject;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertPlayAndInspectActionExists;
		assertPlayAndInspectExampleActionNotExists;
		select: 'VarA' from: 8 to: 12;
		printIt;
		assertPrintItString: GtPharoDummyOneObject varA printString;
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithOneObjectMethodSumOneTwoOnSelfArgument [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ self methodCoderWithOneObjectMethodSumOneTwoOnSelfArgument asCoderViewModel ].

	aScripter methodCoder
		assertSelfObjectIs: nil;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertPlayAndInspectActionNotExists;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :stepA | 
				stepA
					assertSelfObjectIs: nil;
					assertExplicitReceiverClassIs: GtPharoDummyOneObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject;
					assertHeaderMethodDefiningBehaviorIsNotVisible;
					assertMethodExpandersCountIs: 1;
					assertBindingIsNotDefined: #anObject;
					assertPlayAndInspectActionNotExists ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithOneObjectMethodSumOneTwoOnSelfArgumentWithExplicitProviderClass [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder | 
				aCoder := self methodCoderWithOneObjectMethodSumOneTwoOnSelfArgument.
				aCoder explicitReceiverClass: GtPharoDummyThreeObject.
				aCoder asCoderViewModel ].

	aScripter methodCoder
		assertSelfObjectIs: nil;
		assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
		assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
		assertPlayAndInspectActionNotExists;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :stepA | 
				stepA
					assertSelfObjectIs: nil;
					assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
					assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
					assertMethodExpandersCountIs: 1;
					assertBindingIsNotDefined: #anObject;
					assertPlayAndInspectActionNotExists ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithOneObjectMethodSumOneTwoOnSuperArgument [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ self methodCoderWithOneObjectMethodSumOneTwoOnSuperArgument asCoderViewModel ].

	aScripter methodCoder
		assertSelfObjectIs: nil;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertPlayAndInspectActionNotExists;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :stepA | 
				stepA
					assertSelfObjectIs: nil;
					assertExplicitReceiverClassIs: GtPharoDummyOneObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyOneObject;
					assertHeaderMethodDefiningBehaviorIsNotVisible;
					assertMethodExpandersCountIs: 1;
					assertBindingIsNotDefined: #anObject;
					assertPlayAndInspectActionNotExists ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithSubclassBehaviorWithAnotherExampleCallingSuperclassExample [
	"See https://github.com/feenkcom/gtoolkit/issues/4306.
	Ensure expanded embedded example is executable."

	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self
						methodCoderWithSubclassBehaviorWithAnotherExampleCallingSuperclassExample ].

	aScripter methodCoder
		mouseMoveOver;
		assertCompiledMethodIs: GtPharoDummyTwoObject >> #anotherExampleCallingSuperclassExample;
		assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
		assertHeaderMethodDefiningBehaviorIs: GtPharoDummyTwoObject;
		assertSelfObjectIs: nil;
		assertMethodExpandersCountIs: 1;
		coderModelDo: [ :aCoder | 
			| anExample |
			anExample := aCoder example.
			self assert: anExample receiverClass equals: GtPharoDummyThreeObject.
			self assert: anExample methodClass equals: GtPharoDummyTwoObject ];
		clickOnMethodCoderExpander: 1
			insideDo: [ :aStep | 
				aStep
					mouseMoveOver;
					assertCompiledMethodIs: GtPharoDummyOneObject >> #successfulExample;
					assertSelfObjectIs: nil;
					assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
					assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
					assertMethodExpandersCountIs: 2;
					coderModelDo: [ :aCoder | 
						| anExample |
						aCoder methodBehavior
							ifRealSubclassBehaviorSameAsRealBehaviorDo: [ :aSubclassBehavior :aMethodBehavior | 
								AssertionFailure
									signal: ('Subclass behavior must be different from the method behavior: {1} ~= {2}'
											format: {aSubclassBehavior.
													aMethodBehavior}) ]
							ifDifferentDo: [ :aSubclassBehavior | self assert: aSubclassBehavior equals: GtPharoDummyThreeObject ]
							ifAbsent: [ AssertionFailure signal: 'Real method behavior must exist' ].

						anExample := aCoder example.
						self assert: anExample receiverClass equals: GtPharoDummyThreeObject.
						self assert: anExample methodClass equals: GtPharoDummyOneObject.
						self assert: anExample run returnValue equals: 4.4 ];
					clickOnPlayAndInspectExampleButton;
					coderModelDo: [ :aCoder | 
						self
							assert: aCoder example hasResult
							description: [ 'Coder example must have result' ].
						self assert: aCoder example result returnValue equals: 4.4 ] ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithTwoObjectAndMethodAnotherNumber [
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ self methodCoderWithTwoObjectAndMethodAnotherNumber asCoderViewModel ].

	aScripter
		methodCoderStep: [ :s | 
			s
				assertMethodExpandersCountIs: 1;
				assertSelfObjectIs: nil;
				clickOnMethodCoderExpander: 1
					insideDo: [ :selfNumberStep | 
						selfNumberStep
							assertMethodExpandersCountIs: 7;
							assertSelfObjectIs: nil ] ].

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithTwoObjectAndMethodAnotherNumberAndSelfObject [
	<gtExample>
	| aScripter aSelfObject |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithTwoObjectAndMethodAnotherNumber.
				aCoder asCoderViewModel selfObject: (aSelfObject := aCoder behavior new) ].

	aScripter methodCoder
		mouseMoveOver;
		assertMethodExpandersCountIs: 1;
		assertSelfObjectIs: aSelfObject;
		assertTargetBehaviorIs: aSelfObject class;
		assertExplicitReceiverClassIs: nil;
		assertPlayAndInspectActionExists;
		clickOnPlayAndInspectButton;
		clickOnMethodCoderExpander: 1
			insideDo: [ :stepSelfNumber | 
				stepSelfNumber
					mouseMoveOver;
					assertMethodExpandersCountIs: 7;
					assertSelfObjectIs: aSelfObject;
					assertTargetBehaviorIs: aSelfObject class;
					assertExplicitReceiverClassIs: aSelfObject class;
					assertPlayAndInspectActionExists;
					clickOnPlayAndInspectButton;
					clickOnMethodCoderExpander: 1
						insideDo: [ :stepSuperNumber | 
							stepSuperNumber
								mouseMoveOver;
								assertMethodExpandersCountIs: 1;
								assertSelfObjectIs: aSelfObject;
								assertTargetBehaviorIs: aSelfObject class superclass;
								assertExplicitReceiverClassIs: aSelfObject class;
								assertPlayAndInspectActionExists;
								clickOnPlayAndInspectButton;
								clickOnMethodCoderExpander: 1
									insideDo: [ :stepSelfOne | 
										stepSelfOne
											mouseMoveOver;
											assertMethodExpandersCountIs: 1;
											assertSelfObjectIs: aSelfObject;
											assertTargetBehaviorIs: aSelfObject class;
											assertExplicitReceiverClassIs: aSelfObject class;
											assertPlayAndInspectActionExists;
											clickOnPlayAndInspectButton ] ];
					clickOnMethodCoderExpander: 2
						insideDo: [ :stepSelfOne | 
							stepSelfOne
								mouseMoveOver;
								assertMethodExpandersCountIs: 1;
								assertSelfObjectIs: aSelfObject;
								assertTargetBehaviorIs: aSelfObject class;
								assertExplicitReceiverClassIs: aSelfObject class;
								assertPlayAndInspectActionExists;
								clickOnPlayAndInspectButton ] ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithTwoObjectMethodCallMethodWithSubclassResponsibility [
	"Related to https://github.com/feenkcom/gtoolkit/issues/4306#issuecomment-2671710301.
	For expanded subclass responsibility methods, users might want to save changes in such
	methods into its subclass (provider behavior)."
	
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithTwoObjectMethodCallMethodWithSubclassResponsibility. ].

	aScripter methodCoder
		assertCompiledMethodIs: GtPharoDummyTwoObject>>#callMethodWithSubclassResponsibility;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
		assertHeaderMethodReceiverBehaviorIsVisible;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertSelfObjectIs: nil;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :aStep | 
				aStep
					assertCompiledMethodIs: GtPharoDummyOneObject>>#methodWithSubclassResponsibility;
					assertSelfObjectIs: nil;
					assertExplicitReceiverClassIs: GtPharoDummyTwoObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
					assertHeaderMethodDefiningBehaviorIsVisible;
					assertHeaderMethodReceiverBehaviorIsVisible;
					assertMethodExpandersCountIs: 1;
					coderModelDo: [ :aCoder | 
						aCoder methodBehavior 
							ifRealSubclassBehaviorSameAsRealBehaviorDo: [ :aSubclassBehavior :aMethodBehavior | 
								AssertionFailure signal: (
									'Subclass behavior must be different from the method behavior: {1} ~= {2}' 
										format: { aSubclassBehavior. aMethodBehavior } ) ]
							ifDifferentDo: [ :aSubclassBehavior :aMethodBehavior |
								self assert: aSubclassBehavior equals: GtPharoDummyTwoObject  ]
							ifAbsent: [ 
								AssertionFailure signal: 'Real method behavior must exist' ] ];
					coderViewModelDo: [ :aCoder | 
						| someBehaviors |
						someBehaviors := aCoder availableCompilationBehaviorSources toArray wait.
						self assert: someBehaviors size equals: 2.
						self assert: someBehaviors first behavior equals: GtPharoDummyTwoObject.
						self assert: someBehaviors second behavior equals: GtPharoDummyOneObject ] ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithTwoObjectMethodNumber [
	"See https://github.com/feenkcom/gtoolkit/issues/4306#issuecomment-2671710301.
	Ensure expanded methods have meanigful compile behaviors."
	
	<gtExample>
	| aScripter |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithTwoObjectMethodNumber. ].

	aScripter methodCoder
		assertCompiledMethodIs: GtPharoDummyTwoObject >>#number;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
		assertHeaderMethodReceiverBehaviorIsVisible;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertSelfObjectIs: nil;
		assertMethodExpandersCountIs: 7;
		clickOnMethodCoderExpander: 3
			insideDo: [ :aStep | 
				aStep
					assertCompiledMethodIs: GtPharoDummyOneObject>>#three;
					assertSelfObjectIs: nil;
					assertExplicitReceiverClassIs: GtPharoDummyTwoObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
					assertHeaderMethodDefiningBehaviorIsVisible;
					assertHeaderMethodReceiverBehaviorIsVisible;
					assertMethodExpandersCountIs: 2;
					coderModelDo: [ :aCoder | 
						aCoder methodBehavior 
							ifRealSubclassBehaviorSameAsRealBehaviorDo: [ :aSubclassBehavior :aMethodBehavior | 
								self assert: aSubclassBehavior equals: GtPharoDummyOneObject ]
							ifDifferentDo: [ :aSubclassBehavior :aMethodBehavior | 
								AssertionFailure signal: (
									'Subclass behavior must not be different from the method behavior: {1} ~= {2}' 
										format: { aSubclassBehavior. aMethodBehavior } ) ]
							ifAbsent: [ 
								AssertionFailure signal: 'Real method behavior must exist' ] ];
					coderViewModelDo: [ :aCoder | 
						| someBehaviors |
						someBehaviors := aCoder availableCompilationBehaviorSources toArray wait.
						self assert: someBehaviors size equals: 1.
						self assert: someBehaviors first behavior equals: GtPharoDummyOneObject ] ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithTwoObjectMethodOne [
	<gtExample>
	| aScripter aSelfObject |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithTwoObjectMethodOne ].
	aSelfObject := nil.

	aScripter methodCoder
		assertCompiledMethodIs: GtPharoDummyTwoObject >> #one;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertSelfObjectIs: aSelfObject;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :s | 
				s
					assertCompiledMethodIs: GtPharoDummyOneObject >> #one;
					assertSelfObjectIs: aSelfObject;
					assertExplicitReceiverClassIs: GtPharoDummyTwoObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
					assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
					assertMethodExpandersCountIs: 1;
					clickOnMethodCoderExpander: 1
						insideDo: [ :printStringStep | 
							printStringStep
								assertCompiledMethodIs: GtPharoDummyTwoObject >> #printString;
								assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
								assertHeaderMethodDefiningBehaviorIsNotVisible;
								assertSelfObjectIs: aSelfObject;
								assertMethodExpandersCountIs: 1;
								clickOnMethodCoderExpander: 1
									insideDo: [ :objectPrintStringStep | 
										objectPrintStringStep
											assertCompiledMethodIs: Object >> #printString;
											assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
											assertHeaderMethodDefiningBehaviorIs: Object;
											assertSelfObjectIs: aSelfObject;
											assertMethodExpandersCountIs: 1 ] ] ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithTwoObjectMethodOneAndExplicitProviderClass [
	<gtExample>
	| aScripter aSelfObject |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithTwoObjectMethodOne.
				aCoder explicitReceiverClass: GtPharoDummyThreeObject ].
	aSelfObject := nil.

	aScripter methodCoder
		assertCompiledMethodIs: GtPharoDummyTwoObject >> #one;
		assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
		assertHeaderMethodDefiningBehaviorIs: GtPharoDummyTwoObject;
		assertSelfObjectIs: aSelfObject;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :s | 
				s
					assertCompiledMethodIs: GtPharoDummyOneObject >> #one;
					assertSelfObjectIs: aSelfObject;
					assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
					assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
					assertMethodExpandersCountIs: 1;
					clickOnMethodCoderExpander: 1
						insideDo: [ :printStringStep | 
							printStringStep
								assertCompiledMethodIs: GtPharoDummyTwoObject >> #printString;
								assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
								assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
								assertHeaderMethodDefiningBehaviorIs: GtPharoDummyTwoObject;
								assertSelfObjectIs: aSelfObject;
								assertMethodExpandersCountIs: 1;
								clickOnMethodCoderExpander: 1
									insideDo: [ :objectPrintStringStep | 
										objectPrintStringStep
											assertCompiledMethodIs: Object >> #printString;
											assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
											assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
											assertHeaderMethodDefiningBehaviorIs: Object;
											assertSelfObjectIs: aSelfObject;
											assertMethodExpandersCountIs: 1 ] ] ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithTwoObjectMethodOneAndSelfObject [
	<gtExample>
	| aScripter aSelfObject |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithTwoObjectMethodOne.
				aCoder asCoderViewModel selfObject: (aSelfObject := GtPharoDummyThreeObject new) ].

	aScripter methodCoder
		assertCompiledMethodIs: GtPharoDummyTwoObject >> #one;
		assertExplicitReceiverClassIs: nil;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
		assertHeaderMethodDefiningBehaviorIsNotVisible;
		assertSelfObjectIs: aSelfObject;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :s | 
				s
					assertCompiledMethodIs: GtPharoDummyOneObject >> #one;
					assertSelfObjectIs: aSelfObject;
					assertExplicitReceiverClassIs: GtPharoDummyTwoObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
					assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
					assertMethodExpandersCountIs: 1;
					clickOnMethodCoderExpander: 1
						insideDo: [ :printStringStep | 
							printStringStep
								assertCompiledMethodIs: GtPharoDummyTwoObject >> #printString;
								assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
								assertHeaderMethodDefiningBehaviorIsNotVisible;
								assertSelfObjectIs: aSelfObject;
								assertMethodExpandersCountIs: 1;
								clickOnMethodCoderExpander: 1
									insideDo: [ :objectPrintStringStep | 
										objectPrintStringStep
											assertCompiledMethodIs: Object >> #printString;
											assertHeaderMethodReceiverBehaviorIs: GtPharoDummyTwoObject;
											assertHeaderMethodDefiningBehaviorIs: Object;
											assertSelfObjectIs: aSelfObject;
											assertMethodExpandersCountIs: 1;
											assertPlayAndInspectActionExists ] ] ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderElementWithTwoObjectMethodOneAndSelfObjectAndExplicitProviderBehavior [
	<gtExample>
	| aScripter aSelfObject |
	aScripter := self
			scripterForBlock: [ | aCoder |
				aCoder := self methodCoderWithTwoObjectMethodOne.
				aCoder explicitReceiverClass: GtPharoDummyThreeObject.
				aCoder asCoderViewModel selfObject: (aSelfObject := GtPharoDummyThreeObject new) ].

	aScripter methodCoder
		assertCompiledMethodIs: GtPharoDummyTwoObject >> #one;
		assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
		assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
		assertHeaderMethodDefiningBehaviorIs: GtPharoDummyTwoObject;
		assertSelfObjectIs: aSelfObject;
		assertMethodExpandersCountIs: 1;
		clickOnMethodCoderExpander: 1
			insideDo: [ :s | 
				s
					assertCompiledMethodIs: GtPharoDummyOneObject >> #one;
					assertSelfObjectIs: aSelfObject;
					assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
					assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
					assertHeaderMethodDefiningBehaviorIs: GtPharoDummyOneObject;
					assertMethodExpandersCountIs: 1;
					clickOnMethodCoderExpander: 1
						insideDo: [ :printStringStep | 
							printStringStep
								assertCompiledMethodIs: GtPharoDummyTwoObject >> #printString;
								assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
								assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
								assertHeaderMethodDefiningBehaviorIs: GtPharoDummyTwoObject;
								assertSelfObjectIs: aSelfObject;
								assertMethodExpandersCountIs: 1;
								clickOnMethodCoderExpander: 1
									insideDo: [ :objectPrintStringStep | 
										objectPrintStringStep
											assertCompiledMethodIs: Object >> #printString;
											assertExplicitReceiverClassIs: GtPharoDummyThreeObject;
											assertHeaderMethodReceiverBehaviorIs: GtPharoDummyThreeObject;
											assertHeaderMethodDefiningBehaviorIs: Object;
											assertSelfObjectIs: aSelfObject;
											assertMethodExpandersCountIs: 1 ] ] ];
		play.

	^ aScripter
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithAnotherExampleCallingSuperclassExample [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithAnotherExampleCallingSuperclassExample.
	aMethod clearExampleAndTestCaches.
	(GtPharoDummyOneObject>>#successfulExample) clearExampleAndTestCaches.
	
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithClassSideMethodInstA [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithClassSideMethodInstA.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithClassSideMethodVarA [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithClassSideMethodVarA.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithFailingExample [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithFailingExample.
	aMethod clearExampleAndTestCaches.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithFiveObjectSum21Reference [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithFiveObjectSum21Reference.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithInstanceSideMethodInstA [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithInstanceSideMethodInstA.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithInstanceSideMethodVarA [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithInstanceSideMethodVarA.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithOneObjectMethodSumOneTwoOnSelfArgument [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithOneObjectMethodSumOneTwoOnSelfArgument.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithOneObjectMethodSumOneTwoOnSuperArgument [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithOneObjectMethodSumOneTwoOnSuperArgument.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithSelfCalls [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithOneObjectMethodThree.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithSubclassBehaviorWithAnotherExampleCallingSuperclassExample [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithAnotherExampleCallingSuperclassExample.
	aMethod clearExampleAndTestCaches.
	(GtPharoDummyOneObject>>#successfulExample) clearExampleAndTestCaches.
	
	aCoder := self coderOnMethod: aMethod in: GtPharoDummyThreeObject.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithTwoObjectAndMethodAnotherNumber [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithTwoObjectMethodAnotherNumber.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithTwoObjectMethodCallMethodWithSubclassResponsibility [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithTwoObjectMethodCallMethodWithSubclassResponsibility.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithTwoObjectMethodNumber [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithTwoObjectMethodNumber.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodCoderWithTwoObjectMethodOne [
	<gtExample>
	| aMethod aCoder |
	aMethod := self methodWithTwoObjectMethodOne.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithAnotherExampleCallingSuperclassExample [
	<gtExample>

	^ GtPharoDummyTwoObject>>#anotherExampleCallingSuperclassExample
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodWithClassSideMethodInstA [
	<gtExample>
	^ GtPharoDummyOneObject class >> #instA
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodWithClassSideMethodVarA [
	<gtExample>
	^ GtPharoDummyOneObject class >> #varA
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithFailingExample [
	<gtExample>
	^ GtPharoDummyTwoObject >> #failingExample
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithFiveObjectSum21Reference [
	<gtExample>

	^ GtPharoDummyFiveObject class>>#sum21Reference
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodWithInstanceSideMethodInstA [
	<gtExample>
	^ GtPharoDummyOneObject >> #instA
]

{ #category : #'examples - evaluation context' }
GtPharoMethodCoderByScripterExamples >> methodWithInstanceSideMethodVarA [
	<gtExample>
	^ GtPharoDummyOneObject >> #varA
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithOneObjectMethodSumOneTwoOnSelfArgument [
	<gtExample>

	^ GtPharoDummyOneObject >> #sumOneTwoOnSelfArgument
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithOneObjectMethodSumOneTwoOnSuperArgument [
	<gtExample>

	^ GtPharoDummyOneObject >> #sumOneTwoOnSuperArgument
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithOneObjectMethodThree [
	<gtExample>

	^ GtPharoDummyOneObject >> #three
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithTwoObjectMethodAnotherNumber [
	<gtExample>

	^ GtPharoDummyTwoObject >> #anotherNumber
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithTwoObjectMethodCallMethodWithSubclassResponsibility [
	<gtExample>

	^ GtPharoDummyTwoObject>>#callMethodWithSubclassResponsibility
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithTwoObjectMethodNumber [
	<gtExample>

	^ GtPharoDummyTwoObject>>#number
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> methodWithTwoObjectMethodOne [
	<gtExample>

	^ GtPharoDummyTwoObject >> #one
]

{ #category : #accessing }
GtPharoMethodCoderByScripterExamples >> modifiedCodeExpectedMainActions [
	^ self basicExpectedMainActions copyWith: GtMethodCoderDiscardChangesActionId
]

{ #category : #'examples - move variable scope' }
GtPharoMethodCoderByScripterExamples >> moveVariableSource [
	^ '
	{1}
	self printString size > 4 
		ifTrue: [{2} temp := 4. 
			^ 3 + temp] 
		ifFalse: [{2} temp := 2. 
			^ temp + 40]'
]

{ #category : #examples }
GtPharoMethodCoderByScripterExamples >> navigationMethodCoderHeader [
	<gtExample>
	<return: #GtPharoMethodCoderHeaderElement>
	| aCoder |
	aCoder := self binaryMethodCoder.
	^ GtPharoMethodCoderHeaderElement new
		textualCoderViewModel: aCoder asCoderViewModel;
		yourself
]

{ #category : #examples }
GtPharoMethodCoderByScripterExamples >> navigationMethodCoderWithHoveredBreadcrumbs [
	<gtExample>
	| aScripter |
	aScripter := BlScripter new
			extent: 540 @ 100;
			element: self navigationMethodCoderHeader;
			yourself.
	{GtPharoHeaderPackageId.
		GtPharoHeaderMethodReceiverBehaviorId}
		do: [ :anId | 
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the breadcrumb before hover';
						// anId;
						value: [ :aButton | aButton border width ] equals: 0 ].
			aScripter
				mouseMoveOverStep: [ :aStep | 
					aStep
						label: 'Hover the breadcrumb';
						// anId ].
			aScripter
				checkStep: [ :aStep | 
					aStep
						label: 'Check the breadcrumb hover border';
						// anId;
						satisfies: [ :aButton | 
							(aButton border paint color blocResolveColorForTheme: aButton theme)
								= (aButton theme button hoveredBorderColor blocResolveColorForTheme: aButton theme) ] ] ].
	^ aScripter
]

{ #category : #'examples - statement selection/motion' }
GtPharoMethodCoderByScripterExamples >> nodeAtForSelection [
	<gtExample>
	| coder aScripter |
	coder := GtPharoMethodCoder
				forMethod: GtPharoMethodCoderExamples >> #sampleMethodWithCascades.
	aScripter := self scripterForBlock: [coder].
	aScripter
		substeps: 'Tight Selection'
			do: 
				[:aStep |
				aStep doStep: 
						[:s |
						s
							label: 'Select text string';
							action: 
									[:aSourceEditor |
									| index |
									index := aSourceEditor text asString indexOfSubCollection: 'Testing'.
									aSourceEditor textualCoderViewModel select: index - 2
										to: index + 'Testing' size];
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected text';
							value: [:aSourceEditor | aSourceEditor editor selectedText asString]
								equals: '''Testing''';
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected node';
							satisfies: 
									[:aSourceEditor |
									| literalNode |
									literalNode := aSourceEditor textualCoderViewModel coderModel
												nodeFrom: aSourceEditor textualCoderViewModel.
									literalNode isString and: [literalNode value value = '''Testing''']];
							id: GtSourceCoderEditorId]];
		substeps: 'Enlarged Selection'
			do: 
				[:aStep |
				aStep doStep: 
						[:s |
						s
							label: 'Select text string';
							action: 
									[:aSourceEditor |
									| index |
									index := aSourceEditor text asString indexOfSubCollection: 'Testing'.
									aSourceEditor textualCoderViewModel select: index - 3
										to: index + 'Testing' size];
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected text';
							value: [:aSourceEditor | aSourceEditor editor selectedText asString]
								equals: ' ''Testing''';
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected node';
							satisfies: 
									[:aSourceEditor |
									| literalNode |
									literalNode := aSourceEditor textualCoderViewModel coderModel
												nodeFrom: aSourceEditor textualCoderViewModel.
									literalNode isString and: [literalNode value value = '''Testing''']];
							id: GtSourceCoderEditorId]].
	^aScripter
]

{ #category : #'examples - statement selection/motion' }
GtPharoMethodCoderByScripterExamples >> nodeAtForSelectionWithReturn [
	<gtExample>
	| coder aScripter |
	coder := GtPharoMethodCoder
				forMethod: GtPharoMethodCoderExamples >> #sampleMethodWithCascades.
	aScripter := self scripterForBlock: [coder].
	aScripter
		substeps: 'Tight Selection'
			do: 
				[:aStep |
				aStep doStep: 
						[:s |
						s
							label: 'Select text string';
							action: 
									[:aSourceEditor |
									| index |
									index := aSourceEditor text asString
												indexOfSubCollection: 'stream contents'.
									aSourceEditor textualCoderViewModel select: index - 1
										to: index + 'stream contents' size];
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected text';
							value: [:aSourceEditor | aSourceEditor editor selectedText asString]
								equals: 'stream contents';
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected node';
							satisfies: 
									[:aSourceEditor |
									| messageSendNode |
									messageSendNode := aSourceEditor textualCoderViewModel coderModel
												nodeFrom: aSourceEditor textualCoderViewModel.
									messageSendNode isMessageSend
										and: [messageSendNode source = 'stream contents']];
							id: GtSourceCoderEditorId]];
		substeps: 'Enlarged Selection'
			do: 
				[:aStep |
				aStep doStep: 
						[:s |
						s
							label: 'Select text string';
							action: 
									[:aSourceEditor |
									| index |
									index := aSourceEditor text asString
												indexOfSubCollection: 'stream contents'.
									aSourceEditor textualCoderViewModel select: index - 2
										to: index + 'stream contents' size];
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected text';
							value: [:aSourceEditor | aSourceEditor editor selectedText asString]
								equals: ' stream contents';
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected node';
							satisfies: 
									[:aSourceEditor |
									| messageSendNode |
									messageSendNode := aSourceEditor textualCoderViewModel coderModel
												nodeFrom: aSourceEditor textualCoderViewModel.
									messageSendNode isMessageSend
										and: [messageSendNode source = 'stream contents']];
							id: GtSourceCoderEditorId]];
		substeps: 'Selection with return'
			do: 
				[:aStep |
				aStep doStep: 
						[:s |
						s
							label: 'Select text string';
							action: 
									[:aSourceEditor |
									| index |
									index := aSourceEditor text asString
												indexOfSubCollection: 'stream contents'.
									aSourceEditor textualCoderViewModel select: index - 3
										to: index + 'stream contents' size];
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected text';
							value: [:aSourceEditor | aSourceEditor editor selectedText asString]
								equals: '^ stream contents';
							id: GtSourceCoderEditorId].
				aStep assertStep: 
						[:s |
						s
							label: 'Assert selected node';
							satisfies: 
									[:aSourceEditor |
									| messageSendNode |
									messageSendNode := aSourceEditor textualCoderViewModel coderModel
												nodeFrom: aSourceEditor textualCoderViewModel.
									messageSendNode isReturn
										and: [messageSendNode source = '^ stream contents']];
							id: GtSourceCoderEditorId]].
	^aScripter
]

{ #category : #'examples - fixit class' }
GtPharoMethodCoderByScripterExamples >> openAndClickFixItActionFor: aScripter id: aBlElementId [
	"An utility method to open and click on the fixIt action with id.
	I assume that the fixit menu does not already exists"
	
	self clickFixItFor: aScripter.
	self clickFixItActionFor: aScripter id: aBlElementId
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> openContextMenu: aScripter [
	<gtExample>
	aScripter
		secondaryClickStep: [ :s | 
			s
				label: 'Open context menu';
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - pattern highlighter' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterMethod [
	<gtExample>
	^ GtPharoMethodCoderExamples >> #a:a:a:a:
]

{ #category : #'examples - pattern highlighter' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := self patternHighlighterMethod.
	aCoder := self coderOnMethod: aMethod.
	aCoder highlighter: (GtPharoImplementorPatternHighlighter forPattern: 'a:').
	^ aCoder
]

{ #category : #'examples - pattern highlighter' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterMethodCoderUI [
	<gtExample>
	| aScripter |
	aScripter := self scripterForBlock: [ self patternHighlighterMethodCoder ].
	^ aScripter
]

{ #category : #'examples - pattern highlighter' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterMethodCoderUI_CheckUndelineAttributes [
	<gtExample>
	| aScripter |

	aScripter := self patternHighlighterMethodCoderUI.
	
	self
		checkFor: aScripter
		textAttributesAt: 2
		anySatisfies: [ :aTextAttribute | aTextAttribute class = BlTextDecorationAttribute ].
	
	self
		checkFor: aScripter
		numberfOfTextAttributes: 8
		ofType: BlTextDecorationAttribute.

	^ aScripter
]

{ #category : #'examples - pattern highlither - print' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterPrintMethod [
	<gtExample>
	^ GtPharoMethodCoderExamples >> #printStringReference
]

{ #category : #'examples - pattern highlither - print' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterPrintMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := self patternHighlighterPrintMethod.
	aCoder := self coderOnMethod: aMethod.
	aCoder highlighter: (GtPharoImplementorPatternHighlighter forPattern: 'print').
	^ aCoder
]

{ #category : #'examples - pattern highlither - print' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterPrintMethodCoderUI [
	<gtExample>
	| aScripter |
	aScripter := self scripterForBlock: [ self patternHighlighterPrintMethodCoder ].
	^ aScripter
]

{ #category : #'examples - pattern highlither - print' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterPrintMethodCoderUI_CheckUndelineAttributes [
	<gtExample>
	| aScripter |

	aScripter := self patternHighlighterPrintMethodCoderUI.
	
	self
		checkFor: aScripter
		textAttributesAt: 1
		anySatisfies: [ :aTextAttribute | aTextAttribute class = BlTextDecorationAttribute ].
	
	self
		checkFor: aScripter
		numberfOfTextAttributes: 5
		ofType: BlTextDecorationAttribute.

	self
		checkFor: aScripter
		textAttributesAt: 30
		nonSatisfies: [ :aTextAttribute | aTextAttribute class = BlTextDecorationAttribute ].

	^ aScripter
]

{ #category : #'examples - reference highlighter' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterPrintStringMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := self patternHighlighterPrintMethod.
	aCoder := self coderOnMethod: aMethod.
	aCoder highlighter: (GtPharoSelectorReferenceAndLiteralHighlighter forSelector: #printString).
	^ aCoder
]

{ #category : #'examples - reference highlighter' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterPrintStringMethodCoderUI [
	<gtExample>
	| aScripter |
	aScripter := self scripterForBlock: [ self patternHighlighterPrintStringMethodCoder ].
	^ aScripter
]

{ #category : #'examples - reference highlighter' }
GtPharoMethodCoderByScripterExamples >> patternHighlighterPrintStringMethodCoderUI_CheckUndelineAttributes [
	<gtExample>
	| aScripter |

	aScripter := self patternHighlighterPrintStringMethodCoderUI.
	aScripter checks: 'Check Pattern Highlighter Source Code Style' do: [ :aStep |
		self checkFor: aStep textAttributesAt: 1 nonSatisfies: [ :aTextAttribute | aTextAttribute class = BlTextDecorationAttribute ].
		self checkFor: aStep textAttributesAt: 30 anySatisfies: [ :aTextAttribute | aTextAttribute class = BlTextDecorationAttribute ].
		self checkFor: aStep numberfOfTextAttributes: 11 ofType: BlTextDecorationAttribute ].

	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> performRefactoringAndCheckSelector: newSelector permutation: newOrder in: scripter [
	| changes ast change |
	ast := GtPharoParser parse: (Collection sourceCodeAt: #detect:ifFound:ifNone:).
	scripter clickStep: [ :s | s // #previewCheckButton ].

	"scripter
		clickStep: [ :s | 
			s
				label: 'Expand preview';
				onSpaceRoot;
				// GtChangesElement;
				// #triangle ]."
	scripter
		doStep: [ :s | 
			s
				onSpaceRoot;
				// GtChangesElement;
				block: [ :each | changes := each changes ] ].
	change := changes gtAllChanges
			detect: [ :each | (each isKindOf: RBAddMethodChange) and: [ each changeClassName = #Collection ] ].
			
	scripter do 
		label: ('Scroll to change: {1}' format: { change });
		block: [ :aTree | 
			aTree scrollToItemSuchThat:  [ :each | 
				each change = change] ];
		onPopover;
		// BrSimpleTree;
		play.
			
	scripter
		clickStep: [ :s | 
			s
				label: 'Expanding Collection change';
				onSpaceRoot;
				// GtUserActivatableChangeWithExpanderElement;
				@ [ :each | each activatableChange change = change ];
				// GtSourceCoderExpanderToggleId ].
	self assert: change parseTree selector equals: newSelector.
	change parseTree arguments
		with: newOrder
		do: [ :new :i | self assert: new name asString equals: (ast pattern variables at: i) name source ]
]

{ #category : #'examples - push down method' }
GtPharoMethodCoderByScripterExamples >> pushDownClassMethod [
	<gtExample>
	| scripter selector class |
	scripter := self
			scripterForBlock: [ | rootClass method coder |
				environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 3.
				rootClass := environment anyDummyRootClass.
				method := rootClass anyDummyUnaryClassMethod realMethod.

				coder := GtPharoMethodCoder forMethod: method.
				coder attributeNamed: #dummyEnvironment put: environment.
				coder attributeNamed: #dummyMethod put: rootClass anyDummyUnaryMethod.
				coder ].

	scripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'Unique
	^ self printString' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save a method with argument';
				action: [ :aCoder | aCoder save ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the method pattern';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 0 to: 1;
						select ];
				id: GtSourceCoderEditorId ].
	self openContextMenu: scripter.
	scripter
		clickStep: [ :s | 
			s
				label: 'Click push up method';
				onSpaceRoot;
				id: #'context-menu--push-down-method' ].

	selector := scripter model selector.
	class := scripter model behavior.
	scripter
		clickStep: [ :s | 
			s
				label: 'Execute refactoring';
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].
	(Delay forMilliseconds: 100) wait.
	scripter pulse.
	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button does not exists';
				onSpaceRoot;
				notExists;
				id: GtRefactoringsPreviewAcceptId ].
	self assert: (class includesSelector: selector) not.
	self assert: (class subclasses first includesSelector: selector).
	^ scripter
]

{ #category : #'examples - referenced example' }
GtPharoMethodCoderByScripterExamples >> referencedExampleMethod [
	<gtExample>
	^ GtPharoMethodCoderExamples >> #b
]

{ #category : #'examples - referenced example' }
GtPharoMethodCoderByScripterExamples >> referencedExampleMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := self referencedExampleMethod.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - referenced example' }
GtPharoMethodCoderByScripterExamples >> referencedExampleMethodCoderUI [
	<gtExample>
	| aScripter |
	aScripter := self scripterForBlock: [ self referencedExampleMethodCoder asCoderViewModel ].
	^ aScripter
]

{ #category : #'examples - referenced example' }
GtPharoMethodCoderByScripterExamples >> referencedExampleMethodCoderUI_CheckExampleAttribute [
	<gtExample>
	| aScripter |
	
	aScripter := self referencedExampleMethodCoderUI.
	self checkFor: aScripter textExampleStatusAttributeAt: 1.
	
	^ aScripter
]

{ #category : #'examples - referenced example' }
GtPharoMethodCoderByScripterExamples >> referencedExampleMethodCoderUI_CheckExampleExpandAttribute [
	<gtExample>
	| aScripter |
	aScripter := self referencedExampleMethodCoderUI.
	aScripter checks: 'Check Example Status and Expand Attribute' do: [ :aStep | 
		self checkFor: aStep textExpandAttributeAt: 24.
		self checkFor: aStep textExampleStatusAttributeAt: 1 ].
	^ aScripter
]

{ #category : #'examples - referenced example' }
GtPharoMethodCoderByScripterExamples >> referencedExampleMethodCoderUI_NoExampleStatusAfterPragmaDeletion [
	<gtExample>
	| aScripter |
	aScripter := self referencedExampleMethodCoderUI.
	aScripter
		substeps: 'Remove Pragma'
		do: [ :aStep | 
			aStep
				doStep: [ :s | 
					s
						label: 'Delete e character from <gtExample>';
						action: [ :anEditor | 
							anEditor deleter
								from: 12 to: 13;
								delete ];
						id: GtSourceCoderEditorId;
						onBrTextEditor ].

			self
				checkFor: aStep
				expectedMainActions: self modifiedCodeExpectedMainActions
				expectedContextActions: #()
				unexpectedMainActions: #()
				unexpectedContextActions: self exampleMethodContextActions.

			self checkFor: aStep absenceOfContextActionNamed: 'Play Example' ].
	aScripter
		checks: 'Assert Example Status Is Not Present'
		do: [ :aStep | 
			self checkFor: aStep textExpandAttributeAt: 23.
			self
				checkFor: aStep
				textAttributesAt: 1
				nonSatisfies: [ :aTextAttribute | aTextAttribute class = GtCoderExampleStatusAttribute ] ].

	^ aScripter
]

{ #category : #'examples - referenced example' }
GtPharoMethodCoderByScripterExamples >> referencedExampleMethodCoderUI_NoExampleStatusAfterPragmaDeletion_WriteExamplePragma [
	<gtExample>
	| aScripter |
	aScripter := self
			referencedExampleMethodCoderUI_NoExampleStatusAfterPragmaDeletion.

	aScripter
		substeps: 'Insert Pragma'
		do: [ :aStep | 
			aStep
				doStep: [ :s | 
					s
						label: 'Insert e character in <gtExample>';
						action: [ :anEditor | 
							anEditor inserter
								at: 12;
								string: 'e';
								insert ];
						id: GtSourceCoderEditorId;
						onBrTextEditor ].

			self
				checkFor: aStep
				expectedMainActions: self basicExpectedMainActions
				expectedContextActions: self exampleMethodContextActions
				unexpectedMainActions: #()
				unexpectedContextActions: #().

			self checkFor: aStep existenceOfContextActionNamed: 'Evaluate example' ].

	aScripter
		checks: 'Check Example Status Is Present'
		do: [ :aStep | 
			self checkFor: aStep textExpandAttributeAt: 24.
			self checkFor: aStep textExampleStatusAttributeAt: 1 ].
	^ aScripter
]

{ #category : #'examples - rename variable' }
GtPharoMethodCoderByScripterExamples >> renameClassInstanceVariable [
	<gtExample>
	| scripter coder |
	scripter := self
			scripterForBlock: [ coder := GtPharoMethodCoderExamples new forUnaryClassMethod.
				coder behavior addInstVarNamed: '_someVar_'.
				environment := coder attributeNamed: #dummyEnvironment.
				coder ].

	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method';
				action: [ :aCoder | 
					aCoder
						appendString: '
	^ _someVar_' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Save method';
				action: [ :aCoder | aCoder save ];
				onModel ].

	scripter do
		label: 'Position cursor';
		id: GtSourceCoderEditorId;
		block: [ :each | each editor moveCursorTo: coder currentSourceString size ];
		play.

	scripter shortcut
		combination: BlKeyCombination primaryR;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.

	self checkFor: scripter renameEditorExists: true.

	scripter
		typeStep: [ :s | 
			s
				label: 'Enter variable name';
				text: 'someVar' ].

	self checkFor: scripter renameEditorExists: true.
	self checkFor: scripter refactoringPreviewButtonExists: true.
	self checkFor: scripter saveButtonEnabled: false.

	scripter
		keyPressStep: [ :s | 
			s
				label: 'Perform rename';
				key: BlKeyboardKey return ].

	(Delay forMilliseconds: 50) wait.
	scripter pulse.

	scripter
		checkStep: [ :s | 
			s
				label: 'Check refactoring apply button exists';
				onSpaceRoot;
				exists;
				id: GtRefactoringsPreviewAcceptId ].

	scripter
		checkStep: [ :s | 
			s
				onSpaceRoot;
				label: 'Assert accept button is enabled';
				satisfies: [ :anElement | anElement isEnabled ]
					description: [ 'Accept button must be enabled' ];
				// GtRefactoringsPreviewAcceptId ].

	scripter
		clickStep: [ :s | 
			s
				onSpaceRoot;
				// GtRefactoringsPreviewAcceptId ].

	self
		assert: (coder behavior >> coder selector) ast
		equals: (RBParser parseMethod: 'classMethod1 ^someVar').

	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMessageSend [
	<gtExample>
	| scripter method ast node |
	method := [ (1 to: 100)
			detect: [ :each | each odd and: [ (each >> 2) odd ] ]
			ifFound: [ :each | 
				Transcript
					print: each;
					cr;
					flush ]
			ifNone: [ Transcript
					show: 'Not found';
					cr;
					flush ] ] method.
	ast := GtPharoParser parse: method sourceCode.
	node := ast body statements first value receiver body statements first.
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: method method ].
	scripter
		doStep: [ :s | 
			s
				action: [ :each | 
					(GtRenameMethodController2 new
						sourceCoderViewModel: each textualCoderViewModel;
						documentId: each textualCoderViewModel documentId;
						originalNode: node) executeIn: each ];
				id: GtSourceCoderEditorId ].
	self checkButtonVisibility: #(1) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(2) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(3) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(1) in: scripter.
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMessageSendAfterOpenedPreview [
	<gtExample>
	| scripter |
	scripter := self renameMessageSendChangeKeywordOrder.
	scripter clickStep: [ :s | s on: GtRenameEditor index: 1 ].
	scripter typeStep: [ :s | s text: 'a' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter typeStep: [ :s | s text: 'b' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter typeStep: [ :s | s text: 'c' ].
	(scripter keyPress: BlKeyboardKey tab) play.
	self
		performRefactoringAndCheckSelector: #a:b:c:
		permutation: #(3 1 2)
		in: scripter.
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMessageSendChangeKeywordOrder [
	<gtExample>
	^ self changeKeywordOrderIn: self renameMessageSend
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMessageSendChangeOrder [
	<gtExample>
	^ self changeOrderIn: self renameMessageSend
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMessageSendChangeSelector [
	<gtExample>
	| scripter |
	scripter := self renameMessageSend.
	^ self changeSelectorIn: scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMessageSendChangeSelectorAndOrder [
	<gtExample>
	^ self changeSelectorAndOrderIn: self renameMessageSend
]

{ #category : #'examples - rename' }
GtPharoMethodCoderByScripterExamples >> renameMessageSendWithExpressionNewSwap [
	<gtExample>
	| aScripter aChanges |
	aScripter := self renameMessageSendWithExpressionShortcut.
	aScripter click
		id: #'move-parameter-right-1';
		play.
	aScripter assert
		label: 'Expression and variable arguments are swapped';
		satisfies: [ :anEditor | 
			anEditor userData
				at: #selectorModel
				ifPresent: [ :aModel | 
					aModel currentParameterPermutations = #(2 1)
						and: [ aModel parameters first currentName = 'instA'
								and: [ aModel parameters second currentName = 'instA + 0' ] ] ]
				ifAbsent: [ false ] ];
		id: GtSourceCoderEditorInnerId;
		play.
	aScripter assert
		label: 'Rename refactoring can be computed after swapping';
		satisfies: [ :anEditor | (anEditor userData at: #selectorController) computeRefactorings size = 1 ];
		id: GtSourceCoderEditorInnerId;
		play.
	aScripter click
		id: #previewCheckButton;
		play.
	aScripter do
		onSpaceRoot;
		// GtChangesElement;
		block: [ :each | aChanges := each changes ];
		play.
	self
		assert: (aChanges gtAllChanges
				anySatisfy: [ :each | 
					(each isKindOf: RBAddMethodChange)
						and: [ each changeClassName = #GtPharoDummyOneObject
								and: [ each source includesSubstring: 'sumA: instA b: instA + 0' ] ] ]).
	^ aScripter
]

{ #category : #'examples - rename' }
GtPharoMethodCoderByScripterExamples >> renameMessageSendWithExpressionOldShortcut [
	<gtExample>
	| aScripter aMethod aPreviousSetting |
	aMethod := GtPharoDummyOneObject >> #instAPlusOneWithExpression.
	aScripter := self scripterForBlock: [ GtPharoMethodCoder forMethod: aMethod ].
	aScripter assert
		label: 'Coder uses BrEditor';
		satisfies: [ :anEditor | anEditor isKindOf: BrEditor ];
		id: GtSourceCoderEditorInnerId;
		play.
	aScripter click
		label: 'Focus the method editor';
		id: GtSourceCoderEditorInnerId;
		play.
	aScripter do
		label: 'Put the cursor in sumA:';
		id: GtSourceCoderEditorId;
		block: [ :each | each editor moveCursorTo: (aMethod sourceCode indexOfSubCollection: 'sumA:') + 1 ];
		play.
	aPreviousSetting := GtPharoCoderSettings
			displayNewRenameImplementationContextMenuItem.
	[ GtPharoCoderSettings displayNewRenameImplementationContextMenuItem: false.
	aScripter shortcut
		combination: BlKeyCombination primaryR;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play.
	self checkFor: aScripter renameEditorExists: true.
	aScripter click
		id: #'move-parameter-right-1';
		play.
	aScripter assert
		label: 'Expression and variable arguments are swapped in the source';
		satisfies: [ :aCoderElement | aCoderElement editor text asString includesSubstring: 'sumA: instA b: instA + 0' ];
		id: GtSourceCoderEditorId;
		play.
	self checkFor: aScripter refactoringPreviewButtonExists: true ]
		ensure: [ GtPharoCoderSettings
				displayNewRenameImplementationContextMenuItem: aPreviousSetting ].
	^ aScripter
]

{ #category : #'examples - rename' }
GtPharoMethodCoderByScripterExamples >> renameMessageSendWithExpressionShortcut [
	<gtExample>
	| aScripter aMethod aPreviousSetting |
	aMethod := GtPharoDummyOneObject >> #instAPlusOneWithExpression.
	aScripter := self scripterForBlock: [ GtPharoMethodCoder forMethod: aMethod ].
	aScripter assert
		label: 'Coder uses BrEditor';
		satisfies: [ :anEditor | anEditor isKindOf: BrEditor ];
		id: GtSourceCoderEditorInnerId;
		play.
	aScripter click
		label: 'Focus the method editor';
		id: GtSourceCoderEditorInnerId;
		play.
	aScripter do
		label: 'Put the cursor in sumA:';
		id: GtSourceCoderEditorInnerId;
		block: [ :each | each editor moveCursorTo: (aMethod sourceCode indexOfSubCollection: 'sumA:') + 1 ];
		play.
	aPreviousSetting := GtPharoCoderSettings
			displayNewRenameImplementationContextMenuItem.
	[ GtPharoCoderSettings displayNewRenameImplementationContextMenuItem: true.
	aScripter shortcut
		combination: BlKeyCombination primaryR;
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		play ]
		ensure: [ GtPharoCoderSettings
				displayNewRenameImplementationContextMenuItem: aPreviousSetting ].
	aScripter assert
		label: 'Rename selector model is installed';
		satisfies: [ :anEditor | 
			anEditor userData
				at: #selectorModel
				ifPresent: [ :aModel | 
					aModel currentSelector = #sumA:b:
						and: [ aModel numberOfParameters = 2
								and: [ aModel parameters first currentName = 'instA + 0'
										and: [ aModel currentParameterPermutations = #(1 2) ] ] ] ]
				ifAbsent: [ false ] ];
		id: GtSourceCoderEditorInnerId;
		play.
	^ aScripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMethodPattern [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forMethod: Collection >> #detect:ifFound:ifNone: ].
	scripter do
		label: 'Set window extent';
		block: [ :aSpace | aSpace windowExtent: 1200 @ 800 ];
		onSpace;
		play.
	scripter
		doStep: [ :s | 
			s
				action: [ :each | 
					| ast |
					ast := GtPharoParser parse: each editor text asString.
					(GtRenameMethodController2 new
						sourceCoderViewModel: each textualCoderViewModel;
						documentId: each textualCoderViewModel documentId;
						originalNode: ast pattern) executeIn: each ];
				id: GtSourceCoderEditorId ].
	self checkButtonVisibility: #(1) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(2) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(3) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(1) in: scripter.
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMethodPatternChangeSelectorAndOrder [
	<gtExample>
	^ self changeSelectorAndOrderIn: self renameMethodPattern
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMethodPatternHoverButtonShowsHighlight [
	<gtExample>
	| scripter |
	scripter := self renameMethodPattern.
	self hoverButton: 'move-keyword-and-parameter-left' index: 2 in: scripter.
	self hoverButton: 'move-keyword-and-parameter-left' index: 3 in: scripter.
	self hoverButton: 'move-parameter-left' index: 2 in: scripter.
	self hoverButton: 'move-parameter-left' index: 3 in: scripter.
	"self hoverButton: 'move-keyword-and-parameter-right' index: 1 in: scripter."
	self hoverButton: 'move-keyword-and-parameter-right' index: 2 in: scripter.
	self hoverButton: 'move-parameter-right' index: 1 in: scripter.
	self hoverButton: 'move-parameter-right' index: 2 in: scripter.
	^ scripter
]

{ #category : #'examples - rename method' }
GtPharoMethodCoderByScripterExamples >> renameMethodPatternHoverShowsButtons [
	<gtExample>
	| scripter |
	scripter := self renameMethodPattern.
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover second item';
				on: GtRenameEditor index: 2 ].
	self checkButtonVisibility: #(1 2) in: scripter.
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover third item';
				on: GtRenameEditor index: 3 ].
	self checkButtonVisibility: #(1 3) in: scripter.
	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover third item';
				on: GtRenameEditor index: 1 ].
	self checkButtonVisibility: #(1) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(1 2) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(1 3) in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self checkButtonVisibility: #(1) in: scripter.
	^ scripter
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> sampleMethod [
	| oc |
	oc := OrderedCollection new.
	oc add: self.
	oc add: Object.
	^ oc
]

{ #category : #'examples - extract method' }
GtPharoMethodCoderByScripterExamples >> sampleMethod2 [
	| oc |
	^ [ oc := OrderedCollection new.
	oc add: self.
	oc add: Object.
	oc ] value
]

{ #category : #utilities }
GtPharoMethodCoderByScripterExamples >> scripterForBlock: aBlock [
	<gtExample>
	| aScripter |
	aScripter := self scripter.
	aScripter substep: 'Initialize Coder Model and UI' do: [ :aStep | 
		aStep set 
			label: 'Initialize Coder Model';
			model: aBlock;
			play.
		aStep set 
			label: 'Initialize Coder UI';
			element: [ :aCoder | aCoder asElement ];
			onModel;
			play ].

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> scrollToUndefinedTemp [
	<gtExample>
	| scripter source |
	scripter := self scripter.
	scripter
		substep: 'Initialize Coder Model and UI'
		do: [ :aStep | 
			aStep set
				label: 'Initialize Coder Model';
				model: [ source := String
							streamContents: [ :stream | 
								stream << 'a'.
								500 timesRepeat: [ stream cr ].
								stream << '^someVarThatDoesNotExist' ].
					(GtPharoMethodCoder forNewMethod: self class)
						currentSourceString: source;
						yourself ];
				play.
			aStep set
				label: 'Initialize Coder UI';
				element: [ :aCoder | 
					aCoder asElement
						hMatchParent;
						vFitContentLimited;
						yourself ];
				onModel;
				play ].

	scripter do
		label: 'Set window extent';
		block: [ :aSpace | aSpace windowExtent: 600 @ 300 ];
		onSpace;
		play.

	scripter
		clickStep: [ :s | 
			s
				label: 'Focus editor';
				// GtSourceCoderEditorId ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Click on the save button';
				// GtMethodCoderSaveActionId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert source coder error attribute';
				// GtSourceCoderEditorId;
				value: [ :aCoderEditor | 
						| anInterval |
						aCoderEditor text
							findAttributesSuchThat: [ :eachAttribute | eachAttribute isKindOf: GtSourceCoderErrorAttribute ]
							indicesDo: [ :aStart :anEnd | anInterval := aStart to: anEnd ].
						anInterval ]
					equals: [ :aCoderEditor | (source indexOf: $s) - 1 to: (source indexOf: $s) - 1 ] ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert error button exists';
				// GtSourceCoderEditorId;
				// GtSourceCoderErrorButtonElementId;
				value: [ :aButton | aButton background paint color blocResolveColorForTheme: aButton theme ]
					equals: [ :aButton | aButton theme status errorBackgroundColor rawColor ] ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert error text is correct';
				onSpaceRoot;
				onDropdown: true;
				// BrEditor;
				value: [ :editor | editor text asString ]
					equals: [ 'Variable is undeclared.' ] ].

	^ scripter
]

{ #category : #'examples - statement selection/motion' }
GtPharoMethodCoderByScripterExamples >> selectStatementsDown [
	<gtExample>
	| aScripter expecteds |
	aScripter := self scripterForBlock: [ self statementMethodCoder ].
	aScripter
		doStep: [ :s | 
			s
				label: 'Move cursor to middle of statement';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOf: $2.
					aSourceEditor textualCoderViewModel
						cursors: (BrTextEditorCursor at: index - 1) ];
				id: GtSourceCoderEditorId ].

	expecteds := #('b := 2' 'b := 2.
			c := 3' 'a = 1
		ifTrue: [ b := 2.
			c := 3 ]
		ifFalse: [ c := 4.
			d := 5 ]' 'a = 1
		ifTrue: [ b := 2.
			c := 3 ]
		ifFalse: [ c := 4.
			d := 5 ].
	d := 6' 'multipleStatementMethod
	| a b c d |
	a := 1.
	a = 1
		ifTrue: [ b := 2.
			c := 3 ]
		ifFalse: [ c := 4.
			d := 5 ].
	d := 6').

	expecteds
		do: [ :each | 
			aScripter shortcut
				combination: BlKeyCombination builder primary shift arrowDown build;
				id: GtSourceCoderEditorId;
				id: GtSourceCoderEditorInnerId;
				play.

			aScripter
				assertStep: [ :s | 
					s
						label: 'Assert selected text';
						value: [ :aSourceEditor | aSourceEditor editor selectedText asString ]
							equals: each;
						id: GtSourceCoderEditorId ] ].

	^ aScripter
]

{ #category : #'examples - statement selection/motion' }
GtPharoMethodCoderByScripterExamples >> selectStatementsUp [
	<gtExample>
	| aScripter expecteds |
	aScripter := self scripterForBlock: [ self statementMethodCoder ].
	aScripter
		doStep: [ :s | 
			s
				label: 'Move cursor to middle of statement';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOf: $2.
					aSourceEditor textualCoderViewModel
						cursors: (BrTextEditorCursor at: index - 1) ];
				id: GtSourceCoderEditorId ].

	expecteds := #('b := 2' 'a = 1
		ifTrue: [ b := 2.
			c := 3 ]
		ifFalse: [ c := 4.
			d := 5 ]' 'a := 1.
	a = 1
		ifTrue: [ b := 2.
			c := 3 ]
		ifFalse: [ c := 4.
			d := 5 ]' 'multipleStatementMethod
	| a b c d |
	a := 1.
	a = 1
		ifTrue: [ b := 2.
			c := 3 ]
		ifFalse: [ c := 4.
			d := 5 ].
	d := 6').

	expecteds
		do: [ :each | 
			aScripter shortcut
				combination: BlKeyCombination builder primary shift arrowUp build;
				id: GtSourceCoderEditorId;
				id: GtSourceCoderEditorInnerId;
				play.

			aScripter
				assertStep: [ :s | 
					s
						label: 'Assert selected text';
						value: [ :aSourceEditor | aSourceEditor editor selectedText asString ]
							equals: each;
						id: GtSourceCoderEditorId ] ].

	^ aScripter
]

{ #category : #'examples - statement selection/motion' }
GtPharoMethodCoderByScripterExamples >> selectStatementsWithError [
	<gtExample>
	| aScripter coder |
	aScripter := self scripterForBlock: [ coder := self statementMethodCoder ].	"Create a syntax error"
	coder appendString: ';'.

	aScripter
		doStep: [ :s | 
			s
				label: 'Move cursor to last statement';
				action: [ :aSourceEditor | 
					| index |
					index := aSourceEditor text asString indexOf: $6.
					aSourceEditor textualCoderViewModel
						cursors: (BrTextEditorCursor at: index - 1) ];
				id: GtSourceCoderEditorId ].

	aScripter shortcut
		combination: BlKeyCombination builder primary shift arrowUp build;
		id: GtSourceCoderEditorId;
		play.

	aScripter
		assertStep: [ :s | 
			s
				label: 'Assert selected text';
				value: [ :aSourceEditor | aSourceEditor editor selectedText asString ]
					equals: '';
				id: GtSourceCoderEditorId ].

	^ aScripter
]

{ #category : #'examples - inline message send' }
GtPharoMethodCoderByScripterExamples >> startInlineMessageFromComponent [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPharoMethodCoder forNewMethod: self class ].

	scripter
		doStep: [ :s | 
			s
				label: 'type in a method with argument';
				action: [ :aCoder | 
					aCoder
						appendString: 'addFirst: anObject to: aCollection
	^ aCollection addFirst: anObject' ];
				onModel ].

	scripter
		doStep: [ :s | 
			s
				label: 'Select part of the message node';
				action: [ :aSourceEditor | 
					aSourceEditor selecter
						from: 51 to: 52;
						select ];
				id: GtSourceCoderEditorId ].

	self openContextMenu: scripter.

	scripter
		mouseMoveOverStep: [ :s | 
			s
				label: 'Hover inline message send';
				onSpaceRoot;
				id: #'context-menu--inline-message' ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Click inline message';
				onSpaceRoot;
				id: #'context-menu--inline-message' ].

	^ scripter
]

{ #category : #'examples - statement selection/motion' }
GtPharoMethodCoderByScripterExamples >> statementMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := GtPharoMethodCoderExamples >> #multipleStatementMethod.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - expansion' }
GtPharoMethodCoderByScripterExamples >> traitMethodCoderSpawnsTrait [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ GtPagerSettings usedPager
					createWrappedOn: (self coderOnMethod: GtPharoProgramNodeVisitor >> #visitSmaCCParseNode:)
							asCoderViewModel asElement ].

	scripter methodCoder
		mouseMoveOver;
		assertHeaderMethodReceiverBehaviorIs: TSmaCCParseNodeVisitor;
		play.

	scripter clickStep: [ :s | s // GtPharoHeaderMethodReceiverBehaviorId ].

	scripter
		assertStep: [ :s | 
			s
				label: 'Assert class name';
				value: [ :anEditor | anEditor text asString ]
					equals: 'TSmaCCParseNodeVisitor';
				onPagerPaneWithIndex: 2;
				// GtBehaviorCoderBehaviorNameId ].

	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoAfterCancel [
	<gtExample>
	| scripter source |
	source := Object sourceCodeAt: #printString.
	[ scripter := self undoRedoAfterTyping.
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryL;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate original string';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ source ] ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				exists;
				label: 'Cancel button exists';
				// GtMethodCoderDiscardChangesActionId ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate edited';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ source , '"a"' ] ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				notExists;
				label: 'Cancel button exists';
				// GtMethodCoderDiscardChangesActionId ] ]
		ensure: [ Object
				compile: source
				classified: (Object protocolNameOfSelector: #printString) ].
	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoOnInitialDisplay [
	<gtExample>
	| scripter |
	scripter := self
			scripterForBlock: [ self coderOnMethod: Object >> #printString ].
	5
		timesRepeat: [ scripter shortcut
				id: GtSourceCoderEditorId;
				combination: BlKeyCombination primaryZ;
				play ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate undo did not change text';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ]
					equals: [ Object sourceCodeAt: #printString ] ].
	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoRedoAfterDiscarding [
	<gtExample>
	| scripter source newSource |
	source := Object sourceCodeAt: #printString.
	newSource := source , '"a"'.
	scripter := self undoRedoAfterTyping.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate original string';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ newSource ] ].

	scripter
		clickStep: [ :s | 
			s
				label: 'Cancel';
				// GtMethodCoderDiscardChangesActionId ].

	scripter
		checkStep: [ :s | 
			s
				label: 'Validate canceled';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ source ] ].

	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate edited';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ newSource ] ].


	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate canceled';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ source ] ].
	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoRedoAfterFormatting [
	<gtExample>
	| scripter source formattedSource |
	source := (Object sourceCodeAt: #printString) , '"a"'.
	formattedSource := (RBParser parseMethod: source) formattedCode.
	scripter := self undoRedoAfterTyping.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate original string';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ source ] ].

	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftF;
		play.

	scripter
		checkStep: [ :s | 
			s
				label: 'Validate formatted';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ formattedSource ] ].

	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate original string';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ source ] ].


	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate formatted';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ formattedSource ] ].
	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoRedoAfterRebuildingCoder [
	<gtExample>
	| oldScripter scripter |
	oldScripter := self undoRedoAfterTyping.
	scripter := self scripter.
	scripter
		substep: 'Open element'
		do: [ :s | 
			s set
				label: 'Initialize Coder UI';
				element: [ :aCoder | oldScripter element coderViewModel asElement ];
				play ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate undo';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ]
					equals: [ Object sourceCodeAt: #printString ] ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate redo';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ]
					equals: [ (Object sourceCodeAt: #printString) , '"a"' ] ].
	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoRedoAfterSaving [
	<gtExample>
	| scripter source |
	source := Object sourceCodeAt: #printString.
	[ scripter := self undoRedoAfterTyping.
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryS;
		play.
	self assert: ((Object sourceCodeAt: #printString) endsWith: '"a"').
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate original string';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ source ] ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryS;
		play.
	self assert: ((Object sourceCodeAt: #printString) endsWith: '"a"') not.

	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate edited';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ] equals: [ source , '"a"' ] ] ]
		ensure: [ Object
				compile: source
				classified: (Object protocolNameOfSelector: #printString) ].
	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoRedoAfterTyping [
	<gtExample>
	| scripter |
	scripter := self undoOnInitialDisplay.
	scripter
		clickStep: [ :s | 
			s
				label: 'focus editor';
				id: GtSourceCoderEditorId ].
	20
		timesRepeat: [ scripter shortcut
				combination: BlKeyCombination arrowDown;
				id: GtSourceCoderEditorId;
				id: GtSourceCoderEditorInnerId;
				play ].
	scripter
		typeStep: [ :s | 
			s
				label: 'Enter comment';
				text: '"a"' ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate source changed';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ]
					equals: [ (Object sourceCodeAt: #printString) , '"a"' ] ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate undo restored source';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ]
					equals: [ Object sourceCodeAt: #printString ] ].
	scripter shortcut
		id: GtSourceCoderEditorId;
		id: GtSourceCoderEditorInnerId;
		combination: BlKeyCombination primaryShiftZ;
		play.
	scripter
		checkStep: [ :s | 
			s
				label: 'Validate redo updated source';
				id: GtSourceCoderEditorId;
				value: [ :each | each text asString ]
					equals: [ (Object sourceCodeAt: #printString) , '"a"' ] ].
	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoRedoRecompileMethod [
	<gtExample>
	| scripter rootClass originalSource |
	scripter := self
			scripterForBlock: [ | method coder |
				environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 1.
				rootClass := environment anyDummyLeafClass.
				method := rootClass anyDummyUnaryMethod realMethod.
				coder := GtPharoMethodCoder forMethod: method.
				coder attributeNamed: #dummyEnvironment put: environment.
				coder attributeNamed: #dummyMethod put: rootClass anyDummyUnaryMethod.
				coder ].
	scripter
		doStep: [ :s | 
			s
				label: 'Type in a method';
				action: [ :coder | 
					originalSource := coder currentSourceText asString.
					coder
						appendString: '
	"This is a comment"' ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Save a method';
				action: [ :coder | coder save ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Check source is different';
				action: [ :coder | self assert: originalSource ~= coder currentSourceText asString ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Undo change';
				action: [ :coder | 
					self assert: GtRefactoryChangeManager instance hasUndoableOperations.
					GtRefactoryChangeManager instance undoChange ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Check source is equal to original';
				action: [ :coder | self assert: originalSource = coder currentSourceText asString ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Redo change';
				action: [ :coder | 
					self assert: GtRefactoryChangeManager instance hasRedoableOperations.
					GtRefactoryChangeManager instance redoChange ];
				onModel ].
	scripter
		doStep: [ :s | 
			s
				label: 'Check source is different after redo';
				action: [ :coder | self assert: originalSource ~= coder currentSourceText asString ];
				onModel ].
	^ scripter
]

{ #category : #'examples - undo/redo' }
GtPharoMethodCoderByScripterExamples >> undoRedoRemoveMethod [
	<gtExample>
	| scripter rootClass selector originalSource |
	scripter := self
			scripterForBlock: [ | method coder |
				environment := GtPharoDummiesGenerator withPackages: 1 classHierarchy: 1.
				rootClass := environment anyDummyLeafClass.
				method := rootClass anyDummyUnaryMethod realMethod.
				selector := method selector.
				originalSource := method sourceCode.
				coder := GtPharoMethodCoder forMethod: method.
				coder attributeNamed: #dummyEnvironment put: environment.
				coder attributeNamed: #dummyMethod put: rootClass anyDummyUnaryMethod.
				coder ].
	scripter
		doStep: [ :s | 
			s
				label: 'Remove method';
				action: [ :coder | coder remove ];
				onModel ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check method no longer exists';
				do: [ :coder | self assert: (rootClass realClass includesSelector: selector) not ] ].
	scripter
		doStep: [ :s | 
			s
				label: 'Undo change';
				action: [ :coder | 
					self assert: GtRefactoryChangeManager instance hasUndoableOperations.
					GtRefactoryChangeManager instance undoChange ];
				onModel ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check method exists';
				do: [ :coder | 
					self assert: (rootClass realClass includesSelector: selector).
					self assert: (rootClass realClass sourceCodeAt: selector) = originalSource ] ].
	scripter
		doStep: [ :s | 
			s
				label: 'Redo change';
				action: [ :coder | 
					self assert: GtRefactoryChangeManager instance hasRedoableOperations.
					GtRefactoryChangeManager instance redoChange ];
				onModel ].
	scripter
		checkStep: [ :s | 
			s
				label: 'Check method no longer exists after redo';
				do: [ :coder | self assert: (rootClass realClass includesSelector: selector) not ] ].
	^ scripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethod [
	<gtExample>
	^ GtPharoDummyFiveObject >> #veryLongMethod
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoder [
	<gtExample>
	| aMethod aCoder |
	aMethod := self veryLongMethod.
	aCoder := self coderOnMethod: aMethod.
	^ aCoder
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderExpandedOnlyUI [
	<gtExample>
	| aScripter |
	aScripter := self scripter.
	aScripter
		substep: 'Initialize Coder Model and UI'
		do: [ :aStep | 
			aStep set
				label: 'Initialize Coder Model';
				model: [ self veryLongMethodCoder ];
				play.
			aStep set
				label: 'Initialize Coder UI';
				element: [ :aCoder | aCoder asExpandedOnlyElement vFitContentLimited ];
				onModel;
				play ].

	aScripter editor
		assertFullyVisibleParagraphAt: #first
			hasText: self veryLongMethod selector asString;
		play.
	aScripter editor
		assertFullyVisibleParagraphAt: #last
			hasText: self veryLongMethodLastLineString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderExpandedOnlyUI_insertEmptyLines [
	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderExpandedOnlyUI.

	aScripter do
		label: 'Insert new lines';
		block: [ :anEditor | 
			anEditor navigator
				moveTo: 79;
				apply.
			anEditor inserter
				atCursor;
				text: self insertedText;
				insert ];
		// GtSourceCoderEditorId;
		play.

	aScripter editor
		assertFullyVisibleParagraphAt: #first
			hasText: self veryLongMethod selector asString;
		play.
	aScripter editor
		assertFullyVisibleParagraphAt: #last
			hasNotText: self veryLongMethodLastLineString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderExpandedOnlyUI_insertEmptyLines_scrollToTheEnd [
	"See https://github.com/feenkcom/gtoolkit/issues/4267"

	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderExpandedOnlyUI_insertEmptyLines.

	aScripter substeps: 'Small scroll events' do: [ :aStep | 
		40 timesRepeat: [
			aStep mouseWheel
				downBy: 3;
				// GtSourceCoderEditorId;
				play ] ].

	aScripter editor
		assertFullyVisibleParagraphAt: #first
			hasNotText: self veryLongMethod selector asString;
		play.
	aScripter editor
		assertFullyVisibleParagraphAt: #last
			hasText: self veryLongMethodLastLineString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderExpandedOnlyUI_insertEmptyLines_scrollToTheEnd_oneBigScroll [
	"See https://github.com/feenkcom/gtoolkit/issues/4267"

	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderExpandedOnlyUI_insertEmptyLines.

	aScripter mouseWheel
		downBy: 100;
		// GtSourceCoderEditorId;
		play.

	aScripter editor
		assertFullyVisibleParagraphAt: #first
			hasNotText: self veryLongMethod selector asString;
		play.
	aScripter editor
		assertFullyVisibleParagraphAt: #last
			hasText: self veryLongMethodLastLineString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderExpandedOnlyUI_insertEmptyLines_scrollToTheEnd_oneBigScroll_scrollToTheBeginning [
	"See https://github.com/feenkcom/gtoolkit/issues/4267"

	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderExpandedOnlyUI_insertEmptyLines_scrollToTheEnd_oneBigScroll.

	aScripter mouseWheel
		upBy: 100;
		// GtSourceCoderEditorId;
		play.

	aScripter editor
		assertFullyVisibleParagraphAt: #first
			hasText: self veryLongMethod selector asString;
		play.
	aScripter editor
		assertFullyVisibleParagraphAt: #last
			hasNotText: self veryLongMethodLastLineString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderExpandedOnlyUI_insertEmptyLines_scrollToTheEnd_scrollToTheBeginning [
	"See https://github.com/feenkcom/gtoolkit/issues/4267"

	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderExpandedOnlyUI_insertEmptyLines_scrollToTheEnd.

	aScripter substeps: 'Small scroll events' do: [ :aStep | 
		40 timesRepeat: [
			aStep mouseWheel
				upBy: 3;
				// GtSourceCoderEditorId;
				play ] ].

	aScripter editor
		assertFullyVisibleParagraphAt: #first
			hasText: self veryLongMethod selector asString;
		play.
	aScripter editor
		assertFullyVisibleParagraphAt: #last
			hasNotText: self veryLongMethodLastLineString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderUI [
	<gtExample>
	| aScripter aScripter1 |
	aScripter1 := self scripter.
	aScripter1
		substep: 'Initialize Coder Model and UI'
		do: [ :aStep | 
			aStep set
				label: 'Initialize Coder Model';
				model: [ self veryLongMethodCoder ];
				play.
			aStep set
				label: 'Initialize Coder UI';
				element: [ :aCoder | aCoder asElement fitContentLimited ];
				onModel;
				play ].
	aScripter := aScripter1.

	aScripter editor
		assertFullyVisibleParagraphAt: #first
			hasText: self veryLongMethod selector asString;
		assertFullyVisibleParagraphAt: #last
			hasText: self veryLongMethodLastLineString asString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderUI_insertEmptyLines [
	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderUI.

	aScripter do
		label: 'Insert new lines';
		block: [ :anEditor | 
			anEditor navigator
				moveTo: 79;
				apply.
			anEditor inserter
				atCursor;
				text: self insertedText;
				insert ];
		// GtSourceCoderEditorId;
		play.

	aScripter editor
		// GtSourceCoderEditorId;
		assertFullyVisibleParagraphAt: #first
			hasText: self veryLongMethod selector asString;
		assertFullyVisibleParagraphAt: #last
			hasNotText: self veryLongMethodLastLineString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderUI_insertEmptyLines_scrollToTheEnd [
	"See https://github.com/feenkcom/gtoolkit/issues/4267"

	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderUI_insertEmptyLines.

	aScripter mouseMoveOver
		label: 'Hover coder element';
		// GtSourceCoderEditorId;
		play.
	
	aScripter substeps: 'Small scroll events' do: [ :aStep | 
		40 timesRepeat: [
			aStep mouseWheel
				downBy: 1;
				// GtSourceCoderEditorId;
				play ] ].

	aScripter editor
		// GtSourceCoderEditorId;
		assertFullyVisibleParagraphAt: #first
			hasNotText: self veryLongMethod selector asString;
		assertFullyVisibleParagraphAt: #last
			hasText: self veryLongMethodLastLineString;
		play.

	aScripter assert
		label: '';
		do: [ :aCoderElement | 
			| aQuery aToolbar |
			aQuery := aCoderElement query // #actions.
			self
				assert: aQuery isEmpty not
				description: [ 'Actions toolbar must exists' ].
			self assert: aQuery result size equals: 1.
			aToolbar := aQuery anyOne.
			self
				assert: aToolbar isVisibleInSpace
				description: ('Actions must be visible in space: {1}' format: {aToolbar}).
			aToolbar
				allParentsDo: [ :aParent | 
					self
						assert: (aToolbar isVisibleFullyInParent: aParent)
						description: ('Actions `{1}` must be visible in parent `{2}`'
								format: {aToolbar.
										aParent}) ] ];
		// GtSourceCoderExpandedContentElement;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderUI_insertEmptyLines_scrollToTheEnd_oneBigScroll [
	"See https://github.com/feenkcom/gtoolkit/issues/4267"

	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderUI_insertEmptyLines.

	aScripter mouseMoveOver
		label: 'Hover coder element';
		// GtSourceCoderEditorId;
		play.
	
	aScripter mouseWheel
		downBy: 100;
		// GtSourceCoderEditorId;
		play.

	aScripter editor
		// GtSourceCoderEditorId;
		assertFullyVisibleParagraphAt: #first
			hasNotText: self veryLongMethod selector asString;
		assertFullyVisibleParagraphAt: #last
			hasText: self veryLongMethodLastLineString;
		play.

	aScripter assert
		label: '';
		do: [ :aCoderElement | 
			| aQuery aToolbar |
			aQuery := aCoderElement query // #actions.
			self
				assert: aQuery isEmpty not
				description: [ 'Actions toolbar must exists' ].
			self assert: aQuery result size equals: 1.
			aToolbar := aQuery anyOne.
			self
				assert: aToolbar isVisibleInSpace
				description: ('Actions must be visible in space: {1}' format: {aToolbar}).
			aToolbar
				allParentsDo: [ :aParent | 
					self
						assert: (aToolbar isVisibleFullyInParent: aParent)
						description: ('Actions `{1}` must be visible in parent `{2}`'
								format: {aToolbar.
										aParent}) ] ];
		// GtSourceCoderExpandedContentElement;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodCoderUI_insertEmptyLines_scrollToTheEnd_scrollToTheBeginning [
	"See https://github.com/feenkcom/gtoolkit/issues/4267"

	<gtExample>
	| aScripter |
	aScripter := self veryLongMethodCoderUI_insertEmptyLines_scrollToTheEnd.

	aScripter substeps: 'Small scroll events' do: [ :aStep | 
		40 timesRepeat: [
			aStep mouseWheel
				upBy: 1;
				// GtSourceCoderEditorId;
				play ] ].

	aScripter editor
		// GtSourceCoderEditorId;
		assertFullyVisibleParagraphAt: #first
			hasText: self veryLongMethod selector asString;
		assertFullyVisibleParagraphAt: #last
			hasNotText: self veryLongMethodLastLineString;
		play.

	^ aScripter
]

{ #category : #'examples - scrolling' }
GtPharoMethodCoderByScripterExamples >> veryLongMethodLastLineString [
	<gtExample>
	| aLine |
	aLine := self veryLongMethod sourceCode lines last.
	self assert: (aLine includesSubstring: '^').
	^ aLine
]

{ #category : #'examples - support' }
GtPharoMethodCoderByScripterExamples >> withActiveMethodAdvice: anAdvice during: aBlock [
	"Evaluate aBlock with anAdvice active in addition to the active method advices"

	| previousAdvices |
	previousAdvices := GtMethodAdvice classPool at: #ActiveAdvices.
	GtMethodAdvice activeAdvices: (GtMethodAdvice activeAdvices copyWith: anAdvice).
	^ aBlock ensure: [ GtMethodAdvice activeAdvices: previousAdvices ]
]
