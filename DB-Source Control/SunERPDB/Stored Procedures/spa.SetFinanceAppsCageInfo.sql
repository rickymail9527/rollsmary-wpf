SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinanceAppsCageInfo]

	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- FOR DBML
	--SELECT CAST(0 AS BIGINT) RowID
	-- created on 13/02/2020
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', --  added on 30/01/2020
			@sThisTableName		VARCHAR(50) = 'FinanceAppsCageInfo', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

	CREATE TABLE #sDataSet_SetFinanceAppsCageInfo(
			RowNum INT,
			[RowID] [bigint] ,
			[CompNo] [int],
			[CageCodeIn] [varchar] (14) ,
			[CageName] [nvarchar] (30),
			[CageAddress] [nvarchar] (2000),
			[CageDesc] [nvarchar] (2000),
			[Lang] [varchar] (10) ,
			[SysStatus] [varchar] (1) ,
			[UpdBy] [bigint],
			[UpdDt] [datetime2],
			RecordState VARCHAR(1)
	)

	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64)
	)

	INSERT INTO #baseInputDatatable(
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

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_SetFinanceAppsCageInfo(
				RowNum,
				RowID, 
				CompNo,
				CageCodeIn,
				CageName,
				CageAddress,
				CageDesc,
				Lang,
				SysStatus,
				UpdBy,
				UpdDt,
				RecordState 
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
				RowID, 
				CompNo,
				CageCodeIn,
				CageName,
				CageAddress,
				CageDesc,
				Lang,
				SysStatus,
				UpdBy,
				UpdDt,
				RecordState 
        FROM OPENJSON(@pJson) WITH (
			RowID			    BIGINT '$.RowID',
			[CompNo] [INT] '$.CompNo',
			[CageCodeIn] [varchar] (14) '$.CageCodeIn',
			[CageName] [nvarchar] (30) '$.CageName',
			[CageAddress] [nvarchar] (2000) '$.CageAddress',
			[CageDesc] [nvarchar] (2000) '$.CageDesc',
			[Lang] [varchar] (10) '$.Lang',
			[SysStatus] [varchar] (1) '$.SysStatus',
			[UpdBy] [BIGINT] '$.UpdBy',
			[UpdDt] [DATETIME2] '$.UpdDt',
			RecordState VARCHAR(1) '$.RecordState'
		)


		IF (SELECT COUNT(1) FROM #sDataSet_SetFinanceAppsCageInfo sdssfac
		INNER JOIN dbo.FinanceAppsCageInfo faci ON faci.CompNo=sdssfac.CompNo AND faci.CageCodeIn=sdssfac.CageCodeIn AND faci.Lang=sdssfac.Lang AND faci.SysStatus ='A' 
		WHERE sdssfac.RecordState='I') > 0 or 

		(SELECT COUNT(1) FROM #sDataSet_SetFinanceAppsCageInfo sdssfac
		LEFT JOIN dbo.FinanceAppsCageInfo faci ON faci.CompNo=sdssfac.CompNo AND faci.CageCodeIn=sdssfac.CageCodeIn AND faci.Lang=sdssfac.Lang AND faci.SysStatus ='A' 
		WHERE sdssfac.RowID<>faci.RowID  AND sdssfac.RecordState='U') > 0  BEGIN
				--RAISERROR (N'語言不可重覆', 16, 1);
				SET @pErrCode=1
				SET @pErrMsg=N'語言不可重覆'				
				RETURN;
		END

		
	 	

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetFinanceAppsCageInfo))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetFinanceAppsCageInfo WHERE RowNum = @sLoopStart) = 'I' BEGIN
				
					INSERT INTO dbo.FinanceAppsCageInfo
					(
					    CompNo,
					    CageCodeIn,
					    CageName,
					    CageAddress,
					    CageDesc,
					    Lang,
					    SysStatus,
					    UpdBy,
					    UpdDt
					)							
					SELECT						
                        sdsfaci.CompNo,
                        sdsfaci.CageCodeIn,
                        sdsfaci.CageName,
                        sdsfaci.CageAddress,
                        sdsfaci.CageDesc,
                        sdsfaci.Lang,
                        sdsfaci.SysStatus,
                        sdsfaci.UpdBy,
                        sdsfaci.UpdDt                
					FROM
						 #sDataSet_SetFinanceAppsCageInfo AS sdsfaci
					WHERE 
						RowNum = @sLoopStart

				--    UPDATE #sDataSet_SetRelation SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetFinanceAppsCageInfo WHERE RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						 faci
					SET
						 faci.CageName=tmp.CageName,
						 faci.Lang=tmp.Lang,
						 faci.UpdBy=tmp.UpdBy,
						 faci.UpdDt=tmp.UpdDt,
						 faci.SysStatus=tmp.SysStatus,
						 faci.CageDesc=tmp.CageDesc,
						 faci.CageAddress=tmp.CageAddress
					FROM dbo.FinanceAppsCageInfo AS faci
					INNER JOIN #sDataSet_SetFinanceAppsCageInfo AS tmp 
						ON tmp.RowID = faci.RowID
					WHERE tmp.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetFinanceAppsCageInfo where RowNum = @sLoopStart) = 'D' BEGIN
					 
					 UPDATE 
					  faci
					SET						
						 faci.UpdBy=tmp.UpdBy,
						 faci.UpdDt=tmp.UpdDt,
						 faci.SysStatus='T'
					FROM dbo.FinanceAppsCageInfo AS faci
					INNER JOIN #sDataSet_SetFinanceAppsCageInfo AS tmp 
						ON tmp.RowID = faci.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END


				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID
			FROM #sDataSet_SetFinanceAppsCageInfo		
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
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
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#sDataSet_SetFinanceAppsCageInfo') IS NOT NULL
        DROP TABLE #sDataSet_SetFinanceAppsCageInfo;
END
GO
