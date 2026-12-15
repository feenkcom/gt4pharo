Extension { #name : #UnicodeCharacterData }

{ #category : #'*GToolkit-Pharo-Coder-Method-UI' }
UnicodeCharacterData class >> gtViewUnicodeCharacterDatabaseFor: view [
	<gtClassView>
	^ view columnedList
		title: 'Database';
		items: [ self database values sorted ];
		column: 'Unicode' text: [ :each | each printString ] weight: 4;
		column: 'Character' text: [ :each | each character ];
		actionStencil: [ :aButton | 
				GtSpotterDropdownButtonStencil new
					object: self;
					tooltip: 'Search Unicode character database';
					id: GtPharoSearchCodeButtonId;
					objectActOn: [ :anActOnEvent :anItem :theButton | 
						| target |
						target := anActOnEvent objectToSend.
						(target isKindOf: UnicodeCharacterData) 
							ifTrue: [ 
								| columnedList |
						
								columnedList := theButton phlow viewContent 
									allChildrenBreadthFirstDetect: [ :child | 
										child isKindOf:  BrColumnedList ] 
									ifFound: [ :child | child ].
								columnedList scrollToItem: target.
								columnedList selectOne: (columnedList items indexOf: target).
								
								anActOnEvent beActed ] ];
					asElement ]
			tooltip: 'Search Unicode character database'
]
