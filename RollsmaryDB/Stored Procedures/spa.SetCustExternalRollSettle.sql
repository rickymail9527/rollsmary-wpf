SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustExternalRollSettle]
/*
	版面: 場面管理
*/
(
	@pMainCompNo				INT,
	@pCustExternalRollRid		BIGINT,
	@pCustWinLossAmt			NUMERIC(18,4),
	@pUpdBy						BIGINT, 
	@pRtnCode					INT OUTPUT,
	@pErrMessage				NVARCHAR(2000) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
		**BookCoins 客人離場**
		--------------------------------------------------------------------
		Case 1: 如果客人輸(pCustWinLossAmt < 0)
		Step 1.1 將所有凍結單解凍
			 1.2 將pCustWinLossAmt 的金額 扣 AGENT 抵押ACCOUNT
			 1.3 將pCustWinLossAmt 的金額(*-1) 存入公司卡(用作對數)
		--------------------------------------------------------------------	 
		Case 2: 如果客人贏(pCustWinLossAmt > 0)
		Step 1.1 將所有凍結單解凍
			 1.2 將pCustWinLossAmt 存入AGENT 抵押ACCOUNT
			 
		--------------------------------------------------------------------	
		Exec [spa].[SetCustExternalRollSettle] 10, 10000000010009, -300000, 1000000000, 0, ''
		Exec [spa].[SetCustExternalRollSettle] 10, 10000000010009, 670000, 1000000000, 0, ''
	*/
	--For DBML
	/*
		SELECT ecer.RowID ,
		       ecer.wCompNo ,
		       ecer.wDate ,
		       ecer.wShift ,
		       ecer.wCurDateTime ,
		       ecer.wAgentCodeIn ,
		       ecer.wCustomerRid ,
		       ecer.wRollTranRid ,
		       ecer.wCurrCode ,
		       ecer.wTotRollingAmt ,
		       ecer.wTotWinLoss ,
		       ecer.wStatus ,
		       ecer.wSysStage ,
		       ecer.wUpdBy ,
		       ecer.wUpdDt 
		FROM dbo.eCustExternalRoll ecer
		RETURN;
	--*/

	DECLARE
		@sTestTransferCentre CHAR(1)			= 'N',
		@sTestTransferCentreError CHAR(1)		= 'N',
		@sBeginTranCount INT					= 0,
		@sXMLStr NVARCHAR(MAX)					= '',
		@sXMLStrLog NVARCHAR(MAX)				= '',
		@sGuid varchar(30)						= dbo.fnGetGuid(@pMainCompNo, 'CRS')

	DECLARE
		@sCapitalAmt			NUMERIC(18,4),							-- 本金
		@sCustomerCName			NVARCHAR(100)			= '',			-- 客人名稱
		@sCustomerRid			BIGINT					= -1,			-- 客人ID
		@sAgentCode				NVARCHAR(20)			= N'',			-- 抵押Agent Code
		@sAgentCodeIn			VARCHAR(14)				= '',			-- 抵押Agent Code internal
		@sAgentCode_CompCard	NVARCHAR(20)			= N'',			-- 公司收益卡Agent Code
		@sAgentCodeIn_CompCard	VARCHAR(14)				= ''			-- 公司收益卡Agent Code internal			

	IF (
			SELECT COUNT(1)
			FROM dbo.eCustExternalRoll ecer
			WHERE ecer.RowID = @pCustExternalRollRid
				AND ecer.wSysStage IN ('5')
			) > 0
	BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = 'Customer rolling already settle'
		RETURN;
	END
	ELSE
    BEGIN 
		-- Get Customer information
		SELECT @sCapitalAmt = ecer.wTotRollingAmt,
			@sCustomerCName = mc.wCustCName,
			@sCustomerRid = ecer.wCustomerRid
		FROM dbo.eCustExternalRoll ecer
		INNER JOIN dbo.mCustomer mc
			ON mc.RowID = ecer.wCustomerRid
		WHERE ecer.RowID = @pCustExternalRollRid

		--Get @sAgentCodeIn
		SELECT @sAgentCodeIn = mst.wValue 
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'CUST_EXTERNAL_ROLLING_AGENT'
		
		--Get @sAgentCodeIn_CompCard
		SELECT @sAgentCodeIn_CompCard = mst.wValue 
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'BOOKCOINS_COMP_CARD'

		--Get AgentCode for remark
		SELECT @sAgentCode = wAgentCode
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @sAgentCodeIn
		SELECT @sAgentCode_CompCard = wAgentCode
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @sAgentCodeIn_CompCard
		
	END
    
	SET @sBeginTranCount = @@trancount;
    SELECT @pRtnCode = 0, @pErrMessage = '';
	--------------------------------------------------------
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
		DECLARE @sStoreLocal_Store NUMERIC(18, 4) = 0,
			@sStoreLocal_WIN NUMERIC(18, 4) = 0
		IF (@pCustWinLossAmt < 0)
		BEGIN
			--Case 1
			IF (
					SELECT COUNT(1)
					FROM dbo.eCustExternalRoll ecer
					INNER JOIN dbo.eCustExternalRollDtl ecerd
						ON ecerd.wCustExternalRollRid = ecer.RowID
					INNER JOIN dbo.eCapitalTran ect
						ON ect.wType = 'H'
							AND ect.wStatus = 'O'
							AND ecerd.wHoldRefNo = ect.wRefNo
					WHERE ecer.RowID = @pCustExternalRollRid
					) > 0
			BEGIN
				SET @sXMLStr = '';
				BEGIN /* 解凍所有單 Step 1.1 */
					PRINT N'解凍所有單 Step 1.1'
					SET @sXMLStr = (SELECT																																																																											 
					(
						SELECT wMainCompNo = @pMainCompNo,
							ect.wCompNo,
							wUpdBy = @pUpdBy,
							wAuthBy = 0,
							wDepositor = @sCustomerCName,
							wCustomerRid = @sCustomerRid,
							wIDNo = '',
							wFuncCd = 'spa.SetCustExternalRollSettle',
							ect.wAgentCodeIn
						FROM dbo.eCustExternalRoll ecer
						INNER JOIN dbo.eCustExternalRollDtl ecerd
							ON ecerd.wCustExternalRollRid = ecer.RowID
						INNER JOIN dbo.eCapitalTran ect
							ON ect.wType = 'H'
								AND ect.wStatus = 'O'
								AND ecerd.wHoldRefNo = ect.wRefNo
						WHERE ecer.RowID = @pCustExternalRollRid
						FOR XML RAW('TransferModel'), TYPE
					 ),
					(
						SELECT RunData = 'Y',
							TranID = ROW_NUMBER() OVER ( ORDER BY ect.RowID ),
							DtlID = ROW_NUMBER() OVER ( ORDER BY ect.RowID ),
							wTranSeq = '1',
							ect.RowID,
							ect.wAgentCodeIn,
							wTransferTranType = 'FROM',
							wTransferType = 'CAPITAL',
							wType = 'H',
							ect.wCompNo,
							ect.wAmount,
							ect.wCurrCode,
							wFxRate = 1,
							wFxRateToHKD = wFxRate,
							ect.wRefNo,
							wRemark = N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(REAL, ect.wAmount / 10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + (CASE WHEN @pCustWinLossAmt < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(REAL, @pCustWinLossAmt / 10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20),
							wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(REAL, ect.wAmount / 10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + (CASE WHEN @pCustWinLossAmt < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(REAL, @pCustWinLossAmt / 10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20)
						FROM dbo.eCustExternalRoll ecer
						INNER JOIN dbo.eCustExternalRollDtl ecerd
							ON ecerd.wCustExternalRollRid = ecer.RowID
						INNER JOIN dbo.eCapitalTran ect
							ON ect.wType = 'H'
								AND ect.wStatus = 'O'
								AND ecerd.wHoldRefNo = ect.wRefNo
						WHERE ecer.RowID = @pCustExternalRollRid
						FOR XML RAW('TransferModelDtl'),
								TYPE
					),
					(
						SELECT RunData = 'Y',
							TranID = ROW_NUMBER() OVER (ORDER BY ect.RowID),
							DtlID = ROW_NUMBER() OVER ( ORDER BY ect.RowID ) + (
									SELECT COUNT(1)
									FROM dbo.eCustExternalRoll ecer
									INNER JOIN dbo.eCustExternalRollDtl ecerd
										ON ecerd.wCustExternalRollRid = ecer.RowID
									INNER JOIN dbo.eCapitalTran ect
										ON ect.wType = 'H'
											AND ect.wStatus = 'O'
											AND ecerd.wHoldRefNo = ect.wRefNo
									WHERE ecer.RowID = @pCustExternalRollRid
									),
							wTranSeq = '2',
							RowID = 0,
							ect.wAgentCodeIn,
							wTransferTranType = 'TO',
							wTransferType = 'CASH',
							wType = 'CASH',
							ect.wCompNo,
							ect.wAmount,
							ect.wCurrCode,
							wFxRate = 1,
							wFxRateToHKD = wFxRate,
							wRefNo,
							wRemark = N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(REAL, ect.wAmount / 10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + (CASE WHEN @pCustWinLossAmt < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(REAL, @pCustWinLossAmt / 10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20),
							wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(REAL, ect.wAmount / 10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + (CASE WHEN @pCustWinLossAmt < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(REAL, @pCustWinLossAmt / 10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20)
						FROM dbo.eCustExternalRoll ecer
						INNER JOIN dbo.eCustExternalRollDtl ecerd
							ON ecerd.wCustExternalRollRid = ecer.RowID
						INNER JOIN dbo.eCapitalTran ect
							ON ect.wType = 'H'
								AND ect.wStatus = 'O'
								AND ecerd.wHoldRefNo = ect.wRefNo
						WHERE ecer.RowID = @pCustExternalRollRid
						FOR XML RAW('TransferModelDtl'), TYPE
					),
					(
						SELECT DtlID = ROW_NUMBER() OVER (
								ORDER BY ect.RowID
								),
							ect.wOperateRefNo,
							ect.wOrgDate,
							ect.wBPlayRefNo,
							ect.wDayIssueInterest,
							ect.wRate,
							ect.wIOURefNo,
							ect.wIsVoid,
							ect.wIOURid,
							ect.wIOUType,
							ect.wForeignTourNo,
							ect.wFBPlayRefNo,
							ect.wForeignRefNo,
							ect.wAmountHKD,
							wTtlAmt = ect.wAmount,
							ect.wMType,
							wAmount_ToNew = 0
						FROM dbo.eCustExternalRoll ecer
						INNER JOIN dbo.eCustExternalRollDtl ecerd
							ON ecerd.wCustExternalRollRid = ecer.RowID
						INNER JOIN dbo.eCapitalTran ect
							ON ect.wType = 'H'
								AND ect.wStatus = 'O'
								AND ecerd.wHoldRefNo = ect.wRefNo
						WHERE ecer.RowID = @pCustExternalRollRid
						FOR XML RAW('CapitalTranDtl'), TYPE
					)
					FOR XML PATH('DataSet')
				)

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'解凍', @sXMLStr
					END         

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'解凍',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT

					IF @pRtnCode > 0
					BEGIN
						IF (@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 解凍', @sXMLStr
						END

						RAISERROR ( @pErrMessage, 16, 1 );
					END
				END

				SET @sXMLStr = '';

				BEGIN /* Step 1.2, 1.3 */	
					PRINT N'Step 1.2, 1.3'																																																															
					SET @sXMLStr = (SELECT																																																																											 
						(
								SELECT wMainCompNo = @pMainCompNo,
									wCompNo = ecer.wCompNo,
									wUpdBy = @pUpdBy,
									wAuthBy = 0,
									wDepositor = @sCustomerCName,
									wCustomerRid = @sCustomerRid,
									wIDNo = '',
									wFuncCd = 'spa.SetCustExternalRollSettle',
									wAgentCodeIn = @sAgentCodeIn
								FROM dbo.eCustExternalRoll ecer
								WHERE ecer.RowID = @pCustExternalRollRid
								FOR XML RAW('TransferModel'), TYPE
							),
						(
								SELECT RunData = 'Y',
									TranID = '1',
									DtlID = '1',
									wTranSeq = '1',
									RowID = 0,
									wAgentCodeIn = @sAgentCodeIn,
									wTransferTranType = 'FROM',
									wTransferType = 'CHIP',
									wType = 'B',
									wCompNo = 0,
									wAmount = ABS(@pCustWinLossAmt),
									wCurrCode = ecer.wCurrCode,
									wFxRate = 1,
									wFxRateToHKD = 1,
									wRefNo = '',
									wRemark = @sAgentCode + N' 提取' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬 (存入) ' + @sAgentCode_CompCard,
									wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + ' - ' + @sAgentCode + N' 提取' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬 存入 ' + @sAgentCode_CompCard
								FROM dbo.eCustExternalRoll ecer
								WHERE ecer.RowID = @pCustExternalRollRid
								FOR XML RAW('TransferModelDtl'), TYPE
							),
						(
								SELECT RunData = 'Y',
									TranID = '1',
									DtlID = '2',
									wTranSeq = '2',
									RowID = 0,
									wAgentCodeIn = @sAgentCodeIn_CompCard,
									wTransferTranType = 'TO',
									wTransferType = 'CHIP',
									wType = 'B',
									wCompNo = ecer.wCompNo,
									wAmount = ABS(@pCustWinLossAmt),
									wCurrCode = ecer.wCurrCode,
									wFxRate = 1,
									wFxRateToHKD = 1,
									wRefNo = '',
									wRemark = @sAgentCode + N' 提取' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬 (存入) ' + @sAgentCode_CompCard,
									wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + ' - ' + @sAgentCode + N' 提取' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬 存入 ' + @sAgentCode_CompCard
								FROM dbo.eCustExternalRoll ecer
								WHERE ecer.RowID = @pCustExternalRollRid
								FOR XML RAW('TransferModelDtl'), TYPE
							),
						(
								SELECT DtlID = '2',
									wStoreType = 'STORE_C'
								FOR XML RAW('ChipTranDtl'),
									TYPE
							)
						FOR XML PATH('DataSet')
					)

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'本地存款', @sXMLStr
					END         

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'本地存款 Store',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'Y',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
						
					IF @pRtnCode > 0 BEGIN
				    
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 本地存款',@sXMLStr
						END 
				    
						RAISERROR (@pErrMessage, 16, 1);
					END 

				END
			END
			
		END
        ELSE IF (@pCustWinLossAmt > 0)
		BEGIN
			--Case 2
			IF (
					SELECT COUNT(1)
					FROM dbo.eCustExternalRoll ecer
					INNER JOIN dbo.eCustExternalRollDtl ecerd
						ON ecerd.wCustExternalRollRid = ecer.RowID
					INNER JOIN dbo.eCapitalTran ect
						ON ect.wType = 'H'
							AND ect.wStatus = 'O'
							AND ecerd.wHoldRefNo = ect.wRefNo
					WHERE ecer.RowID = @pCustExternalRollRid
					) > 0
			BEGIN
				SET @sXMLStr = '';
				BEGIN /* 解凍所有單 */
					PRINT N'Case 2 客人贏 Step 1.1'	
					SET @sXMLStr = (SELECT																																																																											 
					(
						SELECT wMainCompNo = @pMainCompNo,
							ect.wCompNo,
							wUpdBy = @pUpdBy,
							wAuthBy = 0,
							wDepositor = @sCustomerCName,
							wCustomerRid = @sCustomerRid,
							wIDNo = '',
							wFuncCd = 'spa.SetCustExternalRollSettle',
							ect.wAgentCodeIn
						FROM dbo.eCustExternalRoll ecer
						INNER JOIN dbo.eCustExternalRollDtl ecerd
							ON ecerd.wCustExternalRollRid = ecer.RowID
						INNER JOIN dbo.eCapitalTran ect
							ON ect.wType = 'H'
								AND ect.wStatus = 'O'
								AND ecerd.wHoldRefNo = ect.wRefNo
						WHERE ecer.RowID = @pCustExternalRollRid
						FOR XML RAW('TransferModel'), TYPE
					 ),
					(
						SELECT RunData = 'Y',
							TranID = ROW_NUMBER() OVER ( ORDER BY ect.RowID ),
							DtlID = ROW_NUMBER() OVER ( ORDER BY ect.RowID ),
							wTranSeq = '1',
							ect.RowID,
							ect.wAgentCodeIn,
							wTransferTranType = 'FROM',
							wTransferType = 'CAPITAL',
							wType = 'H',
							ect.wCompNo,
							ect.wAmount,
							ect.wCurrCode,
							wFxRate = 1,
							wFxRateToHKD = wFxRate,
							ect.wRefNo,
							wRemark = N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(REAL, ect.wAmount / 10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + (CASE WHEN @pCustWinLossAmt < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(REAL, @pCustWinLossAmt / 10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20),
							wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(REAL, ect.wAmount / 10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + (CASE WHEN @pCustWinLossAmt < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(REAL, @pCustWinLossAmt / 10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20)
						FROM dbo.eCustExternalRoll ecer
						INNER JOIN dbo.eCustExternalRollDtl ecerd
							ON ecerd.wCustExternalRollRid = ecer.RowID
						INNER JOIN dbo.eCapitalTran ect
							ON ect.wType = 'H'
								AND ect.wStatus = 'O'
								AND ecerd.wHoldRefNo = ect.wRefNo
						WHERE ecer.RowID = @pCustExternalRollRid
						FOR XML RAW('TransferModelDtl'),
								TYPE
					),
					(
						SELECT RunData = 'Y',
							TranID = ROW_NUMBER() OVER (ORDER BY ect.RowID),
							DtlID = ROW_NUMBER() OVER ( ORDER BY ect.RowID ) + (
									SELECT COUNT(1)
									FROM dbo.eCustExternalRoll ecer
									INNER JOIN dbo.eCustExternalRollDtl ecerd
										ON ecerd.wCustExternalRollRid = ecer.RowID
									INNER JOIN dbo.eCapitalTran ect
										ON ect.wType = 'H'
											AND ect.wStatus = 'O'
											AND ecerd.wHoldRefNo = ect.wRefNo
									WHERE ecer.RowID = @pCustExternalRollRid
									),
							wTranSeq = '2',
							RowID = 0,
							ect.wAgentCodeIn,
							wTransferTranType = 'TO',
							wTransferType = 'CASH',
							wType = 'CASH',
							ect.wCompNo,
							ect.wAmount,
							ect.wCurrCode,
							wFxRate = 1,
							wFxRateToHKD = wFxRate,
							wRefNo,
							wRemark = N'解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(REAL, ect.wAmount / 10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + (CASE WHEN @pCustWinLossAmt < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(REAL, @pCustWinLossAmt / 10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20),
							wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + N' - 解除凍結存款單 ' + wRefNo + ' :' + CAST(CONVERT(REAL, ect.wAmount / 10000) AS VARCHAR(50)) + N'萬  結算金額:上下數' + (CASE WHEN @pCustWinLossAmt < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(REAL, @pCustWinLossAmt / 10000)) AS VARCHAR(50)) + N'萬 ' + CONVERT(VARCHAR(50), DATEADD(HOUR, 8, GETUTCDATE()), 20)
						FROM dbo.eCustExternalRoll ecer
						INNER JOIN dbo.eCustExternalRollDtl ecerd
							ON ecerd.wCustExternalRollRid = ecer.RowID
						INNER JOIN dbo.eCapitalTran ect
							ON ect.wType = 'H'
								AND ect.wStatus = 'O'
								AND ecerd.wHoldRefNo = ect.wRefNo
						WHERE ecer.RowID = @pCustExternalRollRid
						FOR XML RAW('TransferModelDtl'), TYPE
					),
					(
						SELECT DtlID = ROW_NUMBER() OVER (
								ORDER BY ect.RowID
								),
							ect.wOperateRefNo,
							ect.wOrgDate,
							ect.wBPlayRefNo,
							ect.wDayIssueInterest,
							ect.wRate,
							ect.wIOURefNo,
							ect.wIsVoid,
							ect.wIOURid,
							ect.wIOUType,
							ect.wForeignTourNo,
							ect.wFBPlayRefNo,
							ect.wForeignRefNo,
							ect.wAmountHKD,
							wTtlAmt = ect.wAmount,
							ect.wMType,
							wAmount_ToNew = 0
						FROM dbo.eCustExternalRoll ecer
						INNER JOIN dbo.eCustExternalRollDtl ecerd
							ON ecerd.wCustExternalRollRid = ecer.RowID
						INNER JOIN dbo.eCapitalTran ect
							ON ect.wType = 'H'
								AND ect.wStatus = 'O'
								AND ecerd.wHoldRefNo = ect.wRefNo
						WHERE ecer.RowID = @pCustExternalRollRid
						FOR XML RAW('CapitalTranDtl'), TYPE
					)
					FOR XML PATH('DataSet')
				)

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'解凍', @sXMLStr
					END         

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'解凍',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'N',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT

					IF @pRtnCode > 0
					BEGIN
						IF (@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 解凍', @sXMLStr
						END

						RAISERROR ( @pErrMessage, 16, 1 );
					END
				END

				SET @sXMLStr = '';

				BEGIN /* Case 2 客人贏 Step 1.2 */	
					PRINT N'Case 2 客人贏 Step 1.2 '																																																																
					SET @sXMLStr = (SELECT																																																																											 
						(
								SELECT wMainCompNo = @pMainCompNo,
									wCompNo = ecer.wCompNo,
									wUpdBy = @pUpdBy,
									wAuthBy = 0,
									wDepositor = @sCustomerCName,
									wCustomerRid = @sCustomerRid,
									wIDNo = '',
									wFuncCd = 'spa.SetCustExternalRollSettle',
									wAgentCodeIn = @sAgentCodeIn
								FROM dbo.eCustExternalRoll ecer
								WHERE ecer.RowID = @pCustExternalRollRid
								FOR XML RAW('TransferModel'), TYPE
							),
						(
								SELECT RunData = 'Y',
									TranID = '1',
									DtlID = '1',
									wTranSeq = '1',
									RowID = 0,
									wAgentCodeIn = @sAgentCodeIn,
									wTransferTranType = 'FROM',
									wTransferType = 'CASH',
									wType = 'CASH',
									wCompNo = 0,
									wAmount = @pCustWinLossAmt,
									wCurrCode = ecer.wCurrCode,
									wFxRate = 1,
									wFxRateToHKD = 1,
									wRefNo = '',
									wRemark = N'完場存入' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬',
									wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + ' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬 (存本地) '
								FROM dbo.eCustExternalRoll ecer
								WHERE ecer.RowID = @pCustExternalRollRid
								FOR XML RAW('TransferModelDtl'), TYPE
							),
						(
								SELECT RunData = 'Y',
									TranID = '1',
									DtlID = '2',
									wTranSeq = '2',
									RowID = 0,
									wAgentCodeIn = @sAgentCodeIn,
									wTransferTranType = 'TO',
									wTransferType = 'CHIP',
									wType = 'B',
									wCompNo = ecer.wCompNo,
									wAmount = @pCustWinLossAmt,
									wCurrCode = ecer.wCurrCode,
									wFxRate = 1,
									wFxRateToHKD = 1,
									wRefNo = '',
									wRemark = N'完場存入' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬',
									wSysRemark = N'入場編號 ' + cast(@pCustExternalRollRid AS NVARCHAR(14)) + ' - ' + @sAgentCode + N' 存入' + CAST(CONVERT(REAL, @pCustWinLossAmt / 10000) AS VARCHAR(50)) + N'萬 (存本地) '
								FROM dbo.eCustExternalRoll ecer
								WHERE ecer.RowID = @pCustExternalRollRid
								FOR XML RAW('TransferModelDtl'), TYPE
							),
						(
								SELECT DtlID = '2',
									wStoreType = 'STORE_C'
								FOR XML RAW('ChipTranDtl'),
									TYPE
							)
						FOR XML PATH('DataSet')
					)

					IF	(@sTestTransferCentre = 'Y')
					BEGIN
						SELECT N'本地存款', @sXMLStr
					END         

					SET @sXMLStrLog = CONCAT(@sXMLStrLog,N'本地存款 Store',CHAR(10),CHAR(11),@sXMLStr,CHAR(10),CHAR(11))

					exec [spa].[SetTransferCentre] @sXMLStr,@sTestTransferCentre,'', 'Y',@sGUID output,@pRtnCode output,@pErrMessage OUTPUT
						
					IF @pRtnCode > 0 BEGIN
				    
						IF	(@sTestTransferCentreError = 'Y')
						BEGIN
							SELECT N'Error 本地存款',@sXMLStr
						END 
				    
						RAISERROR (@pErrMessage, 16, 1);
					END 

				END
			END
		END

		IF (@pRtnCode = 0)
		BEGIN 
			--Update the request to 'C'.
			UPDATE ecer
			SET ecer.wSysStage = '5',
				ecer.wStatus = 'C'
			FROM dbo.eCustExternalRoll ecer
			WHERE ecer.RowID = @pCustExternalRollRid
		END
        

		SELECT ecer.RowID ,
		       ecer.wCompNo ,
		       ecer.wDate ,
		       ecer.wShift ,
		       ecer.wCurDateTime ,
		       ecer.wAgentCodeIn ,
		       ecer.wCustomerRid ,
		       ecer.wRollTranRid ,
		       ecer.wCurrCode ,
		       ecer.wTotRollingAmt ,
		       ecer.wTotWinLoss ,
		       ecer.wStatus ,
		       ecer.wSysStage ,
		       ecer.wUpdBy ,
		       ecer.wUpdDt 
		FROM dbo.eCustExternalRoll ecer
		WHERE ecer.RowID = @pCustExternalRollRid

		--------------------------------------------------------
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END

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
		
        IF ISNULL(@pRtnCode, 0) = 0 BEGIN
        	SET @pRtnCode = 999;
        END
        SET @pErrMessage = CONCAT(@pErrMessage, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'SetCustExternalRollSettle', @pErrMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH
	
END
GO
