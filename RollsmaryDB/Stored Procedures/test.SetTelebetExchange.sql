SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SetTelebetExchange] (
	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pNonceToken VARCHAR(64),
	@pSessionID BIGINT,
	@pUpdBy BIGINT,
	@pAuthBy BIGINT,
	@pTryRun CHAR(1) = 'Y',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE	@Result AS TABLE (
			 TranID INT,
			 DtlID INT,
			 wTranSeq INT,
			 wTranSubSeq INT,
			 wTransferTranType VARCHAR(6),
			 wTranType VARCHAR(6),
			 wTransferType VARCHAR(20),
			 wType VARCHAR(10),
			 wStoreType VARCHAR(10),
			 wRefNo VARCHAR(20),
			 RowID BIGINT,
			 wTranAgentCodeIn VARCHAR(14),
			 wTranAgentCode NVARCHAR(20),
			 wTranAgentCode_Display NVARCHAR(30),
			 wRelateAgentCodeIn VARCHAR(14),
			 wRelateAgentCode NVARCHAR(20),
			 wCompNo INT,
			 wCompCName NVARCHAR(20),
			 wLocationGrp VARCHAR(15),
			 wCageCodeIn VARCHAR(14),
			 wCageCName NVARCHAR(30),
			 wCounter VARCHAR(2),
			 wCurrCode VARCHAR(3),
			 wCurDateTime DATETIME2,
			 wRemark NVARCHAR(1500),
			 wSysRemark NVARCHAR(1500),
			 wIsInternalTran CHAR(1),
			 wAmount NUMERIC(18, 4),
			 wAmountHKD NUMERIC(18, 4),
			 wFxRate NUMERIC(12, 6),
			 wFxRateToHKD NUMERIC(12, 6),
			 wPenalty NUMERIC(18, 4),
			 wPenaltyHKD NUMERIC(18, 4),
			 wAction CHAR(1),
			 wCustomerRID BIGINT,
			 wCustomer NVARCHAR(50),
			 wPrtPage INT
			);
	--SELECT * FROM  @Result	RETURN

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
		@sGUID VARCHAR(30) = dbo.fnGetGuid(@pMainCompNo,'TBE'),
		@sPROPSAgentCodeIn VARCHAR(14) = '',
		@sCustomerRID BIGINT,
		@sCustomerCName NVARCHAR(50),
		@sXMLStr NVARCHAR(MAX) = ''

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	BEGIN TRY
	
		SELECT @sPROPSAgentCodeIn = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'PROPS_CHIP_ACCT'

		SELECT @sCustomerRID = tt.wCustomerRid 
		,@sCustomerCName = mc.wCustCName
		FROM eTelebetTran tt 
		INNER JOIN dbo.mCustomer mc
		ON tt.wCustomerRid = mc.RowID
		WHERE tt.wSessionID = @pSessionID

		IF (SELECT ett.wSysStage
		  FROM dbo.eTelebetTran ett
		  WHERE ett.wSessionID = @pSessionID
		  ) <> '8'
		BEGIN
			SET @pErrCode = 001
			SET @pErrMsg = N'記錄未離場 或 已交易'
			RETURN;
		END


		BEGIN -- Cal Result
			--Hold Amt
			SELECT ROW_NUMBER() OVER (ORDER BY ect.wCurDateTime) AS wRunID, ect.wCompNo,ect.wCageCodeIn,ect.wCounter,ect.wAgentCodeIn,ettd.wHoldRefNo ,ect.wAmount AS wHoldAmt, ect.wCurrCode
			INTO #sTeleBetHoldData
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
			ON ett.RowID = ettd.wTelebetTranRid
			INNER JOIN dbo.eCapitalTran ect 
			ON ect.wType = 'H'
			AND ISNULL(ettd.wHoldRefNo,'') = ect.wRefNo
			AND ect.wTranType = 'CS'
			AND ect.wStatus = 'O'
			WHERE ett.wSessionID = @pSessionID

			--Marker
			SELECT ROW_NUMBER() OVER (ORDER BY iou.wCurDateTime) AS wRunID, iou.wCompNo,iou.wCageCodeIn,iou.wCounter,iou.wAgentCodeIn,ettd.wIOURefNo ,iou.wAmount - iou.wTotSetAmt AS wOutstanding, iou.wCurrCode, 0 AS wRtnAmt
			INTO #sTeleBetMarkerData
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
			ON ett.RowID = ettd.wTelebetTranRid
			INNER JOIN dbo.eIOUTran iou
			ON ISNULL(ettd.wIOURefNo,'') = iou.wRefNo
			AND RIGHT(iou.wTranType,1) = 'O'
			AND iou.wStatus = 'O'
			WHERE ett.wSessionID = @pSessionID

			--WinLoss
			;WITH cteHoldAmt AS (
				SELECT hd.wCompNo,hd.wCageCodeIn,hd.wCounter,SUM(hd.wHoldAmt) AS wHoldAmt 
				FROM #sTeleBetHoldData hd
				GROUP BY hd.wCompNo,hd.wCageCodeIn,hd.wCounter
			),
			cteWinLoss AS (
				SELECT ettco.wCompNo,ettco.wCageCodeIn,1 AS wCounter,ett.wAgentCodeIn, @sPROPSAgentCodeIn AS wTranAgentCodeIn,SUM(ettco.wWinLoss) AS wWinLoss,ett.wCurrCode
				FROM dbo.eTelebetTran ett
				INNER JOIN eTelebetTranCheckOut ettco
				ON ett.wSessionID = ettco.wSessionID
				WHERE ett.wSessionID = @pSessionID
				GROUP BY ettco.wCompNo,ettco.wCageCodeIn,ett.wAgentCodeIn,ett.wCurrCode
			)

			SELECT 
			ROW_NUMBER() OVER (ORDER BY wl.wCompNo) AS wRunID
			,wl.wCompNo
			,wl.wCageCodeIn
			,wl.wCounter
			,wl.wAgentCodeIn
			,wl.wTranAgentCodeIn
			,wl.wCurrCode
			,ISNULL(hd.wHoldAmt,0) AS wHoldAmt
			,wl.wWinLoss 
			,ISNULL(hd.wHoldAmt,0) + wl.wWinLoss AS wBalAmt -- 館剩餘金額
			,0 AS wTranOutAmt -- 館實際要轉出金額
			,0 AS wTranInAmt -- 館實際要轉入金額
			,0 AS wRtnAgentAmt -- 實際存入AGENT 金額
			INTO #sTeleBetTranData
			FROM cteWinLoss wl
			LEFT JOIN cteHoldAmt hd
			ON wl.wCompNo = hd.wCompNo
			AND wl.wCageCodeIn = hd.wCageCodeIn
			AND wl.wCounter = hd.wCounter

			---------------------------------------------------------------------------------------
			--Cal Bal Transaction
			CREATE TABLE #sTeleBetInternalTran  (
				wRunID INT IDENTITY,
				wCompNo_fm INT,
				wCageCodeIn_fm VARCHAR(14),
				wCounter_fm VARCHAR(2),
				wCompNo_to INT,
				wCageCodeIn_to VARCHAR(14),
				wCounter_to VARCHAR(2),
				wCurrCode VARCHAR(3),
				wAmount DECIMAL(18,4)
			)

			SELECT ROW_NUMBER() OVER (ORDER BY wWinLoss) AS wRunID, 
			wCompNo,
			wCageCodeIn,
			wCounter,
			wAgentCodeIn,
			wTranAgentCodeIn,
			wCurrCode,
			wHoldAmt,
			wWinLoss,
			wBalAmt,
			wTranOutAmt,
			wTranInAmt,
			wRtnAgentAmt
			INTO #stmpTeleBetTranData FROM #sTeleBetTranData WHERE wBalAmt < 0

			IF	(SELECT COUNT(*) FROM #stmpTeleBetTranData) > 0 
			BEGIN
				DECLARE @sRunIndex_Source INT = 1, @sRunCnt_Source INT = 0

				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #stmpTeleBetTranData

				WHILE @sRunIndex <= @sRunCnt
				BEGIN
					IF OBJECT_ID('tempdb..#stmpTeleBetTranData_Source') IS NOT NULL
					DROP TABLE #stmpTeleBetTranData_Source

					--Find wBalAmt > 0 
					SELECT ROW_NUMBER() OVER (ORDER BY wWinLoss) AS wRunID, 
					wCompNo,
					wCageCodeIn,
					wCounter,
					wAgentCodeIn,
					wTranAgentCodeIn,
					wCurrCode,
					wHoldAmt,
					wWinLoss,
					wBalAmt,
					wTranOutAmt,
					wTranInAmt,
					wRtnAgentAmt
					INTO #stmpTeleBetTranData_Source FROM #sTeleBetTranData WHERE wBalAmt - wTranOutAmt > 0

					SET @sRunIndex_Source = 1
					SELECT @sRunCnt_Source = COUNT(*) FROM #stmpTeleBetTranData_Source

					IF	@sRunCnt_Source > 0
					BEGIN
						WHILE @sRunIndex_Source <= @sRunCnt_Source
						BEGIN

							DECLARE @sTranOutAmt DECIMAL(18,4) = 0
							, @sTranInAmt DECIMAL(18,4) = 0

							SELECT @sTranOutAmt = wBalAmt - wTranOutAmt FROM #stmpTeleBetTranData_Source WHERE wRunID = @sRunIndex_Source

							UPDATE td SET wTranInAmt = CASE WHEN @sTranOutAmt > 0 THEN CASE WHEN @sTranOutAmt > (wBalAmt + wTranOutAmt) * -1 THEN (wBalAmt + wTranOutAmt) * -1 ELSE @sTranOutAmt END ELSE 0 END ,
							@sTranInAmt =  CASE WHEN @sTranOutAmt > 0 THEN CASE WHEN @sTranOutAmt > (wBalAmt + wTranOutAmt) * -1 THEN (wBalAmt + wTranOutAmt) * -1 ELSE @sTranOutAmt END ELSE 0 END
							FROM #stmpTeleBetTranData td WHERE wRunID = @sRunIndex AND (wBalAmt + wTranOutAmt) < 0

							UPDATE td SET td.wTranOutAmt = td.wTranOutAmt + @sTranInAmt FROM #stmpTeleBetTranData_Source td WHERE td.wRunID = @sRunIndex_Source

							--SELECT * FROM #stmpTeleBetTranData_Source
							--SELECT * FROM #stmpTeleBetTranData

							--Insert Internal Tran-------------------------------------------------------------------------------------------------------------
							INSERT INTO #sTeleBetInternalTran
									( wCompNo_fm ,
									  wCageCodeIn_fm ,
									  wCounter_fm ,
									  wCompNo_to ,
									  wCageCodeIn_to ,
									  wCounter_to ,
									  wCurrCode ,
									  wAmount
									)
							SELECT tds.wCompNo AS wCompNo_fm,
							tds.wCageCodeIn AS wCageCodeIn_fm,
							tds.wCounter AS wCounter_fm,
							td.wCompNo AS wCompNo_to,
							td.wCageCodeIn AS wCageCodeIn_to,
							td.wCounter AS wCounter_to,
							tds.wCurrCode,
							@sTranInAmt AS wAmount

							FROM #stmpTeleBetTranData_Source tds LEFT JOIN #stmpTeleBetTranData td
							ON 1=1 WHERE tds.wRunID = @sRunIndex_Source AND td.wRunID = @sRunIndex

							--Update Data----------------------------------------------------------------------------------------------------------------------

							UPDATE td SET td.wTranOutAmt = tds.wTranOutAmt
							FROM #sTeleBetTranData td INNER JOIN #stmpTeleBetTranData_Source tds ON td.wCompNo = tds.wCompNo AND td.wCageCodeIn = tds.wCageCodeIn AND td.wCounter = tds.wCounter
							WHERE tds.wRunID = @sRunIndex_Source

							UPDATE td SET td.wTranInAmt = tds.wTranInAmt
							FROM #sTeleBetTranData td INNER JOIN #stmpTeleBetTranData tds ON td.wCompNo = tds.wCompNo AND td.wCageCodeIn = tds.wCageCodeIn AND td.wCounter = tds.wCounter
							WHERE tds.wRunID = @sRunIndex

							SET @sRunIndex_Source = @sRunIndex_Source + 1
						END
					END
				
					--SELECT * FROM #stmpTeleBetTranData WHERE wRunID = @sRunIndex

					SET @sRunIndex = @sRunIndex + 1
				END

			END 

			--Update Rtn Amount
			UPDATE ttd SET wRtnAgentAmt = wBalAmt - wTranOutAmt + wTranInAmt
			FROM #sTeleBetTranData ttd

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
					DECLARE @sCanRtnAmt DECIMAL(18,4), @sIOUAmt DECIMAL(18,4), @sIOURefNo VARCHAR(20),
					@sRuniouIndex INT = 1, @sRuniouCnt INT = 0
					SELECT @sCanRtnAmt = wRtnAgentAmt FROM #sTeleBetTranData WHERE wRunID = @sRunIndex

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

			END

		END
	
	
		--Result For Checking------------------------------------------------------------------------------------------------------------
		--SELECT '#sTeleBetHoldData',* FROM #sTeleBetHoldData stbhd
		--SELECT '#sTeleBetRtnMarkerData',* FROM #sTeleBetRtnMarkerData stbmd
		--SELECT '#sTeleBetMarkerData',* FROM #sTeleBetMarkerData stbmd
		--SELECT '#sTeleBetInternalTran',* FROM #sTeleBetInternalTran
		--SELECT '#sTeleBetTranData',* FROM #sTeleBetTranData
		------------------------------------------------------------------------------------------------------------

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		IF	@pTryRun = 'N'
		BEGIN
			PRINT  @sGUID 
			SELECT @sXMLStr = (
					SELECT @pSessionID AS wSessionID,@sGUID AS wGuid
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
				@pActionType = 'X', -- char(1)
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
		
		
			BEGIN --解凍

				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetHoldData
			
				WHILE @sRunIndex <= @sRunCnt 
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
					,wFuncCd = 'spa.SetTelebetExchange'	
					,wAgentCodeIn

					FROM #sTeleBetHoldData stbhd WHERE stbhd.wRunID = @sRunIndex
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 1
					,wTranSeq = '1'
					,ect.RowID
					,ect.wAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CAPITAL'
					,wType = 'H'
					,ect.wCompNo
					,ect.wCageCodeIn
					,ect.wCounter
					,ect.wAmount
					,ect.wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = wFxRate
					,wRefNo
					,wRemark = N'解凍 ' + ect.wRefNo
					,wSysRemark = N'解凍 ' + ect.wRefNo
					FROM #sTeleBetHoldData hd 
					INNER JOIN dbo.eCapitalTran ect 
					ON hd.wHoldRefNo = ect.wRefNo
					AND ect.wTranType = 'CS'
					AND ect.wStatus = 'O'
					AND ect.wType = 'H'
					WHERE hd.wRunID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 2
					,wTranSeq = '2'
					,RowID = 0
					,ect.wAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CASH'
					,wType = 'CASH'
					,ect.wCompNo 
					,ect.wCageCodeIn
					,ect.wCounter
					,ect.wAmount
					,ect.wCurrCode 				
					,wFxRate = 1
					,wFxRateToHKD = wFxRate
					,wRefNo 
					,wRemark = N'解凍 ' + ect.wRefNo
					,wSysRemark = N'解凍 ' + ect.wRefNo

					FROM #sTeleBetHoldData hd 
					INNER JOIN dbo.eCapitalTran ect 
					ON hd.wHoldRefNo = ect.wRefNo
					AND ect.wTranType = 'CS'
					AND ect.wStatus = 'O'
					AND ect.wType = 'H'
					WHERE hd.wRunID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = 2
					,ect.wOperateRefNo 
					,ect.wOrgDate	
					,ect.wBPlayRefNo 
					,ect.wDayIssueInterest
					,ect.wRate 
					,ect.wIOURefNo 
					,ect.wIsVoid
					,ect.wIOURid 
					,ect.wIOUType 
					,ect.wForeignTourNo 
					,ect.wFBPlayRefNo 
					,ect.wForeignRefNo 
					,ect.wAmountHKD 
					,wTtlAmt = ect.wAmount
					,ect.wMType 
					,wAmount_ToNew = 0 

					FROM #sTeleBetHoldData hd 
					INNER JOIN dbo.eCapitalTran ect 
					ON hd.wHoldRefNo = ect.wRefNo
					AND ect.wTranType = 'CS'
					AND ect.wStatus = 'O'
					AND ect.wType = 'H'
					WHERE hd.wRunID = @sRunIndex
					FOR XML RAW('CapitalTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))
				
					--SELECT @sXMLStr

					INSERT INTO @Result
					exec [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sGUID output,@pErrCode output,@pErrMsg OUTPUT
  
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END 

					SET @sRunIndex = @sRunIndex + 1
				END
			END

			BEGIN --內部轉帳
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetInternalTran 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = wCompNo_to
					,wCageCodeIn = wCageCodeIn_to
					,wCounter = wCounter_to
					,wUpdBy	= @pUpdBy	
					,wAuthBy = @pAuthBy
					,wDepositor	= @sCustomerCName
					,wCustomerRid = @sCustomerRid
					,wIDNo = ''
					,wFuncCd = 'spa.SetTelebetExchange'	
					,wAgentCodeIn = @sPROPSAgentCodeIn
					,wSelfTransfer = 'Y'
					FROM #sTeleBetInternalTran it WHERE it.wRunID = @sRunIndex
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 1
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = @sPROPSAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = it.wCompNo_fm
					,wCageCodeIn = it.wCageCodeIn_fm
					,wCounter = it.wCounter_fm
					,wAmount
					,wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = cl.wFxRate
					,wRefNo = ''
					,wRemark = N'內部轉帳' 
					,wSysRemark = N'內部轉帳' 
					FROM #sTeleBetInternalTran it 
					INNER JOIN #sCurrList cl
					ON it.wCurrCode = cl.wCurr
					WHERE it.wRunID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = 'STORE_C'  
					FROM #sTeleBetInternalTran it 
					WHERE it.wRunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = 1
					,DtlID = 2
					,wTranSeq = '2'
					,RowID = 0
					,wAgentCodeIn = @sPROPSAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo  = it.wCompNo_to
					,wCageCodeIn = it.wCageCodeIn_to
					,wCounter = it.wCounter_to
					,wAmount
					,wCurrCode 				
					,wFxRate = 1
					,wFxRateToHKD = cl.wFxRate
					,wRefNo = ''
					,wRemark = N'內部轉帳' 
					,wSysRemark = N'內部轉帳' 

					FROM #sTeleBetInternalTran it 
					INNER JOIN #sCurrList cl
					ON it.wCurrCode = cl.wCurr
					WHERE it.wRunID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE),

					(SELECT 
					DtlID = '2'
					,wStoreType = 'STORE_C'  
					FROM #sTeleBetInternalTran it 
					WHERE it.wRunID = @sRunIndex FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))
				
					--SELECT @sXMLStr

					INSERT INTO @Result
					exec [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sGUID output,@pErrCode output,@pErrMsg OUTPUT
  
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END 

					SET @sRunIndex = @sRunIndex + 1
				END
			END
				
			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN

					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.wRunID = @sRunIndex AND it.wRtnAgentAmt > 0 )  > 0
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
						,wFuncCd = 'spa.SetTelebetExchange'	
						,wAgentCodeIn = @sPROPSAgentCodeIn
						FROM #sTeleBetTranData it WHERE it.wRunID = @sRunIndex
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = 1
						,DtlID = 1
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = @sPROPSAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo 
						,wCageCodeIn 
						,wCounter
						,wAmount = CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END 
						,wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000)) + N' 萬' + it.wCurrCode 
						,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000)) + N' 萬' + it.wCurrCode 
						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.wCurrCode = cl.wCurr
						WHERE it.wRunID = @sRunIndex AND CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END >0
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
						,wCompNo  
						,wCageCodeIn 
						,wCounter 
						,wAmount = CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END 
						,wCurrCode 				
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000)) + N' 萬' + it.wCurrCode 
						,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000)) + N' 萬' + it.wCurrCode 

						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.wCurrCode = cl.wCurr
						WHERE it.wRunID = @sRunIndex AND CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END > 0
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
						,wAgentCodeIn = @sPROPSAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo 
						,wCageCodeIn 
						,wCounter
						,wAmount = it.wRtnAgentAmt - it.wHoldAmt
						,wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL,(it.wRtnAgentAmt - it.wHoldAmt) / 10000 )) + N'萬' + it.wCurrCode 
						,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL,(it.wRtnAgentAmt - it.wHoldAmt) / 10000 )) + N'萬' + it.wCurrCode 
						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.wCurrCode = cl.wCurr
						WHERE it.wRunID = @sRunIndex
						AND it.wRtnAgentAmt > it.wHoldAmt 
						AND it.wRtnAgentAmt - it.wHoldAmt > 0
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = '3'
						,wStoreType = 'WIN'  
						FROM #sTeleBetTranData it 
						WHERE it.wRunID = @sRunIndex AND it.wRtnAgentAmt > it.wHoldAmt FOR XML RAW('ChipTranDtl'), TYPE), 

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
						,wCompNo  
						,wCageCodeIn 
						,wCounter 
						,wAmount = it.wRtnAgentAmt - it.wHoldAmt 
						,wCurrCode 				
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL,(it.wRtnAgentAmt - it.wHoldAmt) / 10000 )) + N'萬' + it.wCurrCode 
						,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL,(it.wRtnAgentAmt - it.wHoldAmt) / 10000 )) + N'萬' + it.wCurrCode 

						FROM #sTeleBetTranData it 
						INNER JOIN #sCurrList cl
						ON it.wCurrCode = cl.wCurr
						WHERE it.wRunID = @sRunIndex
						AND it.wRtnAgentAmt > it.wHoldAmt 
						AND it.wRtnAgentAmt - it.wHoldAmt > 0
						FOR XML RAW('TransferModelDtl'), TYPE),

						(SELECT 
						DtlID = '4'
						,wStoreType = 'WIN'  
						FROM #sTeleBetTranData it 
						WHERE it.wRunID = @sRunIndex AND it.wRtnAgentAmt > it.wHoldAmt FOR XML RAW('ChipTranDtl'), TYPE) 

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
						,wFuncCd = 'spa.SetTelebetExchange'	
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
						,md.wCompNo
						,md.wCageCodeIn
						,md.wCounter
						,wAmount = md.wRtnAmt
						,md.wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = iou.wFxRate
						,wRefNo = ''
						,wRemark = N'回M ' + md.wIOURefNo
						,wSysRemark = N'回M ' + md.wIOURefNo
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
						,wRemark = N'回M ' + iou.wRefNo
						,wSysRemark = N'回M ' + iou.wRefNo

						FROM #sTeleBetMarkerData md 
						INNER JOIN dbo.eIOUTran iou
						ON md.wIOURefNo = iou.wRefNo
						AND RIGHT(iou.wTranType,1) = 'O'
						AND iou.wStatus = 'O'
						WHERE md.wRunID = @sRunIndex
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						DtlID = 2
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
		
		END
		ELSE
		BEGIN
			--模擬Transfer					
			BEGIN --解凍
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
				,DtlID = 1
				,wTranSeq = 1
				,wTranSubSeq = 1
				,wTransferTranType = 'FROM'
				,wTranType = 'CR'					
				,wTransferType = 'CAPITAL'
				,wType = 'H'
				,wStoreType = ''
				,wRefNo = ''
				,RowID = 0
				,wTranAgentCodeIn = ect.wAgentCodeIn
				,wTranAgentCode = ma.wAgentCode
				,wTranAgentCode_Display = ma.wAgentCode_Display
				,wRelateAgentCodeIn = ''
				,wRelateAgentCode = ''
				,wCompNo = ect.wCompNo
				,wCompCName = mc.wCName
				,wLocationGrp = mc.wLocationGrp
				,wCageCodeIn = ect.wCageCodeIn
				,wCageCName = mca.wCName
				,wCounter = 1
				,wCurrCode = ect.wCurrCode
				,wCurDateTime = dbo.fnUTC8Now()
				,wRemark = N'解凍 ' + ect.wRefNo
				,wSysRemark = N'解凍 ' + ect.wRefNo
				,wIsInternalTran = 'N'
				,wAmount = ect.wAmount
				,wAmountHKD = ect.wAmount * wFxRate
				,wFxRate = wFxRate
				,wFxRateToHKD = wFxRate
				,wPenalty = 0
				,wPenaltyHKD = 0
				,wAction = 'A'
				,wCustomerRID = 0 
				,wCustomer = ''
				,wPrtPage = ''
				FROM #sTeleBetHoldData hd 
				INNER JOIN dbo.eCapitalTran ect 
				ON hd.wHoldRefNo = ect.wRefNo
				AND ect.wTranType = 'CS'
				AND ect.wStatus = 'O'
				AND ect.wType = 'H'
				INNER JOIN dbo.mAgent ma 
				ON ect.wAgentCodeIn = ma.wAgentCodeIn
				INNER JOIN mCompany mc
				on ect.wCompNo = mc.wCompNo
				INNER JOIN mCage mca
				on ect.wCageCodeIn = mca.wCageCodeIn
				WHERE hd.wRunID = @sRunIndex
			END

			--BEGIN --內部轉帳
								
			--END

			BEGIN --存回AGENT
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTeleBetTranData stbtd 
			
				WHILE @sRunIndex <= @sRunCnt 
				BEGIN
					IF	(SELECT COUNT(*) FROM #sTeleBetTranData it WHERE it.wRunID = @sRunIndex AND it.wRtnAgentAmt > 0 )  > 0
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
							,wTranAgentCodeIn = @sPROPSAgentCodeIn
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
							,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000)) + N' 萬' + it.wCurrCode
							,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000)) + N' 萬' + it.wCurrCode
							,wIsInternalTran = 'N'
							,wAmount = CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END 
							,wAmountHKD = CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END  * wFxRate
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
							ON ma.wAgentCodeIn = @sPROPSAgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.wCompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.wCageCodeIn = mca.wCageCodeIn
							WHERE it.wRunID = @sRunIndex AND CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END > 0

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
							,wRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000)) + N' 萬' + it.wCurrCode
							,wSysRemark = N'轉帳 本金 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL, CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END / 10000)) + N' 萬' + it.wCurrCode 
							,wIsInternalTran = 'N'
							,wAmount = CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END 
							,wAmountHKD = CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END  * wFxRate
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
							WHERE it.wRunID = @sRunIndex AND CASE WHEN it.wRtnAgentAmt > it.wHoldAmt THEN it.wHoldAmt ELSE it.wRtnAgentAmt END > 0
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
							,wTranAgentCodeIn = @sPROPSAgentCodeIn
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
							,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL,(it.wRtnAgentAmt - it.wHoldAmt) / 10000 )) + N'萬' + it.wCurrCode
							,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 提 ' + CONVERT(NVARCHAR(20),CONVERT(REAL,(it.wRtnAgentAmt - it.wHoldAmt) / 10000 )) + N'萬' + it.wCurrCode 
							,wIsInternalTran = 'N'
							,wAmount = it.wRtnAgentAmt - it.wHoldAmt
							,wAmountHKD = it.wRtnAgentAmt - it.wHoldAmt  * wFxRate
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
							ON ma.wAgentCodeIn = @sPROPSAgentCodeIn
							INNER JOIN dbo.mCompany mc
							ON it.wCompNo = mc.wCompNo
							INNER JOIN dbo.mCage mca
							ON it.wCageCodeIn = mca.wCageCodeIn
							WHERE it.wRunID = @sRunIndex
							AND it.wRtnAgentAmt > it.wHoldAmt 
							AND it.wRtnAgentAmt - it.wHoldAmt > 0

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
							,wRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL,(it.wRtnAgentAmt - it.wHoldAmt) / 10000 )) + N'萬' + it.wCurrCode
							,wSysRemark = N'轉帳 羸錢 ' + ma.wAgentCode_Display + N' 存 ' + CONVERT(NVARCHAR(20),CONVERT(REAL,(it.wRtnAgentAmt - it.wHoldAmt) / 10000 )) + N'萬' + it.wCurrCode 
							,wIsInternalTran = 'N'
							,wAmount = it.wRtnAgentAmt - it.wHoldAmt 
							,wAmountHKD = it.wRtnAgentAmt - it.wHoldAmt  * wFxRate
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
							AND it.wRtnAgentAmt > it.wHoldAmt 
							AND it.wRtnAgentAmt - it.wHoldAmt > 0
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
						,wRemark = N'回M ' + md.wIOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, md.wRtnAmt / 10000)) + N' 萬' + md.wCurrCode
						,wSysRemark = N'回M ' + md.wIOURefNo + N' ' + CONVERT(NVARCHAR(20),CONVERT(REAL, md.wRtnAmt / 10000)) + N' 萬' + md.wCurrCode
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
						INNER JOIN #sTeleBetRtnMarkerData rmd
						ON md.wRunID = rmd.wRefRunID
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
				END
			END

		END

		SELECT * FROM @Result

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH


	
	IF OBJECT_ID('tempdb..#sTeleBetHoldData') IS NOT NULL
	DROP TABLE #sTeleBetHoldData
	IF OBJECT_ID('tempdb..#sTeleBetRtnMarkerData') IS NOT NULL
	DROP TABLE #sTeleBetMarkerData
	IF OBJECT_ID('tempdb..#sTeleBetMarkerData') IS NOT NULL
	DROP TABLE #sTeleBetMarkerData
	IF OBJECT_ID('tempdb..#sTeleBetTranData') IS NOT NULL
	DROP TABLE #sTeleBetTranData
	IF OBJECT_ID('tempdb..#sTeleBetInternalTran') IS NOT NULL
	DROP TABLE #sTeleBetInternalTran
	IF OBJECT_ID('tempdb..#stmpTeleBetTranData') IS NOT NULL
	DROP TABLE #stmpTeleBetTranData


END
GO
