SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDeleteCreditGroup]
/*
	Description:
	************
	版面 : 信貸V4  例會討論分類 - 全部刪除

	OP# 42690 
	信貸監控系統內的”例會分類”請安排新增一功能鍵為全部刪除(包括分類名稱及分類內的所有戶口)

	FLOW:
	先TERMINATE dbo.CreditGroupAgent 的record, 再TERMINATE dbo.CreditGroup 的record

	Example Execution:
	************
	DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
		EXEC spa.SetDeleteCreditGroup @pBaseJson = N'{"TestMode":0,"NonceToken":""}',                -- nvarchar(max)
													@pCreditGroupRID = 10000000010020,            -- bigint
													@pMainCompNo = 80,                -- int
													@pIsReturnRID = 'Y',              -- char(1)
													@pUpdBy = 36000000010000,                     -- bigint
													@pUpdDT = '2021-02-08 07:24:41', -- datetime2(7)
													@pErrCode = @pErrCode OUTPUT,    -- int
													@pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)
													SELECT @pErrCode, @pErrMsg

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pCreditGroupRID	BIGINT,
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

	DECLARE @vDataSet_SetCreditGroup TABLE(
		RowID				BIGINT,
		CrtTimestamp		DATETIME2(7),
		RecStatus			char(1),	
		GroupName			nvarchar(100),	
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);


	DECLARE @vDataSet_SetCreditGroupAgent TABLE(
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



	INSERT INTO @vDataSet_SetCreditGroup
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
	cg.RowID,
	cg.CrtTimestamp,
	cg.RecStatus,
	cg.GroupName,
	cg.UpdBy,
	cg.UpdDT,
	'D' AS RecordState
	FROM dbo.CreditGroup cg
	WHERE 
	cg.RowID = @pCreditGroupRID
	AND cg.RecStatus = 'A'


	INSERT INTO @vDataSet_SetCreditGroupAgent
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
	cga.RowID,
	cga.GroupRID,
	cga.CrtTimestamp,
	cga.AgentCodeIn,
	cga.RecStatus,
	cga.UpdBy,
	cga.UpdDT,
	'D' AS RecordState
	FROM dbo.CreditGroupAgent cga 
	INNER JOIN dbo.CreditGroup AS cg
	ON cg.RowID = cga.GroupRID AND cga.RecStatus = 'A'
	WHERE 
	cg.RowID = @pCreditGroupRID
	AND cg.RecStatus = 'A'



	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		
		IF (SELECT COUNT(1) FROM @vDataSet_SetCreditGroup AS vdsscg) = 0 BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'找不到輸入的分類/分類已被刪除, 請重新輸入';
			RAISERROR(@pErrMsg, 11, 1);
		END

		-- call SetCreditGroupAgent first, then call SetCreditGroup
		IF ( SELECT COUNT(1) FROM @vDataSet_SetCreditGroupAgent AS vdsscga ) > 0 BEGIN
			SET @sJson = ''
			SELECT @sJson = 
			(
				SELECT
                vdsscga.RowID,
                vdsscga.GroupRID,
                vdsscga.CrtTimestamp,
                vdsscga.AgentCodeIn,
                vdsscga.RecStatus,
                @pUpdBy AS UpdBy,
                @sNow AS UpdDT,
                vdsscga.RecordState
				FROM @vDataSet_SetCreditGroupAgent AS vdsscga
				FOR JSON PATH, INCLUDE_NULL_VALUES
			)


			EXEC spa.SetCreditGroupAgent @pBaseJson = @pBaseJson,             -- nvarchar(max)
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
            vdsscg.RowID,
            vdsscg.CrtTimestamp,
            vdsscg.RecStatus,
            vdsscg.GroupName,
            @pUpdBy AS UpdBy,
            @sNow AS UpdDT,
            vdsscg.RecordState
			FROM @vDataSet_SetCreditGroup AS vdsscg
			FOR JSON PATH, INCLUDE_NULL_VALUES
		)

		INSERT INTO #sRtnRowID
		(
		    RowID
		)
		EXEC spa.SetCreditGroup @pBaseJson = @pBaseJson,             -- nvarchar(max)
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
