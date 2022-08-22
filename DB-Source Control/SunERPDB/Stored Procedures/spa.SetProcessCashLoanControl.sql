SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessCashLoanControl]
/*
	Description:
	************
	版面 :  現金借貸 -- 到期日紀錄 Set
			

	

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pJson		NVARCHAR(MAX),
	@pMainCompNo	INT,
	@pUpdBy			BIGINT,
	@pUpdDT			DATETIME2(7),
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN



	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT,
	*/



 --DECLARE @pErrCode INT,
 --       @pErrMsg NVARCHAR(200);
	--	EXEC spa.SetProcessCashLoanControl @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
	--								@pJson = N'{"RowID":0,"RefNo":"A146156","RecDate":"2020-06-08","DueDate":"2020-08-08","SignStatus":"N","RecStatus":"A","RecordState":"I"}',
	--								@pMainCompNo = 10,
	--								@pUpdBy			 = 10000010124,
	--								@pUpdDT			='2019-04-10 10:58:00 +00:00',
	--								@pIsReturnRID = 'Y',
	--								@pErrCode = @pErrCode OUTPUT,
	--								@pErrMsg = @pErrMsg OUTPUT

	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount			INT = 0,
	@sTestMode					INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken				VARCHAR(64) ,
	@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
	@sJson						NVARCHAR(MAX)
	--,
	--@sRowID				BIGINT = 0

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	-- 
	DECLARE @vDataSet_SetCashLoanControl TABLE(
		wRowNum					BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID					BIGINT,
		RefNo					VARCHAR(15),
		RecDate					DATE, 
		DueDate					DATE, 
		SignStatus				CHAR(1), 
		RecStatus				CHAR(1), 
		RecordState				VARCHAR(1)		
	);

	CREATE TABLE #sCashLoanControl (
		RowID			BIGINT, 
		RefNo			VARCHAR(15),
		RecDate			DATE, 
		DueDate			DATE, 
		SignStatus		CHAR(1), 
		RecStatus		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		VARCHAR(1)
	)


	CREATE TABLE #sControlRowID (
		RowID BIGINT
	)


	----------------------------------------------------------------------------
    -- Exclude LineGrp (HaveCounter = -2, 無counter 但當外線)
    ----------------------------------------------------------------------------       
	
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

	INSERT INTO @vDataSet_SetCashLoanControl
	(
	    RowID,
	    RefNo,
	    RecDate,
	    DueDate,
	    SignStatus,
	    RecStatus,
		RecordState
	)
	SELECT 
        RowID,
	    RefNo,
	    RecDate,
	    DueDate,
	    SignStatus,
	    RecStatus,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID', 
		RefNo				VARCHAR(15)		'$.RefNo',
		RecDate				DATE			'$.RecDate', 
		DueDate				DATE			'$.DueDate', 
		SignStatus			CHAR(1)			'$.SignStatus', 
		RecStatus			CHAR(1)			'$.RecStatus', 
		RecordState			char(1)			'$.RecordState'
	)


	

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

			IF 
			(	SELECT COUNT(1) 
				FROM  @vDataSet_SetCashLoanControl AS vdsscll			
			) > 0 BEGIN

			
			INSERT INTO #sCashLoanControl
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
                @pUpdBy AS UpdBy,
                @pUpdDT AS UpdDT,
                RecordState
			FROM @vDataSet_SetCashLoanControl AS vdsscll


			IF (SELECT COUNT(1) FROM @vDataSet_SetCashLoanControl WHERE RecordState = 'I' ) > 0 
			BEGIN
				INSERT INTO #sCashLoanControl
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
				clc.RowID,
				clc.RefNo,
				clc.RecDate,
				clc.DueDate,
				clc.SignStatus,
				'T' AS RecStatus,
				@pUpdBy AS UpdBy,
				@pUpdDT AS UpdDT,
				'U 'AS RecordState
			 FROM dbo.CashLoanControl AS clc 
			 INNER JOIN #sCashLoanControl AS sclc
				ON sclc.RefNo = clc.RefNo
			WHERE
				clc.RecStatus = 'A'

			END


			
			SET @sJson = ''
			SELECT @sJson =
			( SELECT 
                 RowID,
				 RefNo,
				 RecDate,
				 DueDate,
				 SignStatus,
				 RecStatus,
                 UpdBy,
                 UpdDT,
                 RecordState FROM #sCashLoanControl AS ssclc
			FOR JSON PATH, INCLUDE_NULL_VALUES)
			
			-- SELECT @sJson AS json
		
			
			INSERT INTO #sControlRowID
			(
			    RowID
			)
			EXEC spa.SetCashLoanControl @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                             @pJson = @sJson,                 -- nvarchar(max)
			                             @pMainCompNo = @pMainCompNo,             -- int
			                             @pIsReturnRID = 'Y',           -- char(1)
			                             @pErrCode = @pErrCode OUTPUT, -- int
			                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			IF @pErrCode > 0
				BEGIN		
				
					RAISERROR(@pErrMsg, 16, 1);				
				END;	
			


			END
			IF (@pIsReturnRID = 'Y') BEGIN
				SELECT sclri.RowID
				FROM #sControlRowID AS sclri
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



	IF OBJECT_ID('tempdb..#sCashLoanControl') IS NOT NULL
        DROP TABLE #sCashLoanControl;

	IF OBJECT_ID('tempdb..#sControlRowID') IS NOT NULL
        DROP TABLE #sControlRowID;

END
GO
