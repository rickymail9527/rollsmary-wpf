SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[OP_SetExt_EOperateSettleProcess](
--營運單綁定eSpecialIOUTran
	@pCustRealWinLossHKD AS NUMERIC(18,4),
	@pSettleDate AS DATETIME,
	@pOpearateRefNo AS VARCHAR(20),
	@pMarkerDays AS INT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
/*
----2020-02-28_19:07:17 OP#37033 解掛營運單加多一個Account ZZ29911不綁定 
*/
)
AS
BEGIN
    SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @sBeginTranCount INT = 0,
		        @sSpecialIOURID BIGINT,
				@sIOUAdjustAmt NUMERIC(16, 4),
				@sHoldAjustAmt NUMERIC(16, 4)
				--@sMarkerDays INT

		DECLARE 
			@sRowID BIGINT,
			@sCompNo INT,
			@sCageCodeIn VARCHAR(14),
			@sAgentCodeIn VARCHAR(14),
			@sCurrCode VARCHAR(3),
			@sFxRate DECIMAL(12, 6),
			@sFxRateDiv DECIMAL(12, 6),
			@sGuid VARCHAR(30),
			@sShift CHAR(1),
			@sCustomer BIGINT,
			@sPeriodCodeIn VARCHAR(14),
			@sYSRefNo VARCHAR(30),
			@sLocationGrp VARCHAR(30)

		--Get Currency Rate------------------------------------------------------
		CREATE TABLE #tmpCurrRate (
			wCurrCode VARCHAR(3),
			wCName NVARCHAR(30),
			wEName VARCHAR(30),
			wFxRate DECIMAL(18, 6),
			wFxRateDivide DECIMAL(18, 6),
			wFxRate_Mth DECIMAL(18, 6),
			wFxRateDivide_Mth DECIMAL(18, 6),
			wToCurrCode VARCHAR(3),
			wCurrCodeAvailable CHAR(1)
			)

		INSERT INTO #tmpCurrRate
		SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

		-------------------------------------------------------------------------

		SET @sBeginTranCount = @@trancount;
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		SELECT TOP 1 @sCompNo = eotds.wCompNo,
			@sCageCodeIn = eotds.wCageCodeIn,
			@sAgentCodeIn = eotds.wIntroducer,
			@sCurrCode = eotds.wSettleCurrCode,
			@sFxRate = curr.wFxRate_Mth,
			@sFxRateDiv = curr.wFxRateDivide_Mth,
			@sPeriodCodeIn = eotds.wPeriodCodeIn
		FROM opt.eOPTranDtlSection eotds
		LEFT JOIN #tmpCurrRate curr
			ON eotds.wSettleCurrCode = curr.wCurrCode
		WHERE eotds.wRefNo = @pOpearateRefNo

		SELECT @sLocationGrp = mc.wLocationGrp
		FROM dbo.mCompany mc
		WHERE mc.wCompNo = @sCompNo

		SELECT @sShift = ecs.wShift
		FROM dbo.eCompShift ecs
		WHERE ecs.wCompNo = @sCompNo
		AND ecs.wComplete = 0
		
		SELECT TOP 1 @sCustomer = mc.RowID
		FROM dbo.mAgent ma
		INNER JOIN dbo.mCustomer mc
			ON mc.wAgentCodeIn = ma.wAgentCodeIn
		WHERE ma.wAgentCodeIn = @sAgentCodeIn
			AND ma.wType = 'AGENT'
			AND mc.wStatus = 'A'
			AND ma.wCName = mc.wCustCName

	    EXEC spaGetAutoGenRefNo -1, @sLocationGrp, 'Y_SIOU', @sYSRefNo OUTPUT


		SELECT @sSpecialIOURID = RowID FROM eSpecialIOUTran WHERE wOperateRefNo = @pOpearateRefNo And RIGHT(wTranType, 1) = 'O' AND wTranType !='TSO'
		SET @sIOUAdjustAmt = @pCustRealWinLossHKD * -1
		SET @sHoldAjustAmt = (CASE WHEN @pCustRealWinLossHKD > 0 THEN 0 ELSE @pCustRealWinLossHKD * -1 END) 
		--SET @sMarkerDays = isnull((SELECT TOP 1 wTitle FROM mLookup WHERE wType='COMMTYPEDAY' And wCode = @pCommType),0)

        --- Update 營運單
		IF(@sSpecialIOURID IS NOT NULL OR @sSpecialIOURID != 0) BEGIN
		    --2017.1.18 copy from hk
	        --Special handle 2017 check systable 'SPECIAL_CREDITDAY'
			--Special handle Credit Day 收到老闆通知說希望在16/1~3/2期間所簽的marker到期日統一set到28/2 2017

			DECLARE @sSpecialCreditDay int = -100
			IF	(SELECT wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_CREDITDAY') = 'Y'						
			BEGIN							
				SELECT @sSpecialCreditDay = DATEDIFF(DAY,@pSettleDate,'2017-02-28') + 1
				FROM eSpecialIOUTran ds
				INNER JOIN dbo.mAgent ma 
				ON ds.wAgentCodeIn = ma.wAgentCodeIn
				WHERE ds.RowID = @sSpecialIOURID
				AND @pSettleDate <= '2017-02-03'
				AND @pSettleDate >= '2017-01-16'
				AND ma.wLineGrp NOT IN (SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != '' AND wHaveCounter in (1, -2))
			END

			UPDATE
				eSpecialIOUTran
			SET
				wAmountForeign = @sIOUAdjustAmt,
				wFxRate = 1,
				wAmountHKD = Round(@sIOUAdjustAmt * wFxRateHKD, 0),
				wAmount = @sIOUAdjustAmt,
				wRemark = (CASE WHEN isnull(wRemark,'') != '' THEN wRemark + CHAR(13) ELSE isnull(wRemark,'') END) + 
							N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
							(CASE WHEN @pCustRealWinLossHKD <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@pCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]',
				wCheckOutDateTime = @pSettleDate,
				wCreditDay = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 WHEN @sSpecialCreditDay > 0 and @sSpecialCreditDay > @pMarkerDays THEN @sSpecialCreditDay ELSE @pMarkerDays END),
				wPenaltyRate = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 ELSE 1 END),
				wStatus = (CASE WHEN @sIOUAdjustAmt = 0 THEN 'C' ELSE 'O' END),
				wTranType = (CASE WHEN @sIOUAdjustAmt < 0 THEN 'CWO' ELSE (CASE WHEN wTranType In ('CWO') THEN 'IO' ELSE wTranType END) END)
			WHERE
				RowID = @sSpecialIOURID
			AND
				RIGHT(wTranType, 1) = 'O' AND wTranType !='TSO' And wType ='Y' AND wStatus = 'O'
		END
		ELSE
        BEGIN
		--OP#37033 解掛營運單加多一個Account ZZ29911不綁定 2020-02-28_19:07:17
			IF (SELECT COUNT(1) FROM dbo.mAgent ma WHERE ma.wAgentCode_Old IN ('ZZ2992', 'ZZ2994', 'ZZ21833','ZZ29911') AND ma.wStatus = 'A' AND ma.wType = 'AGENT' AND ma.wAgentCodeIn = @sAgentCodeIn) = 0
			BEGIN 

				EXEC spa.GetRowId 95, 'eSpecialIOUTran', @sRowID OUTPUT

				INSERT INTO dbo.eSpecialIOUTran
						( RowID ,
						  wCompNo ,
						  wCageCodeIn ,
						  wDate ,
						  wLoanDateTime ,
						  wCurDateTime ,
						  wInputDateTime ,
						  wCheckOutDateTime ,
						  wShift ,
						  wCounter ,
						  wType ,
						  wTranType ,
						  wIOUType ,
						  wSite ,
						  wBetLocation ,
						  wAgentCodeIn ,
						  wAgentCodeInRoll ,
						  wAgentCodeInFroze ,
						  wAgentStaff ,
						  wGuarantorCodeIn ,
						  wCustomerRid ,
						  wOrgDate ,
						  wRefNo ,
						  wCurrCode ,
						  wFxRate ,
						  wAmountForeign ,
						  wAmount ,
						  wCreditDay ,
						  wPenaltyRate ,
						  wSysRemark ,
						  wRemark ,
						  wChqCodeIn ,
						  wStatus ,
						  wLastSettleDate ,
						  wTotSetAmt ,
						  wReferRID ,
						  wLinkRefNo ,
						  wPeriodCodeIn ,
						  wReturnType ,
						  wConditionType ,
						  wIsMthInterestIOU ,
						  wPenaltyRtnAmount ,
						  wPenaltyRtnRid ,
						  wUpdBy ,
						  wUpdDt ,
						  wFrozeDt ,
						  wAuthBy ,
						  wGroupTotal ,
						  wGroupAllTotal ,
						  wIsVoid ,
						  wVoidRid ,
						  wSettleCompNo ,
						  wBadDebt ,
						  wOperateRefNo ,
						  wForeignRefNo ,
						  wForeignTourNo ,
						  wSettleCurrCode ,
						  wFxRateHKD ,
						  wAmountHKD ,
						  wTotSetAmtHKD ,
						  wToken ,
						  wGuid ,
						  wRollSource ,
						  wRateType ,
						  wHoldStoreRate ,
						  wMaxIOUHoldAmt ,
						  wCreditAgentCodeIn
						)
				VALUES  ( @sRowID , -- RowID - bigint
						  95 , -- wCompNo - int
						  '9500000001' , -- wCageCodeIn - varchar(14)
						  dbo.fnUTC8Now() , -- wDate - date
						  CAST(dbo.fnUTC8Now() AS DATE) , -- wLoanDateTime - datetime2
						  dbo.fnUTC8Now() , -- wCurDateTime - datetime2
						  dbo.fnUTC8Now() , -- wInputDateTime - datetime2
						  @pSettleDate , -- wCheckOutDateTime - datetime2
						  @sShift , -- wShift - char(1)
						  '1' , -- wCounter - varchar(2)
						  'Y' , -- wType - varchar(50)
						  (CASE WHEN @sIOUAdjustAmt < 0 THEN 'CWO' ELSE 'IO' END) , -- wTranType - varchar(50)
						  'IOU' , -- wIOUType - varchar(50)
						  '' , -- wSite - varchar(15)
						  N'' , -- wBetLocation - nvarchar(50)
						  @sAgentCodeIn , -- wAgentCodeIn - varchar(14)
						  '' , -- wAgentCodeInRoll - varchar(14)
						  NULL , -- wAgentCodeInFroze - varchar(14)
						  NULL , -- wAgentStaff - nvarchar(100)
						  '' , -- wGuarantorCodeIn - varchar(14)
						  @sCustomer , -- wCustomerRid - bigint
						  CAST(dbo.fnUTC8Now() AS DATE) , -- wOrgDate - datetime2
						  @sYSRefNo , -- wRefNo - varchar(50)
						  @sCurrCode , -- wCurrCode - varchar(3)
						  @sFxRate , -- wFxRate - numeric
						  @sIOUAdjustAmt , -- wAmountForeign - numeric
						  @sIOUAdjustAmt , -- wAmount - numeric
						  (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 WHEN @sSpecialCreditDay > 0 and @sSpecialCreditDay > @pMarkerDays THEN @sSpecialCreditDay ELSE @pMarkerDays END) , -- wCreditDay - int
						  (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 ELSE 1 END) , -- wPenaltyRate - numeric
						  N'' , -- wSysRemark - nvarchar(1500)
						  N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
								(CASE WHEN @pCustRealWinLossHKD <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@pCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]', -- wRemark - nvarchar(1500)
						  NULL , -- wChqCodeIn - varchar(14)
						  (CASE WHEN @sIOUAdjustAmt = 0 THEN 'C' ELSE 'O' END) , -- wStatus - char(1)
						  NULL , -- wLastSettleDate - date
						  0 , -- wTotSetAmt - numeric
						  NULL , -- wReferRID - varchar(50)
						  NULL , -- wLinkRefNo - varchar(50)
						  @sPeriodCodeIn , -- wPeriodCodeIn - varchar(14)
						  NULL , -- wReturnType - varchar(10)
						  'NORMAL' , -- wConditionType - varchar(10)
						  NULL , -- wIsMthInterestIOU - char(1)
						  0 , -- wPenaltyRtnAmount - numeric
						  NULL , -- wPenaltyRtnRid - bigint
						  1000000000 , -- wUpdBy - bigint
						  dbo.fnUTC8Now() , -- wUpdDt - datetime2
						  NULL , -- wFrozeDt - datetime2
						  0 , -- wAuthBy - bigint
						  NULL , -- wGroupTotal - numeric
						  NULL , -- wGroupAllTotal - numeric
						  'N' , -- wIsVoid - char(1)
						  NULL , -- wVoidRid - bigint
						  NULL , -- wSettleCompNo - int
						  'N' , -- wBadDebt - char(1)
						  @pOpearateRefNo , -- wOperateRefNo - varchar(20)
						  NULL , -- wForeignRefNo - varchar(20)
						  NULL , -- wForeignTourNo - varchar(20)
						  @sCurrCode , -- wSettleCurrCode - varchar(3)
						  @sFxRate , -- wFxRateHKD - numeric
						  Round(@sIOUAdjustAmt * @sFxRate, 0) , -- wAmountHKD - numeric
						  0 , -- wTotSetAmtHKD - numeric
						  NULL , -- wToken - varchar(40)
						  CAST(@sRowID AS varchar(30)), -- wGuid - varchar(30)
						  'IOU' , -- wRollSource - varchar(15)
						  'D' , -- wRateType - char(1)
						  0 , -- wHoldStoreRate - numeric
						  0 , -- wMaxIOUHoldAmt - numeric
						  @sAgentCodeIn  -- wCreditAgentCodeIn - varchar(14)
						)

					END 
			/*
			SELECT '1'
			-- 當底面都是拎現金來玩, 自動開借貸單
			DECLARE @sXMLStr NVARCHAR(MAX)= ''
			SET @sXMLStr = '';
			SET @sXMLStr = (SELECT																																																																											 
				(
					SELECT wTranType = (CASE WHEN @sIOUAdjustAmt < 0 THEN 'CWO' ELSE 'IO' END),
						wAgentCodeInRoll = @sAgentCodeIn,
						wBadDebt = 'N',
						wConditionType = 'NORMAL',
						wCreditDay = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 WHEN @sSpecialCreditDay > 0 and @sSpecialCreditDay > @pMarkerDays THEN @sSpecialCreditDay ELSE @pMarkerDays END),
						wPenaltyRate = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 ELSE 1 END),
						wOperateRefNo = @pOpearateRefNo,
						wOrgDate= CONVERT(date, dbo.fnUTC8Now()),
						wFxRateHKD = 1,
						wAmountForeign = @sIOUAdjustAmt,
						wBetLocation = '',
						wTelebetRid = 0,
						wTelebetSessionID = 0,
						wRollSource = 'IOU',
						wIOUContractNo = '',
						wCashIOUContractNo = '',
						wRateType = 'D',
						wHoldStoreRate = 0,
						wMaxIOUHoldAmt = 0,
						wCreditAgentCodeIn = @sAgentCodeIn,
						DtlID = 1
					FOR XML RAW('IOUTranDtl'), TYPE
					),
					(
					SELECT wRefRID = 1,
						wAmount = @sIOUAdjustAmt,
						wIOUSource = 'IOU',
						wIOUContractNo = '',
						wCashIOUContractNo = '',
						wMaxIOUHoldAmt = 0,
						wCreditAgentCodeIn = @sAgentCodeIn,
						DtlID = 1
					FOR XML RAW('IOUTranSourceDtl'), TYPE
					),
					(
					SELECT RunData = 'Y',
						TranID = 1,
						DtlID = 1,
						wTranSeq = 1,
						RowID = -1,
						wAgentCodeIn = @sAgentCodeIn,
						wTransferTranType = 'FROM',
						wTransferType = 'SPIOU',
						wType = 'Y',
						wCompNo = @sCompNo,
						wCageCodeIn = @sCageCodeIn,
						wCounter = 1,
						wAmount = @sIOUAdjustAmt,
						wPenalty = 0,
						wCurrCode = @sCurrCode,
						wFxRate = @sFxRate,
						wCheckOutDateTime = @pSettleDate,
						wCreditDay = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 WHEN @sSpecialCreditDay > 0 and @sSpecialCreditDay > @pMarkerDays THEN @sSpecialCreditDay ELSE @pMarkerDays END),
						wPenaltyRate = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 ELSE 1 END),
						wStatus = (CASE WHEN @sIOUAdjustAmt = 0 THEN 'C' ELSE 'O' END),
						wRemark = 
							N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
							(CASE WHEN @pCustRealWinLossHKD <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@pCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]'
					FOR XML RAW('TransferModelDtl'), TYPE
					),
					(
					SELECT RunData = 'Y',
						TranID = 1,
						DtlID = 2,
						wTranSeq = 2,
						RowID = 0,
						wAgentCodeIn = @sAgentCodeIn,
						wTransferTranType = 'TO',
						wTransferType = 'CASH',
						wType = 'Y',
						wCompNo = @sCompNo,
						wCageCodeIn = @sCageCodeIn,
						wCounter = 1,
						wAmount = @sIOUAdjustAmt,
						wPenalty = 0,
						wCurrCode = @sCurrCode,
						wFxRate = @sFxRate,
						wCheckOutDateTime = @pSettleDate,
						wCreditDay = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 WHEN @sSpecialCreditDay > 0 and @sSpecialCreditDay > @pMarkerDays THEN @sSpecialCreditDay ELSE @pMarkerDays END),
						wPenaltyRate = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 ELSE 1 END),
						wStatus = (CASE WHEN @sIOUAdjustAmt = 0 THEN 'C' ELSE 'O' END),
						wRemark = 
							N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
							(CASE WHEN @pCustRealWinLossHKD <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@pCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]'
					FOR XML RAW('TransferModelDtl'), TYPE
					),
					(
					SELECT 
						wMainCompNo = @sCompNo,
						wMainCageCodeIn = @sCageCodeIn,
						wMainCounter = 1,
						wCompNo = @sCompNo,
						wCageCodeIn = @sCageCodeIn,
						wCounter = 1,
						wUpdBy = '1000000000',
						wIDNo = '',
						wFuncCd = 'MARKERDTLV2_Y',
						wAgentCodeIn = '',
						wSearchOverSea = 'N',
						wCheckGuid = 'Y',
						wCanVoid = 'Y',
						wRateBase = 'D',
						wType = '',
						pSendSMS = 'True',
						wWithStore = 'N',
						wWinFirst = 'N',
						wSelfTransfer = 'N',
						wDiffCurrRtnMRate = 'N',
						wHardCodeFlow1 = 'N'

					FOR XML RAW('TransferModel'), TYPE
					)
				FOR XML PATH('DataSet')
				)
				SELECT @sXMLStr
			EXEC [spa].[SetTransferCentre] @sXMLStr, 'Y','', 'N', @sGuid, @pErrCode, @pErrMsg

			SELECT @sGuid, @pErrCode, @pErrMsg*/
		END

		--- 凍結存單, Hold面數
		DECLARE @sCapitalRID BIGINT
		SELECT @sCapitalRID = RowID FROM eCapitalTran WHERE wOperateRefNo =  @pOpearateRefNo And wTranType like '%S%'
		IF (@sCapitalRID IS NOT NULL Or @sCapitalRID != 0) BEGIN
			UPDATE
				eCapitalTran
			SET
				wAmount = @sHoldAjustAmt,
				--wGrpTotAmt
				wRemark = (CASE WHEN isnull(wRemark,'') != '' THEN wRemark + CHAR(13) ELSE isnull(wRemark,'') END) + 
							N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
							(CASE WHEN @pCustRealWinLossHKD < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@pCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]',
				wStatus = (CASE WHEN @sHoldAjustAmt = 0 THEN 'C' ELSE 'O' END)
			WHERE
				RowID = @sCapitalRID AND wStatus = 'O'
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
			DROP TABLE #tmpCurrRate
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
	  	EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
