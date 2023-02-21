-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SetUsrChipTranEdit]
	-- Add the parameters for the stored procedure here
	@pXML XML,
	@pUsrChipTranRid BIGINT,
	@pMainCompNo INT,
	@pUpdBy BIGINT,
	@pAuthBy BIGINT,
	@pTryRun CHAR(1) = 'Y',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
AS
	BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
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
			 wPrtPage INT,
			 wGuid VARCHAR(30)
			);

		--SELECT
		--	*
		--FROM
		--	@Result;

		DECLARE
			@sThisTableName VARCHAR(50) = 'eUsrChipTran', -- For RowID
			@sBeginTranCount INT = 0,
			@sGuid VARCHAR(30),
			@sXMLStr NVARCHAR(MAX) = '',
			@sNow DATETIME2 = dbo.fnUTC8Now();

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';	          

		BEGIN TRY		   

			----------------------------------------------------------------------------------------------
				
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
	
			IF @pErrCode = 0
				BEGIN   
					SET @sGuid = '';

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
							EXEC [spa].[SetTransferCentre] @pXML, 'Y', '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

					IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END;

					IF @pTryRun = 'N'
						BEGIN

							DECLARE	@sUsrChipXML XML = (
														 SELECT
															RowID = @pUsrChipTranRid,
															--euct.wCompNo,
															--euct.wCageCodeIn,
															--euct.wDate,
															--euct.wCurDateTime,
															--euct.wShift,
															--euct.wOrgDate,
															--euct.wCounter,
															--euct.wTranType,
															--euct.wAgentCodeIn,
															--euct.wDepositor,
															--euct.wRefNo,
															--euct.wCashChip,
															--euct.wType,
															r.wSysRemark,
															r.wRemark,
															--euct.wStatus,
															--euct.wTotSetAmt_Cash,
															--euct.wPeriodCodeIn,
															--euct.wLinkRefNo,
															--euct.wGuid,
															@pUpdBy AS wUpdBy,
															@sNow AS wUpdDt,
															--euct.wGrpTotAmt_Cash,
															--euct.wIsInternal,
															@pAuthBy AS wAuthBy
															--euct.wCurrCode,
															--euct.wFxRate,
															--euct.wLocGrpTotAmt_Cash,
															--euct.wLineGrp
														 FROM
															@Result AS r
															--dbo.eChipTran AS euct
															--INNER JOIN @Result AS r
															--ON r.RowID = euct.RowID
													   FOR
														 XML RAW('Record'),
															 ROOT('DataSet')
													   );
							EXEC spa.SetUsrChipTran @sUsrChipXML, 'U', @sGuid, @pMainCompNo, '', 'Y', @pErrCode OUTPUT, @pErrMsg OUTPUT;
						END;

				END;

			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;

			SELECT
				*
			FROM
				@Result;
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
	END;