-- Fix wCapitalAmt, wForeignCapitalAmt, wShareDate (using Table test.eCreditTrantest [use [util].[spzRecalCreditTran] to fix data]

-------------------------------------------------------------------------------
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info	

-- Update Current Record
	Select ct.*
	/*
			UPDATE c SET
					  [wCreditAmt] = ct.wCreditAmt
					  ,[wCapitalAmt] = ct.wCapitalAmt
					  ,[wMthInterestAmt] = ct.wMthInterestAmt
					  ,[wCreditCapitalAmt] = ct.wCreditCapitalAmt
					  ,[wStatus] = ct.wStatus
					  ,[wMasterCasinoCreditAmt] = ct.wMasterCasinoCreditAmt
					  ,[wCashLoanAmt] = ct.wCashLoanAmt
					  ,[wCreditAmtYellow] = ct.wCreditAmtYellow
					  ,[wCreditAmtForeign] = ct.wCreditAmtForeign
					  ,[wCreditAmtDiff] = ct.wCreditAmtDiff
					  ,[wCapitalAmtDiff] = ct.wCapitalAmtDiff
					  ,[wMthInterestAmtDiff] = ct.wMthInterestAmtDiff
					  ,[wCreditCapitalAmtDiff] = ct.wCreditCapitalAmtDiff
					  ,[wMasterCasinoCreditAmtDiff] = ct.wMasterCasinoCreditAmtDiff
					  ,[wCashLoanAmtDiff] = ct.wCashLoanAmtDiff
					  ,[wCreditAmtYellowDiff] = ct.wCreditAmtYellowDiff
					  ,[wCreditAmtForeignDiff] = ct.wCreditAmtForeignDiff
					  ,[wForeignCapitalAmt] = ct.wForeignCapitalAmt
					  ,[wForeignCapitalAmtDiff] = ct.wForeignCapitalAmtDiff
					  ,[wShareDate] = ct.wShareDate
	*/
			FROM eCreditTran c
			INNER JOIN [test].[eCreditTrantest] ct on ct.RowID = c.RowID
			WHERE 	(ISNULL(c.wCapitalAmt,0) <> ISNULL(ct.wCapitalAmt,0) Or ISNULL(c.wForeignCapitalAmt,0) <> ISNULL(ct.wForeignCapitalAmt,0) Or ISNULL(c.wMthInterestAmt,0) <> ISNULL(ct.wMthInterestAmt,0) Or
						ISNULL(c.wCreditAmt,0) <> ISNULL(ct.wCreditAmt,0) Or ISNULL(c.wCreditCapitalAmt,0) <> ISNULL(ct.wCreditCapitalAmt,0) Or ISNULL(c.wMasterCasinoCreditAmt,0) <> ISNULL(ct.wMasterCasinoCreditAmt,0) Or
						ISNULL(c.wCashLoanAmt,0) <> ISNULL(ct.wCashLoanAmt,0) Or ISNULL(c.wCreditAmtYellow,0) <> ISNULL(ct.wCreditAmtYellow,0) Or ISNULL(c.wCreditAmtForeign,0) <> ISNULL(ct.wCreditAmtForeign,0) Or 	
						ISNULL(c.wCapitalAmtDiff,0) <> ISNULL(ct.wCapitalAmtDiff,0) Or ISNULL(c.wForeignCapitalAmtDiff,0) <> ISNULL(ct.wForeignCapitalAmtDiff,0) Or ISNULL(c.wMthInterestAmtDiff,0) <> ISNULL(ct.wMthInterestAmtDiff,0) Or
						ISNULL(c.wCreditAmtDiff,0) <> ISNULL(ct.wCreditAmtDiff,0) Or ISNULL(c.wCreditCapitalAmtDiff,0) <> ISNULL(ct.wCreditCapitalAmtDiff,0) Or ISNULL(c.wMasterCasinoCreditAmtDiff,0) <> ISNULL(ct.wMasterCasinoCreditAmtDiff,0) Or
						ISNULL(c.wCashLoanAmtDiff,0) <> ISNULL(ct.wCashLoanAmtDiff,0) Or ISNULL(c.wCreditAmtYellowDiff,0) <> ISNULL(ct.wCreditAmtYellowDiff,0) Or ISNULL(c.wCreditAmtForeignDiff,0) <> ISNULL(ct.wCreditAmtForeignDiff,0) Or
						ISNULL(c.wStatus,'') <> ISNULL(ct.wStatus, '') Or ISNULL(c.wShareDate, CAST('1900/01/01' as DATE)) <> ISNULL(ct.wShareDate, CAST('1900/01/01' as DATE))
					)

-- Create New Record
	/*
			INSERT  INTO dbo.eCreditTran ( [RowID], [wCompNo], [wCageCodeIn],
											   [wCurDateTime], [wAgentCodeIn], [wType],
											   [wCreditDay], [wCreditAmt], [wCapitalAmt],
											   [wMthInterestAmt], [wPercent],
											   [wGuarantorCodeIn], [wCreateDate],
											   [wRemark], [wUpdBy], [wUpdDt],
											   [wCreditCapitalAmt], [wStatus], [wURemark],
											   [wMasterCasinoCreditAmt], [wCashLoanAmt],
											   [wCreditAmtYellow], [wCreditAmtForeign],
											   [wCreditYellow_Type], [wCreditForeign_Type],
											   [wCreditAmtDiff], [wCapitalAmtDiff],
											   [wMthInterestAmtDiff],
											   [wCreditCapitalAmtDiff],
											   [wMasterCasinoCreditAmtDiff],
											   [wCashLoanAmtDiff], [wCreditAmtYellowDiff],
											   [wCreditAmtForeignDiff], [wURemarkDiff],
											   [wCreditYellow_TypeDiff],
											   [wCreditForeign_TypeDiff], [wIOUContractNo],
											   [wAuthBy], [wLocationGrp], [wCurrCode],
											   [wExpiryDateTime], [wForeignCapitalAmt],
											   [wForeignCapitalAmtDiff], [wFxRate],
											   [wShareDate], [wCreditExpiryDate] )
				*/
					SELECT  RowID, 
							[wCompNo], [wCageCodeIn], [wCurDateTime],
							[wAgentCodeIn], [wType], [wCreditDay], [wCreditAmt],
							[wCapitalAmt], [wMthInterestAmt], [wPercent],
							[wGuarantorCodeIn], [wCreateDate], [wRemark], [wUpdBy],
							[wUpdDt], [wCreditCapitalAmt], [wStatus], [wURemark],
							[wMasterCasinoCreditAmt], [wCashLoanAmt], [wCreditAmtYellow],
							[wCreditAmtForeign], [wCreditYellow_Type],
							[wCreditForeign_Type], [wCreditAmtDiff], [wCapitalAmtDiff],
							[wMthInterestAmtDiff], [wCreditCapitalAmtDiff],
							[wMasterCasinoCreditAmtDiff], [wCashLoanAmtDiff],
							[wCreditAmtYellowDiff], [wCreditAmtForeignDiff],
							[wURemarkDiff], [wCreditYellow_TypeDiff],
							[wCreditForeign_TypeDiff], [wIOUContractNo], [wAuthBy],
							[wLocationGrp], [wCurrCode], [wExpiryDateTime],
							[wForeignCapitalAmt], [wForeignCapitalAmtDiff], [wFxRate],
							[wShareDate], [wCreditExpiryDate]
					FROM [test].[eCreditTrantest] ct
					WHERE ct.wUpdateMode='new';
