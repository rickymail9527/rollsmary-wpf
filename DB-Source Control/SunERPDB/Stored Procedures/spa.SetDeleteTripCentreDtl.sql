SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDeleteTripCentreDtl]
/*
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	delete dtl SP

	Remarks: 
	********

	checking  (done)
	call Log sp (後補)
	call Recall sp (後補)


	Example Execution:
	******************
	DECLARE @pErrCode INT,
	@pErrMsg NVARCHAR(200);
	EXEC spa.SetDeleteTripCentreDtl @pBaseJson = N'{"TestMode":0,"NonceToken":""}',                -- nvarchar(max)
						            @pTripCentreDtlRID = 1,          -- bigint
						            @pRecSource = 'ROLLSMARY',                -- varchar(20)
						            @pUpdBy = 1000000000,                     -- bigint
						            @pUpdDT = '2021-10-06 01:17:41', -- datetime2(7)
						            @pMainCompNo = 95,                -- int
						            @pIsReturnRID = 'Y',              -- char(1)
						            @pErrCode = @pErrCode OUTPUT,   -- int
						            @pErrMsg = @pErrMsg OUTPUT      -- nvarchar(200)
						  SELECT @pErrCode, @pErrMsg

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pTripCentreDtlRID	BIGINT,
	@pRecSource			VARCHAR(20),
	@pUpdBy				BIGINT,
	@pUpdDT				DATETIME2(7), -- added on 31/01/2020
    @pMainCompNo		INT,
	@pIsReturnRID		CHAR(1) = 'Y',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN

	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount	INT = 0,
	@sJson				NVARCHAR(MAX),
	@sUpdBy				BIGINT = @pUpdBy,
	@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@sNonceToken		VARCHAR(64)



	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	
	CREATE TABLE #sReturnRID (
		RowID BIGINT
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

	

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY


		-- checking

		IF (SELECT COUNT(1) FROM dbo.TripCentreDtl AS tcd WHERE tcd.RowID = @pTripCentreDtlRID AND tcd.RecStatus = 'T') > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'紀錄已被刪除';
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (
		SELECT COUNT(1) 
		FROM dbo.TripCentreDtl AS tcd
		INNER JOIN dbo.TripCentre AS tc
			ON tcd.TripCentreRID = tc.RowID
		WHERE
		tcd.RowID = @pTripCentreDtlRID
		AND
        tc.RecStatus <> 'EDITING'
		) > 0
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'旅程狀態非"修改中"時, 博彩記錄/訂務記錄/貨品記錄不能被刪除';
			RAISERROR(@pErrMsg, 11, 1);

		END

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
		SET @sJson = ''
			SELECT @sJson = 
			(SELECT	
				tcd.RowID,
                tcd.CrtTimestamp,
                tcd.TripCentreRID,
                tcd.RefTable,
                tcd.RefRID,
                tcd.RefNo,
                tcd.RecType,
                'T' AS RecStatus,
                @pUpdBy AS UpdBy,
                @pUpdDT AS UpdDT,
				'U' AS RecordState
				FROM dbo.TripCentreDtl AS tcd
				WHERE 
				tcd.RowID = @pTripCentreDtlRID
			FOR JSON PATH, INCLUDE_NULL_VALUES)


			INSERT INTO #sReturnRID
			(
			    RowID
			)
			EXEC spa.SetTripCentreDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                          @pJson = @sJson,                 -- nvarchar(max)
			                          @pMainCompNo = @pMainCompNo,             -- int
			                          @pIsReturnRID = 'Y',           -- char(1)
			                          @pErrCode = @pErrCode OUTPUT, -- int
			                          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
		-- call Log sp (後補)

		-- call recall sp (後補)
	
		
		IF (@pIsReturnRID = 'Y') BEGIN	
			SELECT 
			RowID 
			FROM #sReturnRID AS sri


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
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



	IF OBJECT_ID('tempdb..#sReturnRID') IS NOT NULL
		DROP TABLE #sReturnRID
	
	
END
GO
