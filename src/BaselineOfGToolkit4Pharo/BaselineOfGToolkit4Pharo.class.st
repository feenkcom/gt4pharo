Class {
	#name : #BaselineOfGToolkit4Pharo,
	#superclass : #BaselineOf,
	#category : #BaselineOfGToolkit4Pharo
}

{ #category : #baseline }
BaselineOfGToolkit4Pharo >> baseline: spec [
	<baseline>
	spec for: #'common' do: [
		spec
			baseline: 'Futures' with: [
				spec repository: 'github://feenkcom/pharo-futures:v0.6.175/src' ].
		spec
			baseline: 'GToolkitFileUtility' with: [
				spec repository: 'github://feenkcom/gtoolkit-utility:v0.9.85/src' ].
		spec
			baseline: 'GToolkitExamplesEngine' with: [
				spec repository: 'github://feenkcom/gtoolkit-examples:v0.8.163/src' ].
		spec
			baseline: 'GToolkitCoder' with: [
				spec repository: 'github://feenkcom/gtoolkit-coder:v0.9.335/src' ].
		spec
			baseline: 'GToolkitCompleter' with: [
				spec repository: 'github://feenkcom/gtoolkit-completer:v0.9.232/src' ].
		spec
			baseline: 'GToolkit4Magritte' with: [
				spec repository: 'github://feenkcom/gt4magritte:v0.7.235/src' ].
		spec
			baseline: 'SmaCCRuntime' with: [
				spec repository: 'github://j-brant/SmaCC:d061540d5c870a39e74f37aab43547423277690b/src' ].
		spec
			baseline: 'Unicode' with: [
				spec repository: 'github://feenkcom/pharo-unicode:6009624954a01d2febc984c854581e02834c2d2b/src' ].
		spec
			baseline: 'GToolkitInspector' with: [
				spec repository: 'github://feenkcom/gtoolkit-inspector:v0.9.426/src' ].

		spec package: 'GToolkit-Pharo-System' with: [
			spec requires: #(#GToolkitExamplesEngine) ].
		spec package: 'GToolkit-Pharo-Parser' with: [
			spec requires: #(#SmaCCRuntime) ].
		spec package: 'GToolkit-Pharo-Parser-Examples' with: [
			spec requires: #(#'GToolkit-Pharo-Parser') ].
		spec package: 'GToolkit-Pharo-Index' with: [
			spec requires: #(#GToolkitCompleter #'GToolkit-Pharo-System' #Futures) ].
		spec package: 'GToolkit-Pharo-System-DoneCalls' with: [
			spec requires: #(#'GToolkit-Pharo-System' #'GToolkit-Pharo-Index') ].
		spec package: 'GToolkit-Pharo-SearchFilters' with: [
			spec requires: #(#Futures #GToolkitCoder #'GToolkit-Pharo-System' #'GToolkit-Pharo-Index') ].
		spec package: 'GToolkit-Pharo-SearchFilters-UI' with: [
			spec requires: #(#'GToolkit-Pharo-SearchFilters') ].
		spec package: 'GToolkit-Pharo-SearchFilters-Examples' with: [
			spec requires: #(#'GToolkit-Pharo-SearchFilters') ].
		spec package: 'GToolkit-Pharo-Completer' with: [
			spec requires: #(#SmaCCRuntime #GToolkitCompleter #'GToolkit-Pharo-Index' #'GToolkit-Pharo-Parser' #'GToolkit-Pharo-System') ].
		spec package: 'GToolkit-Pharo-Completer-Examples' with: [
			spec requires: #(#'GToolkit-Pharo-Completer') ].
		spec package: 'GToolkit-Pharo-TestSuite' with: [
			spec requires: #(#Futures #'GToolkit-Pharo-SearchFilters') ].
		spec package: 'GToolkit-Pharo-TestSuite-Remote' with: [
			spec requires: #(#'GToolkit-Pharo-TestSuite') ].
		spec package: 'GToolkit-Pharo-TestSuite-UI' with: [
			spec requires: #(#Futures #GToolkitCoder #'GToolkit-Pharo-TestSuite' #'GToolkit-Pharo-TestSuite-Remote') ].
		spec package: 'GToolkit-Pharo-BaseRefactorings'.
		spec package: 'GToolkit-Pharo-GtRefactorings' with: [
			spec requires: #(#'GToolkit-Pharo-BaseRefactorings') ].
		spec package: 'GToolkit-Pharo-Metamodels' with: [
			spec requires: #(#Futures #GToolkitFileUtility #'GToolkit-Pharo-GtRefactorings' #'GToolkit-Pharo-Parser' #'GToolkit-Pharo-System') ].
		spec package: 'GToolkit-Pharo-Coder-Method' with: [
			spec requires: #(#GToolkitCoder #GToolkitCompleter #GToolkitExamplesEngine #'GToolkit-Pharo-GtRefactorings' #'GToolkit-Pharo-Completer' #'GToolkit-Pharo-Metamodels' #'GToolkit-Pharo-Parser' #'GToolkit-Pharo-SearchFilters' #'GToolkit-Pharo-System' #'GToolkit-Pharo-TestSuite') ].
		spec package: 'GToolkit-Pharo-Coder' with: [
			spec requires: #(#GToolkitCoder #GToolkit4Magritte #GToolkitCompleter #'GToolkit-Pharo-Coder-Method' #'GToolkit-Pharo-Metamodels' #'GToolkit-Pharo-Parser' #'GToolkit-Pharo-SearchFilters' #'GToolkit-Pharo-System') ].
		spec package: 'GToolkit-Pharo-Coder-Method-UI' with: [
			spec requires: #(#GToolkitCoder #GToolkitCompleter #'GToolkit-Pharo-Coder-Method' #'GToolkit-Pharo-Parser' #'GToolkit-Pharo-SearchFilters' #Unicode #GToolkitInspector) ].
		spec package: 'GToolkit-Pharo-Extensions' with: [
			spec requires: #(#GToolkitCoder #'GToolkit-Pharo-Coder' #'GToolkit-Pharo-Coder-Method-UI' #'GToolkit-Pharo-Metamodels' #'GToolkit-Pharo-BaseRefactorings') ].
		spec package: 'GToolkit-Pharo-Coder-UI' with: [
			spec requires: #(#GToolkitCoder #GToolkit4Magritte #GToolkitCompleter #'GToolkit-Pharo-GtRefactorings' #'GToolkit-Pharo-Coder' #'GToolkit-Pharo-Coder-Method' #'GToolkit-Pharo-Coder-Method-UI' #'GToolkit-Pharo-Metamodels' #'GToolkit-Pharo-SearchFilters' #'GToolkit-Pharo-System' #'GToolkit-Pharo-TestSuite' #'GToolkit-Pharo-TestSuite-UI') ].
		spec package: 'GToolkit-Pharo-Coder-AddOns' with: [
			spec requires: #(#'GToolkit-Pharo-Coder-UI') ].
		spec package: 'GToolkit-Pharo-Coder-Method-Examples' with: [
			spec requires: #(#'GToolkit-Pharo-Extensions' #'GToolkit-Pharo-Coder-Method' #'GToolkit-Pharo-SearchFilters' #'GToolkit-Pharo-Coder-AddOns') ].
		spec package: 'GToolkit-Pharo-StrictSymbolComparison' with: [
			spec requires: #(#'GToolkit-Pharo-Coder-AddOns') ].
		spec package: 'GT-PackageWithSuperclasses'.
		spec package: 'GT-PackageWithSubclasses' with: [
			spec requires: #(#'GT-PackageWithSuperclasses') ].
		spec package: 'GT-PackageWithExtensions' with: [
			spec requires: #(#'GT-PackageWithSuperclasses' #'GT-PackageWithSubclasses') ].
		spec package: 'GToolkit-Pharo-Coder-Examples' with: [
			spec requires: #(#'GToolkit-Pharo-Coder' #'GToolkit-Pharo-Coder-AddOns' #'GToolkit-Pharo-Coder-Method' #'GToolkit-Pharo-Coder-Method-UI' #'GToolkit-Pharo-Coder-UI' #'GToolkit-Pharo-Completer' #'GToolkit-Pharo-Metamodels' #'GToolkit-Pharo-Parser' #'GToolkit-Pharo-SearchFilters' #'GToolkit-Pharo-System' #'GToolkit-Pharo-TestSuite' #'GT-PackageWithSuperclasses' #'GT-PackageWithSubclasses' #'GT-PackageWithExtensions') ].
		spec package: 'GToolkit-Pharo-TestSuite-Examples' with: [
			spec requires: #(#'GToolkit-Pharo-Coder' #'GToolkit-Pharo-Coder-Examples' #'GToolkit-Pharo-Coder-Method' #'GToolkit-Pharo-TestSuite' #'GToolkit-Pharo-TestSuite-UI') ].
		spec package: 'GToolkit-Pharo-Coder-Examples-RustEditor' with: [
			spec requires: #(#'GToolkit-Pharo-Coder-Examples') ].
		spec package: 'GToolkit-Pharo-Coder-BigMethods' with: [
			spec requires: #(#GToolkitCoder #'GToolkit-Pharo-Coder-Method' #'GToolkit-Pharo-Coder-Method-UI') ].
	]
]
