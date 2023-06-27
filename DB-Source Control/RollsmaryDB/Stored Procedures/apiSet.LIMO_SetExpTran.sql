SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[LIMO_SetExpTran] (
	/*
			exec  [apiSet].[LIMO_SetExpTran]
		*/
	@pRowID BIGINT, -- ACS RowID
	@pLIMORefSysId VARCHAR(40), -- LIMO Record ID
	@pCompNo INT,
	@pAgentCodeIn VARCHAR(14),
	@pCustName NVARCHAR(30),
	@pExpenseDateTime DATETIME2(7),
	@pInvoiceDatetime DATETIME2(7),
	@pCurrency VARCHAR(10),
	@pExpDesc NVARCHAR(200),
	@pAmount NUMERIC(18, 4),
	@pAmountActual_LIMO NUMERIC(18, 4), -- LIMO Actual expense Amount
	@pVoucherNo NVARCHAR(400),
	@pCardNo VARCHAR(100),
	@pExtUpdBy NVARCHAR(50),
	@pRemark NVARCHAR(500),
	@pAuthorizerName NVARCHAR(200) = '',
	@pProgramCentreRID BIGINT = 0,
	@pAcsId_In BIGINT OUTPUT, -- return ACS Rowid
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
			SELECT pRowID = CAST(@pRowID AS BIGINT),
				pLIMORefSysId = @pLIMORefSysId,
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
				pAmountActual_LIMO = @pAmountActual_LIMO,
				pVoucherNo = @pVoucherNo,
				pCardNo = @pCardNo,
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

		IF (@pLIMORefSysId = '')
		BEGIN
			SET @pErrCode_In = 6;
			SET @pErrMsg_In = 'RefSysId does not exists';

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

		--唔會修改
		SET @sActionType = 'I';

		--IF (@pLIMORefSysId != '')
		--BEGIN --- LIMO Record Id existed
		--	IF EXISTS (
		--			SELECT RowID
		--			FROM eExpTran
		--			WHERE wReferId = @pLIMORefSysId
		--				AND wExpGroup = 'LIMO'
		--			)
		--	BEGIN
		--		--SET @pRowID = (Select RowID	FROM eExpTran WHERE wReferId = @pLIMORefSysId); 
		--		SELECT @pRowID = RowID,
		--			@sTranNo = wTranNo
		--		FROM eExpTran
		--		WHERE wReferId = @pLIMORefSysId
		--			AND wExpGroup = 'LIMO';

		--		SET @sActionType = 'U';
		--	END;
		--	ELSE
		--	BEGIN
		--		SET @sActionType = 'I';
		--	END;
		--END;
		--ELSE
		--BEGIN -- 理論上是不會有非LIMO transaction 出現
		--	IF EXISTS (
		--			SELECT RowID
		--			FROM eExpTran
		--			WHERE RowID = @pRowID
		--			)
		--	BEGIN
		--		SET @sActionType = 'U';
		--	END;
		--	ELSE
		--	BEGIN
		--		SET @sActionType = 'I';
		--	END;
		--END;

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

		SELECT TOP 1 @sPeriodCodeIn = wPeriodCodeIn,
			@sYearMth = wYear + wMonth
		FROM mSettlePeriod
		WHERE wCompNo = @pCompNo
			AND @sDate BETWEEN wStartDate AND wEndDate;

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
		-- check the month end process or not
		DECLARE @sIsEnable_ImportLIMOExp_AfterMthEnd CHAR(1) = 'N';

		SET @sIsEnable_ImportLIMOExp_AfterMthEnd = isnull((
					SELECT wValue
					FROM mSysTable
					WHERE wItemCode = 'IS_ENABLE_IMPORTLIMOEXP_AFTERMTHEND'
					), 'N');

		IF (
				SELECT COUNT(*)
				FROM eSettleTran
				WHERE wSettleLineGrp = ''
					AND wYearMth = isnull(@sYearMth, '')
				) > 0
		BEGIN
			IF (@sIsEnable_ImportLIMOExp_AfterMthEnd = 'N')
			BEGIN
				IF (@sActionType = 'U')
				BEGIN
					IF (
							SELECT COUNT(*)
							FROM eExpTran
							WHERE RowID = @pRowID
								AND (
									wCompNo != @pCompNo
									OR wAgentCodeIn != @pAgentCodeIn
									OR wPeriodCodeIn != @sPeriodCodeIn
									OR wAmount != @pAmount
									)
							) > 0
					BEGIN
						SET @pErrCode_In = 5;
						SET @pErrMsg_In = 
							'Month End already existed (cannot change any related grpFooter)';

						RAISERROR (
						@pErrMsg_In,
						16,
						1
						);
						END;
				END;
				ELSE
				BEGIN
					SET @pErrCode_In = 4;
					SET @pErrMsg_In = 'Month End already existed (cannot add expense)';

					RAISERROR (
					@pErrMsg_In,
					16,
					1
					);
				END;
			END;
		END;

		---------------------------------------------------------------------------
		--- Get Expense Type
		--- 7 機票, 8 私人飛機, 9 機場VIP通道, 10 遊艇, 12 演唱會, 13 水舞間, 14 高爾夫球場, 15 銀河電影院戲票, 18 短期活動門票, 22 流動登機服務, 23 房間消費
		SET @sExpTypeCode = 'CAR';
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
				SELECT RowID = CAST(@pRowID AS BIGINT),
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
					wPrice = @pAmountActual_LIMO,
					wRoomExpAmt = NULL,
					wAmount = @pAmount,
					wExpLocation = '',
					wVoucherNo = @pVoucherNo,
					wVoucherDt = @pExpenseDateTime,
					wRemark = @pRemark,
					wPeriodCodeIn = @sPeriodCodeIn,
					wExpType = 'I',
					wExpGroup = 'LIMO',
					wDedcutType = '',
					wPrtPage = 0,
					wPrtRow = 0,
					wTotSetAmt = 0,
					wUpdBy = 1000001713,
					wUpdDt = @sNow,
					wRefRid = 0,
					wReferId = @pLIMORefSysId,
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
					wAmountActual_CRM = @pAmountActual_LIMO,
					wInvoiceDateTime_CRM = @pInvoiceDatetime,
					wCardNo_CRM = @pCardNo,
					wAuthorizer_CRM = @pAuthorizerName,
					wExpCategory = 'TRAVEL',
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
		EXEC [spa].[SetExpTran] @sXML,
			@sActionType,
			@pCompNo,
			'',
			@pErrCode_In OUTPUT,
			@pErrMsg_In OUTPUT;



		IF ISNULL((
					SELECT COUNT(*)
					FROM @sReturn
					), 0) > 0
		BEGIN
			SELECT TOP 1 @pAcsId_In = RowID
			FROM @sReturn;

			UPDATE e
			SET e.wErrCode = @pErrCode_In,
				e.wErrMsg = @pErrMsg_In
			FROM @sReturn e;
		END;
		ELSE
		BEGIN
			RAISERROR (
					@pErrMsg_In,
					16,
					1
					);
		END;


		IF	@pProgramCentreRID > 0 AND EXISTS(SELECT 1 FROM SUNERP.dbo.ProgramCentre pc WHERE pc.RowID = @pProgramCentreRID)        
		BEGIN
		
			DECLARE @vJson      NVARCHAR(MAX),
            @vBaseJson  NVARCHAR(1024);

			IF	EXISTS(SELECT 1 FROM SUNERP.dbo.ProgramCentreDtl pcd 
			WHERE pcd.ProgramCentreRID = @pProgramCentreRID 
			AND pcd.RefTable = 'eLimoOrder' 
			AND pcd.RecType = 'LIMO' 
			AND pcd.RecStatus = 'A' 
			AND pcd.RefRID = @pLIMORefSysId
			AND pcd.RefNo = (SELECT TOP 1 elo.wOrderID FROM dbo.eLimoOrder elo WHERE elo.RowID = @pLIMORefSysId))
			BEGIN

				SET @vJson = (
					SELECT  RowID            = pcd.RowID,
							CrtTimestamp     = pcd.CrtTimestamp,
							ProgramCentreRID = pcd.ProgramCentreRID,
							UUID             = pcd.UUID,
							RefRID           = pcd.RefRID,
							RefNo            = pcd.RefTable,
							RefTable         = pcd.RefTable,
							RecType          = pcd.RecType,
							TranType         = pcd.TranType,
							CurrCode         = pcd.CurrCode,
							Amount           = @pAmount,
							RecStatus        = 'A',
							UpdBy            = 1000001713,
							UpdDT            = @sNow,
							RecordState      = 'U'
					FROM SUNERP.dbo.ProgramCentreDtl pcd 
					WHERE pcd.ProgramCentreRID = @pProgramCentreRID 
						AND pcd.RefTable = 'eLimoOrder' 
						AND pcd.RecType = 'LIMO' 
						AND pcd.RecStatus = 'A' 
						AND pcd.RefRID = @pLIMORefSysId
						AND pcd.RefNo = (SELECT TOP 1 elo.wOrderID FROM dbo.eLimoOrder elo WHERE elo.RowID = @pLIMORefSysId)
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				);
			END 
			ELSE
			BEGIN
					
				SET @vJson = (
				SELECT  RowID            = 0,
						CrtTimestamp     = @sNow,
						ProgramCentreRID = @pProgramCentreRID,
						UUID             = @pLIMORefSysId,
						RefRID           = (SELECT TOP 1 elo.RowID FROM dbo.eLimoOrder elo WHERE elo.wOrderID = @pLIMORefSysId),
						RefNo            = @pLIMORefSysId,
						RefTable         = 'eLimoOrder' ,
						RecType          = 'LIMO',
						TranType         = '',
						CurrCode         = @sCurrCode,
						Amount           = @pAmount,
						RecStatus        = 'A',
						UpdBy            = 1000001713,
						UpdDT            = @sNow,
						RecordState      = 'I'
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				);
			END

			IF @vJson IS NOT NULL
            BEGIN

				SET @vBaseJson = (SELECT TestMode = 0, NonceToken=NEWID() FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);

                EXEC SUNERP.spa.SetProgramCentreDtl @pBaseJson    = @vBaseJson,
                                                    @pJson        = @vJson,
                                                    @pMainCompNo  = @sMainCompNo,
                                                    @pIsReturnRID = 'N',
                                                    @pErrCode     = @pErrCode_In OUTPUT,
                                                    @pErrMsg      = @pErrMsg_In OUTPUT;

				IF @pErrCode_In > 0
				BEGIN
					RAISERROR (
							@pErrMsg_In,
							16,
							1
							);
				END;
            END

		END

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




GO
