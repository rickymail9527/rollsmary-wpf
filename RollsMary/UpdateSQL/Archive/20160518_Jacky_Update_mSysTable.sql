

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'IOUPENALTY_F_CHIPB') = 0
BEGIN

	INSERT INTO mSysTable
	VALUES
	(  N'IOUPENALTY_F_CHIPB', N'海外罰息卡 華1 華哥利息咭', N'1000028328', N'SYS', 0, 0, N'' )
END

UPDATE ss SET wDesc = N'營運本金卡CodeIn, 華1 (CheckoutDate< 20131201) => 改為2柜 OP#1484', ss.wValue = '1000031225'
FROM dbo.mSysTable ss WHERE wItemCode = 'IOU_Y_CHIPB03'


IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'BPLAY_EXCHANGE_K_CARD10') = 0
BEGIN

	INSERT INTO mSysTable
	VALUES
	(  N'BPLAY_EXCHANGE_K_CARD10', N'韓10', (SELECT wAgentCodeIn FROM dbo.mAgent WHERE wAgentCode = N'韓國10'), N'SYS', 0, 0, N'' )
END

IF (SELECT COUNT(*) FROM dbo.mSysTable WHERE wItemCode = 'BPLAY_EXCHANGE_K_CARD11') = 0
BEGIN

	INSERT INTO mSysTable
	VALUES
	(  N'BPLAY_EXCHANGE_K_CARD11', N'韓11', (SELECT wAgentCodeIn FROM dbo.mAgent WHERE wAgentCode = N'韓國11'), N'SYS', 0, 0, N'' )
END
