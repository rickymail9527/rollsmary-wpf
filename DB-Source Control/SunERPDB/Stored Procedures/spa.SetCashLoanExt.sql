SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanExt]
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
		EXEC spa.SetCashLoanExt @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								@pJson = N'[{"RowID":0,"RefNo":"A146156","InputDate":"2019-12-21","ExtContent":"新增利息問題","ContentType":"","CurrCode":"CNY","Amount":2000000.0000,"RecType":"PENALTY","RecStatus":"A","UpdBy":10000000013468,"UpdDT":"2019-12-21T08:17:45.3981281","RecordState":"I"},{"RowID":0,"RefNo":"A146156","InputDate":"2019-12-21","ExtContent":"新增利息問題","ContentType":"","CurrCode":"USD","Amount":1000000.0000,"RecType":"PENALTY","RecStatus":"A","UpdBy":10000000013468,"UpdDT":"2019-12-21T08:18:03.3610084","RecordState":"I"}]',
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
		@sThisTableName			VARCHAR(50)		= 'CashLoanExt', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanExt TABLE(
		RowNum			BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID			BIGINT, 
		RefNo			VARCHAR(15),
		InputDate		DATE, 
		ExtContent		NVARCHAR(2000), 
		ContentType		VARCHAR(10), 
		CurrCode		VARCHAR(3), 
		Amount			NUMERIC(18,4), 
		RecType			VARCHAR(20), 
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

	INSERT INTO @vDataSet_SetCashLoanExt
	(
	    RowID,
	    RefNo,
	    InputDate,
	    ExtContent,
	    ContentType,
	    CurrCode,
	    Amount,
	    RecType,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		RowID,
        RefNo,
        InputDate,
        ExtContent,
        ContentType,
        CurrCode,
        Amount,
        RecType,
        RecStatus,
        UpdBy,
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID',
		RefNo			VARCHAR(15)		'$.RefNo',
		InputDate		DATE			'$.InputDate', 
		ExtContent		NVARCHAR(2000)	'$.ExtContent', 
		ContentType		VARCHAR(10)		'$.ContentType', 
		CurrCode		VARCHAR(3)		'$.CurrCode', 
		Amount			NUMERIC(18,4)	'$.Amount', 
		RecType			VARCHAR(20)		'$.RecType', 
		RecStatus		VARCHAR(1)		'$.RecStatus',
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
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCashLoanExt))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetCashLoanExt WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.CashLoanExt
				(
				    RowID,
				    RefNo,
				    CrtTimestamp,
				    InputDate,
				    ExtContent,
				    ContentType,
				    CurrCode,
				    Amount,
				    RecType,
				    RecStatus,
				    UpdBy,
				    UpdDT
				)
				SELECT 
                    @sRowID,
                    vdsscle.RefNo,
					@sUpdDt AS CrtTimestamp,
                    vdsscle.InputDate,
                    vdsscle.ExtContent,
                    vdsscle.ContentType,
                    vdsscle.CurrCode,
                    vdsscle.Amount,
                    vdsscle.RecType,
                    vdsscle.RecStatus,
                    vdsscle.UpdBy,
                    @sUpdDt AS UpdDT
				FROM @vDataSet_SetCashLoanExt vdsscle
				WHERE RowNum = @sLoopStart

				UPDATE @vDataSet_SetCashLoanExt SET RowID = @sRowID WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanExt where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE 
					cle
				SET
					cle.InputDate = tmp.InputDate, 
					cle.ExtContent = tmp.ExtContent, 
					cle.ContentType = tmp.ContentType, 
					cle.CurrCode = tmp.CurrCode, 
					cle.Amount = tmp.Amount, 
					cle.RecType = tmp.RecType, 
					cle.RecStatus = tmp.RecStatus, 
					cle.UpdBy = tmp.UpdBy,
					cle.UpdDT = @sUpdDt
				FROM dbo.CashLoanExt cle
				INNER JOIN @vDataSet_SetCashLoanExt tmp 
					ON tmp.RowNum = @sLoopStart 
					AND tmp.RowID = cle.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanExt where RowNum = @sLoopStart) = 'D' 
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
			SELECT
        		RowID
			FROM @vDataSet_SetCashLoanExt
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
