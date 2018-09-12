	
	if not exists (Select * from dbo.mSettleInstantSet where wtype='EXP_CARD_MANILA')
	begin 
		INSERT INTO mSettleInstantSet (wCompNo,	wType,	wItemCode,	wDesc,	wValue,	wOption,	wLvlAgentCodeIn,	wIsEditByUser,	wOptValue,	wSettleType,	wUpdBy,	wUpdDt,	wOptType,	wOtherValue)
									Select 0, 	'EXP_CARD_MANILA','SYS', N'Expense Card °¨®ø1', '9500026239', '', '', 0, '', '', 0, getdate(), '', ''
	end
