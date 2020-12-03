SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanLitigate]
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
		EXEC spa.SetCashLoanLitigate @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
									 @pJson = N'{"RowID":0,"RefNo":"A146156","LitigateStartDate":"2020-05-01","CaseLocation":"澳門","CaseRefNo":"CIA-63546854-12-Z","LitigateRemark":"唔還錢3年","LawFirm":"澳門律師樓","LoanCertCurrCode":"HKD","LoanCertAmt":20000000,"CaseInterestCurrCode":"HKD","CaseInterestAmt":5000000,"RecStatus":"A","UpdBy":1000000124,"UpdDT":"2020-05-22T19:05:22.6624143"}',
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
		@sBeginTranCount		INT = 0,
		@sThisTableName			VARCHAR(50) = 'CashLoanLitigate', -- For RowID
		@sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64); 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanLitigate TABLE(
		RowID					BIGINT, 
		RefNo					VARCHAR(15),
		LitigateStartDate		DATE, 
		LitigateEndDate			DATE, 
		CaseLocation			NVARCHAR(200), 
		CaseRefNo				VARCHAR(50), 
		LitigateRemark			NVARCHAR(2000), 
		LawFirm					NVARCHAR(2000), 
		LoanCertCurrCode		VARCHAR(3), 
		LoanCertAmt				NUMERIC(18,4), 
		CaseInterestCurrCode	VARCHAR(3), 
		CaseInterestAmt			NUMERIC(18,4), 
		RecStatus				CHAR(1), 
		UpdBy					BIGINT, 
		UpdDT					DATETIME2(7)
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

	INSERT INTO @vDataSet_SetCashLoanLitigate
	(
	    RowID,
	    RefNo,
	    LitigateStartDate,
	    LitigateEndDate,
	    CaseLocation,
	    CaseRefNo,
	    LitigateRemark,
	    LawFirm,
	    LoanCertCurrCode,
	    LoanCertAmt,
	    CaseInterestCurrCode,
	    CaseInterestAmt,
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID,
        RefNo,
        LitigateStartDate,
        LitigateEndDate,
        CaseLocation,
        CaseRefNo,
        LitigateRemark,
        LawFirm,
        LoanCertCurrCode,
        LoanCertAmt,
        CaseInterestCurrCode,
        CaseInterestAmt,
        RecStatus,
        UpdBy,
        UpdDT
	FROM OPENJSON(@pJson) WITH (
		RowID						BIGINT			'$.RowID', 
		RefNo						VARCHAR(15)		'$.RefNo',
		LitigateStartDate			DATE			'$.LitigateStartDate', 
		LitigateEndDate				DATE			'$.LitigateEndDate', 
		CaseLocation				NVARCHAR(200)	'$.CaseLocation', 
		CaseRefNo					VARCHAR(50)		'$.CaseRefNo', 
		LitigateRemark				NVARCHAR(2000)	'$.LitigateRemark', 
		LawFirm						NVARCHAR(2000)	'$.LawFirm', 
		LoanCertCurrCode			VARCHAR(3)		'$.LoanCertCurrCode', 
		LoanCertAmt					NUMERIC(18,4)	'$.LoanCertAmt', 
		CaseInterestCurrCode		VARCHAR(3)		'$.CaseInterestCurrCode', 
		CaseInterestAmt				NUMERIC(18,4)	'$.CaseInterestAmt', 
		RecStatus					CHAR(1)			'$.RecStatus', 
		UpdBy						BIGINT			'$.UpdBy', 
		UpdDT						DATETIME2(7)	'$.UpdDT'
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
			
			INSERT INTO dbo.CashLoanLitigate
			(
			    RowID,
			    RefNo,
			    CrtTimestamp,
			    LitigateStartDate,
			    LitigateEndDate,
			    CaseLocation,
			    CaseRefNo,
			    LitigateRemark,
			    LawFirm,
			    LoanCertCurrCode,
			    LoanCertAmt,
			    CaseInterestCurrCode,
			    CaseInterestAmt,
			    RecStatus,
			    UpdBy,
			    UpdDT
			)
			SELECT 
				@sRowID,
                vdsscll.RefNo,
				@sUpdDt AS CrtTimestamp,
                vdsscll.LitigateStartDate,
                vdsscll.LitigateEndDate,
                vdsscll.CaseLocation,
                vdsscll.CaseRefNo,
                vdsscll.LitigateRemark,
                vdsscll.LawFirm,
                vdsscll.LoanCertCurrCode,
                vdsscll.LoanCertAmt,
                vdsscll.CaseInterestCurrCode,
                vdsscll.CaseInterestAmt,
                vdsscll.RecStatus,
                vdsscll.UpdBy,
                @sUpdDt AS UpdDT
			FROM @vDataSet_SetCashLoanLitigate vdsscll

			UPDATE vdsscll SET vdsscll.RowID = @sRowID FROM @vDataSet_SetCashLoanLitigate vdsscll
		END;
        ELSE IF @pActionType = 'U'
        BEGIN	
			UPDATE cll
			SET
				cll.LitigateStartDate = tmp.LitigateStartDate, 
				cll.LitigateEndDate = tmp.LitigateEndDate, 
				cll.CaseLocation = tmp.CaseLocation, 
				cll.CaseRefNo = tmp.CaseRefNo, 
				cll.LitigateRemark = tmp.LitigateRemark, 
				cll.LawFirm = tmp.LawFirm, 
				cll.LoanCertCurrCode = tmp.LoanCertCurrCode, 
				cll.LoanCertAmt = tmp.LoanCertAmt, 
				cll.CaseInterestCurrCode = tmp.CaseInterestCurrCode, 
				cll.CaseInterestAmt = tmp.CaseInterestAmt, 
				cll.RecStatus = tmp.RecStatus, 
				cll.UpdBy = tmp.UpdBy,
				cll.UpdDT = @sUpdDt
			FROM dbo.CashLoanLitigate cll
			INNER JOIN @vDataSet_SetCashLoanLitigate tmp
				ON tmp.RowID = cll.RowID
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
			FROM @vDataSet_SetCashLoanLitigate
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
