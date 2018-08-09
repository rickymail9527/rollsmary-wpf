SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetFundOut]

	/*
		版面:電投記錄管理

		客人提取, 分卡做轉帳 / 回M
	*/

	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pNonceToken			VARCHAR(64), 
	@pSessionID				BIGINT,
	@pRefRid				BIGINT,
	@pUpdBy					BIGINT,
	@pAuthBy				BIGINT,
	@pTryRun				CHAR(1),
	@pGUID					VARCHAR(30) OUTPUT,
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

As
BEGIN
	SET NOCOUNT ON;
	/*
		有M必須所有錢先回M
	*/

	DECLARE @Result AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action

	)
	--SELECT * FROM  @Result	RETURN
	
	IF (SELECT COUNT(1)
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wSessionID = @pSessionID
			AND ettd.wRefRid = @pRefRid
			AND ettd.wType = 'FUND_OUT_PROCESS'
		) > 0
	BEGIN
		SET @pErrCode = 7079
		SET @pErrMsg = N'記錄已交易'
		RETURN;
	END

	Create table #sCurrList
	(	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr varchar(3)		
	);

	Insert into #sCurrList (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	EXEC dbo.spqGetCurrList '', 'HKD', '', '';	
		
	DECLARE @sThisTableName VARCHAR(50) = 'eTelebetTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRunIndex INT = 1,
		@sRunCnt INT = 0,
		@sGUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TBO'),
		@sEasyBetStoreCardAgentCodeIn VARCHAR(14) = '',
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),
		@sXMLStr NVARCHAR(MAX) = '',
		@sRatio NUMERIC(18,4) = 0,
		@sWithdrawal_CapitalAmt NUMERIC(18, 4),
		@sWithdrawal_WinAmt NUMERIC(18, 4),
		@sAgentCodeIn_A VARCHAR(14),
		@sAgentCodeIn_B VARCHAR(14),
		@sSessionIDRemark NVARCHAR(30) = N' [入場編號:' + CAST(@pSessionID AS NVARCHAR(10)) + ']'

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';
	
	BEGIN TRY
		SELECT @sAgentCodeIn_A = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'EASYBET_STORE_CARD'
		SELECT @sAgentCodeIn_B = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'EASYBET_B_STORE_CARD'

		SELECT @sCustomerRID = tt.wCustomerRid,
			@sCustomerCName = mc.wCustCName,
			@sRatio = (1 - (tt.wRatio/ 100))
		FROM eTelebetTran tt
		INNER JOIN dbo.mCustomer mc
			ON tt.wCustomerRid = mc.RowID
		WHERE tt.wSessionID = @pSessionID

		IF (@sRatio = 1) --0佔
		BEGIN
			SET @sEasyBetStoreCardAgentCodeIn = @sAgentCodeIn_A
		END
		ELSE --有佔成
		BEGIN
			SET @sEasyBetStoreCardAgentCodeIn = @sAgentCodeIn_B
		END

		SELECT @sWithdrawal_CapitalAmt = SUM(ettd.wWithdrawal_Capital),
			@sWithdrawal_WinAmt = SUM(ettd.wWithdrawal_Win)
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wSessionID = @pSessionID
			AND ettd.wType = 'FUND_OUT'
			AND ettd.wRefRid = @pRefRid

		--Marker
		SELECT ROW_NUMBER() OVER (
				ORDER BY iou.wCurDateTime
				) AS wRunID,
			iou.wCompNo,
			iou.wCageCodeIn,
			iou.wCounter,
			iou.wAgentCodeIn,
			iou.wRefNo AS wIOURefNo,
			iou.wAmount - iou.wTotSetAmt AS wOutstanding,
			iou.wCurrCode,
			0 AS wRtnAmt
		INTO #sTeleBetMarkerData
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ett.RowID = ettd.wTelebetTranRid
		INNER JOIN dbo.eIOUTran iou
			ON ISNULL(ettd.wIOUGuid, '') = iou.wGuid
				AND RIGHT(iou.wTranType, 1) = 'O'
				AND iou.wStatus = 'O'
		WHERE ett.wSessionID = @pSessionID
		
		-- Fund out Amount
		;WITH cteFundOutCapital AS (
			SELECT ettd.wCompNo,
				ettd.wCageCodeIn,
				ett.wAgentCodeIn,
				ett.wCurrCode,
				SUM(ettd.wWithdrawal_Capital) AS wFundOutCapitalAmt,
				SUM(ettd.wWithdrawal_Win) AS wFundOutWinAmt
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			WHERE ett.wSessionID = @pSessionID
				AND ettd.wType = 'FUND_OUT'
				AND ettd.wRefRid = @pRefRid
			GROUP BY ettd.wCompNo,
				ettd.wCageCodeIn,
				ett.wAgentCodeIn,
				ett.wCurrCode
		), cteOverFlowPoint AS (
			SELECT ettd.wCompNo,
				ettd.wCageCodeIn,
				CASE WHEN (
				(SUM(ettd.wWithdrawal_Capital) * @sRatio)
				+
				(SUM(ettd.wWithdrawal_Win) * @sRatio)
				-
				CAST(FLOOR(SUM(ettd.wWithdrawal_Capital) * @sRatio) AS NUMERIC)
				-
				CAST(FLOOR(SUM(ettd.wWithdrawal_Win) * @sRatio) AS NUMERIC)
				) >= 1 THEN 1 ELSE 0 END AS wOverFlowPoint
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			WHERE ett.wSessionID = @pSessionID
				AND ettd.wType = 'FUND_OUT'
				AND ettd.wRefRid = @pRefRid
			GROUP BY ettd.wCompNo,
				ettd.wCageCodeIn
		)
		SELECT ROW_NUMBER() OVER (ORDER BY cfoc.wCompNo) AS wRunID,
			cfoc.wCompNo,
			cfoc.wCageCodeIn,
			'1' AS wCounter,
			cfoc.wAgentCodeIn,
			@sEasyBetStoreCardAgentCodeIn AS wTranAgentCodeIn,
			cfoc.wCurrCode,
			FLOOR(cfoc.wFundOutCapitalAmt * @sRatio) AS wFundOutCapitalAmt, -- 提取本金
			FLOOR(cfoc.wFundOutWinAmt * @sRatio) + ISNULL(cofp.wOverFlowPoint, 0) AS wFundOutWinAmt -- 提取贏錢
		INTO #sTeleBetTranData
		FROM cteFundOutCapital cfoc
		INNER JOIN cteOverFlowPoint cofp
			ON cofp.wCompNo = cfoc.wCompNo
			AND cofp.wCageCodeIn = cfoc.wCageCodeIn
				 
		--Update Marker Rtn Amount
		CREATE TABLE #sTeleBetRtnMarkerData (
			wRunID INT IDENTITY,
			wRefRunID INT, 
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wCounter VARCHAR(2),
			wIOURefNo VARCHAR(20),
			wRtnAmt DECIMAL(18,4)
		)

		IF	(SELECT COUNT(*) FROM #sTeleBetMarkerData md) > 0
		BEGIN
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData 
				
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
				DECLARE @sCanRtnAmt DECIMAL(18,4) = 0, @sIOUAmt DECIMAL(18,4)  = 0, @sIOURefNo VARCHAR(20) = '',
				@sRuniouIndex INT = 1, @sRuniouCnt INT = 0
				SELECT @sCanRtnAmt = (wFundOutCapitalAmt + wFundOutWinAmt) FROM #sTeleBetTranData WHERE wRunID = @sRunIndex
					
				IF @sCanRtnAmt > 0
				BEGIN
						
					SELECT @sRuniouIndex = 1 , @sRuniouCnt = COUNT(*) FROM #sTeleBetMarkerData 
						
					WHILE @sRuniouIndex <= @sRuniouCnt
					BEGIN
						SELECT @sIOURefNo = wIOURefNo, @sIOUAmt = wOutstanding - wRtnAmt FROM #sTeleBetMarkerData WHERE wRunID = @sRuniouIndex
						
						IF @sIOUAmt > 0 AND @sCanRtnAmt > 0
						BEGIN
							IF	@sCanRtnAmt >= @sIOUAmt
							BEGIN
								INSERT INTO #sTeleBetRtnMarkerData
									    ( wRefRunID , 
											wCompNo ,
									        wCageCodeIn ,
									        wCounter ,
									        wIOURefNo ,
									        wRtnAmt
									    )
								SELECT @sRuniouIndex,wCompNo,wCageCodeIn,wCounter,@sIOURefNo,@sIOUAmt
								FROM #sTeleBetTranData WHERE wRunID = @sRunIndex

								UPDATE md SET md.wRtnAmt = md.wRtnAmt + @sIOUAmt FROM #sTeleBetMarkerData md WHERE wRunID = @sRuniouIndex

								SET @sCanRtnAmt = @sCanRtnAmt - @sIOUAmt
							END
							ELSE
                            BEGIN
								INSERT INTO #sTeleBetRtnMarkerData
									    ( wRefRunID ,
											wCompNo ,
									        wCageCodeIn ,
									        wCounter ,
									        wIOURefNo ,
									        wRtnAmt
									    )
								SELECT @sRuniouIndex,wCompNo,wCageCodeIn,wCounter,@sIOURefNo,@sCanRtnAmt
								FROM #sTeleBetTranData WHERE wRunID = @sRunIndex

								UPDATE md SET md.wRtnAmt = md.wRtnAmt + @sCanRtnAmt FROM #sTeleBetMarkerData md WHERE wRunID = @sRuniouIndex

								SET @sCanRtnAmt = 0
							END
						END

						SET @sRuniouIndex = @sRuniouIndex + 1
					END
				END
					
				SET @sRunIndex = @sRunIndex + 1
			END           

			--回M 至百位
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetMarkerData 
			
			WHILE @sRunIndex <= @sRunCnt 
			BEGIN

				DECLARE @sDiff NUMERIC(18,4) = 0 , @sUpdateKey INT = 0
				SELECT @sDiff =  bmd.wRtnAmt - (FLOOR(bmd.wRtnAmt / 100) * 100) FROM #sTeleBetMarkerData bmd WHERE bmd.wRunID = @sRunIndex

				UPDATE bmd SET bmd.wRtnAmt = FLOOR(bmd.wRtnAmt / 100) * 100 FROM #sTeleBetMarkerData bmd WHERE bmd.wRunID = @sRunIndex
				SELECT @sUpdateKey = MAX(brmd.wRunID) FROM #sTeleBetRtnMarkerData brmd WHERE brmd.wRefRunID = @sRunIndex
				UPDATE brmd SET brmd.wRtnAmt = wRtnAmt - @sDiff FROM #sTeleBetRtnMarkerData brmd WHERE wRunID = @sUpdateKey

				SET @sRunIndex = @sRunIndex + 1
			END
		END

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
		
		IF	@pTryRun = 'N'
		BEGIN
			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN

					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.wRunID = @sRunIndex AND (it.wFundOutCapitalAmt + it.wFundOutWinAmt) > 0 )  > 0
					BEGIN
						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo 
						,wCageCodeIn 
						,wCounter 
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetTelebetFundOut'	
						,wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						FROM #sTeleBetTranData it WHERE it.wRunID = @sRunIndex
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 1
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,it.wCompNo 
						,it.wCageCodeIn 
						,wCounter
						,wAmount = it.wFundOutCapitalAmt
						,wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wFundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark
						,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wFundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark
						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.wCurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						WHERE it.wRunID = @sRunIndex AND it.wFundOutCapitalAmt >0
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '1'
						,wStoreType = 'STORE_C'  
						FROM #sTeleBetTranData it 
						WHERE it.wRunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 2
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = it.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,it.wCompNo  
						,it.wCageCodeIn 
						,wCounter 
						,wAmount = it.wFundOutCapitalAmt 
						,wCurrCode 				
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wFundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark
						,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wFundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark

						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.wCurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = it.wAgentCodeIn
						WHERE it.wRunID = @sRunIndex AND it.wFundOutCapitalAmt > 0
						FOR XML RAW('TransferModelDtl'), TYPE),

						(SELECT 
						DtlID = '2'
						,wStoreType = 'STORE_C'  
						FROM #sTeleBetTranData it 
						WHERE it.wRunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE) ,

						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 3
						,wTranSeq = '3'
						,RowID = 0
						,wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,it.wCompNo 
						,it.wCageCodeIn 
						,wCounter
						,wAmount = it.wFundOutWinAmt
						,wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wFundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark
						,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wFundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark
						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.wCurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
						WHERE it.wRunID = @sRunIndex
						AND it.wFundOutWinAmt > 0
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '3'
						,wStoreType = 'WIN'  
						FROM #sTeleBetTranData it 
						WHERE it.wRunID = @sRunIndex AND it.wFundOutWinAmt > 0 FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = 2
						,DtlID = 4
						,wTranSeq = '4'
						,RowID = 0
						,wAgentCodeIn = it.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,it.wCompNo  
						,it.wCageCodeIn 
						,wCounter 
						,wAmount = it.wFundOutWinAmt
						,wCurrCode 				
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wFundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark
						,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wFundOutWinAmt) / 10000  AS numeric(18,4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark

						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.wCurrCode = cl.wCurr
						INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = it.wAgentCodeIn
						WHERE it.wRunID = @sRunIndex
						AND it.wFundOutWinAmt > 0
						FOR XML RAW('TransferModelDtl'), TYPE),

						(SELECT 
						DtlID = '4'
						,wStoreType = 'WIN'  
						FROM #sTeleBetTranData it 
						WHERE it.wRunID = @sRunIndex AND it.wFundOutWinAmt > 0 FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))
				
						--SELECT @sXMLStr

						INSERT INTO @Result
						exec [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sGUID output,@pErrCode output,@pErrMsg OUTPUT
  
						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 
					END
					SET @sRunIndex = @sRunIndex + 1
				END
			END

			BEGIN --回M
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetMarkerData 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF (SELECT wRtnAmt FROM #sTeleBetMarkerData WHERE wRunID = @sRunIndex) > 0
					BEGIN
						SET @sXMLStr = '';
																																																																											
						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo 	
						,wCageCodeIn
						,wCounter
						,wUpdBy	= @pUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= @sCustomerCName
						,wCustomerRid = @sCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetTelebetFundOut'	
						,wAgentCodeIn
						FROM #sTeleBetMarkerData md WHERE md.wRunID = @sRunIndex
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = ROW_NUMBER() OVER (ORDER BY md.wRunID)
						,wTranSeq = ROW_NUMBER() OVER (ORDER BY md.wRunID)
						,RowID = 0
						,md.wAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,rmd.wCompNo
						,rmd.wCageCodeIn
						,rmd.wCounter
						,wAmount = rmd.wRtnAmt
						,md.wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = iou.wFxRate
						,wRefNo = ''
						,wRemark = N'回M ' + md.wIOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(rmd.wRtnAmt / 10000 AS numeric(18,4)))) + N' 萬' + md.wCurrCode + @sSessionIDRemark
						,wSysRemark = N'回M ' + md.wIOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(rmd.wRtnAmt / 10000 AS numeric(18,4)))) + N' 萬' + md.wCurrCode + @sSessionIDRemark
						FROM #sTeleBetMarkerData md 
						INNER JOIN #sTeleBetRtnMarkerData rmd
						ON md.wRunID = rmd.wRefRunID
						INNER JOIN dbo.eIOUTran iou
						ON md.wIOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.wRunID = @sRunIndex
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = ROW_NUMBER() OVER (ORDER BY md.wRunID)
						,wStoreType = ''
						FROM #sTeleBetMarkerData md 
						INNER JOIN #sTeleBetRtnMarkerData rmd
						ON md.wRunID = rmd.wRefRunID
						WHERE md.wRunID = @sRunIndex
						FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = (SELECT COUNT(*) + 1 FROM #sTeleBetRtnMarkerData WHERE wRefRunID = @sRunIndex)
						,wTranSeq = (SELECT COUNT(*) + 1 FROM #sTeleBetRtnMarkerData WHERE wRefRunID = @sRunIndex)
						,RowID = 0
						,iou.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'IOU'
						,wType = wIOUType
						,iou.wCompNo 
						,iou.wCageCodeIn
						,iou.wCounter
						,wAmount = md.wRtnAmt
						,iou.wCurrCode 				
						,wFxRate = 1
						,wFxRateToHKD = wFxRate
						,wRefNo 
						,wRemark = N'回M ' + md.wIOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.wRtnAmt / 10000 AS numeric(18,4)))) + N' 萬' + md.wCurrCode + @sSessionIDRemark
						,wSysRemark = N'回M ' + md.wIOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.wRtnAmt / 10000 AS numeric(18,4)))) + N' 萬' + md.wCurrCode + @sSessionIDRemark

						FROM #sTeleBetMarkerData md 
						INNER JOIN dbo.eIOUTran iou
						ON md.wIOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.wRunID = @sRunIndex
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = (SELECT COUNT(*) + 1 FROM #sTeleBetRtnMarkerData WHERE wRefRunID = @sRunIndex)
						,wReturnType = 'C'
						,wTranType 
						,wAgentCodeInRoll
						,wCreditDay  
						,wPenaltyRate  
						,wBadDebt	
						,wBPlayRefNo	
						,wConditionType 
						,wOrgDate	
						,wCheckOutDateTime	
						FROM #sTeleBetMarkerData md 
						INNER JOIN dbo.eIOUTran iou
						ON md.wIOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.wRunID = @sRunIndex
						FOR XML RAW('IOUTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))
				
						INSERT INTO @Result
						exec [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sGUID output,@pErrCode output,@pErrMsg OUTPUT
  
						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 
					END

					SET @sRunIndex = @sRunIndex + 1
				END
			END
		
			PRINT  @sGUID 
			SELECT @sXMLStr = (
					SELECT @pSessionID AS wSessionID,@sGUID AS wGuid, @pRefRid AS wRefRid, ISNULL(@sWithdrawal_CapitalAmt, 0) AS wWithdrawal_Capital, ISNULL(@sWithdrawal_WinAmt, 0) AS wWithdrawal_Win
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			DECLARE  @pTelebetTranRid  bigint,
				@pTelebetTranDtlRid  BIGINT
                
			DECLARE  @sTeleBetReturnRowID TABLE (
				wCustomerRid BIGINT,
				wTelebetTranRid BIGINT
				)

			INSERT INTO @sTeleBetReturnRowID ( wCustomerRid, wTelebetTranRid )	
			EXEC [spa].[SetProcessTelebetTran] @pXML = @sXMLStr, -- xml
				@pXMLCheckOutData = NULL, -- xml
				@pActionType = 'P', -- char(1)
				@pUpdBy = @pUpdBy, -- bigint
				@pMainCompNo = @pMainCompNo, -- int
				@pNonceToken = '', -- varchar(64)
				@pErrCode = @pErrCode out, -- int
				@pErrMsg = @pErrMsg out, -- nvarchar(200)
				@pTelebetTranRid = @pTelebetTranRid out, -- bigint
				@pTelebetTranDtlRid = @pTelebetTranDtlRid out -- bigint

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END 	

		END
		ELSE
        BEGIN
			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.wRunID = @sRunIndex AND (it.wFundOutCapitalAmt + it.wFundOutWinAmt) > 0 )  > 0
					BEGIN
						BEGIN -- 本金
							-- 本金 from 
							INSERT INTO @Result
							( TranID ,
								DtlID ,
								wTranSeq ,
								wTranSubSeq ,
								wTransferTranType ,
								wTranType ,
								wTransferType ,
								wType ,
								wStoreType ,
								wRefNo ,
								RowID ,
								wTranAgentCodeIn ,
								wTranAgentCode ,
								wTranAgentCode_Display ,
								wRelateAgentCodeIn ,
								wRelateAgentCode ,
								wCompNo ,
								wCompCName ,
								wLocationGrp ,
								wCageCodeIn ,
								wCageCName ,
								wCounter ,
								wCurrCode ,
								wCurDateTime ,
								wRemark ,
								wSysRemark ,
								wIsInternalTran ,
								wAmount ,
								wAmountHKD ,
								wFxRate ,
								wFxRateToHKD ,
								wPenalty ,
								wPenaltyHKD ,
								wAction ,
								wCustomerRID ,
								wCustomer ,
								wPrtPage
							)
							SELECT 
							TranID = 1
							,DtlID = 2
							,wTranSeq = 2
							,wTranSubSeq = 2
							,wTransferTranType = 'FROM'
							,wTranType = 'CR'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.wCompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.wCageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.wCurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wFundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark
							,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wFundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark
							,wIsInternalTran = 'N'
							,wAmount = it.wFundOutCapitalAmt 
							,wAmountHKD = it.wFundOutCapitalAmt  * wFxRate
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sTeleBetTranData it 
							INNER JOIN #sCurrList cl
							ON it.wCurrCode = cl.wCurr
							INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.wCompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.wCageCodeIn = mca.wCageCodeIn
							WHERE it.wRunID = @sRunIndex AND it.wFundOutCapitalAmt >0

							-- 本金 To
							INSERT INTO @Result
							( TranID ,
								DtlID ,
								wTranSeq ,
								wTranSubSeq ,
								wTransferTranType ,
								wTranType ,
								wTransferType ,
								wType ,
								wStoreType ,
								wRefNo ,
								RowID ,
								wTranAgentCodeIn ,
								wTranAgentCode ,
								wTranAgentCode_Display ,
								wRelateAgentCodeIn ,
								wRelateAgentCode ,
								wCompNo ,
								wCompCName ,
								wLocationGrp ,
								wCageCodeIn ,
								wCageCName ,
								wCounter ,
								wCurrCode ,
								wCurDateTime ,
								wRemark ,
								wSysRemark ,
								wIsInternalTran ,
								wAmount ,
								wAmountHKD ,
								wFxRate ,
								wFxRateToHKD ,
								wPenalty ,
								wPenaltyHKD ,
								wAction ,
								wCustomerRID ,
								wCustomer ,
								wPrtPage
							)
							SELECT 
							TranID = 1
							,DtlID = 3
							,wTranSeq = 3
							,wTranSubSeq = 3
							,wTransferTranType = 'TO'
							,wTranType = 'CS'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = it.wAgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.wCompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.wCageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.wCurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wFundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark
							,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(it.wFundOutCapitalAmt / 10000 AS NUMERIC(18,4)))) + N' 萬' + it.wCurrCode + @sSessionIDRemark
							,wIsInternalTran = 'N'
							,wAmount = it.wFundOutCapitalAmt 
							,wAmountHKD = it.wFundOutCapitalAmt  * wFxRate
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sTeleBetTranData it 
							INNER JOIN #sCurrList cl
							ON it.wCurrCode = cl.wCurr
							INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = it.wAgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.wCompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.wCageCodeIn = mca.wCageCodeIn
							WHERE it.wRunID = @sRunIndex AND it.wFundOutCapitalAmt > 0
						END

						BEGIN --羸錢
							-- 羸錢 from 
							INSERT INTO @Result
							( TranID ,
								DtlID ,
								wTranSeq ,
								wTranSubSeq ,
								wTransferTranType ,
								wTranType ,
								wTransferType ,
								wType ,
								wStoreType ,
								wRefNo ,
								RowID ,
								wTranAgentCodeIn ,
								wTranAgentCode ,
								wTranAgentCode_Display ,
								wRelateAgentCodeIn ,
								wRelateAgentCode ,
								wCompNo ,
								wCompCName ,
								wLocationGrp ,
								wCageCodeIn ,
								wCageCName ,
								wCounter ,
								wCurrCode ,
								wCurDateTime ,
								wRemark ,
								wSysRemark ,
								wIsInternalTran ,
								wAmount ,
								wAmountHKD ,
								wFxRate ,
								wFxRateToHKD ,
								wPenalty ,
								wPenaltyHKD ,
								wAction ,
								wCustomerRID ,
								wCustomer ,
								wPrtPage
							)
							SELECT 
							TranID = 1
							,DtlID = 4
							,wTranSeq = 4
							,wTranSubSeq = 4
							,wTransferTranType = 'FROM'
							,wTranType = 'CR'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.wCompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.wCageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.wCurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wFundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark
							,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wFundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark
							,wIsInternalTran = 'N'
							,wAmount = it.wFundOutWinAmt
							,wAmountHKD = it.wFundOutWinAmt  * wFxRate
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sTeleBetTranData it 
							INNER JOIN #sCurrList cl
							ON it.wCurrCode = cl.wCurr
							INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = @sEasyBetStoreCardAgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.wCompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.wCageCodeIn = mca.wCageCodeIn
							WHERE it.wRunID = @sRunIndex
							AND it.wFundOutWinAmt > 0

							-- 本金 To
							INSERT INTO @Result
							( TranID ,
								DtlID ,
								wTranSeq ,
								wTranSubSeq ,
								wTransferTranType ,
								wTranType ,
								wTransferType ,
								wType ,
								wStoreType ,
								wRefNo ,
								RowID ,
								wTranAgentCodeIn ,
								wTranAgentCode ,
								wTranAgentCode_Display ,
								wRelateAgentCodeIn ,
								wRelateAgentCode ,
								wCompNo ,
								wCompCName ,
								wLocationGrp ,
								wCageCodeIn ,
								wCageCName ,
								wCounter ,
								wCurrCode ,
								wCurDateTime ,
								wRemark ,
								wSysRemark ,
								wIsInternalTran ,
								wAmount ,
								wAmountHKD ,
								wFxRate ,
								wFxRateToHKD ,
								wPenalty ,
								wPenaltyHKD ,
								wAction ,
								wCustomerRID ,
								wCustomer ,
								wPrtPage
							)
							SELECT 
							TranID = 1
							,DtlID = 5
							,wTranSeq = 5
							,wTranSubSeq = 5
							,wTransferTranType = 'TO'
							,wTranType = 'CS'					
							,wTransferType = 'CHIP'
							,wType = 'B'
							,wStoreType = ''
							,wRefNo = ''
							,RowID = 0
							,wTranAgentCodeIn = it.wAgentCodeIn
							,wTranAgentCode = ma.wAgentCode
							,wTranAgentCode_Display = ma.wAgentCode_Display
							,wRelateAgentCodeIn = ''
							,wRelateAgentCode = ''
							,wCompNo = it.wCompNo
							,wCompCName = mc.wCName
							,wLocationGrp = mc.wLocationGrp
							,wCageCodeIn = it.wCageCodeIn
							,wCageCName = mca.wCName
							,wCounter = 1
							,wCurrCode = it.wCurrCode
							,wCurDateTime = dbo.fnUTC8Now()
							,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wFundOutWinAmt) / 10000 AS numeric(18,4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark
							,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST((it.wFundOutWinAmt) / 10000  AS numeric(18,4)))) + N'萬' + it.wCurrCode + @sSessionIDRemark
							,wIsInternalTran = 'N'
							,wAmount = it.wFundOutWinAmt 
							,wAmountHKD = it.wFundOutWinAmt * wFxRate
							,wFxRate = wFxRate
							,wFxRateToHKD = wFxRate
							,wPenalty = 0
							,wPenaltyHKD = 0
							,wAction = 'A'
							,wCustomerRID = 0 
							,wCustomer = ''
							,wPrtPage = ''
							FROM #sTeleBetTranData it 
							INNER JOIN #sCurrList cl
							ON it.wCurrCode = cl.wCurr
							INNER JOIN dbo.mAgent ma
							ON ma.wAgentCodeIn = it.wAgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.wCompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.wCageCodeIn = mca.wCageCodeIn
							WHERE it.wRunID = @sRunIndex
							AND it.wFundOutWinAmt > 0
						END
					END

					SET @sRunIndex = @sRunIndex + 1
				END

			END

			BEGIN --回M
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetMarkerData 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF (SELECT wRtnAmt FROM #sTeleBetMarkerData WHERE wRunID = @sRunIndex) > 0
					BEGIN
						INSERT INTO @Result
						( TranID ,
							DtlID ,
							wTranSeq ,
							wTranSubSeq ,
							wTransferTranType ,
							wTranType ,
							wTransferType ,
							wType ,
							wStoreType ,
							wRefNo ,
							RowID ,
							wTranAgentCodeIn ,
							wTranAgentCode ,
							wTranAgentCode_Display ,
							wRelateAgentCodeIn ,
							wRelateAgentCode ,
							wCompNo ,
							wCompCName ,
							wLocationGrp ,
							wCageCodeIn ,
							wCageCName ,
							wCounter ,
							wCurrCode ,
							wCurDateTime ,
							wRemark ,
							wSysRemark ,
							wIsInternalTran ,
							wAmount ,
							wAmountHKD ,
							wFxRate ,
							wFxRateToHKD ,
							wPenalty ,
							wPenaltyHKD ,
							wAction ,
							wCustomerRID ,
							wCustomer ,
							wPrtPage
						)
						SELECT 
						TranID = 1
						,DtlID = 7
						,wTranSeq = 7
						,wTranSubSeq = 7
						,wTransferTranType = 'FROM'
						,wTranType = 'CR'					
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wStoreType = ''
						,wRefNo = ''
						,RowID = 0
						,wTranAgentCodeIn = md.wAgentCodeIn
						,wTranAgentCode = ma.wAgentCode
						,wTranAgentCode_Display = ma.wAgentCode_Display
						,wRelateAgentCodeIn = ''
						,wRelateAgentCode = ''
						,wCompNo = md.wCompNo
						,wCompCName = mc.wCName
						,wLocationGrp = mc.wLocationGrp
						,wCageCodeIn = md.wCageCodeIn
						,wCageCName = mca.wCName
						,wCounter = 1
						,wCurrCode = md.wCurrCode
						,wCurDateTime = dbo.fnUTC8Now()
						,wRemark = N'回M ' + md.wIOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.wRtnAmt AS NUMERIC(18,4)) / 10000)) + N' 萬' + md.wCurrCode
						,wSysRemark = N'回M ' + md.wIOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(md.wRtnAmt AS NUMERIC(18,4)) / 10000)) + N' 萬' + md.wCurrCode
						,wIsInternalTran = 'N'
						,wAmount = md.wRtnAmt
						,wAmountHKD = md.wRtnAmt * iou.wFxRate
						,wFxRate = wFxRate
						,wFxRateToHKD = wFxRate
						,wPenalty = 0
						,wPenaltyHKD = 0
						,wAction = 'A'
						,wCustomerRID = 0 
						,wCustomer = ''
						,wPrtPage = ''
						FROM #sTeleBetMarkerData md 
						INNER JOIN dbo.eIOUTran iou
						ON md.wIOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						INNER JOIN dbo.mAgent ma
						ON md.wAgentCodeIn = ma.wAgentCodeIn
						INNER JOIN mCompany mc
						ON md.wCompNo = mc.wCompNo
						INNER JOIN mCage mca
						ON md.wCageCodeIn = mca.wCageCodeIn
						WHERE md.wRunID = @sRunIndex

					END

					SET @sRunIndex = @sRunIndex + 1
				END
			END
		END

		IF @pErrCode > 0 BEGIN
			RAISERROR ('', 16, 1);
		END	

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        	COMMIT
		END

		-- Return result
		SET @pGuid = @sGUID;

		SELECT r.TranID ,
               r.DtlID ,
               r.wTranSeq ,
               r.wTranSubSeq ,
               r.wTransferTranType ,
               r.wTranType ,
               r.wTransferType ,
               r.wType ,
               r.wStoreType ,
               r.wRefNo ,
               r.RowID ,
               r.wTranAgentCodeIn ,
               r.wTranAgentCode ,
               r.wTranAgentCode_Display ,
               r.wRelateAgentCodeIn ,
               r.wRelateAgentCode ,
               r.wCompNo ,
               r.wCompCName ,
               r.wLocationGrp ,
               r.wCageCodeIn ,
               r.wCageCName ,
               r.wCounter ,
               r.wCurrCode ,
               r.wCurDateTime ,
               r.wRemark ,
               r.wSysRemark ,
               r.wIsInternalTran ,
               r.wAmount ,
               r.wAmountHKD ,
               r.wFxRate ,
               r.wFxRateToHKD ,
               r.wPenalty ,
               r.wPenaltyHKD ,
               r.wAction ,
               r.wCustomerRID ,
               r.wCustomer ,
               r.wPrtPage 
		FROM @Result r
	END TRY
	BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH


		

END
GO
