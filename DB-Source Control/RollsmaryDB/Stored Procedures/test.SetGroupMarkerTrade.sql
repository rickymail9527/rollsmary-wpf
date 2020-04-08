SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SetGroupMarkerTrade] (
	 /*

		版面：月結-> 外團結算
		Result Same as Transfer Centre

	  */
	 @pMainCompNo INT,
	 @pCompNo INT,
	 @pMainCageCodeIn VARCHAR(14),
	 @pMainCounter VARCHAR(2),
	 @pCageCodeIn VARCHAR(14),
	 @pRowID BIGINT,
	 @pUpdBy BIGINT,
	 @pAuthBy BIGINT,
	 @pTryRun CHAR(1) = 'Y',
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT
	
	)
AS
	BEGIN
		SET NOCOUNT ON;
		--SET FMTONLY OFF;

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
        

		DECLARE
			@sThisTableName VARCHAR(50) = 'eGroupMarkerSettle', -- For RowID
			@sBeginTranCount INT = 0,
			@sGuid VARCHAR(30),
			@sXMLStr NVARCHAR(MAX) = '',
			@sNow DATETIME2 = dbo.fnUTC8Now();

		DECLARE
			@sGroupMCard VARCHAR(14),			-- 外團橙1卡		
			@sRunIndex INT = 1,
			@sRunCnt INT = 0

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';	 
			
		DECLARE	@sReturnRowID TABLE ( RowID BIGINT );         
	    
		CREATE TABLE #sCurrList (
			 wCurr VARCHAR(3),
			 wCName NVARCHAR(20),
			 wEName NVARCHAR(20),
			 wFxRate NUMERIC(12, 6) DEFAULT 0,
			 wFxRateDivide NUMERIC(12, 6) DEFAULT 0,
			 wToCurr VARCHAR(3)
			);

		INSERT	INTO #sCurrList
				( wCurr,
				  wCName,
				  wEName,
				  wFxRate,
				  wFxRateDivide,
				  wToCurr )
				EXEC dbo.spqGetCurrList '', 'HKD', '', '';

		-- 外團橙1卡
		SELECT
			@sGroupMCard = mst.wValue
		FROM
			dbo.mSysTable AS mst
		WHERE
			mst.wItemCode = 'GROUPM_SETTLE_CARD01';


		BEGIN TRY		   

			--Checking
			IF (
				 SELECT
					COUNT(*)
				 FROM
					dbo.eGroupMarkerSettle AS egms
				 WHERE
					RowID = @pRowID
					AND egms.wStatus IN ( 'T', 'C' )
			   ) > 0
				BEGIN
					SET @pErrCode = '550';
					SET @pErrMsg = N'交易已完成/取消,請檢查數據!';
				--RAISERROR (@pErrMsg, 16, 1); 
				END;

			----------------------------------------------------------------------------------------------
				
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
	
			IF @pErrCode = 0
				BEGIN       
					SET @sGuid = dbo.fnGetGuid(@pMainCompNo, 'BGE'); -- Code TBC

					SELECT  
						ROW_NUMBER() OVER (ORDER BY gmsd.RowID) AS RunID
						,gms.RowID
						,gms.wCurDateTime
						,gms.wYearMth
						,gms.wLocationGrp
						,gms.wAgentCodeIn
						,gmsd.wCompNo
						,gmsd.wCageCodeIn
						,gmsd.wCurrCode
						,gmsd.wRolling
						,gmsd.wWinLoss
						,gmsd.wTips
						,gmsd.wSettleAmount
						,gmsd.wCompSettleAmt
						,gmsd.wGrpSettleAmt			
					INTO #sTmpGroupMarkerSettle
					FROM eGroupMarkerSettle gms
					INNER JOIN eGroupMarkerSettleDtl gmsd
					ON gms.RowID = gmsd.wRefRID
					WHERE gms.RowID = @pRowID
					AND gms.wStatus = 'O'

					SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTmpGroupMarkerSettle


					--LOOP and Call TransferCentre
						IF ( @pTryRun = 'N' )
						BEGIN
					WHILE @sRunIndex <= @sRunCnt
					BEGIN 
						
						SET @sXMLStr = '';

						/*************************************
												
						wWinLoss > 0 = 客上
						先團M > AGENT
						後橙1 <> AGENT
						
						wWinLoss < 0 = 客下
						先橙1 <> AGENT
						後AGENT > 團M
						***********************************
						wGrpSettleAmt > 0
						AGENT > 橙1

						wGrpSettleAmt < 0 
						橙1 > AGENT
						
						*************************************/
						SET @sXMLStr = (
							SELECT
							(
								SELECT
								wMainCompNo = @pMainCompNo,
								wMainCageCodeIn = @pMainCageCodeIn,
								wMainCounter = @pMainCounter,
								wCompNo = egms.wCompNo,
								wCageCodeIn = egms.wCageCodeIn,
								wCounter = '1',
								wUpdBy = @pUpdBy,
								wAuthBy = @pAuthBy,
								wDepositor = ma.wCName,
								wCustomerRid = 0,
								wIDNo = '',
								wFuncCd = 'spa.SetGroupMarkerTrade',
								wAgentCodeIn = egms.wAgentCodeIn,
								wCanVoid = 'Y',
								wSearchOverSea = 'Y',
								wWithStore = 'Y'
								FROM
								#sTmpGroupMarkerSettle AS egms
								INNER JOIN dbo.mAgent ma ON egms.wAgentCodeIn = ma.wAgentCodeIn
								WHERE egms.RunID = @sRunIndex
							FOR
								XML RAW('TransferModel'),
									TYPE
							),
							(
								SELECT
								RunData = 'Y',
								TranID = CASE WHEN egms.wWinLoss >= 0 THEN '1' ELSE '2' END ,
								DtlID = CASE WHEN egms.wWinLoss >= 0 THEN '1' ELSE '3' END, --'1',
								wTranSeq = CASE WHEN egms.wWinLoss >= 0 THEN '1' ELSE '3' END, --'1',
								RowID = 0,
								wAgentCodeIn = egms.wAgentCodeIn,
								wTransferTranType = 'FROM',
								wTransferType = CASE WHEN egms.wWinLoss >= 0 THEN 'CAPITAL' ELSE 'CHIP' END ,
								wType = CASE WHEN egms.wWinLoss >= 0 THEN 'G' ELSE 'B' END,
								wCompNo = CASE WHEN egms.wWinLoss >= 0 THEN egms.wCompNo ELSE 0 END ,
								wCageCodeIn = CASE WHEN egms.wWinLoss >= 0 THEN egms.wCageCodeIn ELSE '' END,
								wCounter = CASE WHEN egms.wWinLoss >= 0 THEN '1' ELSE '' END,
								wAmount = ABS(egms.wWinLoss),
								wCurrCode = egms.wCurrCode,
								wFxRate = 1,
								wFxRateToHKD = curr.wFxRate,
								wRefNo = '',
								wRemark = '',
								wSysRemark = CONCAT(N'外團結算 ', ma.wAgentCode_Display, ' ', egms.wCurrCode, ' ',
													FORMAT(ABS(egms.wWinLoss) / 10000, '#,##0.######'), N'萬',
													CASE WHEN egms.wWinLoss >= 0 THEN N' 提取團M 存入 存卡' ELSE N' 提取存卡 存入 團M' END )
								FROM
								#sTmpGroupMarkerSettle AS egms
								INNER JOIN dbo.mAgent ma ON egms.wAgentCodeIn = ma.wAgentCodeIn
								INNER JOIN #sCurrList curr ON egms.wCurrCode = curr.wCurr
								WHERE egms.RunID = @sRunIndex AND ABS(egms.wWinLoss) > 0
							FOR
								XML RAW('TransferModelDtl'),
									TYPE
							),(
								SELECT
								RunData = 'Y',
								TranID = CASE WHEN egms.wWinLoss >= 0 THEN '1' ELSE '2' END,
								DtlID = 10,
								wTranSeq = 10,
								RowID = 0,
								wAgentCodeIn = ma.wAgentCodeIn,
								wTransferTranType = 'TO',
								wTransferType = 'CASH' ,
								wType = 'CASH',
								wCompNo = egms.wCompNo,
								wCageCodeIn = egms.wCageCodeIn,
								wCounter = '1',
								wAmount = ABS(egms.wWinLoss),
								wCurrCode = egms.wCurrCode,
								wFxRate = 1,
								wFxRateToHKD = curr.wFxRate,
								wRefNo = '',
								wRemark = '',
								wSysRemark = CONCAT(N'外團結算 ', ma.wAgentCode_Display, ' ', egms.wCurrCode, ' ',
													FORMAT(ABS(egms.wWinLoss) / 10000, '#,##0.######'), N'萬',
													CASE WHEN egms.wWinLoss >= 0 THEN N' 提取團M 存入 存卡' ELSE N' 提取存卡 存入 團M' END )
								FROM
								#sTmpGroupMarkerSettle AS egms
								INNER JOIN dbo.mAgent ma ON egms.wAgentCodeIn = ma.wAgentCodeIn
								INNER JOIN dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = @sGroupMCard
								INNER JOIN #sCurrList curr ON egms.wCurrCode = curr.wCurr
								WHERE egms.RunID = @sRunIndex AND ABS(egms.wWinLoss) > 0
							FOR
								XML RAW('TransferModelDtl'),
									TYPE
							),(
								SELECT
								RunData = 'Y',
								TranID = CASE WHEN egms.wWinLoss >= 0 THEN '1' ELSE '3' END,
								DtlID = 20,
								wTranSeq = 20,
								RowID = 0,
								wAgentCodeIn = ma.wAgentCodeIn,
								wTransferTranType = 'FROM',
								wTransferType = 'CASH' ,
								wType = 'CASH',
								wCompNo = egms.wCompNo,
								wCageCodeIn = egms.wCageCodeIn,
								wCounter = '1',
								wAmount = ABS(egms.wWinLoss),
								wCurrCode = egms.wCurrCode,
								wFxRate = 1,
								wFxRateToHKD = curr.wFxRate,
								wRefNo = '',
								wRemark = '',
								wSysRemark = CONCAT(N'外團結算 ', ma.wAgentCode_Display, ' ', egms.wCurrCode, ' ',
													FORMAT(ABS(egms.wWinLoss) / 10000, '#,##0.######'), N'萬',
													CASE WHEN egms.wWinLoss >= 0 THEN N' 提取團M 存入 存卡' ELSE N' 提取存卡 存入 團M' END )
								FROM
								#sTmpGroupMarkerSettle AS egms
								INNER JOIN dbo.mAgent ma ON egms.wAgentCodeIn = ma.wAgentCodeIn
								INNER JOIN dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = @sGroupMCard
								INNER JOIN #sCurrList curr ON egms.wCurrCode = curr.wCurr
								WHERE egms.RunID = @sRunIndex AND ABS(egms.wWinLoss) > 0
							FOR
								XML RAW('TransferModelDtl'),
									TYPE
							),
							(
								SELECT
								RunData = 'Y',
								TranID = CASE WHEN egms.wWinLoss >= 0 THEN '1' ELSE '3' END,
								DtlID = CASE WHEN egms.wWinLoss >= 0 THEN '2' ELSE '4' END, --'2',
								wTranSeq = CASE WHEN egms.wWinLoss >= 0 THEN '2' ELSE '4' END, --'2',
								RowID = 0,
								wAgentCodeIn = ma.wAgentCodeIn,
								wTransferTranType = 'TO',
								wTransferType = CASE WHEN egms.wWinLoss >= 0 THEN 'CHIP' ELSE 'CAPITAL' END ,
								wType = CASE WHEN egms.wWinLoss >= 0 THEN 'B' ELSE 'G' END,
								wCompNo = egms.wCompNo,
								wCageCodeIn = egms.wCageCodeIn,
								wCounter = '1',
								wAmount = ABS(egms.wWinLoss),
								wCurrCode = egms.wCurrCode,
								wFxRate = 1,
								wFxRateToHKD = curr.wFxRate,
								wRefNo = '',
								wRemark = '',
								wSysRemark = CONCAT(N'外團結算 ', ma.wAgentCode_Display, ' ', egms.wCurrCode, ' ',
													FORMAT(ABS(egms.wWinLoss) / 10000, '#,##0.######'), N'萬',
													CASE WHEN egms.wWinLoss >= 0 THEN N' 提取團M 存入 存卡' ELSE N' 提取存卡 存入 團M' END )
								FROM
								#sTmpGroupMarkerSettle AS egms
								INNER JOIN dbo.mAgent ma ON egms.wAgentCodeIn = ma.wAgentCodeIn
								INNER JOIN dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = @sGroupMCard
								INNER JOIN #sCurrList curr ON egms.wCurrCode = curr.wCurr
								WHERE egms.RunID = @sRunIndex AND ABS(egms.wWinLoss) > 0
							FOR
								XML RAW('TransferModelDtl'),
									TYPE
							),							
							(
								SELECT
								DtlID = CASE WHEN egms.wWinLoss >= 0 THEN '1' ELSE '4' END
								FROM
								#sTmpGroupMarkerSettle AS egms
								WHERE egms.RunID = @sRunIndex
							FOR
								XML RAW('CapitalDtl'),
									TYPE
							),
							(
								SELECT
								DtlID = CASE WHEN egms.wWinLoss >= 0 THEN '2' ELSE '3' END,
								wStoreType = CASE WHEN egms.wWinLoss >= 0 THEN 'WIN' ELSE '' END
								FROM
								#sTmpGroupMarkerSettle AS egms
								WHERE egms.RunID = @sRunIndex
							FOR
								XML RAW('ChipTranDtl'),
									TYPE
							),
							(
								SELECT
								RunData = 'Y',
								TranID = CASE WHEN egms.wWinLoss < 0 THEN '1' ELSE '2' END,
								DtlID = CASE WHEN egms.wWinLoss < 0 THEN '1' ELSE '3' END, --'3',
								wTranSeq = CASE WHEN egms.wWinLoss < 0 THEN '1' ELSE '3' END, --'3',
								RowID = 0,
								wAgentCodeIn = CASE WHEN egms.wGrpSettleAmt >= 0 THEN ma.wAgentCodeIn ELSE ma2.wAgentCodeIn END,
								wTransferTranType = 'FROM',
								wTransferType = 'CHIP',
								wType = 'B',
								wCompNo = egms.wCompNo ,
								wCageCodeIn = egms.wCageCodeIn,
								wCounter = '1',
								wAmount = ABS(egms.wGrpSettleAmt),
								wCurrCode = egms.wCurrCode,
								wFxRate = 1,
								wFxRateToHKD = curr.wFxRate,
								wRefNo = '',
								wRemark = '',
								wSysRemark = CONCAT(N'外團結算 ', N' 提取 ', CASE WHEN egms.wGrpSettleAmt >= 0 THEN ma.wAgentCode_Display ELSE ma2.wAgentCode_Display END , ' ', egms.wCurrCode, ' ',
													FORMAT(ABS(egms.wGrpSettleAmt) / 10000, '#,##0.######'),N'萬', N' 存入 ',
													CASE WHEN egms.wGrpSettleAmt >= 0 THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END , ' ')
								FROM
								#sTmpGroupMarkerSettle AS egms
								INNER JOIN dbo.mAgent ma ON egms.wAgentCodeIn = ma.wAgentCodeIn
								INNER JOIN dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = @sGroupMCard
								INNER JOIN #sCurrList curr ON egms.wCurrCode = curr.wCurr
								WHERE egms.RunID = @sRunIndex AND ABS(egms.wGrpSettleAmt) > 0
							FOR
								XML RAW('TransferModelDtl'),
									TYPE
							),
							(
								SELECT
								RunData = 'Y',
								TranID = CASE WHEN egms.wWinLoss < 0 THEN '1' ELSE '2' END,
								DtlID = CASE WHEN egms.wWinLoss < 0 THEN '2' ELSE '4' END, --'4',
								wTranSeq = CASE WHEN egms.wWinLoss < 0 THEN '2' ELSE '4' END, --'4',
								RowID = 0,
								wAgentCodeIn = CASE WHEN egms.wGrpSettleAmt >= 0 THEN ma2.wAgentCodeIn ELSE ma.wAgentCodeIn END ,
								wTransferTranType = 'TO',
								wTransferType = 'CHIP',
								wType = 'B',
								wCompNo = egms.wCompNo,
								wCageCodeIn = egms.wCageCodeIn,
								wCounter = '1',
								wAmount = ABS(egms.wGrpSettleAmt),
								wCurrCode = egms.wCurrCode,
								wFxRate = 1,
								wFxRateToHKD = curr.wFxRate,
								wRefNo = '',
								wRemark = '',
								wSysRemark = CONCAT(N'外團結算 ', N' 提取 ', CASE WHEN egms.wGrpSettleAmt >= 0 THEN ma.wAgentCode_Display ELSE ma2.wAgentCode_Display END , ' ', egms.wCurrCode, ' ',
													FORMAT(ABS(egms.wGrpSettleAmt) / 10000, '#,##0.######'),N'萬', N' 存入 ',
													CASE WHEN egms.wGrpSettleAmt >= 0 THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END , ' ')
								FROM
								#sTmpGroupMarkerSettle AS egms
								INNER JOIN dbo.mAgent ma ON egms.wAgentCodeIn = ma.wAgentCodeIn
								INNER JOIN dbo.mAgent AS ma2 ON ma2.wAgentCodeIn = @sGroupMCard
								INNER JOIN #sCurrList curr ON egms.wCurrCode = curr.wCurr
								WHERE egms.RunID = @sRunIndex AND ABS(egms.wGrpSettleAmt) > 0
							FOR
								XML RAW('TransferModelDtl'),
									TYPE
							),
							(
								SELECT
								DtlID = CASE WHEN egms.wWinLoss < 0 THEN '1' ELSE '3' END, --'3',
								wStoreType = 'WIN'
								FROM
								#sTmpGroupMarkerSettle AS egms
								WHERE egms.RunID = @sRunIndex AND ABS(egms.wGrpSettleAmt) > 0
							FOR
								XML RAW('ChipTranDtl'),
									TYPE
							),
							(
								SELECT
								DtlID = CASE WHEN egms.wWinLoss < 0 THEN '2' ELSE '4' END, --'4',
								wStoreType = 'WIN' --CASE WHEN egms.wGrpSettleAmt >= 0 THEN 'WIN' ELSE '' END
								FROM
								#sTmpGroupMarkerSettle AS egms
								WHERE egms.RunID = @sRunIndex AND ABS(egms.wGrpSettleAmt) > 0
							FOR
								XML RAW('ChipTranDtl'),
									TYPE
							)
						FOR
							XML PATH('DataSet')
						);
								
						SELECT 	@sXMLStr			
						--PRINT @sXMLStr;
					SELECT * FROM #sTmpGroupMarkerSettle
						--PRINT @sGuid;

						INSERT	INTO @Result
								( TranID,
								  DtlID,
								  wTranSeq,
								  wTranSubSeq,
								  wTransferTranType,
								  wTranType,
								  wTransferType,
								  wType,
								  wStoreType,
								  wRefNo,
								  RowID,
								  wTranAgentCodeIn,
								  wTranAgentCode,
								  wTranAgentCode_Display,
								  wRelateAgentCodeIn,
								  wRelateAgentCode,
								  wCompNo,
								  wCompCName,
								  wLocationGrp,
								  wCageCodeIn,
								  wCageCName,
								  wCounter,
								  wCurrCode,
								  wCurDateTime,
								  wRemark,
								  wSysRemark,
								  wIsInternalTran,
								  wAmount,
								  wAmountHKD,
								  wFxRate,
								  wFxRateToHKD,
								  wPenalty,
								  wPenaltyHKD,
								  wAction,
								  wCustomerRID,
								  wCustomer,
								  wPrtPage )
						EXEC spa.SetTransferCentre @sXMLStr, @pTryRun, '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			    
						IF @pErrCode != 0
						BEGIN
							PRINT @pErrMsg;
							RAISERROR (@pErrMsg, 16, 1); 
						END;

						SET @sRunIndex = @sRunIndex + 1
					END
					END
					ELSE
                    BEGIN
					BEGIN --joe
					
				SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTmpGroupMarkerSettle
			
				WHILE @sRunIndex <= @sRunCnt 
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
					,DtlID = @sRunIndex * 100
					,wTranSeq = 1
					,wTranSubSeq = 1
					,wTransferTranType = 'FROM'
					,wTranType = 'GCR'					
					,wTransferType = CASE WHEN gms.wWinLoss >= 0 THEN 'CAPITAL' ELSE 'CHIP' END 
					,wType = CASE WHEN gms.wWinLoss >= 0 THEN 'G' ELSE 'B' END
					,wStoreType = NULL
					,wRefNo = ''
					,RowID = 0
					,wTranAgentCodeIn = ma.wAgentCodeIn
					,wTranAgentCode = ma.wAgentCode
					,wTranAgentCode_Display = ma.wAgentCode_Display
					,wRelateAgentCodeIn = ''
					,wRelateAgentCode = ''
					,wCompNo = CASE WHEN gms.wWinLoss >= 0 THEN gms.wCompNo ELSE 0 END 
					,wCompCName = mc.wCName
					,wLocationGrp = mc.wLocationGrp
					,wCageCodeIn = gms.wCageCodeIn
					,wCageCName = mca.wCName
					,wCounter = 1
					,wCurrCode = gms.wCurrCode
					,wCurDateTime = dbo.fnUTC8Now()
					,wRemark = ''
					,wSysRemark = CONCAT(N'外團結算 ', ma.wAgentCode_Display, ' ', gms.wCurrCode, ' ',
													FORMAT(ABS(gms.wWinLoss) / 10000, '#,##0.######'), N'萬',
													CASE WHEN gms.wWinLoss >= 0 THEN N' 提取團M 存入 存卡' ELSE N' 提取存卡 存入 團M' END )
					,wIsInternalTran = 'N'
					,wAmount = ABS(gms.wWinLoss)
					,wAmountHKD = ABS(gms.wWinLoss * curr.wFxRate)
					,wFxRate = 1
					,wFxRateToHKD = curr.wFxRate
					,wPenalty = 0
					,wPenaltyHKD = 0
					,wAction = 'Y'
					,wCustomerRID = -1
					,wCustomer = ''
					,wPrtPage = ''
					FROM #sTmpGroupMarkerSettle gms
					INNER JOIN eGroupMarkerSettleDtl gmsd
					ON gms.RowID = gmsd.wRefRID
					INNER JOIN dbo.mAgent ma 
					ON gms.wAgentCodeIn = ma.wAgentCodeIn
					INNER JOIN mCompany mc
					ON gms.wCompNo = mc.wCompNo
					INNER JOIN mCage mca
					ON gms.wCageCodeIn = mca.wCageCodeIn
					INNER JOIN #sCurrList curr 
					ON gms.wCurrCode = curr.wCurr
					WHERE gms.RunID = @sRunIndex
					UNION
					SELECT 
					TranID = 1
					,DtlID = (@sRunIndex + 1) * 100
					,wTranSeq = 1
					,wTranSubSeq = 1
					,wTransferTranType = 'TO'
					,wTranType = 'CS'					
					,wTransferType = CASE WHEN gms.wWinLoss >= 0 THEN 'CHIP' ELSE 'CAPITAL' END 
					,wType = CASE WHEN gms.wWinLoss >= 0 THEN 'B' ELSE 'G' END
					,wStoreType = CASE WHEN gms.wWinLoss >= 0 THEN 'WIN' END
					,wRefNo = ''
					,RowID = 0
					,wTranAgentCodeIn = ma.wAgentCodeIn
					,wTranAgentCode = ma.wAgentCode
					,wTranAgentCode_Display = ma.wAgentCode_Display
					,wRelateAgentCodeIn = ''
					,wRelateAgentCode = ''
					,wCompNo = gms.wCompNo
					,wCompCName = mc.wCName
					,wLocationGrp = mc.wLocationGrp
					,wCageCodeIn = gms.wCageCodeIn
					,wCageCName = mca.wCName
					,wCounter = 1
					,wCurrCode = gms.wCurrCode
					,wCurDateTime = dbo.fnUTC8Now()
					,wRemark = ''
					,wSysRemark = CONCAT(N'外團結算 ', ma.wAgentCode_Display, ' ', gms.wCurrCode, ' ',
													FORMAT(ABS(gms.wWinLoss) / 10000, '#,##0.######'), N'萬',
													CASE WHEN gms.wWinLoss >= 0 THEN N' 提取團M 存入 存卡' ELSE N' 提取存卡 存入 團M' END )
					,wIsInternalTran = 'N'
					,wAmount = ABS(gms.wWinLoss)
					,wAmountHKD = ABS(gms.wWinLoss * curr.wFxRate)
					,wFxRate = 1
					,wFxRateToHKD = curr.wFxRate
					,wPenalty = 0
					,wPenaltyHKD = 0
					,wAction = 'Y'
					,wCustomerRID = -1
					,wCustomer = ''
					,wPrtPage = ''
					FROM #sTmpGroupMarkerSettle gms
					INNER JOIN eGroupMarkerSettleDtl gmsd
					ON gms.RowID = gmsd.wRefRID
					INNER JOIN dbo.mAgent ma 
					ON gms.wAgentCodeIn = ma.wAgentCodeIn
					INNER JOIN mCompany mc
					ON gms.wCompNo = mc.wCompNo
					INNER JOIN mCage mca
					ON gms.wCageCodeIn = mca.wCageCodeIn
					INNER JOIN #sCurrList curr 
					ON gms.wCurrCode = curr.wCurr
					WHERE gms.RunID = @sRunIndex
					UNION
					
					SELECT 
					TranID = CASE WHEN gms.wWinLoss < 0 THEN '1' ELSE '2' END
					,DtlID = (@sRunIndex + 2) * 100
					,wTranSeq = 1
					,wTranSubSeq = 1
					,wTransferTranType = 'FROM'
					,wTranType = 'GCR'					
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wStoreType = NULL
					,wRefNo = ''
					,RowID = 0
					,wTranAgentCodeIn = CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma2.wAgentCodeIn ELSE ma.wAgentCodeIn END
					,wTranAgentCode = CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma2.wAgentCode ELSE ma.wAgentCode END
					,wTranAgentCode_Display = CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END
					,wRelateAgentCodeIn = ''
					,wRelateAgentCode = ''
					,wCompNo = gms.wCompNo
					,wCompCName = mc.wCName
					,wLocationGrp = mc.wLocationGrp
					,wCageCodeIn = gms.wCageCodeIn
					,wCageCName = mca.wCName
					,wCounter = 1
					,wCurrCode = gms.wCurrCode
					,wCurDateTime = dbo.fnUTC8Now()
					,wRemark = ''
					,wSysRemark = CONCAT(N'外團結算 ', N' 提取 ', CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma.wAgentCode_Display ELSE ma2.wAgentCode_Display END , ' ', gms.wCurrCode, ' ',
													FORMAT(ABS(gms.wGrpSettleAmt) / 10000, '#,##0.######'),N'萬', N' 存入 ',
													CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END , ' ')
					,wIsInternalTran = 'N'
					,wAmount = ABS(gms.wGrpSettleAmt)
					,wAmountHKD = ABS(gms.wGrpSettleAmt * curr.wFxRate)
					,wFxRate = 1
					,wFxRateToHKD = curr.wFxRate
					,wPenalty = 0
					,wPenaltyHKD = 0
					,wAction = 'Y'
					,wCustomerRID = -1
					,wCustomer = ''
					,wPrtPage = ''
					FROM #sTmpGroupMarkerSettle gms
					INNER JOIN eGroupMarkerSettleDtl gmsd
					ON gms.RowID = gmsd.wRefRID
					INNER JOIN dbo.mAgent ma 
					ON gms.wAgentCodeIn = ma.wAgentCodeIn
					INNER JOIN mCompany mc
					on gms.wCompNo = mc.wCompNo
					INNER JOIN mCage mca
					on gms.wCageCodeIn = mca.wCageCodeIn
					INNER JOIN #sCurrList curr 
					ON gms.wCurrCode = curr.wCurr
					INNER JOIN dbo.mAgent AS ma2 
					ON ma2.wAgentCodeIn = @sGroupMCard
					WHERE gms.RunID = @sRunIndex AND gms.wGrpSettleAmt > 0
					UNION
					SELECT 
					TranID = CASE WHEN gms.wWinLoss < 0 THEN '1' ELSE '2' END
					,DtlID = (@sRunIndex + 3) * 100
					,wTranSeq = 1
					,wTranSubSeq = 1
					,wTransferTranType = 'TO'
					,wTranType = 'CS'					
					,wTransferType = 'CHIP'  
					,wType = 'B'
					,wStoreType = CASE WHEN gms.wWinLoss >= 0 THEN 'WIN' END
					,wRefNo = ''
					,RowID = 0
					,wTranAgentCodeIn = CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma2.wAgentCodeIn ELSE ma.wAgentCodeIn END
					,wTranAgentCode = CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma2.wAgentCode ELSE ma.wAgentCode END
					,wTranAgentCode_Display = CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END
					,wRelateAgentCodeIn = ''
					,wRelateAgentCode = ''
					,wCompNo = gms.wCompNo
					,wCompCName = mc.wCName
					,wLocationGrp = mc.wLocationGrp
					,wCageCodeIn = gms.wCageCodeIn
					,wCageCName = mca.wCName
					,wCounter = 1
					,wCurrCode = gms.wCurrCode
					,wCurDateTime = dbo.fnUTC8Now()
					,wRemark = ''
					,wSysRemark = CONCAT(N'外團結算 ', N' 提取 ', CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma.wAgentCode_Display ELSE ma2.wAgentCode_Display END , ' ', gms.wCurrCode, ' ',
													FORMAT(ABS(gms.wGrpSettleAmt) / 10000, '#,##0.######'),N'萬', N' 存入 ',
													CASE WHEN gms.wGrpSettleAmt >= 0 THEN ma2.wAgentCode_Display ELSE ma.wAgentCode_Display END , ' ')
					,wIsInternalTran = 'N'
					,wAmount = ABS(gms.wGrpSettleAmt)
					,wAmountHKD = ABS(gms.wGrpSettleAmt * curr.wFxRate)
					,wFxRate = 1
					,wFxRateToHKD = curr.wFxRate
					,wPenalty = 0
					,wPenaltyHKD = 0
					,wAction = 'Y'
					,wCustomerRID = -1
					,wCustomer = ''
					,wPrtPage = ''
					FROM #sTmpGroupMarkerSettle gms
					INNER JOIN eGroupMarkerSettleDtl gmsd
					ON gms.RowID = gmsd.wRefRID
					INNER JOIN dbo.mAgent ma 
					ON gms.wAgentCodeIn = ma.wAgentCodeIn
					INNER JOIN mCompany mc
					on gms.wCompNo = mc.wCompNo
					INNER JOIN mCage mca
					on gms.wCageCodeIn = mca.wCageCodeIn
					INNER JOIN #sCurrList curr 
					ON gms.wCurrCode = curr.wCurr
					INNER JOIN dbo.mAgent AS ma2 
					ON ma2.wAgentCodeIn = @sGroupMCard
					WHERE gms.RunID = @sRunIndex AND gms.wGrpSettleAmt > 0
					SET @sRunIndex = @sRunIndex + 1

			
				END
			END
                    END
                    


					IF ( @pTryRun = 'N' )
						BEGIN
							--SET @sXMLStr = (
							--				 SELECT
							--					RowID,
							--					wCompNo,
							--					wCurDateTime,
							--					wYearMth,
							--					wAgentCodeIn,
							--					wCurrCode,
							--					'C' AS wStatus,
							--					wRolling,
							--					wWinLoss,
							--					wRealWinLoss,
							--					wTips,
							--					wRealTips,
							--					wSettleAmount,
							--					wCompSettleAmt,
							--					wGrpSettleAmt,
							--					wExtGrpProfitRate,
							--					@sGuid AS wGuid,
							--					wRollBackGuid,
							--					@pUpdBy AS wUpdBy,
							--					wUpdDt,
							--					@pAuthBy AS wAuthBy,
							--					'U' AS RecordState
							--				 FROM
							--					dbo.eGroupMarkerSettle egms
							--				 WHERE
							--					egms.RowID = @pRowID
							--			   FOR
							--				 XML RAW('Record'),
							--					 ROOT('DataSet')
							--			   );   

							--INSERT	INTO @sReturnRowID
							--		EXEC [spa].[SetGroupMarkerSettle] @pXML = @sXMLStr, @pMainCompNo = @pMainCompNo, @pNonceToken = NULL,
							--			@pErrCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;

							--IF @pErrCode != 0
							--	BEGIN
							--		RAISERROR (@pErrMsg, 16, 1); 
							--	END;

							UPDATE
								egms
							SET	
								egms.wStatus = 'C',
								egms.wGuid = @sGuid,
								egms.wUpdBy = @pUpdBy,
								egms.wUpdDt = @sNow,
								egms.wAuthBy = @pAuthBy
							FROM
								dbo.eGroupMarkerSettle AS egms
							WHERE
								egms.RowID = @pRowID;
						END;
					
				END;

			SELECT * FROM @Result;

			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					--COMMIT;
					ROLLBACK;
				END;


			RETURN;
			
		END TRY
		BEGIN CATCH
			DECLARE
				@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);
	        
			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);
			
			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;
	        
	        -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;

		IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
			DROP TABLE #sCurrList;
	
	END;





GO
