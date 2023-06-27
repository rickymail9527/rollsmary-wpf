SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAssetProjectTranSection]
/*
	Description:
	************
	This SP is used to insert or update or delete AssetProjectTranSection	
	關聯借貸單不得update, 只能I/D
	Remarks: 
	********
	

	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

--DECLARE 	
--@pBaseJson		NVARCHAR(MAX) = '[{"TestMode":0,"NonceToken":""}]',
--@pJson			NVARCHAR(MAX) = '[{"AssetRid":10000000010024,"LoanAgentCodeIn":"1000010209","RecordState":"I"}]',
--@pMainCompNo	INT = 10,
--@pErrCode		INT = 0 ,
--@pErrMsg		NVARCHAR(200) 


	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'AssetProjectTranSection', -- For RowID
	@sRowID					BIGINT = 0,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64), -- added on 28/08/2019
	@sLoopStart				INT = 1

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	

	DECLARE @vDataSetAssetProjectTranSection TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		AssetRid			BIGINT,
		CrtTimestamp		datetime2(7),
		LoanAgentCodeIn		VARCHAR(14),
		IOURefNo			VARCHAR(15),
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



	INSERT INTO @vDataSetAssetProjectTranSection
	(
	    RowID,
	    AssetRid,
	    CrtTimestamp,
	    LoanAgentCodeIn,
	    IOURefNo,
		RecordState
	)
	SELECT
		RowID,
		AssetRid,
		CrtTimestamp,
		LoanAgentCodeIn,
		IOURefNo,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID',
		AssetRid			BIGINT			'$.AssetRid',
		CrtTimestamp		datetime2(7)	'$.CrtTimestamp',
		LoanAgentCodeIn		VARCHAR(14)		'$.LoanAgentCodeIn',
		IOURefNo			VARCHAR(15)		'$.IOURefNo',
		RecordState			VARCHAR(1)		'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSetAssetProjectTranSection AS vdsapts))
			BEGIN
				IF (SELECT RecordState FROM @vDataSetAssetProjectTranSection WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				INSERT INTO dbo.AssetProjectTranSection
				(
					RowID,
					AssetRid,
					CrtTimestamp,
					LoanAgentCodeIn,
					IOURefNo
				)
				SELECT 
					   @sRowID,
					   vdsapts.AssetRid,
					   @sUpdDt,
					   ISNULL(vdsapts.LoanAgentCodeIn, ''),
					   ISNULL(vdsapts.IOURefNo, '')
					   FROM @vDataSetAssetProjectTranSection AS vdsapts
					   WHERE wRowNum = @sLoopStart
			END

			ELSE IF (SELECT RecordState FROM @vDataSetAssetProjectTranSection  where wRowNum = @sLoopStart) = 'U' BEGIN	
				--只會update loanAgentCodeIn, IOURefNo沒有update function , 用I and D
				UPDATE apts
				SET LoanAgentCodeIn = vdsapts.LoanAgentCodeIn
				FROM dbo.AssetProjectTranSection apts
				INNER JOIN @vDataSetAssetProjectTranSection AS vdsapts
				ON apts.AssetRid = vdsapts.AssetRid		
				WHERE wRowNum = @sLoopStart
				AND apts.IOURefNo = ''
			END

			ELSE IF (SELECT RecordState FROM @vDataSetAssetProjectTranSection  where wRowNum = @sLoopStart) = 'D' BEGIN			

				DELETE apts 
				FROM dbo.AssetProjectTranSection AS apts
				INNER JOIN @vDataSetAssetProjectTranSection AS vdsapts
				ON apts.AssetRid = vdsapts.AssetRid	
				AND (apts.IOURefNo = vdsapts.IOURefNo OR ISNULL(vdsapts.IOURefNo, '') = '' )
				WHERE wRowNum = @sLoopStart
			END

			Set @sLoopStart = @sLoopStart + 1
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
