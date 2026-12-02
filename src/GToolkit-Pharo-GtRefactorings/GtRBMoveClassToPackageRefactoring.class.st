Class {
	#name : #GtRBMoveClassToPackageRefactoring,
	#superclass : #RBClassTransformation,
	#instVars : [
		'packageName',
		'tagName',
		'explicitPlacement'
	],
	#category : #'GToolkit-Pharo-GtRefactorings-Refactorings'
}

{ #category : #'instance creation' }
GtRBMoveClassToPackageRefactoring class >> model: aRBModel move: aClassName to: aPackageName [
	^ self new
		model: aRBModel;
		move: aClassName to: aPackageName;
		yourself
]

{ #category : #'instance creation' }
GtRBMoveClassToPackageRefactoring class >> model: aRBModel move: aClassName toPackage: aPackageName tag: aTagName [
	^ self new
		model: aRBModel;
		move: aClassName
			toPackage: aPackageName
			tag: aTagName;
		yourself
]

{ #category : #'instance creation' }
GtRBMoveClassToPackageRefactoring class >> move: aClassName to: aPackageName [
	^ self new
		move: aClassName to: aPackageName;
		yourself
]

{ #category : #'instance creation' }
GtRBMoveClassToPackageRefactoring class >> move: aClassName toPackage: aPackageName tag: aTagName [
	^ self new
		move: aClassName
			toPackage: aPackageName
			tag: aTagName;
		yourself
]

{ #category : #preconditions }
GtRBMoveClassToPackageRefactoring >> applicabilityPreconditions [
	| conds |
	conds := OrderedCollection new.
	conds
		add: (RBCondition
				withBlock: [ self definingClass isNotNil ]
				errorString: 'Class named ' , className , ' does not exist').
	conds
		add: (RBCondition
				withBlock: [ packageName notNil and: [ packageName notEmpty ] ]
				errorString: 'Not a valid package name').
	^ self
		forPharo13AndNewer: [ conds ]
		forOlder: [ conds inject: RBCondition true into: [ :sum :each | sum & each ] ]
]

{ #category : #executing }
GtRBMoveClassToPackageRefactoring >> ensurePackageCreated [
	| destinationPackage |
	destinationPackage := self definingClass packageName asSymbol.
	(model includesPackageNamed: destinationPackage)
		ifFalse: [ model addPackageNamed: destinationPackage ]
]

{ #category : #'initialize-release' }
GtRBMoveClassToPackageRefactoring >> move: aClassName to: aPackageName [
	self className: aClassName.
	packageName := aPackageName.
	explicitPlacement := false.
	tagName := nil
]

{ #category : #initialization }
GtRBMoveClassToPackageRefactoring >> move: aClassName toPackage: aPackageName tag: aTagName [
	self move: aClassName to: aPackageName.
	explicitPlacement := true.
	tagName := aTagName isEmptyOrNil ifFalse: [ aTagName ]
]

{ #category : #executing }
GtRBMoveClassToPackageRefactoring >> privateTransform [
	| targetClass change |
	targetClass := self definingClass.
	explicitPlacement == true
		ifTrue: [ targetClass
				packageName: packageName asSymbol;
				tagName: tagName.
			change := RBClassRepackagingChange
					repackage: targetClass
					in: targetClass packageName
					tag: tagName ]
		ifFalse: [ targetClass category: packageName.
			change := GtRBClassPackageChange category: packageName for: targetClass ].
	self ensurePackageCreated.
	self model changes addChange: change
]
