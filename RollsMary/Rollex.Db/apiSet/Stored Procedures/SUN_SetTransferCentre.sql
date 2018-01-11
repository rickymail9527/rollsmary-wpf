
CREATE PROCEDURE [apiSet].[SUN_SetTransferCentre] (
	@pLicense_Key VARCHAR(100),
	@pXML XML,
	@pRequestID bigint=0,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(1000) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.TG > SetTransferCentre
	*/
	SET NOCOUNT ON;

	----dbml
	DECLARE @RtnResult AS TABLE(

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
		,wGuid					VARCHAR(30)

	)

	--SELECT *
	--FROM @RtnResult;
	--RETURN;

	DECLARE 
		@sMainCompNo INT = 10,
		@sBeginTranCount INT = 0,
		@sXMLStr XML

	DECLARE
		@sGuid VARCHAR(30) = dbo.fnGetGuid(@sMainCompNo, 'SUN')

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	CREATE TABLE #RtnResult (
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
	)

	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)

	BEGIN TRY
		
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

			--Checking------------------------------------------------------------------------------------------------
			IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SUN_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key) = 0
			BEGIN
				SELECT @pLicense_Key
				SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SUN_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key
				SET @pErrCode = '101';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--------------------------------------------------------------------------------------------------
			--Keep log for run once time.

			SET @sXMLStr = (
				SELECT
				RowID = 0,
				wCurDateTime = dbo.fnUTC8Now(), 
				wApiName = 'SUN/V1/SetTransferCentre', 
				wCheckKey = @pRequestID, 
				wGuid = @sGuid
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiReceiveTran] @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
									
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--------------------------------------------------------------------------------------------------
			INSERT INTO #RtnResult
			EXEC [spa].[SetTransferCentre] @pXML, 'N', '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			declare @sCurDateTime datetime2(7)
			SET @sCurDateTime=dbo.fnUTC8Now()
			
			PRINT @pErrCode
			PRINT @pErrMsg

			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END
			
			---------------------------------------------------------------------------------------------------

			if isnull(@pRequestID,0)>0
			begin
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID =@pRequestID
						,wProcessID='RESPONSE_SUCCESS'
						,wStartDateTime = @sCurDateTime									
						,wQueryStr=''						
					FOR
						XML RAW('Record'),
							ROOT('DataSet')
				);

				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', 99, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN					
					RAISERROR (@pErrMsg, 16, 1);     
				END		
		
				-- Update Header
				SET @sXMLStr = (
					SELECT
						RowID 
						,wType
						,wProcessType
						,wAgentCodeIn
						,wAgentCodeIn_Auth
						,wCurDateTime
						,wReferGuid
						,wGuid=@sGuid
						,wStatus='C'
						,wOneTimePassword						
						,wFailCnt
						,wSysFailCnt
						,wResetOTPCnt
					from 
						dbo.eApiAuthTran h
					where 
						h.RowID =@pRequestID				
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
				);
				
				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', 99, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END
			end
			
			SELECT *,@sGuid AS wGuid FROM #RtnResult
		

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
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
		if @pErrMsg<>@sCatchErrorMessage
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
						
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

		if isnull(@pRequestID,0)>0 
		begin
			Declare @pErrCodeLog int,  @pErrMsgLog NVARCHAR(1000)

			SET @sCurDateTime=dbo.fnUTC8Now()						
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID =@pRequestID
					,wProcessID='RESPONSE_FAIL'
					,wStartDateTime = @sCurDateTime									
					,wQueryStr='ErrCode' + cast( @pErrCode as nvarchar) + ': ' +cast(@pErrMsg as nvarchar)
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', 99, '', @pErrCodeLog OUTPUT, @pErrMsgLog OUTPUT;
			
			IF (@pErrCodeLog != 0)
			BEGIN
				RAISERROR (@pErrMsgLog, 16, 1);     
			END	
		
		-- Update Header
			-- Update Header
			SET @sXMLStr = (
				SELECT
					RowID 
					,wType
					,wProcessType
					,wAgentCodeIn
					,wAgentCodeIn_Auth
					,wCurDateTime
					,wReferGuid
					,wGuid
					,wOneTimePassword
					,wStatus='F'						
					,wFailCnt
					,wSysFailCnt=wSysFailCnt+1
					,wResetOTPCnt
				from 
					dbo.eApiAuthTran h with (nolock)
				where 
					h.RowID =@pRequestID				
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);
		
			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', 99, '', @pErrCodeLog OUTPUT, @pErrMsgLog OUTPUT;
			
			IF (@pErrCodeLog != 0)
			BEGIN
				RAISERROR (@pErrMsgLog, 16, 1);     
			END
		end

		

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	IF object_id('tempdb..#RtnResult') IS NOT NULL
		DROP TABLE #RtnResult

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID
END