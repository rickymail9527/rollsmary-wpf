SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanExcludeLst]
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
		EXEC spa.SetCashLoanExcludeLst @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
									   @pJson = N'[{"RowID":0,"RefNo":"A146156","RecStatus":"A","UpdBy":10000000013468,"UpdDT":"2020-06-12T08:17:45.3981281","RecordState":"I"}]',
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
		@sThisTableName			VARCHAR(50)		= 'CashLoanExcludeLst', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanExcludeLst TABLE(
		RowNum			BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID			BIGINT, 
		RefNo			VARCHAR(15),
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

	INSERT INTO @vDataSet_SetCashLoanExcludeLst
	(
	    RowID,
	    RefNo,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		RowID,
        RefNo,
        RecStatus,
        UpdBy,
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID', 
		RefNo			VARCHAR(15)		'$.RefNo', 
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

		IF (SELECT COUNT(clel.RowID) FROM dbo.CashLoanExcludeLst clel
			INNER JOIN @vDataSet_SetCashLoanExcludeLst vdssclel
				ON vdssclel.RefNo = clel.RefNo
			WHERE 
				clel.RecStatus = 'A' 
				AND vdssclel.RecordState = 'I') > 0
		BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = N'不能重覆輸入借貸單'
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (SELECT COUNT(*) FROM @vDataSet_SetCashLoanExcludeLst vdssclel
			LEFT JOIN RollsMary.dbo.eIOUTran eit
				ON eit.wRefNo = vdssclel.RefNo
				AND eit.wIOUType = 'CH'
				AND RIGHT(eit.wTranType, 1) = 'O'
			WHERE 
				eit.RowID IS NULL) > 0
		BEGIN
			SET @pErrCode = 2
			SET @pErrMsg = N'找不到借貸單'
			RAISERROR(@pErrMsg, 11, 1);
		END

		-- loop here
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCashLoanExcludeLst))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetCashLoanExcludeLst WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.CashLoanExcludeLst
				(
				    RowID,
				    RefNo,
				    CrtTimestamp,
				    RecStatus,
				    UpdBy,
				    UpdDT
				)
				SELECT 
                    @sRowID,
                    vdsscle.RefNo,
					@sUpdDt AS CrtTimestamp,
                    vdsscle.RecStatus,
                    vdsscle.UpdBy,                    
                    @sUpdDt AS UpdDT
				FROM @vDataSet_SetCashLoanExcludeLst vdsscle
				WHERE RowNum = @sLoopStart

				UPDATE @vDataSet_SetCashLoanExcludeLst SET RowID = @sRowID WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanExcludeLst where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE 
					clel
				SET
					clel.RecStatus = tmp.RecStatus, 
					clel.UpdBy = tmp.UpdBy,
					clel.UpdDT = @sUpdDt
				FROM dbo.CashLoanExcludeLst clel
				INNER JOIN @vDataSet_SetCashLoanExcludeLst tmp 
					ON tmp.RowNum = @sLoopStart 
					AND tmp.RowID = clel.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanExcludeLst where RowNum = @sLoopStart) = 'D' 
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
			FROM @vDataSet_SetCashLoanExcludeLst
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
