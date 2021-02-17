SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlLitigate]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditControlLitigate

	Remarks: 
	********
	
	Example Exection:
	*****************
	 DECLARE @pErrCode INT,
	@pErrMsg NVARCHAR(200);
	EXEC spa.SetCreditControlLitigate @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
								@pJson = N'[{"RowID":0,"CompNo":10,"CageCodeIn":"1000000001","CrtTimestamp":"2020-03-01T00:00:00Z","AgentCodeIn":"2500030538","LitigateStartDate":"2020-03-01","LitigateEndDate":"2020-04-26","CaseLocation":"testing location","CaseRefNo":"A13532464","LitigateRemark":"testing LitigateRemark","LawFirm":"\u67d0\u67d0","LoanCertCurrCode":"HKD","LoanCertAmt":100000,"CaseInterestCurrCode":"HKD","CaseInterestAmt":20000,"RecStatus":"A","UpdBy":1000000333,"UpdDT":"2020-03-01T00:00:00Z","RecordState":"I"}]',                 -- nvarchar(max)
								@pMainCompNo = 10,             -- int
								@pIsReturnRID = 'Y',           -- char(1)
								@pErrCode = @pErrCode OUTPUT, -- int
								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	*/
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
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'CreditControlLitigate', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditControlLitigate TABLE(
		wRowNum					BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID					BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		CrtTimestamp			DATETIME2(7),
		AgentCodeIn				VARCHAR(14),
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
	    UpdDT					DATETIME2(7),
		RecordState				VARCHAR(1)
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


	INSERT INTO @vDataSet_SetCreditControlLitigate
	(
	    RowID,
		CompNo,
		CageCodeIn,
		CrtTimestamp,
		AgentCodeIn,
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
	    UpdDT,
	    RecordState
	)
	SELECT RowID,
		   CompNo,
		   CageCodeIn,
		   CrtTimestamp,
		   AgentCodeIn,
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
           UpdDT,
		   RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID					BIGINT			'$.RowID', 
		CompNo					INT				'$.CompNo', 
		CageCodeIn				VARCHAR(14)		'$.CageCodeIn', 
		CrtTimestamp			DATETIME2(7)	'$.CrtTimestamp',
		AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
		LitigateStartDate		DATE			'$.LitigateStartDate',
		LitigateEndDate			DATE			'$.LitigateEndDate',
		CaseLocation			NVARCHAR(200)	'$.CaseLocation',
		CaseRefNo				VARCHAR(50)		'$.CaseRefNo',
		LitigateRemark			NVARCHAR(2000)	'$.LitigateRemark',
		LawFirm					NVARCHAR(2000)	'$.LawFirm',
		LoanCertCurrCode		VARCHAR(3)		'$.LoanCertCurrCode',
		LoanCertAmt				NUMERIC(18,4)	'$.LoanCertAmt',
		CaseInterestCurrCode	VARCHAR(3)		'$.CaseInterestCurrCode',
		CaseInterestAmt			NUMERIC(18,4)	'$.CaseInterestAmt',
		RecStatus				CHAR(1)			'$.RecStatus',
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditControlLitigate))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditControlLitigate WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					INSERT INTO dbo.CreditControlLitigate
					(
					    RowID,
					    CompNo,
					    CageCodeIn,
					    CrtTimestamp,
					    AgentCodeIn,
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
                           vdssccld.CompNo,
                           vdssccld.CageCodeIn,
                           vdssccld.CrtTimestamp,
                           vdssccld.AgentCodeIn,
                           vdssccld.LitigateStartDate,
                           vdssccld.LitigateEndDate,
                           vdssccld.CaseLocation,
                           vdssccld.CaseRefNo,
                           vdssccld.LitigateRemark,
                           vdssccld.LawFirm,
                           vdssccld.LoanCertCurrCode,
                           vdssccld.LoanCertAmt,
                           vdssccld.CaseInterestCurrCode,
                           vdssccld.CaseInterestAmt,
                           vdssccld.RecStatus,
                           vdssccld.UpdBy,
                           vdssccld.UpdDT
						   FROM @vDataSet_SetCreditControlLitigate AS vdssccld
						   WHERE wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditControlLitigate SET RowID = @sRowID WHERE wRowNum = @sLoopStart
					

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlLitigate where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ccld
					SET
					   
					    LitigateStartDate = tmp.LitigateStartDate,
						LitigateEndDate = tmp.LitigateEndDate,
						CaseLocation = tmp.CaseLocation,
						CaseRefNo = tmp.CaseRefNo,
						LitigateRemark = tmp.LitigateRemark, 
						LawFirm = tmp.LawFirm, 
						LoanCertCurrCode = tmp.LoanCertCurrCode, 
						LoanCertAmt = tmp.LoanCertAmt, 
						CaseInterestCurrCode = tmp.CaseInterestCurrCode, 
						CaseInterestAmt = tmp.CaseInterestAmt, 
						RecStatus = tmp.RecStatus, 
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
					FROM dbo.CreditControlLitigate AS ccld 
					INNER JOIN @vDataSet_SetCreditControlLitigate AS tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ccld.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlLitigate where wRowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditControlLitigate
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
