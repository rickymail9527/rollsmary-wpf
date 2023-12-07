SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessCreditControlLitigate]
/*
	Description:
	************
	版面 :  訴訟(聯絡紀錄更新入面) 
			

	

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pLitigateJson		NVARCHAR(MAX),
	@pLitigateDtlJson	NVARCHAR(MAX),
	@pMainCompNo	INT,
	--@pIsReturnRID	CHAR(1),
	@pUpdBy			BIGINT,
	@pUpdDT			DATETIME2(7),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN



	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT,
	*/

	--   DECLARE
	--@pBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
	--@pLitigateJson		NVARCHAR(MAX) = N'[{"RowID":0,"CompNo":10,"CageCodeIn":"1000000001","AgentCodeIn":"1000010182","LitigateStartDate":"2020-05-10","CaseLocation":"testing location","CaseRefNo":"A13532464","LitigateRemark":"testing LitigateRemark","LawFirm":"某某","LoanCertCurrCode":"HKD","LoanCertAmt":10000,"CaseInterestCurrCode":"HKD","CaseInterestAmt":800000,"RecStatus":"A","RecordState":"I"}]',
	--@pLitigateDtlJson	NVARCHAR(MAX) = N'[]',
	--@pMainCompNo	INT = 10,
	--@pUpdBy			BIGINT = 1000000001,
	--@pUpdDT			DATETIME2(7) ='0001-01-01 00:00:00 +00:00',
 --   @pErrCode		INT = 0 ,
 --   @pErrMsg		NVARCHAR(200) = ''

	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount			INT = 0,
	@sTestMode					INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken				VARCHAR(64) ,
	@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
	@sRefIOUJson				NVARCHAR(MAX) = '',
	@sJson						NVARCHAR(MAX),
	@sLitigateRowID				BIGINT = 0

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	--訢訟
	DECLARE @vDataSet_SetCreditControlLitigate TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID					BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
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
		RecordState				VARCHAR(1)		
	);

	--訢訟Dtl
	DECLARE @vDataSet_SetCreditControlLitigateDtl TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		CreditLitigateRID	BIGINT,
		RecDate				DATE,
		RecRemark  			NVARCHAR(2000),
		RecStatus			CHAR(1),
		RecordState			VARCHAR(1)	
	);

	CREATE TABLE #sLitigateRowID (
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
	
	INSERT INTO @vDataSet_SetCreditControlLitigate
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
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
	    RecordState
	)
	SELECT 
           RowID,
           CompNo,
           CageCodeIn,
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
           RecordState 
	FROM OPENJSON(@pLitigateJson) WITH (
		RowID				BIGINT			'$.RowID',
		CompNo				INT				'$.CompNo',
		CageCodeIn			VARCHAR(14)		'$.CageCodeIn',
		AgentCodeIn			varchar(14)		'$.AgentCodeIn',
		LitigateStartDate	date			'$.LitigateStartDate',
		LitigateEndDate     date			'$.LitigateEndDate', 
		CaseLocation		nvarchar(200)	'$.CaseLocation',
		CaseRefNo			varchar(50)		'$.CaseRefNo',
		LitigateRemark		nvarchar(2000)	'$.LitigateRemark',
		LawFirm				nvarchar(2000)	'$.LawFirm',
		LoanCertCurrCode	varchar(3)		'$.LoanCertCurrCode',
		LoanCertAmt			NUMERIC(18,4)	'$.LoanCertAmt',
		CaseInterestCurrCode varchar(3)		'$.CaseInterestCurrCode',
		CaseInterestAmt		NUMERIC(18,4)	'$.CaseInterestAmt',
		RecStatus			char(1)			'$.RecStatus',
		RecordState			char(1)			'$.RecordState'
	)

	INSERT INTO @vDataSet_SetCreditControlLitigateDtl
	(
	    RowID,
	    CreditLitigateRID,
	    RecDate,
	    RecRemark,
		RecStatus,
	    RecordState
	)
	SELECT
		RowID,
	    CreditLitigateRID,
	    RecDate,
	    RecRemark,
		RecStatus,
	    RecordState
	FROM OPENJSON(@pLitigateDtlJson) WITH (
		RowID				BIGINT			'$.RowID',
		CreditLitigateRID	BIGINT			'$.CreditLitigateRID',	
		RecDate				DATE			'$.RecDate', 
		RecRemark			NVARCHAR(2000)	'$.RecRemark',
		RecStatus			CHAR(1)			'$.RecStatus',
		RecordState			char(1)			'$.RecordState'
	)
	WHERE RowID IS NOT NULL

	

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

			IF 
			(	SELECT COUNT(1) 
				FROM  @vDataSet_SetCreditControlLitigate AS vdssccld 				
			) > 0 BEGIN

			SET @sJson = ''
			SELECT @sJson =
			( SELECT 
                 RowID,
                 CompNo,
                 CageCodeIn,
				 @snow AS CrtTimestamp,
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
                 @pUpdBy AS UpdBy,
                 @pUpdDT AS UpdDT,
                 RecordState FROM @vDataSet_SetCreditControlLitigate
			FOR JSON PATH, INCLUDE_NULL_VALUES)
		


			INSERT INTO #sLitigateRowID
			(
			    RowID
			)
			EXEC spa.SetCreditControlLitigate @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                  @pJson = @sJson,                 -- nvarchar(max)
			                                  @pMainCompNo = @pMainCompNo,             -- int
			                                  @pIsReturnRID = 'Y',           -- char(1)
			                                  @pErrCode = @pErrCode OUTPUT, -- int
			                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
				BEGIN					
					RAISERROR(@pErrMsg, 16, 1);				
				END;	
			
			SELECT @sLitigateRowID = slri.RowID
			FROM #sLitigateRowID AS slri

			END

			
			
			IF ISNULL(@sLitigateRowID, 0) = 0 AND 
			(SELECT COUNT(1) FROM @vDataSet_SetCreditControlLitigateDtl WHERE ISNULL(CreditLitigateRID, 0) = 0) 
			> 0
			BEGIN 
				SET @pErrCode = 1;
				SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
				RAISERROR(@pErrMsg, 11, 1);
			END 
			IF 
			(	SELECT COUNT(1) 
				FROM  @vDataSet_SetCreditControlLitigateDtl AS vdssccld 				
			) > 0 BEGIN

			
			UPDATE  vdssccld
			SET
			vdssccld.CreditLitigateRID = @sLitigateRowID
			FROM @vDataSet_SetCreditControlLitigateDtl vdssccld
			WHERE vdssccld.CreditLitigateRID = 0 
			END

			
			SET @sJson = ''
			SELECT @sJson =
			( SELECT 
					 RowID,
					 CreditLitigateRID,
					 @snow AS CrtTimestamp,
					 RecDate,
					 RecRemark,
					 RecStatus,
					 @pUpdBy AS UpdBy,
					 @pUpdDT AS UpdDT,
					 RecordState FROM @vDataSet_SetCreditControlLitigateDtl
				FOR JSON PATH, INCLUDE_NULL_VALUES)
		
			EXEC spa.SetCreditControlLitigateDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                     @pJson = @sJson,                 -- nvarchar(max)
			                                     @pMainCompNo = @pMainCompNo,             -- int
			                                     @pIsReturnRID = 'N',           -- char(1)
			                                     @pErrCode = @pErrCode OUTPUT, -- int
			                                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	

	
		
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
		--SELECT @pErrMsg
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


	IF OBJECT_ID('tempdb..#sLitigateRowID') IS NOT NULL
        DROP TABLE #sLitigateRowID;

END
GO
