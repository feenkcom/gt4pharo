Class {
	#name : #GtPharoEmbeddedMethodId,
	#superclass : #GtPharoCoderElementId,
	#category : #'GToolkit-Pharo-Coder-AddOns-Coder - Ids'
}

{ #category : #'instance creation' }
GtPharoEmbeddedMethodId class >> forExpanderId: anId [
	^ anId isIndexed ifTrue: [ self indexed: anId index ] ifFalse: [ self ]
]

{ #category : #converting }
GtPharoEmbeddedMethodId >> asSymbol [
	^ #'pharo-coder--embedded'
]
