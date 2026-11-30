Class {
	#name : #GtPharoPackagesNavigationElementExamples,
	#superclass : #Object,
	#instVars : [
		'environment'
	],
	#category : #'GToolkit-Pharo-Coder-Examples-Navigation'
}

{ #category : #examples }
GtPharoPackagesNavigationElementExamples >> packagesNavigationView [
	<gtExample>
	| aPackagesNavigationViewModel aPackagesNavigationElement |
	
	aPackagesNavigationViewModel := GtPharoPackagesNavigationViewModelExamples new packagesNavigationViewModel.
	environment := aPackagesNavigationViewModel pharoPackagesCoderModel optionAt: #dummyEnvironment.

	aPackagesNavigationElement := GtPharoPackagesNavigationElement new
		pharoPackagesNavigationViewModel: aPackagesNavigationViewModel.

	^ aPackagesNavigationElement
]
