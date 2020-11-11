SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanControl]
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
		EXEC spa.SetCashLoanControl @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
									@pJson = N'{"RowID":0,"RefNo":"A146156","RecDate":"2020-06-08","DueDate":"2020-08-08","SignStatus":"N","RecStatus":"A","UpdBy":10000010124,"RecordState":"I"}',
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
		@sThisTableName			VARCHAR(50)		= 'CashLoanControl', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanControl TABLE(
		RowNum			BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID			BIGINT, 
		RefNo			VARCHAR(15),
		RecDate			DATE, 
		DueDate			DATE, 
		SignStatus		CHAR(1), 
		RecStatus		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		VARCHAR(1)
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
		TestMode		INT			'$.TestMode', 
		NonceToken		VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO @vDataSet_SetCashLoanControl
	(
	    RowID,
	    RefNo,
	    RecDate,
	    DueDate,
	    SignStatus,
	    RecStatus,
	    UpdBy,
	    UpdDT,
		RecordState
	)
	SELECT
		RowID,
        RefNo,
        RecDate,
        DueDate,
        SignStatus,
        RecStatus,
        UpdBy,
        UpdDT,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID', 
		RefNo			VARCHAR(15)		'$.RefNo',
		RecDate			DATE			'$.RecDate', 
		DueDate			DATE			'$.DueDate', 
		SignStatus		CHAR(1)			'$.SignStatus', 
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
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCashLoanControl))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetCashLoanControl WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
			
				INSERT INTO dbo.CashLoanControl
				(
					RowID,
					RefNo,
					CrtTimestamp,
					RecDate,
					DueDate,
					SignStatus,
					RecStatus,
					UpdBy,
					UpdDT
				)
				SELECT 
					@sRowID,
					vdssclc.RefNo,
					@sUpdDt AS CrtTimestamp,
					vdssclc.RecDate,
					vdssclc.DueDate,
					vdssclc.SignStatus,
					vdssclc.RecStatus,
					vdssclc.UpdBy,
					@sUpdDt AS UpdDT 
				FROM @vDataSet_SetCashLoanControl vdssclc
				WHERE RowNum = @sLoopStart

				UPDATE vdssclc SET vdssclc.RowID = @sRowID FROM @vDataSet_SetCashLoanControl vdssclc
				WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanControl where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE clc
				SET
					clc.RecDate = tmp.RecDate, 
					clc.DueDate = tmp.DueDate, 
					clc.SignStatus = tmp.SignStatus, 
					clc.RecStatus = tmp.RecStatus, 
					clc.UpdBy = tmp.UpdBy, 
					clc.UpdDT = @sUpdDt
				FROM dbo.CashLoanControl clc
				INNER JOIN @vDataSet_SetCashLoanControl tmp
					ON tmp.RowID = clc.RowID
				WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanControl where RowNum = @sLoopStart) = 'D' 
			BEGIN	
				--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
				-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				SET @pErrCode = 1;
				RAISERROR('Deleted operation is not allowed', 16, 1);
			END

			Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			
			IF (SELECT COUNT(1) FROM @vDataSet_SetCashLoanControl WHERE RecordState = 'I') > 0 BEGIN --有insert既話就只show insert完個條
				SELECT RowID
				FROM @vDataSet_SetCashLoanControl
				WHERE RecordState = 'I'
			END
			ELSE BEGIN
				SELECT RowID FROM @vDataSet_SetCashLoanControl		
			END	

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
