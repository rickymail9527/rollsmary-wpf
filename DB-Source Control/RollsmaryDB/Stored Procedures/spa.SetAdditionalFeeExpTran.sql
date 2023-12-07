SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAdditionalFeeExpTran] (

	/* 
		-- 2020-01-28 , OP#42165 [新會籍] 行程積分 - 扣減行程積分生成負消費
		-- 2021-03-04 , OP#43072 行程積分生成負消費按選擇週期
	*/


	/*
		exec  [spa].[SetAdditionalFeeExpTran] 10, '10000000015857', N'陳大明', '2021-01-20 16:26:57',
												'2021-01-20 16:26:57','HKD','',1.00,1000000124,'', N'陳大明',0,''

		exec  [spa].[SetAdditionalFeeExpTran] 10, '10000000015857', N'陳大明', '2021-01-20 16:26:57',
												'2021-01-20','HKD','',1,1,'', N'陳大明','202102',0,''



		Ref: [apiSet].[LIMO_SetExpTran]

	*/

	@pCompNo INT,
	@pAgentCodeIn VARCHAR(14),
	@pCustName NVARCHAR(30),
	@pExpenseDateTime DATETIME2(7),
	@pInvoiceDatetime DATETIME2(7),
	@pCurrency VARCHAR(10),
	@pExpDesc NVARCHAR(200),
	@pAmount NUMERIC(18, 4),
	@pExtUpdBy NVARCHAR(50),
	@pRemark NVARCHAR(500),
	@pAuthorizerName NVARCHAR(200) = '',
	@pYearMth NVARCHAR(6) = '',
	@pErrCode_In INT = 0 OUTPUT,
	@pErrMsg_In NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	--Jacky tmp fix
	SET @pCompNo = CASE WHEN @pCompNo = 37 THEN 36 ELSE @pCompNo END 

	DECLARE @sThisTableName VARCHAR(50) = 'eExpTran', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sLogXML XML,
			@sMainCompNo INT = 10,
			@sNow DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @sReturn TABLE (
		RowID BIGINT,
		wErrCode INT,
		wErrMsg NVARCHAR(200)
	);



	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode_In = 0,
		@pErrMsg_In = '';

	SELECT @sLogXML = (
			SELECT 
				pCompNo = @pCompNo,
				pAgentCodeIn = @pAgentCodeIn,
				pCustName = @pCustName,
				pExpenseDateTime = @pExpenseDateTime,
				pInvoiceDatetime = @pInvoiceDatetime,
				pExpType = '',
				pRoomNo = '',
				pUnit = 1,
				pPrice = @pAmount,
				pExpDesc = @pExpDesc,
				pAmount = @pAmount,
				pExtUpdBy = @pExtUpdBy,
				pRemark = @pRemark,
				pAuthorizerName = @pAuthorizerName
			FOR XML RAW('Record'),
				ROOT('DataSet')
			);

	BEGIN TRY
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		---------------------------------------------------------------------------		
		-- Checking
		IF (
				SELECT COUNT(*)
				FROM mCompany
				WHERE wCompNo = @pCompNo
					AND wStatus = 'A'
				) = 0
		BEGIN
			SET @pErrCode_In = 1;
			SET @pErrMsg_In = 'Company number not exists';

			RAISERROR (
					@pErrMsg_In,
					16,
					1
					);
		END;

		IF (
				SELECT COUNT(*)
				FROM mAgent
				WHERE wAgentCodeIn = @pAgentCodeIn
					AND wType IN ('AGENT', 'STORE', 'STOREC')
					AND wStatus IN ('A','I')
				) = 0
		BEGIN
			SET @pErrCode_In = 2;
			SET @pErrMsg_In = 'Agent number not exists';

			RAISERROR (
					@pErrMsg_In,
					16,
					1
					);
		END;

	

		---------------------------------------------------------------------------	
		DECLARE @sXML XML,
			@sActionType CHAR(1),
			@sTranNo VARCHAR(14) = '',
			@sCurrCode VARCHAR(3) = '';

		SET @sActionType = 'I';

	
		DECLARE @sDefaultMainCompNo INT,
			@sDate DATE,
			@sCageCodeIn VARCHAR(14),
			@sYearMth VARCHAR(6),
			@sCompShift CHAR(1),
			@sPeriodCodeIn VARCHAR(14),
			@sExpTypeCode VARCHAR(30) = '',
			@sExpTargetCode VARCHAR(30) = '',
			@sExpCode VARCHAR(30) = '',
			@sFxRateHKD NUMERIC(12, 6),
			@sFxRateRMB NUMERIC(12, 6);

		SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(@pCompNo, '');
		SET @sCageCodeIn = (
				SELECT wCageCodeIn
				FROM mCage
				WHERE wCompNo = @pCompNo
					AND wCageCode = '001'
				);
		---------------------------------------------------------------------------
		--- if before 8點, wDate is 上一日, otherwise, current date
		SET @sDate = CONVERT(DATE, @pExpenseDateTime);
		SET @sDate = (
				CASE WHEN CONVERT(INT, CONVERT(VARCHAR(2), @pExpenseDateTime, 108)) < 8 THEN DATEADD(day, - 1, 
								@sDate) ELSE @sDate END
				);

		---------------------------------------------------------------------------
		--- Comp Shift (if not exist, create the period)
		IF (
				SELECT COUNT(*)
				FROM eCompShift
				WHERE wCompNo = @pcompNo
					AND wLineGrp = ''
					AND wDate = @sDate
				) = 0
		BEGIN
			EXEC spqGetCompPeriod @sDefaultMainCompNo,
				@pCompNo,
				@sDate,
				'Y',
				'N';

			SELECT @sCompShift = '1';
		END;
		ELSE
		BEGIN
			SET @sCompShift = (
					SELECT TOP 1 wShift
					FROM eCompShift
					WHERE wCompNo = @pcompNo
						AND wLineGrp = ''
						AND wDate = @sDate
					ORDER BY wShift DESC
					);
		END;

		--SELECT TOP 1 @sPeriodCodeIn = wPeriodCodeIn,
		--	@sYearMth = wYear + wMonth
		--FROM mSettlePeriod
		--WHERE wCompNo = @pCompNo
		--	AND @sDate BETWEEN wStartDate AND wEndDate;

		/* 2021-03-04 , OP#43072 行程積分生成負消費按選擇週期 */
		SELECT TOP 1 
			@sPeriodCodeIn = wPeriodCodeIn,
			@sYearMth = wYear + wMonth
		FROM RollsMary.dbo.mSettlePeriod 
		WHERE wCompNo = @pCompNo AND wYear + wMonth = @pYearMth
		/* 2021-03-04 , OP#43072 行程積分生成負消費按選擇週期 END*/


		---
		IF (isnull(@sPeriodCodeIn, '') = '')
		BEGIN
			SET @pErrCode_In = 3;
			SET @pErrMsg_In = 'Settle Period CodeIn not exists';

			RAISERROR (
					@pErrMsg_In,
					16,
					1
					);
		END;

		
		---------------------------------------------------------------------------
		--- Get Expense Type
		--- 7 機票, 8 私人飛機, 9 機場VIP通道, 10 遊艇, 12 演唱會, 13 水舞間, 14 高爾夫球場, 15 銀河電影院戲票, 18 短期活動門票, 22 流動登機服務, 23 房間消費
		SET @sExpTypeCode = '';
		SET @sExpTargetCode = '';
		SET @sExpCode = '';
		---------------------------------------------------------------------------
		--- Get Currency
		SET @sCurrCode = @pCurrency;
		--(
		--    SELECT wCurrCode
		--    FROM mCompany
		--    WHERE wCompNo = @pCompNo
		--);
		SET @sFxRateHKD = NULL;
		SET @sFxRateRMB = NULL;

		---------------------------------------------------------------------------
		SELECT @sXML = (
				SELECT 
					wCompNo = @pCompNo,
					wCageCodeIn = @sCageCodeIn,
					wTranNo = @sTranNo,
					wDate = @sDate,
					wCurDateTime = @sNow, --@pExpenseDateTime,
					wShift = @sCompShift,
					wAgentCodeIn = @pAgentCodeIn,
					wCardCodeIn = '',
					wCustName = @pCustName,
					wShopName = '',
					wExpTypeCode = @sExpTypeCode,
					wExpTargetCode = @sExpTargetCode,
					wExpCode = @sExpCode,
					wExpSubCode1 = '',
					wCurCode = @sCurrCode,
					wRoomNo = '',
					wRoomCfmCode = '',
					wRoomBookDt = NULL,
					wRoomCheckInDt = NULL,
					wRoomDeptDt = NULL,
					wNight = NULL,
					wUnit = '1',
					wPrice = @pAmount,
					wRoomExpAmt = NULL,
					wAmount = @pAmount,
					wExpLocation = '',
					wVoucherNo = '',
					wVoucherDt = @pExpenseDateTime,
					wRemark = @pRemark,
					wPeriodCodeIn = @sPeriodCodeIn,
					wExpType = 'I',
					wExpGroup = '',
					wDedcutType = '',
					wPrtPage = 0,
					wPrtRow = 0,
					wTotSetAmt = 0,
					wUpdBy = 1000001713,
					wUpdDt = @sNow,
					wRefRid = 0,
					wReferId = '',
					wExpSite = '',
					wReferUpdBy = '',
					wEliteCodeIn = '',
					wSettleInstantTranNo = '',
					wIsAdj = 'N',
					wDeductType = '',
					wForeignTranRefNo = '',
					wFxRateHKD = @sFxRateHKD,
					wFxRateRMB = @sFxRateRMB,
					wExpDesc = @pExpDesc,
					wExtUpdBy = @pExtUpdBy,
					wAmountActual_CRM = @pAmount,
					wInvoiceDateTime_CRM = @pInvoiceDatetime,
					wCardNo_CRM = '',
					wAuthorizer_CRM = @pAuthorizerName,
					wExpCategory = '',
					wProductCategory = '',
					wProductDetail = '',
					wBookingRid = -1,
					wBookingActionRid = -1,
					wIsDepositExposed = 'N',
                    wBookingStatus = ''
				FOR XML RAW('Record'),
					ROOT('DataSet')
				);
	
		INSERT INTO @sReturn (RowID)
		EXEC spa.[SetExpTran] 
			@sXML,
			@sActionType,
			@pCompNo,
			'',
			@pErrCode_In OUTPUT,
			@pErrMsg_In OUTPUT;

		

		-- Return
		SELECT *
		FROM @sReturn;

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

		IF ISNULL(@pErrCode_In, 0) = 0
		BEGIN
			SET @pErrCode_In = 999;
		END

		SET @pErrMsg_In = CONCAT (
				@pErrMsg_In,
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
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg_In,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH
END

--SELECT 'SetAdditionalFeeExpTran', @pErrCode_In, @pErrMsg_In


GO
