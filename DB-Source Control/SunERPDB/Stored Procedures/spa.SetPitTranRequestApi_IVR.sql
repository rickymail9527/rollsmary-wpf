SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRequestApi_IVR]
	/*
		exec [spa].[SetPitTranRequestApi_IVR] @pBaseJson = '{"TestMode":0,"NonceToken":""}',
										  @pJson	 = '{"UUID":"20200213115041527_8000_PIT","RequestID":99000000011769, "AuthAgentCodeIn":"1000031235", "IVRPwd":"EKJwEST4CvUwVKLBD35YjQ=="}',
										  @pIsReturnRID	'Y',
										  @pErrCode		OUTPUT,
										  @pErrMsg		OUTPUT
	*/
	@pBaseJson		NVARCHAR(MAX) = '',
	@pJson			NVARCHAR(MAX) = '',
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	DECLARE 
		@sBeginTranCount		INT = 0,
		@sRequestJSONdata		NVARCHAR(MAX) = '',
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@sNonceToken			VARCHAR(64);
    
	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	CREATE TABLE #sPitRequestList (
		UUID			VARCHAR(30),
		RequestID		BIGINT,
		AuthAgentCodeIn	VARCHAR(14),
		IVRPwd			VARCHAR(64)
	)

	-- insert baseJson and Json into temp tables 
	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO #sPitRequestList
	(
	    UUID,
	    RequestID,
	    AuthAgentCodeIn,
	    IVRPwd
	)
	SELECT 
		UUID,
        Requestid,
		AuthAgentCodeIn,
		IVRPwd
	FROM
	OPENJSON(@pJson)
	WITH 
	( 
		UUID VARCHAR(30) '$.UUID',
		RequestID BIGINT '$.RequestID',
		AuthAgentCodeIn VARCHAR(14) '$.AuthAgentCodeIn',
		IVRPwd	VARCHAR(64) '$.IVRPwd'	
	)

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
	    END

		IF (
			SELECT 
				COUNT(ptra.RowID)
			FROM dbo.PitTranRequest_Api ptra
			INNER JOIN #sPitRequestList sprl
				ON sprl.UUID = ptra.UUID
			INNER JOIN RollsMary.dbo.mAgent ma
				ON ma.wAgentCodeIn = sprl.AuthAgentCodeIn
			WHERE
				ma.wStatus = 'A'
				AND (
					(ma.wType = 'AGENT' AND ma.wAgentCodeIn <> ptra.AgentCodeIn)
					OR (ma.wType = 'AUTH' AND ma.wUpLvlAgentCodeIn <> ptra.AgentCodeIn)
				)
			) > 0
		BEGIN
			SET @pErrMsg = N'操作戶口與授權人不符';
			RAISERROR (@pErrMsg, 16, 1);
		END

		SELECT @sRequestJSONdata = 
			(
			SELECT 
				ptra.RowID,
				ptra.CompNo,
				ptra.CageCodeIn,
				ptra.TicketNumber,
				ptra.CrtTimestamp,
				ptra.AgentCodeIn,
				ptra.CustType,
				ptra.CustReferRID,
				ptra.CustName,
				ptra.CustTel,
				ptra.TranType,
				ptra.RecStatus,
				ptra.ResponseRemark,
				ptra.UUID,
				sprl.IVRPwd,
				ptra.SeqNo,
				sprl.AuthAgentCodeIn,
				ptra.ImportRID,
				'MARY' AS IVRType,
				ptra.AppointmentDT,
				sprl.RequestID,
				ptra.TableTranRID,
				ptra.AppointmentCode,
				ptra.Title,
				ptra.AppointmentContent,
				ptra.ShowType,
				ptra.CurrCode,
				ptra.Amt,
				ptra.CancelReason,
				ptra.LoginAppAgentCodeIn,
				ptra.UpdBy,
				dbo.fnUTC8Now() AS UpdDT,
				'U' AS RecordState
			FROM dbo.PitTranRequest_Api ptra
			INNER JOIN #sPitRequestList sprl
				ON sprl.UUID = ptra.UUID
			FOR JSON PATH
			);

		EXEC spa.SetPitTranRequest_Api @pBaseJson = @pBaseJson,              -- nvarchar(max)
									   @pJson = @sRequestJSONdata,           -- nvarchar(max)
									   @pMainCompNo = 10,              -- int
									   @pIsReturnRID = 'Y',            -- char(1)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
		IF @pErrCode > 0 
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @sTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END		
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		--PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sPitRequestList') IS NOT NULL 
		DROP TABLE #sPitRequestList
END

GO
