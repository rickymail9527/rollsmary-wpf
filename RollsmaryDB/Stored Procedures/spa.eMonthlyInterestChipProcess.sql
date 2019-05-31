SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--Create By Thomas 2015-11-02
CREATE PROCEDURE [spa].[eMonthlyInterestChipProcess] @pRtnCode INT = 0 OUTPUT,
	@pErrMessage NVARCHAR(MAX) = '' OUTPUT,
	@pSessionInfo NVARCHAR(255) = '',
	@pIsReturnUpdatedData VARCHAR(1) = 'Y',
	@pMainCompNo INT,
	@pCompNo INT,
	@pCageCodeIn varchar(14),
	@pUserLineGrp nvarchar(10),
	@pRemark NVARCHAR(150),
	@pXMLChipTran XML,
	@pXMLPenaltyTran XML = '',
	@pXMLMonthlyInterest XML = ''
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	--/*  
  -- VS EDMX  
    --SELECT
	   -- RowID		= CAST(0 AS	BIGINT),
    --	wTable		= CAST('' AS VARCHAR(50)),
    --    wInputRowID	= CAST(0 AS	BIGINT),
    --    wCageTotal	= CAST(0 AS	NUMERIC(18, 4)),
    --    wGrpTotal	= CAST(0 AS	NUMERIC(18, 4)),
    --    wGrpAllTotal= CAST(0 AS	NUMERIC(18, 4))
    
--*/

	DECLARE @sDocHandleMonthlyInterest INT,
		@sBeginTranCount INT

	BEGIN TRY
		-- Keep the Last Trancount
		SET @sBeginTranCount = @@trancount

		EXEC sp_xml_preparedocument @sDocHandleMonthlyInterest OUTPUT,
			@pXMLMonthlyInterest

		SELECT *
		INTO #sMonthlyInterest
		FROM OPENXML(@sDocHandleMonthlyInterest, 'DataSet/Record', 1) WITH (
				RowID BIGINT,
				wCompNo INT,
				wCageCodeIn varchar(14),
				wShift NVARCHAR(1),
				wAgentCodeIn varchar(14),
				wCurrCode varchar(3),
				wFxRate NUMERIC(12,6),
				wCapitalTranRid BIGINT,
				wCustomerRid BIGINT,
				wRefNo varchar(15),
				wDepositDateTime DATETIME2,
				wYearMth CHAR(6),
				wTtlCapitalAmount NUMERIC(18,4),
				wTtlRolling NUMERIC(18,4),
				wIsPartialPoint char(1),
				wOrgPoint NUMERIC(18,4),
				wPoint NUMERIC(18,4),
				wOrgInterestAmount NUMERIC(18,4),
				wConfrimPoint NUMERIC(18,4),
				wInterestDate DATETIME2,
				wCapitalAmount NUMERIC(18, 4),
				wRate NUMERIC(18, 4),
				wInterestAmount NUMERIC(18, 4),
				wTtlPenalty NUMERIC(18, 4),
				wOrgChargePenalty NUMERIC(18, 4),
				wChargePenalty NUMERIC(18, 4),
				wRealPenalty NUMERIC(18, 4),
				wRealInterestAmount NUMERIC(18, 4),
				wConfrimInterestAmount NUMERIC(18, 4),
				wConfrimPenalty NUMERIC(18, 4),
				wPeriodCodeIn varchar(14),
				wCurDateTime DATETIME2,
				wPenaltyID BIGINT,
				wRemark NVARCHAR(1000),
				wStatus NVARCHAR(1),
				wCrtBy BIGINT,
				wUpdBy BIGINT,
				wUpdDt DATETIME2,
				wGuid VARCHAR(30)
				)
				
		DECLARE @sRtnStatus NVARCHAR(MAX)
		DECLARE @sTmpP2XML XML 
		set @sTmpP2XML=convert(xml,N'<DataSet></DataSet>')

		CREATE TABLE #rtn (
			RowID BIGINT,
			wTable VARCHAR(50),
			wInputRowID BIGINT,
			wCageTotal NUMERIC(18, 4),
			wGrpTotal NUMERIC(18, 4),
			wGrpAllTotal NUMERIC(18, 4)
			)
			
		INSERT INTO #rtn
		EXEC dbo.spaChipMovementCentre @pRtnCode = @pRtnCode OUTPUT,
			@pErrMessage = @pErrMessage OUTPUT,
			@pSessionInfo = @pSessionInfo,
			@pIsReturnUpdatedData = 'Y',
			@pMainCompNo = @pMainCompNo,
			@pCompNo = @pCompNo,
			@pCageCodeIn = @pCageCodeIn,
			@pUserLineGrp = @pUserLineGrp,
			@pXMLChipTran = @pXMLChipTran,
			@pXMLCapitalTran = @sTmpP2XML,
			@pXMLIOUTran = @sTmpP2XML,
			@pXMLSpecialIOUTran = @sTmpP2XML,
			@pXMLPenaltyTran = @pXMLPenaltyTran,
			@pXMLMonthlyInterest = @pXMLMonthlyInterest

		IF (
				@pRtnCode <> 0
				OR @pErrMessage <> ''
				)
		BEGIN
			SET @sRtnStatus = N'月息內部轉帳發生問題:' + @pErrMessage

			RAISERROR (
					@sRtnStatus,
					11,
					1
					)
				-- goto ErrorHandle
		END

		DECLARE @sRowID  BIGINT
		SELECT TOP 1  @sRowID = RowID FROM #sMonthlyInterest smi

		IF (
				SELECT COUNT(*)
				FROM #sMonthlyInterest smi
				WHERE ISNULL(wConfrimPoint, 0) != 0
					AND (
						wStatus = 'S'
						OR wStatus = 'T'
						)
				) > 0
		BEGIN
			DECLARE @sRID BIGINT
			DECLARE @sCageCodeIn BIGINT = (
					SELECT TOP 1 wCageCodeIn
					FROM mCage
					WHERE wCompNo = 10
					)
			DECLARE @sUpdtBy BIGINT
			DECLARE @sPeriodProcessCodeIn VARCHAR(14) = '10_' + dbo.fnGetNowPeriodYearMonth(10) + '_001'
			DECLARE @sPeriodCodeIn varchar(14) 
			DECLARE @sDate DATETIME2
			DECLARE @sShift VARCHAR(1)
			DECLARE @sAgentCodeIn varchar(14)
			DECLARE @sCurrCode varchar(3)
			DECLARE @sFxRate NUMERIC(12,6)
			DECLARE @sAmount NUMERIC
			DECLARE @sExpireYearMth varchar(6) = dbo.fnAddYearMth(dbo.fnGetNowPeriodYearMonth(10), 5)
			
			SET @pRemark = REPLACE(@pRemark,'<wPenalty>','')

			SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn,
				@sCurrCode = wCurrCode,
				@sFxRate = wFxRate,
				@sAmount = wConfrimPoint,
				@sUpdtBy = wUpdBy,
				@sPeriodCodeIn = '10_' + wYearMth + '_001'
			FROM #sMonthlyInterest smi

			SELECT TOP 1 @sDate = msp.wDate,
				@sShift = wShift
			FROM dbo.eCompShift msp
			WHERE wCompNo = 10
				AND DATEADD(HOUR, 8, GETUTCDATE()) BETWEEN msp.wStartDateTime AND CASE WHEN msp.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE msp.wEndDateTime END

			IF (
					SELECT COUNT(*)
					FROM #sMonthlyInterest smi
					WHERE wStatus = 'S'
					) > 0
			BEGIN
				EXEC spaGetRowID 10,
					'eBFTran',
					1,
					@sRID OUTPUT;

				INSERT INTO dbo.eBFTran (
					RowID,
					wCompNo,
					wCageCodeIn,
					wPeriodCodeIn,
					wDate,
					wShift,
					wCurDateTime,
					wTranNo,
					wAgentCodeIn,
					wFrAgentCodeIn,
					wCurrCode,
					wInAmt,
					wOutAmt,
					wExpirePeriod,
					wActionType,
					wItemGrp,
					wRemark,
					wTotSetAmt,
					wLastSettleDate,
					wStatus,
					wUpdBy,
					wUpdDt,
					wSettleTranNo,
					wPeriodCodeIn_Process,
					wBFRID,
					wSettleInstantTranNo,
					wFxRate,
					wInAmtHKD,
					wOutAmtHKD,
					wTotSetAmtHKD,
					wExpGroup,
					wPointType,
					wMonthlyInterestRID
					)
				VALUES (
					@sRID, -- RowID - bigint
					10, -- wCompNo - int
					@sCageCodeIn, -- wCageCodeIn - nvarchar
					@sPeriodProcessCodeIn, -- wPeriodCodeIn - nvarchar
					@sDate, -- wDate - datetime
					@sShift, -- wShift - nvarchar
					DATEADD(HOUR, 8, GETUTCDATE()), -- wCurDateTime - datetime
					@sRID, -- wTranNo - nvarchar
					@sAgentCodeIn, -- wAgentCodeIn - nvarchar
					'', -- wFrAgentCodeIn - nvarchar
					@sCurrCode, -- wCurrCode - nvarchar
					@sAmount /@sFxRate, -- wInAmt - numeric
					0, -- wOutAmt - numeric
					@sExpireYearMth, -- wExpirePeriod - nvarchar
					'', -- wActionType - nvarchar
					'DRINK', -- wItemGrp - nvarchar
					@pRemark, -- wRemark - nvarchar
					0, -- wTotSetAmt - numeric
					NULL, -- wLastSettleDate - datetime
					'O', -- wStatus - nvarchar
					@sUpdtBy, -- wUpdBy - bigint
					DATEADD(HOUR, 8, GETUTCDATE()), -- wUpdDt - datetime
					'', -- wSettleTranNo - nvarchar
					@sPeriodCodeIn, -- wPeriodCodeIn_Process - nvarchar
					NULL, -- wBFRID - bigint
					'', -- wSettleInstantTranNo - nvarchar
					@sFxRate, -- wFxRate - numeric
					ISNULL(@sAmount, 0) * ISNULL(@sFxRate, 1), -- wInAmtHKD - numeric
					0, -- wOutAmtHKD - numeric
					0, -- wTotSetAmtHKD - numeric
					NULL, -- wExpGroup - nvarchar,
					'MTHINT_POINT', -- wPointType - varchar
					@sRowID -- wMonthlyInterestRID - bigint
					)

					UPDATE eMonthlyInterest
					SET
					    eMonthlyInterest.wPointID = @sRID -- bigint
					WHERE RowID = @sRowID
			END

			IF (
					SELECT COUNT(*)
					FROM #sMonthlyInterest smi
					WHERE wStatus = 'T'
					) > 0
			BEGIN
			DECLARE @sBointID BIGINT
			SELECT TOP 1 @sBointID = emi.wPointID FROM eMonthlyInterest emi WHERE emi.RowID = @sRowID
			DELETE FROM eBFTran
			WHERE RowID = @sBointID
			   
				--EXEC spaGetRowID 10,
				--	'eBFTran',
				--	1,
				--	@sRID OUTPUT;

				--INSERT INTO dbo.eBFTran (
				--	RowID,
				--	wCompNo,
				--	wCageCodeIn,
				--	wPeriodCodeIn,
				--	wDate,
				--	wShift,
				--	wCurDateTime,
				--	wTranNo,
				--	wAgentCodeIn,
				--	wFrAgentCodeIn,
				--	wCurrCode,
				--	wInAmt,
				--	wOutAmt,
				--	wExpirePeriod,
				--	wActionType,
				--	wItemGrp,
				--	wRemark,
				--	wTotSetAmt,
				--	wLastSettleDate,
				--	wStatus,
				--	wUpdBy,
				--	wUpdDt,
				--	wSettleTranNo,
				--	wPeriodCodeIn_Process,
				--	wBFRID,
				--	wSettleInstantTranNo,
				--	wFxRate,
				--	wInAmtHKD,
				--	wOutAmtHKD,
				--	wTotSetAmtHKD,
				--	wExpGroup
				--	)
				--VALUES (
				--	@sRID, -- RowID - bigint
				--	10, -- wCompNo - int
				--	@sCageCodeIn, -- wCageCodeIn - nvarchar
				--	@sPeriodCodeIn, -- wPeriodCodeIn - nvarchar
				--	@sDate, -- wDate - datetime
				--	@sShift, -- wShift - nvarchar
				--	DATEADD(HOUR, 8, GETUTCDATE()), -- wCurDateTime - datetime
				--	@sRID, -- wTranNo - nvarchar
				--	@sAgentCodeIn, -- wAgentCodeIn - nvarchar
				--	'', -- wFrAgentCodeIn - nvarchar
				--	@sCurrCode, -- wCurrCode - nvarchar
				--	0, -- wInAmt - numeric
				--	@sAmount, -- wOutAmt - numeric
				--	'', -- wExpirePeriod - nvarchar
				--	'ADJ', -- wActionType - nvarchar
				--	'DRINK', -- wItemGrp - nvarchar
				--	@pRemark, -- wRemark - nvarchar
				--	0, -- wTotSetAmt - numeric
				--	NULL, -- wLastSettleDate - datetime
				--	'O', -- wStatus - nvarchar
				--	@sUpdtBy, -- wUpdBy - bigint
				--	DATEADD(HOUR, 8, GETUTCDATE()), -- wUpdDt - datetime
				--	'', -- wSettleTranNo - nvarchar
				--	@sPeriodCodeIn, -- wPeriodCodeIn_Process - nvarchar
				--	NULL, -- wBFRID - bigint
				--	'', -- wSettleInstantTranNo - nvarchar
				--	@sFxRate, -- wFxRate - numeric
				--	0, -- wInAmtHKD - numeric
				--	ISNULL(@sAmount, 0) * ISNULL(@sFxRate, 1), -- wOutAmtHKD - numeric
				--	0, -- wTotSetAmtHKD - numeric
				--	NULL -- wExpGroup - nvarchar
				--	)
			END
		END

		SET @pRtnCode = 0

		SELECT *
		FROM #rtn

		RETURN 0
	END TRY

	BEGIN CATCH
		IF @@trancount <> 0
			ROLLBACK TRAN

		DECLARE @vLogInfo NVARCHAR(max)

		SET @vLogInfo = '<SessionInfo: >' + (
				SELECT *
				FROM #sMonthlyInterest
				FOR XML AUTO
				)

		--	set @pRtnCode = -1
		EXEC spa.WriteErrorLog 10,
			10,
			N'月息內部轉帳發生問題',
			@vLogInfo,
			@pRtnCode OUTPUT

		EXEC sp_xml_removedocument @sDocHandleMonthlyInterest

		SET @pRtnCode = - 1

		--Select　RowID, wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType,wRecordState　From #tmpIOUPenaltyDtl
		DROP TABLE #sMonthlyInterest

		RETURN - 1
	END CATCH
END


GO
