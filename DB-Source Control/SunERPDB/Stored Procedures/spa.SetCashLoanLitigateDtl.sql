SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanLitigateDtl]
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

	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetCashLoanLitigateDtl @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
										@pJson = N'[{"RowID":0,"LitigateRID":10000000010000,"RecDate":"2020-05-01","RecRemark":"有3年唔還, 告佢","RecStatus":"A","UpdBy":1000000124,"RecordState":"I"},{"RowID":0,"LitigateRID":10000000010000,"RecDate":"2020-05-04","RecRemark":"出左律師信","RecStatus":"A","UpdBy":1000000124,"RecordState":"I"}]',
										@pMainCompNo = 10,
										@pIsReturnRID = 'Y',
										@pErrCode = @pErrCode OUTPUT,
										@pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT				= 0,
		@sThisTableName			VARCHAR(50)		= 'CashLoanLitigateDtl', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanLitigateDtl TABLE(
		RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		LitigateRID			BIGINT,
		RecDate				DATE,
		RecRemark  			NVARCHAR(2000),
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

	INSERT INTO @vDataSet_SetCashLoanLitigateDtl
	(
	    RowID,
	    LitigateRID,
	    RecDate,
	    RecRemark,
		RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		RowID,
        LitigateRID,
        RecDate,
        RecRemark,
        RecStatus,
        UpdBy,
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID', 
		LitigateRID		BIGINT			'$.LitigateRID',
		RecDate			DATE			'$.RecDate',
		RecRemark		NVARCHAR(2000)	'$.RecRemark',
		RecStatus		CHAR(1)			'$.RecStatus',
		UpdBy			BIGINT			'$.UpdBy',
		UpdDT			DATETIME2(7)	'$.UpdDT',
		RecordState		VARCHAR(1)		'$.RecordState'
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
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCashLoanLitigateDtl))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetCashLoanLitigateDtl WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.CashLoanLitigateDtl
				(
				    RowID,
				    LitigateRID,
				    CrtTimestamp,
				    RecDate,
				    RecRemark,
				    RecStatus,
				    UpdBy,
				    UpdDT
				)
				SELECT 
                    @sRowID,
                    vdssclld.LitigateRID,
                    @sUpdDt AS CrtTimestamp,
                    vdssclld.RecDate,
                    vdssclld.RecRemark,
					vdssclld.RecStatus,
                    vdssclld.UpdBy,
                    @sUpdDt AS UpdDT
				FROM @vDataSet_SetCashLoanLitigateDtl vdssclld
				WHERE RowNum = @sLoopStart

				UPDATE @vDataSet_SetCashLoanLitigateDtl SET RowID = @sRowID WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanLitigateDtl where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE 
					clld
				SET
					clld.RecDate = tmp.RecDate, 
					clld.RecRemark = tmp.RecRemark, 
					clld.RecStatus = tmp.RecStatus, 
					clld.UpdBy = tmp.UpdBy, 
					clld.UpdDT = @sUpdDt
				FROM dbo.CashLoanLitigateDtl clld
				INNER JOIN @vDataSet_SetCashLoanLitigateDtl tmp 
					ON tmp.RowNum = @sLoopStart 
					AND tmp.RowID = clld.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanLitigateDtl where RowNum = @sLoopStart) = 'D' 
			BEGIN											
				UPDATE clld 
				SET clld.RecStatus = 'T' 
				FROM dbo.CashLoanLitigateDtl clld
				INNER JOIN @vDataSet_SetCashLoanLitigateDtl vdssclld
					ON clld.RowID = vdssclld.RowID
				WHERE RowNum = @sLoopStart
			END

			Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCashLoanLitigateDtl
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
