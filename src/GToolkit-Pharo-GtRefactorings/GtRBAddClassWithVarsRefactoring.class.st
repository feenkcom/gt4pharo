Class {
	#name : #GtRBAddClassWithVarsRefactoring,
	#superclass : #RBAddClassRefactoring,
	#instVars : [
		'instanceVariableNames',
		'classVariableNames',
		'superclassObject',
		'subclassObjects'
	],
	#category : #'GToolkit-Pharo-GtRefactorings-Refactorings'
}

{ #category : #initialization }
GtRBAddClassWithVarsRefactoring >> addClass: aName superclass: aClass subclasses: aCollection category: aSymbol [
	self className: aName.
	superclassObject := aClass.
	subclassObjects := OrderedCollection withAll: aCollection.
	category := aSymbol.
	packageName := nil.
	tagName := nil
]

{ #category : #preconditions }
GtRBAddClassWithVarsRefactoring >> applicabilityPreconditions [
	| conds |
	conds := OrderedCollection new.
	self
		forPharo13AndNewer: [ conds addAll: super applicabilityPreconditions ]
		forOlder: [ conds add: super applicabilityPreconditions ].
	self instanceVariableNames
		do: [ :each | 
			conds add: (RBCondition isValidInstanceVariableName: each for: superclass).
			conds add: (RBCondition definesInstanceVariable: each in: superclass) not.
			conds add: (RBCondition isGlobal: each in: self model) not ].
	self classVariableNames
		do: [ :each | 
			conds add: (RBCondition definesClassVariable: each in: superclass) not.
			conds add: (RBCondition isGlobal: each in: self model) not.
			conds add: (RBCondition isValidClassVarName: each for: superclass) ].
	^ self applicabilityPreconditionsFor: conds
]

{ #category : #transforming }
GtRBAddClassWithVarsRefactoring >> basicTransform [
	self model
		defineClassWithDefinition: self classDefinition;
		reparentClasses: subclasses to: (self model classNamed: className asSymbol)
]

{ #category : #transforming }
GtRBAddClassWithVarsRefactoring >> classDefinition [
	packageName ifNotNil: [ ^ self packageClassDefinition ].
	^ '<1s> subclass: #<2s> instanceVariableNames: <3p> classVariableNames: <4p> poolDictionaries: '''' category: <5p>'
		expandMacrosWithArguments: (Array
				with: superclass name
				with: className
				with: self instanceVariableNamesString
				with: self classVariableNamesString
				with: category asString)
]

{ #category : #accessing }
GtRBAddClassWithVarsRefactoring >> classVariableNames [
	^ classVariableNames
]

{ #category : #accessing }
GtRBAddClassWithVarsRefactoring >> classVariableNames: aCollection [
	classVariableNames := aCollection
]

{ #category : #accessing }
GtRBAddClassWithVarsRefactoring >> classVariableNamesString [
	^ String space join: self classVariableNames
]

{ #category : #initialize }
GtRBAddClassWithVarsRefactoring >> initialize [
	super initialize.
	instanceVariableNames := OrderedCollection new.
	classVariableNames := OrderedCollection new
]

{ #category : #accessing }
GtRBAddClassWithVarsRefactoring >> instanceVariableNames [
	^ instanceVariableNames
]

{ #category : #accessing }
GtRBAddClassWithVarsRefactoring >> instanceVariableNames: aCollection [
	instanceVariableNames := aCollection
]

{ #category : #accessing }
GtRBAddClassWithVarsRefactoring >> instanceVariableNamesString [
	^ String space join: self instanceVariableNames
]

{ #category : #transforming }
GtRBAddClassWithVarsRefactoring >> packageClassDefinition [
	^ String
		streamContents: [ :stream | 
			stream << superclass name << ' << ' << className asSymbol storeString
				<< ' slots: {'.
			self instanceVariableNames
				do: [ :name | stream << name asSymbol storeString ]
				separatedBy: [ stream << '. ' ].
			stream << '}; sharedVariables: {'.
			self classVariableNames
				do: [ :name | stream << name asSymbol storeString ]
				separatedBy: [ stream << '. ' ].
			stream << '}; package: ' << packageName storeString.
			tagName ifNotNil: [ stream << '; tag: ' << tagName storeString ] ]
]

{ #category : #transforming }
GtRBAddClassWithVarsRefactoring >> prepareForExecution [
	superclass := self classObjectFor: superclassObject.
	subclasses := subclassObjects collect: [ :each | self classObjectFor: each ].
	super prepareForExecution
]

{ #category : #transforming }
GtRBAddClassWithVarsRefactoring >> privateTransform [
	self basicTransform
]

{ #category : #transforming }
GtRBAddClassWithVarsRefactoring >> transform [
	self basicTransform
]
