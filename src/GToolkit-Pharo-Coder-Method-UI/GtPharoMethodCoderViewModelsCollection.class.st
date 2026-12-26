"
I represent the indexed compiled methods of a methods coder. I answer coder view models on demand and resolve scroll targets from the compiled methods.
"
Class {
	#name : #GtPharoMethodCoderViewModelsCollection,
	#superclass : #SequenceableCollection,
	#instVars : [
		'compiledMethods',
		'methodsCoderViewModel'
	],
	#category : #'GToolkit-Pharo-Coder-Method-UI-! View Models'
}

{ #category : #'instance creation' }
GtPharoMethodCoderViewModelsCollection class >> compiledMethods: aCollection viewModel: aMethodsCoderViewModel [
	^ self new compiledMethods: aCollection viewModel: aMethodsCoderViewModel
]

{ #category : #accessing }
GtPharoMethodCoderViewModelsCollection >> at: anIndex [
	^ methodsCoderViewModel
		viewModelForCompiledMethod: (compiledMethods at: anIndex)
]

{ #category : #initialization }
GtPharoMethodCoderViewModelsCollection >> compiledMethods: aCollection viewModel: aMethodsCoderViewModel [
	compiledMethods := aCollection.
	methodsCoderViewModel := aMethodsCoderViewModel
]

{ #category : #enumerating }
GtPharoMethodCoderViewModelsCollection >> indexOfScrollTarget: aScrollTarget [
	^ compiledMethods
		detectIndex: [ :aCompiledMethod | aScrollTarget applicableToCompiledMethod: aCompiledMethod ]
		ifNone: [ 0 ]
]

{ #category : #printing }
GtPharoMethodCoderViewModelsCollection >> printOn: aStream [
	self printNameOn: aStream.
	aStream
		nextPut: $(;
		print: self size;
		nextPutAll: ' compiled methods)'
]

{ #category : #accessing }
GtPharoMethodCoderViewModelsCollection >> size [
	^ compiledMethods size
]

{ #category : #accessing }
GtPharoMethodCoderViewModelsCollection >> species [
	^ Array
]
