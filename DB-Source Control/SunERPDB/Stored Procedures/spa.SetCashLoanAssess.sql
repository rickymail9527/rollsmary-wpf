SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanAssess]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pActionType	CHAR(1), -- I/U/D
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
		EXEC spa.SetCashLoanAssess @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								   @pJson = N'[{"RowID":0,"RefNo":"A146156","AssessDate":"2020-05-01","Assessors":"Brian","AssessLocation":"澳門","AssessRemark":"評估及意見評估","RecStatus":"A","UpdBy":10000000013467,"UpdDT":"2020-05-27T10:02:44.8375794"}]',
								   @pActionType = 'I',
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
		@sThisTableName			VARCHAR(50)		= 'CashLoanAssess', -- For RowID
		@sRowID					BIGINT			= 0,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanAssess TABLE(
		RowNum			BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID			BIGINT, 
		RefNo			VARCHAR(15), 
		AssessDate		DATE, 
		Assessors		NVARCHAR(20), 
		AssessLocation	NVARCHAR(30), 
		AssessRemark	NVARCHAR(2000),
		RecStatus		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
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

	INSERT INTO @vDataSet_SetCashLoanAssess
	(
	    RowID,
	    RefNo,
	    AssessDate,
	    Assessors,
	    AssessLocation,
	    AssessRemark,
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT 
		RowID,
        RefNo,
        AssessDate,
        Assessors,
        AssessLocation,
        AssessRemark,
        RecStatus,
        UpdBy,
        UpdDT
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID',
		RefNo			VARCHAR(15)		'$.RefNo',
		AssessDate		DATE			'$.AssessDate', 
		Assessors		NVARCHAR(20)	'$.Assessors', 
		AssessLocation	NVARCHAR(30)	'$.AssessLocation', 
		AssessRemark	NVARCHAR(2000)	'$.AssessRemark', 
		RecStatus		VARCHAR(1)		'$.RecStatus',
		UpdBy			BIGINT			'$.UpdBy', 
		UpdDT			DATETIME2(7)	'$.UpdDT'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		IF @pActionType = 'I'
		BEGIN								
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

			INSERT INTO dbo.CashLoanAssess
			(
				RowID,
				RefNo,
				CrtTimestamp,
				AssessDate,
				Assessors,
				AssessLocation,
				AssessRemark,
				RecStatus,
				UpdBy,
				UpdDT
			)
			SELECT 
                @sRowID,
                vdsscla.RefNo,
				@sUpdDt AS CrtTimestamp,
                vdsscla.AssessDate,
                vdsscla.Assessors,
                vdsscla.AssessLocation,
                vdsscla.AssessRemark,
                vdsscla.RecStatus,
                vdsscla.UpdBy,
                @sUpdDt AS UpdDT
			FROM @vDataSet_SetCashLoanAssess vdsscla

			UPDATE vdsscla SET vdsscla.RowID = @sRowID FROM @vDataSet_SetCashLoanAssess vdsscla
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			UPDATE 
				cla
			SET
				cla.AssessDate = tmp.AssessDate, 
				cla.Assessors = tmp.Assessors, 
				cla.AssessLocation = tmp.AssessLocation, 
				cla.AssessRemark = tmp.AssessRemark, 
				cla.RecStatus = tmp.RecStatus, 
				cla.UpdBy = tmp.UpdBy, 					
				cla.UpdDT = @sUpdDt
			FROM dbo.CashLoanAssess cla
			INNER JOIN @vDataSet_SetCashLoanAssess tmp 				
				ON tmp.RowID = cla.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN											
			--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR('Deleted operation is not allowed', 16, 1);
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCashLoanAssess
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
