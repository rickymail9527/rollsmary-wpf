SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditStageSnapshot]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetCreditStageSnapshot @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								   @pJson = N'[{"RecDate":"2020-06-17","AgentCodeIn":"2100032512","RecType":"CASHLOAN","StageCode":"BADDEBT"}]',
								   @pActionType = 'I',
								   @pMainCompNo = 10,
								   @pErrCode = @pErrCode OUTPUT,
								   @pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT				= 0,
		@sThisTableName			VARCHAR(50)		= 'CreditStageSnapshot', -- For RowID
		@sRowID					BIGINT			= 0,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditStageSnapshot TABLE(
		RecDate			DATE, 
		AgentCodeIn		VARCHAR(14), 
		RefNo			VARCHAR(15),
		RecType			VARCHAR(15), 
		StageCode		VARCHAR(50)
	);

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
		TestMode	INT			'$.TestMode', 
		NonceToken	VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO @vDataSet_SetCreditStageSnapshot
	(
	    RecDate,
	    AgentCodeIn,
		RefNo,
	    RecType,
	    StageCode
	)
	SELECT 
		RecDate,
        AgentCodeIn,
		RefNo,
        RecType,
        StageCode
	FROM OPENJSON(@pJson) WITH (
		RecDate			DATE		'$.RecDate', 
		AgentCodeIn		VARCHAR(14) '$.AgentCodeIn', 
		RefNo			VARCHAR(15) '$.RefNo', 
		RecType			VARCHAR(15) '$.RecType', 
		StageCode		VARCHAR(50) '$.StageCode'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		IF @pActionType = 'I'
		BEGIN
			INSERT INTO dbo.CreditStageSnapshot
			(
			    RecDate,
			    AgentCodeIn,
				RefNo,
			    RecType,
			    StageCode,
			    CrtTimestamp
			)
			SELECT                 
                vdsscla.RecDate,
                vdsscla.AgentCodeIn,
				vdsscla.RefNo,
                vdsscla.RecType,
                vdsscla.StageCode,
				@sUpdDt AS CrtTimestamp
			FROM @vDataSet_SetCreditStageSnapshot vdsscla

		END
		ELSE IF @pActionType = 'U'
		BEGIN
			SET @pErrCode = 1;
			RAISERROR('Update operation is not allowed', 16, 1);
		END
		ELSE IF @pActionType = 'D'
		BEGIN											
			--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR('Deleted operation is not allowed', 16, 1);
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
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
			-- Write Log
  			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH
END
GO
