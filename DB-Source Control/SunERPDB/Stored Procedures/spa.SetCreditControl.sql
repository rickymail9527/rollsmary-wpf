SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditControl]

	/*DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetCreditControl @pJson = N'[{"AgentCodeIn":"10000048718", 
		"RecStatus":"A",
		"CrtBy":10000010124,
		"UpdBy":10000010124,
		"RecordState":"U"},
		{"AgentCodeIn":"10000040000", 
		"RecStatus":"A",
		"CrtBy":10000010444,
		"Remark":"",
		"Summary":"現時戶口概況",
		"UpdBy":10000010444,
		"UpdDT":"2019-10-03 15:12:39.1609705",
		"RecordState":"U"}]',      
                           @pBaseJson = N'{"TestMode":0,"NonceToken":"ABCD"}',                 -- nvarchar(max)
                           @pMainCompNo = 80,             -- int
						   @pIsReturnRID = 'Y',
                           @pErrCode = @pErrCode OUTPUT, -- int
                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	--	DECLARE @sResult TABLE(
	--	AgentCodeIn VARCHAR(14)
	--)
	--SELECT * FROM @sResult; RETURN;
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sLoopStart INT = 1,
			@sThisTableName VARCHAR(50) = 'CreditControl', --generating RowID
			@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64)
	CREATE TABLE #sDataSet_SetCreditControl(
			RowNum INT,
			AgentCodeIn VARCHAR(14), 
			RecStatus CHAR(1),
			CrtBy BIGINT,
			Remark NVARCHAR(3000),
			Summary NVARCHAR(3000),
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			RecordState VARCHAR(1) 
	)
	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64),	
			LastUpdDT DATETIME2(7)
	)
	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken,
			LastUpdDT
	)
	SELECT TestMode, NonceToken , @sUpdDt AS LastUpdDT
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_SetCreditControl(
			RowNum,
			AgentCodeIn, 
			RecStatus,
			CrtBy,
			Remark,
			Summary,
			UpdBy,
			UpdDT,
			RecordState 
		)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ),
                AgentCodeIn, 
				RecStatus,
				CrtBy,
				Remark,
				Summary,
				UpdBy,
				UpdDT,
				RecordState
        FROM OPENJSON(@pJson) WITH (
		AgentCodeIn VARCHAR(14) '$.AgentCodeIn', 
		RecStatus CHAR(1) '$.RecStatus',
		CrtBy BIGINT '$.CrtBy',
		Remark NVARCHAR(3000) '$.Remark',
		Summary NVARCHAR(3000) '$.Summary',
		UpdBy BIGINT '$.UpdBy',
		UpdDT DATETIME2(7) '$.UpdDT',
		RecordState VARCHAR(1) '$.RecordState'
	)
	
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCreditControl))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetCreditControl WHERE RowNum = @sLoopStart) = 'I' BEGIN

					INSERT INTO dbo.CreditControl
					(
							AgentCodeIn,
							CrtTimestamp,
							RecStatus,
							CrtBy,
							Remark,
							Summary,
							UpdBy,
							UpdDT
					)
					SELECT
						AgentCodeIn,
						@sUpdDt AS CrtTimestamp, 
						RecStatus,
						CrtBy,
						Remark,
						Summary,
						UpdBy,
						@sUpdDt AS UpdDT
					FROM
						#sDataSet_SetCreditControl
					WHERE 
						RowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetCreditControl where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						cc
					SET
						RecStatus = tmp.RecStatus,
						cc.Remark = tmp.Remark,
						cc.Summary = tmp.Summary,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
						
					FROM dbo.CreditControl cc
					INNER JOIN #sDataSet_SetCreditControl tmp 
						ON tmp.AgentCodeIn = cc.AgentCodeIn
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetCreditControl where RowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT AgentCodeIn
			FROM #sDataSet_SetCreditControl
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControl') IS NOT NULL 
		DROP TABLE #sDataSet_SetCreditControl
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
END
GO
