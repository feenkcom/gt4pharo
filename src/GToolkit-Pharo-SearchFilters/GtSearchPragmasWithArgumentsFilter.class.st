Class {
	#name : #GtSearchPragmasWithArgumentsFilter,
	#superclass : #GtSearchPragmasFilter,
	#instVars : [
		'arguments'
	],
	#category : #'GToolkit-Pharo-SearchFilters-Filters'
}

{ #category : #'instance creation' }
GtSearchPragmasWithArgumentsFilter class >> forPragma: aSymbol withArguments: anArray [
	^ self new
		symbol: aSymbol;
		arguments: anArray
]

{ #category : #accessing }
GtSearchPragmasWithArgumentsFilter >> arguments [
	^ arguments
]

{ #category : #accessing }
GtSearchPragmasWithArgumentsFilter >> arguments: anObject [
	arguments := anObject
]

{ #category : #accessing }
GtSearchPragmasWithArgumentsFilter >> includesMethod: aCompiledMethod [
	"The arguments of the filter may be typed Strings, those of the pragma Symbols: compare them by content"

	| pragmaArguments |
	symbol ifNil: [ ^ true ].
	(super includesMethod: aCompiledMethod) ifFalse: [ ^ false ].
	pragmaArguments := (aCompiledMethod pragmaAt: symbol) arguments.
	^ self arguments allSatisfy: [ :each | pragmaArguments includesSameContentAs: each ]
]

{ #category : #accessing }
GtSearchPragmasWithArgumentsFilter >> initialize [
	arguments := {}
]

{ #category : #testing }
GtSearchPragmasWithArgumentsFilter >> isMethodPragmaFilter [
	"Not the filter of the Pragma drop-down"

	^ false
]
