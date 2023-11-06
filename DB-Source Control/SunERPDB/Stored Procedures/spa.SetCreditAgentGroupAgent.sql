SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditAgentGroupAgent]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditAgentGroupAgent

	Remarks: 
	********
Insert: 

DECLARE @pErrCode1 INT,
        @pErrMsg1 NVARCHAR(200);
EXEC spa.SetCreditAgentGroupAgent @pBaseJson = N'{"TestMode":0,"NonceToken":""}', -- nvarchar(max)
                                   @pJson = N'{
								   		"RowID":"0", 
										"GroupRID":"99000000010000", 
										"AgentCodeIn":"1000017999", 
										"RecStatus":"A", 
										"UpdBy":"100000001", 
										"UpdDT":"", 
										"RecordState":"I"
								   }',                  -- nvarchar(max)
                                   @pMainCompNo = 0,              -- int
                                   @pIsReturnRID = 'Y',            -- char(1)
                                   @pErrCode = @pErrCode1 OUTPUT, -- int
                                   @pErrMsg = @pErrMsg1 OUTPUT    -- nvarchar(200)

Delete: 

DECLARE @pErrCode1 INT,
        @pErrMsg1 NVARCHAR(200);
EXEC spa.SetCreditAgentGroupAgent @pBaseJson = N'{"TestMode":0,"NonceToken":""}', -- nvarchar(max)
                                   @pJson = N'{
								   		"RowID":"99000000010002", 
										"GroupRID":"99000000010002", 
										"AgentCodeIn":"", 
										"RecStatus":"A", 
										"UpdBy":"100000112", 
										"UpdDT":"", 
										"RecordState":"D"
								   }',                  -- nvarchar(max)
                                   @pMainCompNo = 0,              -- int
                                   @pIsReturnRID = 'Y',            -- char(1)
                                   @pErrCode = @pErrCode1 OUTPUT, -- int
                                   @pErrMsg = @pErrMsg1 OUTPUT    -- nvarchar(200)
SELECT @pErrMsg1, @pErrCode1

Update: 

DECLARE @pErrCode1 INT,
        @pErrMsg1 NVARCHAR(200);
EXEC spa.SetCreditAgentGroupAgent @pBaseJson = N'{"TestMode":0,"NonceToken":""}', -- nvarchar(max)
                                   @pJson = N'{
								   		"RowID":"99000000010002", 
										"GroupRID":"99000000010001", 
										"AgentCodeIn":"", 
										"RecStatus":"A", 
										"UpdBy":"100000113", 
										"UpdDT":"", 
										"RecordState":"U"
								   }',                  -- nvarchar(max)
                                   @pMainCompNo = 0,              -- int
                                   @pIsReturnRID = 'Y',            -- char(1)
                                   @pErrCode = @pErrCode1 OUTPUT, -- int
                                   @pErrMsg = @pErrMsg1 OUTPUT    -- nvarchar(200)
SELECT @pErrMsg1, @pErrCode1



	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'CreditAgentGroupAgent', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sNow					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditAgentGroupAgent TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		GroupRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		RecStatus			char(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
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


	INSERT INTO @vDataSet_SetCreditAgentGroupAgent
	(
	    RowID,
	    GroupRID,
	    AgentCodeIn,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT RowID,
           GroupRID,
           AgentCodeIn,
		   RecStatus,
           UpdBy,
           UpdDT,
		   RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		GroupRID BIGINT '$.GroupRID',
		AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
		RecStatus	CHAR(1) '$.RecStatus',
		UpdBy	BIGINT	'$.UpdBy',
		UpdDT	DATETIME2(7)	'$.UpdDT',
		RecordState	VARCHAR(1)	'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditAgentGroupAgent))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditAgentGroupAgent WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					IF (
					SELECT COUNT(1) FROM @vDataSet_SetCreditAgentGroupAgent AS vdsscaga
					INNER JOIN dbo.CreditAgentGroupAgent AS caga
					ON vdsscaga.AgentCodeIn = caga.AgentCodeIn 
					WHERE vdsscaga.wRowNum = @sLoopStart
					AND vdsscaga.GroupRID = caga.GroupRID
					AND caga.RecStatus = 'A'
					) > 0
					BEGIN
						SET @pErrCode = 1;
						SET @pErrMsg = N'此户口已屬於此分類, 不能重複';
						RAISERROR(@pErrMsg, 11, 1);
					END
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					INSERT INTO dbo.CreditAgentGroupAgent
					(
					    RowID,
					    GroupRID,
					    CrtTimestamp,
					    AgentCodeIn,
					    RecStatus,
					    UpdBy,
					    UpdDT
					)			
					SELECT 
                           @sRowID,
                           vdssccld.GroupRID,
                           @sNow AS CrtTimestamp,
                           vdssccld.AgentCodeIn,
						   vdssccld.RecStatus,
                           vdssccld.UpdBy,
                           @sUpdDt
						   FROM @vDataSet_SetCreditAgentGroupAgent AS vdssccld
						   WHERE wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditAgentGroupAgent SET RowID = @sRowID WHERE wRowNum = @sLoopStart
					


				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditAgentGroupAgent where wRowNum = @sLoopStart) = 'U' BEGIN						
					IF (
					SELECT COUNT(1) FROM @vDataSet_SetCreditAgentGroupAgent AS vdsscaga
					INNER JOIN dbo.CreditAgentGroupAgent AS caga
					ON vdsscaga.AgentCodeIn = caga.AgentCodeIn 
					WHERE vdsscaga.wRowNum = @sLoopStart
					AND vdsscaga.GroupRID = caga.GroupRID
					AND caga.RecStatus = 'A'
					) > 0
					BEGIN
						SET @pErrCode = 1;
						SET @pErrMsg = N'此户口已屬於此分類, 不能重複';
						RAISERROR(@pErrMsg, 11, 1);
					END

					UPDATE 
						cca
					SET				   
					    GroupRID = tmp.GroupRID,
					    RecStatus = tmp.RecStatus,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
					FROM dbo.CreditAgentGroupAgent AS cca 
					INNER JOIN @vDataSet_SetCreditAgentGroupAgent AS tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cca.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditAgentGroupAgent where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
						cca
					SET				   					   
					    RecStatus = 'T',
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
					FROM dbo.CreditAgentGroupAgent AS cca 
					INNER JOIN @vDataSet_SetCreditAgentGroupAgent AS tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cca.RowID

				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditAgentGroupAgent AS vdsscaga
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
