SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDeleteCreditAgentGroup]
/*
	Description:
	************
	版面 : 信貸V4  例會 - 戶口分類 - 全部刪除


	FLOW:
	先TERMINATE dbo.CreditAgentGroupAgent 的record, 再TERMINATE dbo.CreditAgentGroup 的record

	Example Execution:
	************
DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.[SetDeleteCreditAgentGroup] @pBaseJson = N'{"TestMode":0,"NonceToken":""}', -- nvarchar(max)
                                      @pCreditAgentGroupRID = 99000000010002,       -- bigint
                                      @pMainCompNo = 0,                -- int
                                      @pIsReturnRID = 'Y',              -- char(1)
                                      @pUpdBy = 0,                     -- bigint
                                      @pUpdDT = '2021-11-08 02:36:21', -- datetime2(7)
                                      @pErrCode = @pErrCode OUTPUT,    -- int
                                      @pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pCreditAgentGroupRID	BIGINT,
	@pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pUpdBy			BIGINT,
	@pUpdDT			DATETIME2(7),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount			INT = 0,
	@sTestMode					INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken				VARCHAR(64) ,
	@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
	@sJson						NVARCHAR(MAX)
	

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetCreditAgentGroup TABLE(
		RowID				BIGINT,
		CrtTimestamp		DATETIME2(7),
		RecStatus			char(1),	
		GroupName			nvarchar(100),	
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);


	DECLARE @vDataSet_SetCreditAgentGroupAgent TABLE(
		RowID				BIGINT,
		GroupRID			BIGINT,
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		RecStatus			char(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);

	CREATE TABLE #sRtnRowID (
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



	INSERT INTO @vDataSet_SetCreditAgentGroup
	(
	    RowID,
	    CrtTimestamp,
	    RecStatus,
	    GroupName,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
	cag.RowID,
	cag.CrtTimestamp,
	cag.RecStatus,
	cag.GroupName,
	cag.UpdBy,
	cag.UpdDT,
	'D' AS RecordState
	FROM dbo.CreditAgentGroup cag
	WHERE 
	cag.RowID = @pCreditAgentGroupRID
	AND cag.RecStatus = 'A'


	INSERT INTO @vDataSet_SetCreditAgentGroupAgent
	(
	    RowID,
	    GroupRID,
	    CrtTimestamp,
	    AgentCodeIn,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
	caga.RowID,
	caga.GroupRID,
	caga.CrtTimestamp,
	caga.AgentCodeIn,
	caga.RecStatus,
	caga.UpdBy,
	caga.UpdDT,
	'D' AS RecordState
	FROM dbo.CreditAgentGroupAgent caga 
	INNER JOIN dbo.CreditAgentGroup AS cag
	ON cag.RowID = caga.GroupRID AND caga.RecStatus = 'A'
	WHERE 
	cag.RowID = @pCreditAgentGroupRID
	AND cag.RecStatus = 'A'



	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		
		IF (SELECT COUNT(1) FROM @vDataSet_SetCreditAgentGroup AS vdsscag) = 0 BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'找不到輸入的分類/分類已被刪除, 請重新輸入';
			RAISERROR(@pErrMsg, 11, 1);
		END

		-- call SetCreditAgentGroupAgent first, then call SetCreditAgentGroup
		IF ( SELECT COUNT(1) FROM @vDataSet_SetCreditAgentGroupAgent AS vdsscaga ) > 0 BEGIN
			SET @sJson = ''
			SELECT @sJson = 
			(
				SELECT
                vdsscaga.RowID,
                vdsscaga.GroupRID,
                vdsscaga.CrtTimestamp,
                vdsscaga.AgentCodeIn,
                vdsscaga.RecStatus,
                @pUpdBy AS UpdBy,
                @sNow AS UpdDT,
                vdsscaga.RecordState
				FROM @vDataSet_SetCreditAgentGroupAgent AS vdsscaga
				FOR JSON PATH, INCLUDE_NULL_VALUES
			)


			EXEC spa.SetCreditAgentGroupAgent	@pBaseJson = @pBaseJson,             -- nvarchar(max)
												@pJson = @sJson,                 -- nvarchar(max)
												@pMainCompNo = @pMainCompNo,             -- int
												@pIsReturnRID = 'N',           -- char(1)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			IF @pErrCode > 0
				BEGIN					
					RAISERROR(@pErrMsg, 16, 1);				
				END;

		END


		
		SET @sJson = ''
		SET @sJson = 
		(
			SELECT
            vdsscag.RowID,
            vdsscag.CrtTimestamp,
            vdsscag.RecStatus,
            vdsscag.GroupName,
            @pUpdBy AS UpdBy,
            @sNow AS UpdDT,
            vdsscag.RecordState
			FROM @vDataSet_SetCreditAgentGroup AS vdsscag
			FOR JSON PATH, INCLUDE_NULL_VALUES
		)

		INSERT INTO #sRtnRowID
		(
		    RowID
		)
		EXEC spa.SetCreditAgentGroup	@pBaseJson = @pBaseJson,             -- nvarchar(max)
										@pJson = @sJson,                 -- nvarchar(max)
										@pMainCompNo = @pMainCompNo,             -- int
										@pIsReturnRID = 'Y',           -- char(1)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0
		BEGIN					
			RAISERROR(@pErrMsg, 16, 1);				
		END;	

		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT srri.RowID
			FROM #sRtnRowID AS srri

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
		PRINT @pErrMsg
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
