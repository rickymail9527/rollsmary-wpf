SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanContactDtl]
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
		EXEC spa.SetCashLoanContactDtl @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
									   @pJson = N'[{"RowID":0,"ContactRID":10000000010000,"RecType":"RESPONSE","RecDate":"2019-10-08","RecStartDate":"2019-10-08","RecRemark":"22\/9已通知伍小姐0~-1天到期數","UpdBy":10000000013468,"UpdDT":"2019-10-08T20:08:32.9460023","RecordState":"I"},{"RowID":0,"ContactRID":10000000010000,"RecType":"ASSET","RecDate":"2019-10-08","RecStartDate":"2019-10-08","RecRemark":"已出售上市公市騰信10%股份抵押","UpdBy":10000000013468,"UpdDT":"2019-10-08T20:08:32.9460023","RecordState":"I"}]',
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
		@sThisTableName			VARCHAR(50)		= 'CashLoanContactDtl', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanContactDtl TABLE(
		RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		ContactRID			BIGINT, 
		RecType				VARCHAR(20), 
		RecDate				DATE, 
		RecStartDate		DATE, 
		RecRemark			NVARCHAR(2000), 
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

	INSERT INTO @vDataSet_SetCashLoanContactDtl
	(
	    RowID,
	    ContactRID,
	    RecType,
	    RecDate,
	    RecStartDate,
	    RecRemark,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		RowID,
        ContactRID,
        RecType,
        RecDate,
        RecStartDate,
        RecRemark,
        UpdBy,
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID					BIGINT			'$.RowID',
		ContactRID				BIGINT			'$.ContactRID', 
		RecType					VARCHAR(20)		'$.RecType', 
		RecDate					DATE			'$.RecDate', 
		RecStartDate			DATE			'$.RecStartDate', 
		RecRemark				NVARCHAR(2000)	'$.RecRemark', 
		UpdBy					BIGINT			'$.UpdBy', 
		UpdDT					DATETIME2(7)	'$.UpdDT',
		RecordState				VARCHAR(1)		'$.RecordState'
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
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCashLoanContactDtl))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetCashLoanContactDtl WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.CashLoanContactDtl
				(
				    RowID,
				    ContactRID,
				    RecType,
				    RecDate,
				    RecStartDate,
				    RecRemark,
				    UpdBy,
				    UpdDT
				)
				SELECT 
                    @sRowID,
                    vdssclcd.ContactRID,
                    vdssclcd.RecType,
                    vdssclcd.RecDate,
                    vdssclcd.RecStartDate,
                    vdssclcd.RecRemark,
                    vdssclcd.UpdBy,
                    @sUpdDt AS UpdDT                  
				FROM @vDataSet_SetCashLoanContactDtl vdssclcd
				WHERE RowNum = @sLoopStart

				UPDATE @vDataSet_SetCashLoanContactDtl SET RowID = @sRowID WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanContactDtl where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE 
					clcd
				SET
					clcd.RecType = tmp.RecType, 
					clcd.RecDate = tmp.RecDate, 
					clcd.RecStartDate = tmp.RecStartDate, 
					clcd.RecRemark = tmp.RecRemark, 
					clcd.UpdBy = tmp.UpdBy,
					clcd.UpdDT = @sUpdDt
				FROM dbo.CashLoanContactDtl clcd
				INNER JOIN @vDataSet_SetCashLoanContactDtl tmp 
					ON tmp.RowNum = @sLoopStart 
					AND tmp.RowID = clcd.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanContactDtl where RowNum = @sLoopStart) = 'D' 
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
			FROM @vDataSet_SetCashLoanContactDtl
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
