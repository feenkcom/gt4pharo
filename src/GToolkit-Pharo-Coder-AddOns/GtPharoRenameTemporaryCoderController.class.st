"
I rename a temporary variable or an argument of a method or a block in a coder. Only occurrences in the same scope are renamed; a variable shadowed by a nested scope is different, see {{gtMethod:GtPharoRenameTemporaryCoderController>>#otherRenameIntervals}}. For an implicit variable in a Lepiter snippet, I notify the page and rename matching references in its other snippets, see {{gtMethod:GtPharoRenameTemporaryCoderController>>#installRelatedCoders}}. The new name must not be reserved, visible in the variable's scope, or used by the class, see {{gtMethod:GtPharoRenameTemporaryCoderController>>#forbiddenNames}}.

There are no refactorings to preview. Enter applies the rename, see {{gtMethod:GtPharoRenameTemporaryCoderController>>#acceptRename}}. Escape cancels it. Until acceptance the source is unchanged. I replace the temporary variable rename implemented by {{gtClass:GtCoderViewModelRenameAction}}. See {{gtMethod:GtPharoSourceCoder>>#renameNewNode:in:documentId:for:}}.

# Examples
{{gtExample:GtPharoRenameVariableModelRustEditorExamples>>#rustScripterEditorWithTempReceiverMethod_enterAppliesRename | codeExpanded=false | previewExpanded | previewHeight=400}}
{{gtExample:LePharoSnippetByScripterExamples>>#renameImplicitVariableAcrossLepiterPage | codeExpanded=false | previewExpanded | previewHeight=400}}
"
Class {
	#name : #GtPharoRenameTemporaryCoderController,
	#superclass : #GtPharoRenameVariableCoderController,
	#instVars : [
		'relatedCoders',
		'relatedRenameAttributes'
	],
	#category : #'GToolkit-Pharo-Coder-AddOns-Refactoring - Method New'
}

{ #category : #actions }
GtPharoRenameTemporaryCoderController >> acceptRename [
	| aNewSource |
	variableModel isModified ifFalse: [ ^ self uninstall ].
	variableModel isValid ifFalse: [ ^ self ].
	aNewSource := self sourceAfterRename.
	self uninstall.
	sourceCoderViewModel
		sourceText: aNewSource asRopedText
		from: self
		synchronously: true.
	relatedCoders
		ifNotNil: [ :coders | 
			coders
				do: [ :each | 
					each
						renameImplicitTemporary: variableModel originalName
						to: variableModel currentName ] ]
]

{ #category : #hooks }
GtPharoRenameTemporaryCoderController >> createRefactoringsStencil [
	"A temporary variable is renamed in the source of the coder, there are no refactorings."

	^ nil
]

{ #category : #hooks }
GtPharoRenameTemporaryCoderController >> forbiddenNames [
	"The new name must not be reserved, visible in the variable's scope, or used by the class."

	| aDefiner aScope someParents someNames aBehavior |
	aDefiner := originalNode whoDefines.
	aScope := aDefiner ifNil: [ originalNode topParent ].
	someParents := aDefiner ifNil: [ #() ] ifNotNil: [ aDefiner allParents ].
	someNames := Set withAll: self reservedNames.
	aScope
		withAllNodesDo: [ :each | each isVariable ifTrue: [ someNames add: each source ] ].
	originalNode topParent
		withAllNodesDo: [ :each | 
			(each isVariable
				and: [ each whoDefines
						ifNil: [ false ]
						ifNotNil: [ :anOtherDefiner | someParents anySatisfy: [ :eachParent | eachParent == anOtherDefiner ] ] ])
				ifTrue: [ someNames add: each source ] ].
	aBehavior := sourceCoderViewModel behavior.
	aBehavior
		ifNotNil: [ someNames addAll: (aBehavior allInstVarNames collect: #asString).
			someNames
				addAll: (aBehavior instanceSide allClassVarNames collect: #asString) ].
	^ someNames asArray
]

{ #category : #hooks }
GtPharoRenameTemporaryCoderController >> includesRefactoringsPreview [
	^ false
]

{ #category : #private }
GtPharoRenameTemporaryCoderController >> installRelatedCoders [
	| anAnnouncement originalSource |
	anAnnouncement := GtCoderRenameTemporaryRequestedAnnouncement new
			variableName: self originalName.
	sourceCoderViewModel coderModel notifyAndAnnounce: anAnnouncement.
	relatedCoders := anAnnouncement interestedCoders
			reject: [ :each | each == sourceCoderViewModel coderModel ].
	relatedRenameAttributes := OrderedCollection new.
	originalSource := sourceCoderViewModel sourceText
			from: originalNode startPosition
			to: originalNode stopPosition.
	relatedCoders
		do: [ :eachCoder | 
			eachCoder
				implicitVariableReferencesTo: self originalName
				do: [ :eachNode | 
					| anAttribute |
					anAttribute := GtRenamePreviewAttribute new text: originalSource.
					(eachCoder currentSourceText
						from: eachNode startPosition
						to: eachNode stopPosition) attributes: {anAttribute}.
					relatedRenameAttributes add: anAttribute ].
			eachCoder sourceChangedTo: eachCoder currentSourceText ].
	variableModel announcer
		when: GtPharoRenameVariableNameChanged
		send: #onGtPharoRenameVariableNameChanged:
		to: self
]

{ #category : #announcements }
GtPharoRenameTemporaryCoderController >> onGtPharoRenameVariableNameChanged: anAnnouncement [
	anAnnouncement variableModel = variableModel ifFalse: [ ^ self ].
	relatedRenameAttributes
		do: [ :each | each updateText: anAnnouncement currentName asRopedText ]
]

{ #category : #'event handling' }
GtPharoRenameTemporaryCoderController >> onGtPharoRenameVariableRefactoringsPreviewRequested: anAnnouncement [
	anAnnouncement variableModel = variableModel ifFalse: [ ^ self ].

	self acceptRename
]

{ #category : #hooks }
GtPharoRenameTemporaryCoderController >> otherRenameIntervals [
	"Rename occurrences in the same scope. An unbound snippet variable uses the snippet root as its search scope."

	| aDefiner aScope someIntervals |
	aDefiner := originalNode whoDefines.
	aScope := aDefiner ifNil: [ originalNode topParent ].
	someIntervals := OrderedCollection new.
	aScope
		withAllNodesDo: [ :each | 
			(each ~~ originalNode
				and: [ each isVariable
						and: [ each source = self originalName and: [ each whoDefines == aDefiner ] ] ])
				ifTrue: [ someIntervals add: each name sourceInterval ] ].
	^ someIntervals
]

{ #category : #hooks }
GtPharoRenameTemporaryCoderController >> refactoringName [
	^ 'Rename temporary variable'
]

{ #category : #hooks }
GtPharoRenameTemporaryCoderController >> reservedNames [
	^ #('self' 'super' 'true' 'false' 'nil' 'thisContext')
]

{ #category : #installation }
GtPharoRenameTemporaryCoderController >> safelyInstall [
	super safelyInstall.
	originalNode whoDefines ifNil: [ self installRelatedCoders ].
	variableModel announcer
		when: GtPharoRenameVariableRefactoringsPreviewRequested
		send: #onGtPharoRenameVariableRefactoringsPreviewRequested:
		to: self
]

{ #category : #actions }
GtPharoRenameTemporaryCoderController >> sourceAfterRename [
	"Return the source of the coder in which all occurrences are replaced by the new name."

	| aSource aPosition |
	aSource := sourceCoderViewModel sourceText asString.
	aPosition := 1.
	^ String
		streamContents: [ :aStream | 
			(variableModel originalIntervals
				asSortedCollection: [ :a :b | a first <= b first ])
				do: [ :eachInterval | 
					aStream
						nextPutAll: (aSource copyFrom: aPosition to: eachInterval first - 1);
						nextPutAll: variableModel currentName.
					aPosition := eachInterval last + 1 ].
			aStream nextPutAll: (aSource copyFrom: aPosition to: aSource size) ]
]

{ #category : #private }
GtPharoRenameTemporaryCoderController >> uninstall [
	super uninstall.
	relatedCoders ifNil: [ ^ self ].
	relatedCoders
		do: [ :eachCoder | 
			eachCoder currentSourceText
				clearAttributes: [ :eachAttribute | relatedRenameAttributes includes: eachAttribute ].
			eachCoder sourceChangedTo: eachCoder currentSourceText ]
]
