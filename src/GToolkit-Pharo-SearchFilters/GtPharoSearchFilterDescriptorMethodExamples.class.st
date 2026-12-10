"
Examples of {{gtMethod:GtSearchFilter class>>#filterDescriptorMethod}} for Pharo filters, which live in this package and therefore cannot be referenced from `GToolkit-SearchFilters`.
"
Class {
	#name : #GtPharoSearchFilterDescriptorMethodExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-SearchFilters-Examples'
}

{ #category : #examples }
GtPharoSearchFilterDescriptorMethodExamples >> filterWithGlobalDescriptorOnly [
	<gtExample>
	<return: #CompiledMethod>
	| aMethod |
	aMethod := GtSearchClassMethodsFilter filterDescriptorMethod.
	self assert: aMethod selector equals: #globalFilterDescriptor2.
	self assert: aMethod methodClass equals: GtSearchClassMethodsFilter class.
	^ aMethod
]

{ #category : #examples }
GtPharoSearchFilterDescriptorMethodExamples >> filterWithOwnDescriptorFor [
	<gtExample>
	<return: #CompiledMethod>
	| aMethod |
	aMethod := GtSearchMethodCategoryFilter filterDescriptorMethod.
	self assert: aMethod selector equals: #filterDescriptor2For:.
	self assert: aMethod methodClass equals: GtSearchMethodCategoryFilter class.
	^ aMethod
]
