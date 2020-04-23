SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProgramCentreDtl]

	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- created on 13/02/2020
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount	INT = 0,
	@sLoopStart			INT = 1,
	@sThisTableName		VARCHAR(50) = 'ProgramCentreDtl', --generating RowID
	@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@sRowID				BIGINT = 0,
	@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
	@sNonceToken		VARCHAR(64)

	CREATE TABLE #sDataSet_SetProgramCentreDtl(
			RowNum				INT,
			RowID				BIGINT,
			CrtTimestamp		DATETIME2(7),
			ProgramCentreRID	BIGINT,
			UUID				VARCHAR(30),
			RefTable			VARCHAR(50),
			RefRID				BIGINT,
			RefNo				VARCHAR(50),
			RecType				VARCHAR(20),
			TranType			VARCHAR(5),
			CurrCode			VARCHAR(3),
			Amount				NUMERIC(18,4),
			RecStatus			CHAR(1),
			UpdBy				BIGINT,
			UpdDT				DATETIME2(7),
			RecordState			VARCHAR(1)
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
		INSERT INTO #sDataSet_SetProgramCentreDtl (
				   RowNum,
				   RowID,
				   CrtTimestamp,
				   ProgramCentreRID,
				   UUID,
				   RefTable,
				   RefRID,
				   RefNo,
				   RecType,
				   TranType,
				   CurrCode,
				   Amount,
				   RecStatus,
				   UpdBy,
				   UpdDT,
				   RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID,
				CrtTimestamp,
				ProgramCentreRID,
				UUID,
				RefTable,
				RefRID,
				RefNo,
				RecType,
				TranType,
				CurrCode,
				Amount,
				RecStatus,
				UpdBy,
				UpdDT,
				RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID				BIGINT '$.RowID',
			CrtTimestamp		DATETIME2(7) '$.CrtTimestamp',
			ProgramCentreRID	BIGINT '$.ProgramCentreRID',
			UUID				VARCHAR(30) '$.UUID',
			RefTable			VARCHAR(50) '$.RefTable',
			RefRID				BIGINT '$.RefRID',
			RefNo				VARCHAR(50) '$.RefNo',
			RecType				VARCHAR(20) '$.RecType',
			TranType			VARCHAR(5) '$.TranType',
			CurrCode			VARCHAR(3) '$.CurrCode',
			Amount				NUMERIC(18,4) '$.Amount',
			RecStatus			CHAR(1) '$.RecStatus',
			UpdBy				BIGINT '$.UpdBy',
			UpdDT				DATETIME2(7) '$.UpdDT',
			RecordState			VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';
    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetProgramCentreDtl))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetProgramCentreDtl WHERE RowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.ProgramCentreDtl
					(
					    RowID,
						CrtTimestamp,
						ProgramCentreRID,
						UUID,
						RefTable,
						RefRID,
						RefNo,
						RecType,
						TranType,
						CurrCode,
						Amount,
						RecStatus,
						UpdBy,
						UpdDT
					)
					SELECT
						@sRowID,
						@sUpdDt AS CrtTimestamp, 
						ProgramCentreRID,
						UUID,
						RefTable,
						RefRID,
						RefNo,
						RecType,
						TranType,
						CurrCode,
						Amount,
						RecStatus,
						UpdBy, 
						@sUpdDt AS UpdDT
						
					FROM
						#sDataSet_SetProgramCentreDtl
					WHERE 
						RowNum = @sLoopStart

					UPDATE #sDataSet_SetProgramCentreDtl SET RowID = @sRowID WHERE RowNum = @sLoopStart
					
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetProgramCentreDtl where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						pcd
					SET
						pcd.RefTable	= ISNULL(tmp.RefTable, pcd.RefTable),
						RefRID			= tmp.RefRID,
						RefNo			= tmp.RefNo,
						RecType			= tmp.RecType,
						TranType		= tmp.TranType,
						CurrCode		= tmp.CurrCode,
						Amount			= tmp.Amount,
						RecStatus		= tmp.RecStatus,
						UpdBy			= tmp.UpdBy, 
						UpdDT			= @sUpdDt
					FROM dbo.ProgramCentreDtl pcd
					INNER JOIN #sDataSet_SetProgramCentreDtl tmp 
						ON tmp.RowID = pcd.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetProgramCentreDtl where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetProgramCentreDtl		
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
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControlContact') IS NOT NULL
        DROP TABLE #sDataSet_SetCreditControlContact;
END
GO
