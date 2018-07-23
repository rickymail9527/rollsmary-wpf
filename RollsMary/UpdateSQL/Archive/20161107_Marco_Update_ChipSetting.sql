SELECT * FROM mChip Where wCompNo=80
SELECT * FROM dbo.mRollCombo WHERE wLocationGrp='mac01'
	/*
		Update c Set wCurrCodeRelate=N'HKD' From mChip c Where wCompNo=80 And wChipCode='HKD'
		--
		SELECT * FROM dbo.mRollCombo WHERE wLocationGrp='mac01' And wChipCode='HKD' And wCurrCode='CNY'
		Update c Set wCompNoAvailable='10,15,16,18,19,21,22,23,24,25,26,28,29,40,50,60,61,62,70,85,86,90'
			FROM dbo.mRollCombo c WHERE wLocationGrp='mac01' And wChipCode='HKD' And wCurrCode='CNY'
	*/
SELECT * FROM mChip Where wCompNo=27
SELECT * FROM dbo.mRollCombo WHERE wLocationGrp='mac01'
	/*
		Update c Set wCurrCodeRelate=N'HKD' From mChip c Where wCompNo=27 And wChipCode='HKD'
		--
		Declare @sRID bigint, @sStartRID bigint
		Declare @pCreateCompNo int = 27
		EXEC spa.GetRowID_Mut @pCreateCompNo, 'mChip', 1, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (1-1)
		Insert into mChip 
				(RowID, wCompNo, wCageCodeIn, wChipCode, wCName, wEName, wStatus, wTerminateDate, wUpdBy, wUpdDt, wCurrCodeRelate, wSecretPlayGrpChip, wChipType)
			Select @sStartRID + 1, @pCreateCompNo, (convert(bigint, @pCreateCompNo) * 100000000)+1, N'CNY', N'¤H¥Á¹ô½X', N'CNY Chip', 'A', NULL, 1000000001, getdate(), N'CNY', N'CNY', NULL
		--
		SELECT * FROM dbo.mRollCombo WHERE wLocationGrp='mac01' And wChipCode='CNY' And wCurrCode='CNY'
		Update c Set wCompNoAvailable='27,80'
			FROM dbo.mRollCombo c WHERE wLocationGrp='mac01' And wChipCode='CNY' And wCurrCode='CNY'
	*/