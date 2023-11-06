SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditAgentGroup]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditAgentGroup

	Remarks: 
	********
Delete:

	DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetCreditAgentGroup @pBaseJson =  N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
                              @pJson = N'{
							  "RowID":99000000010000,
							  "RecStatus":"A",
							  "GroupName":"Testing123",
							  "UpdBy":"100000001",
							  "UpdDT":"",
							  "RecordState":"D"
							  }',                 -- nvarchar(max)
                              @pMainCompNo = 0,             -- int
                              @pIsReturnRID = 'Y',           -- char(1)
                              @pErrCode = @pErrCode OUTPUT, -- int
                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

Update: 
DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetCreditAgentGroup @pBaseJson =  N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
                              @pJson = N'{
							  "RowID":99000000010000,
							  "RecStatus":"A",
							  "GroupName":"Testing123",
							  "UpdBy":"100000001",
							  "UpdDT":"",
							  "RecordState":"U"
							  }',                 -- nvarchar(max)
                              @pMainCompNo = 0,             -- int
                              @pIsReturnRID = 'Y',           -- char(1)
                              @pErrCode = @pErrCode OUTPUT, -- int
                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

Insert
DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetCreditAgentGroup @pBaseJson =  N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
                              @pJson = N'{
							  "RowID":0,
							  "RecStatus":"A",
							  "GroupName":"Testing",
							  "UpdBy":"100000001",
							  "UpdDT":"",
							  "RecordState":"I"
							  }',                 -- nvarchar(max)
                              @pMainCompNo = 0,             -- int
                              @pIsReturnRID = 'Y',           -- char(1)
                              @pErrCode = @pErrCode OUTPUT, -- int
                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)



	

	*/


	@pBaseJson		NVARCHAR(MAX) ,
	@pJson			NVARCHAR(MAX) ,
    @pMainCompNo	INT ,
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
	@sThisTableName			VARCHAR(50) = 'CreditAgentGroup', -- For RowID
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
	
	DECLARE @vDataSet_SetCreditAgentGroup TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		RecStatus			char(1),	
		GroupName			nvarchar(100),	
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


	INSERT INTO @vDataSet_SetCreditAgentGroup
	(
	    RowID,
	    RecStatus,
	    GroupName,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT RowID,
		   RecStatus,
		   GroupName,
		   UpdBy,
		   UpdDT,
		   RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		RecStatus	CHAR(1) '$.RecStatus',
		GroupName nvarchar(100) '$.GroupName',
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditAgentGroup))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditAgentGroup WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					IF (
					SELECT COUNT(1) FROM @vDataSet_SetCreditAgentGroup AS vdsscag
					INNER JOIN dbo.CreditAgentGroup AS cag
					ON vdsscag.GroupName = cag.GroupName
					WHERE 
					cag.RecStatus = 'A'
					) > 0
					BEGIN
						SET @pErrCode = 1;
						SET @pErrMsg = N'已有此分類名稱, 不能重複';
						RAISERROR(@pErrMsg, 11, 1);
					END	
						
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					INSERT INTO dbo.CreditAgentGroup
					(
					    RowID,
					    CrtTimestamp,
					    RecStatus,
					    GroupName,
					    UpdBy,
					    UpdDT
					)	
					SELECT 
                           @sRowID,
                           @sNow AS CrtTimestamp,
						   vdssccld.RecStatus,
                           vdssccld.GroupName,
                           vdssccld.UpdBy,
                           @sUpdDt
						   FROM @vDataSet_SetCreditAgentGroup AS vdssccld
						   WHERE wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditAgentGroup SET RowID = @sRowID WHERE wRowNum = @sLoopStart
					

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditAgentGroup where wRowNum = @sLoopStart) = 'U' BEGIN		
					IF (
						SELECT COUNT(1) FROM @vDataSet_SetCreditAgentGroup AS vdsscag
						INNER JOIN dbo.CreditAgentGroup AS cag
						ON vdsscag.GroupName = cag.GroupName
						WHERE cag.RecStatus = 'A'
						) > 0
						BEGIN
							SET @pErrCode = 1;
							SET @pErrMsg = N'已有此分類名稱, 不能重複';
							RAISERROR(@pErrMsg, 11, 1);
						END	

					UPDATE 
						cag
					SET				   
					    RecStatus = tmp.RecStatus,
					    GroupName = tmp.GroupName,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
					FROM dbo.CreditAgentGroup AS cag 
					INNER JOIN @vDataSet_SetCreditAgentGroup AS tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cag.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditAgentGroup where wRowNum = @sLoopStart) = 'D' BEGIN
					
					--Group內冇Agent先俾del
					IF (SELECT COUNT(1) FROM @vDataSet_SetCreditAgentGroup AS vdsscag
						INNER JOIN dbo.CreditAgentGroupAgent AS caga
						ON caga.GroupRID = vdsscag.RowID
						WHERE caga.RecStatus = 'A'
						) > 0 BEGIN
						SET @pErrCode = 2;
						SET @pErrMsg = N'此分類尚有户口, 不能刪除';
						RAISERROR(@pErrMsg, 11, 1);
						END

					UPDATE 
						cag
					SET				   					   
					    RecStatus = 'T',
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
					FROM dbo.CreditAgentGroup AS cag 
					INNER JOIN @vDataSet_SetCreditAgentGroup AS tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cag.RowID

				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditAgentGroup AS vdsscaga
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
