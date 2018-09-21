if not exists (select * from mLookUp where wType ='VIP_TIPSTATUS')
begin
	INSERT INTO mLookUp 
	(
		[wType],
		[wCode],
		[wSeqNo],
		[wTitle],
		[wDescr],
		[wActive],
		[wUpdBy],
		[wUpdDt],
		[wUserLineGrp],
		[wParentCode],
		[wCanEdit],
		[wCanSelect]
	)
	VALUES
	('VIP_TIPSTATUS', 'OPEN', 1, N'未存款', N'未存款', 'Y', 0, GETDATE(), N'', '', 'Y', 'Y' ), 
	('VIP_TIPSTATUS', 'CANCEL', 2, N'已取消', N'已取消', 'Y', 0, GETDATE(), N'', '', 'Y', 'Y' ),
	('VIP_TIPSTATUS', 'CLOSE', 3, N'存款', N'存款', 'Y', 0, GETDATE(), N'', '', 'Y', 'Y' )
end

