SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCashLoanContactRecord]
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
		EXEC spa.SetCashLoanContactRecord @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
										  @pJson = N'[{"RowID":0,"ContactRID":10000000010000,"Extension":"08534003","ExtensionName":"08534003","Src":"08534003","Dst":"08534000","StartTime":"2019-09-25T13:33:59","Answer":"2019-09-25T13:34:01","EndTime":"2019-09-25T13:34:05","Duration":6,"Billsec":4,"Disposition":"ANSWERED","RecordFile":"08534000_08534003__20190925133359.ogg","Direct":"INCOMING","RecStatus":"A","UpdBy":1000000000,"RecordState":"I"}]',										  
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
		@sThisTableName			VARCHAR(50)		= 'CashLoanContactRecord', -- For RowID
		@sRowID					BIGINT			= 0,
		@sLoopStart				INT				= 1,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64);

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCashLoanContactRecord TABLE(
		RowNum			BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID			BIGINT,
		ContactRID		BIGINT,
		Extension		VARCHAR(20),
		ExtensionName	VARCHAR(20),
		Src				VARCHAR(20),
		Dst				VARCHAR(20),
		StartTime		DATETIME2(7),
		Answer			DATETIME2(7),
		EndTime			DATETIME2(7),
		Duration		INT,
		Billsec			INT,
		Disposition		VARCHAR(20),
		RecordFile		VARCHAR(1000),
		Direct			VARCHAR(20),
		RecStatus		VARCHAR(1),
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

	INSERT INTO @vDataSet_SetCashLoanContactRecord
	(
	    RowID,
	    ContactRID,
	    Extension,
	    ExtensionName,
	    Src,
	    Dst,
	    StartTime,
	    Answer,
	    EndTime,
	    Duration,
	    Billsec,
	    Disposition,
	    RecordFile,
	    Direct,
		RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		RowID,
        ContactRID,
        Extension,
        ExtensionName,
        Src,
        Dst,
        StartTime,
        Answer,
        EndTime,
        Duration,
        Billsec,
        Disposition,
        RecordFile,
        Direct,
        RecStatus,
        UpdBy,
        UpdDT,
        RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID',
		ContactRID		BIGINT			'$.ContactRID',
		Extension		VARCHAR(20)		'$.Extension',
		ExtensionName	VARCHAR(20)		'$.ExtensionName',
		Src				VARCHAR(20)		'$.Src',
		Dst				VARCHAR(20)		'$.Dst',
		StartTime		DATETIME2(7)	'$.StartTime',
		Answer			DATETIME2(7)	'$.Answer',
		EndTime			DATETIME2(7)	'$.EndTime',
		Duration		INT				'$.Duration',
		Billsec			INT				'$.Billsec',
		Disposition		VARCHAR(20)		'$.Disposition',
		RecordFile		VARCHAR(1000)	'$.RecordFile',
		Direct			VARCHAR(20)		'$.Direct',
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
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCashLoanContactRecord))
		BEGIN
			IF (SELECT RecordState FROM @vDataSet_SetCashLoanContactRecord WHERE RowNum = @sLoopStart) = 'I' 
			BEGIN								
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.CashLoanContactRecord
				(
				    RowID,
				    ContactRID,
				    Extension,
				    ExtensionName,
				    Src,
				    Dst,
				    StartTime,
				    Answer,
				    EndTime,
				    Duration,
				    Billsec,
				    Disposition,
				    RecordFile,
				    Direct,
				    RecStatus,
				    UpdBy,
				    UpdDT
				)
				SELECT 
                    @sRowID,
                    vdssclcr.ContactRID,
                    vdssclcr.Extension,
                    vdssclcr.ExtensionName,
                    vdssclcr.Src,
                    vdssclcr.Dst,
                    vdssclcr.StartTime,
                    vdssclcr.Answer,
                    vdssclcr.EndTime,
                    vdssclcr.Duration,
                    vdssclcr.Billsec,
                    vdssclcr.Disposition,
                    vdssclcr.RecordFile,
                    vdssclcr.Direct,
					vdssclcr.RecStatus,
                    vdssclcr.UpdBy,
                    @sUpdDt AS UpdDT
				FROM @vDataSet_SetCashLoanContactRecord vdssclcr
				WHERE RowNum = @sLoopStart

				UPDATE @vDataSet_SetCashLoanContactRecord SET RowID = @sRowID WHERE RowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanContactRecord where RowNum = @sLoopStart) = 'U' 
			BEGIN
				UPDATE 
					clcr
				SET
					clcr.ContactRID = tmp.ContactRID,
					clcr.Extension = tmp.Extension,
					clcr.ExtensionName = tmp.ExtensionName,
					clcr.Src = tmp.Src,
					clcr.Dst = tmp.Dst,
					clcr.StartTime = cast(tmp.StartTime AS DATETIME2(7)),
					clcr.Answer = cast(tmp.Answer AS DATETIME2(7)),
					clcr.EndTime = cast(tmp.EndTime AS DATETIME2(7)),
					clcr.Duration = tmp.Duration,
					clcr.Billsec = tmp.Billsec,
					clcr.Disposition = tmp.Disposition,
					clcr.RecordFile = tmp.RecordFile,
					clcr.Direct = tmp.Direct, 
					clcr.RecStatus = tmp.RecStatus,
					clcr.UpdBy = tmp.UpdBy,
					clcr.UpdDT = @sUpdDt
				FROM dbo.CashLoanContactRecord clcr
				INNER JOIN @vDataSet_SetCashLoanContactRecord tmp 
					ON tmp.RowNum = @sLoopStart 
					AND tmp.RowID = clcr.RowID
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCashLoanContactRecord where RowNum = @sLoopStart) = 'D' 
			BEGIN											
				UPDATE
					clcr
				SET 
					clcr.RecStatus = 'T'
				FROM dbo.CashLoanContactRecord clcr
				INNER JOIN #sDataSet_SetCreditControlContactRecord tmp 
					ON tmp.RowID = clcr.RowID
				WHERE tmp.RowNum = @sLoopStart 
			END

			Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCashLoanContactRecord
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
