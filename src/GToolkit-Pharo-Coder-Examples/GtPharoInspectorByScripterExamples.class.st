"
Scripter examples of {{gtClass:GtInspector}} that need the Pharo coder UI, for example the receiver behavior header of a method coder. They live here so that {{gtPackage:GToolkit-Inspector-Examples}} does not depend on Pharo or coder packages.
"
Class {
	#name : #GtPharoInspectorByScripterExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pharo-Coder-Examples'
}

{ #category : #examples }
GtPharoInspectorByScripterExamples >> clickCleanBlockClassInInspector [
	<gtExample>
	<return: #GtInspectorContentElement>
	| scripter inspector |
	scripter := BlScripter new.
	scripter
		doStep: [ :s | 
			s
				label: 'Set space extent';
				block: [ :aSpace | aSpace extent: 650 @ 500 ];
				onSpace ].
	inspector := GtInspectorExamples new basicContentElement.
	inspector object: [ 42 ].
	scripter element: (GtPagerSettings usedPager createWrappedOn: inspector).
	scripter
		clickStep: [ :s | 
			s
				label: 'Click on method receiver behavior header';
				referenceSender;
				// GtPharoHeaderMethodReceiverBehaviorId ].
	scripter
		assertStep: [ :s | 
			s
				id: GtBehaviorCoderBehaviorNameId;
				value: [ :each | each text asString ] equals: self class name asString ].
	^ scripter
]
