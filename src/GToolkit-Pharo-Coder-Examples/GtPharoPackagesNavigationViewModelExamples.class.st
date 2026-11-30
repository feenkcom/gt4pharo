Class {
	#name : #GtPharoPackagesNavigationViewModelExamples,
	#superclass : #Object,
	#instVars : [
		'environment'
	],
	#category : #'GToolkit-Pharo-Coder-Examples-Navigation'
}

{ #category : #'examples - coders' }
GtPharoPackagesNavigationViewModelExamples >> packagesNavigationViewModel [
	<gtExample>
	| aPackagesCoder aPackagesNavigationViewModel |
	
	aPackagesCoder := GtPharoPackagesCoderExamples new packagesCoderOnManyPackages.
	environment := aPackagesCoder optionAt: #dummyEnvironment.
	
	aPackagesNavigationViewModel := GtPharoPackagesNavigationViewModel new
		pharoPackagesCoderModel: aPackagesCoder.

	^ aPackagesNavigationViewModel
]
