SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetReferrerID]
(
	@pBaseJson			NVARCHAR(MAX),
	@pJson				NVARCHAR(MAX),
    @pMainCompNo		INT,
	@pReturnResultSet	CHAR(1) = 'Y',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)

--DECLARE @pErrCode INT,
--        @pErrMsg NVARCHAR(200);
--EXEC spa.SetReferrerID @pBaseJson = N'{"TestMode":0,"NonceToken":""}',             -- nvarchar(max)
--                       @pJson = N'[{"RowID":10000000010003,"ReferrerProfileRID":"1","IDType":"HKID","IDNo":"A45468977","IDNationality":"CHN", "IDName":"Tom", "RecStatus":"A","UpdBy":1000000000, "RecordState": "D"}, 
--									{"RowID":10000000010000,"ReferrerProfileRID":"1","IDType":"CNID","IDNo":"A12345678","IDNationality":"CHN", "IDName":"陳大文", "RecStatus":"A","UpdBy":1000000000, "RecordState": "U"}
--									]',                 -- nvarchar(max)
--                       @pMainCompNo = 10,             -- int
--                       @pReturnResultSet = 'Y',           -- char(1)
--                       @pErrCode = @pErrCode OUTPUT, -- int
--                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
		@sBeginTranCount  INT			= 0,
		@sThisTableName   VARCHAR(50)	= 'ReferrerID', -- For RowID
		@sRowID           BIGINT		= 0,
		@sRecCount		  INT			= 0,
		@sCurrIndex       INT			= 1,
		@sUpdDt           DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode		  INT			= 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken	  VARCHAR(64);

	DECLARE @sBaseJsonDataTable TABLE(
		TestMode	INT, 
		NonceToken	VARCHAR(64)
	)

	DECLARE @vDataSet_SetReferrerID TABLE
	(
		RowNum			INT,
		RowID			BIGINT,
		ReferrerProfileRID		BIGINT,
		IDType			VARCHAR(10),
		IDNo			VARCHAR(30),
		IDNationality	VARCHAR(3),
		IDName			NVARCHAR(50),
		UpdBy			BIGINT,
		RecordState		VARCHAR(1)
	);

	-- Insert baseJson and Json into temp tables 
	INSERT INTO @sBaseJsonDataTable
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
	
	INSERT INTO @vDataSet_SetReferrerID
	(
		RowNum,
	    RowID,
	    ReferrerProfileRID,
	    IDType,
	    IDNo,
	    IDNationality,
	    IDName,
	    UpdBy,
		RecordState
	)
	SELECT
		RowNum = ROW_NUMBER() OVER (ORDER BY RowID),
		RowID,
	    ReferrerProfileRID,
	    IDType,
	    IDNo,
	    IDNationality,
	    IDName,
	    UpdBy,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID					BIGINT			'$.RowID',
		ReferrerProfileRID		BIGINT			'$.ReferrerProfileRID',
		IDType					VARCHAR(10)		'$.IDType',
		IDNo					VARCHAR(30)		'$.IDNo',
		IDNationality			VARCHAR(3)		'$.IDNationality',
		IDName					NVARCHAR(50)	'$.IDName',
		UpdBy					BIGINT			'$.UpdBy',
		RecordState				VARCHAR(1)		'$.RecordState'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	
	BEGIN TRY
		IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END

		SELECT @sTestMode = TestMode FROM @sBaseJsonDataTable

		IF EXISTS (SELECT 1 FROM @vDataSet_SetReferrerID WHERE RecordState = 'I')
		BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetReferrerID
			SET RowID = 0 WHERE RecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetReferrerID

			WHILE @sCurrIndex <= @sRecCount BEGIN
					IF EXISTS ( SELECT 1 FROM @vDataSet_SetReferrerID
								WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
						UPDATE @vDataSet_SetReferrerID
						SET RowID = @sRowID WHERE RowNum = @sCurrIndex
					END
				SET @sCurrIndex = @sCurrIndex + 1;
			END	

			INSERT INTO dbo.ReferrerID
			(
				RowID,
				CrtTimestamp,
				ReferrerProfileRID,
				IDType,
				IDNo,
				IDNationality,
				IDName,
				UpdBy,
				UpdDT
			)
			SELECT
			   RowID,
			   @sUpdDt AS CrtTimestamp,
			   vdssrid.ReferrerProfileRID,
			   vdssrid.IDType,
			   vdssrid.IDNo,
			   vdssrid.IDNationality,
			   vdssrid.IDName,
			   vdssrid.UpdBy,
			   @sUpdDt AS UpdDT
			FROM @vDataSet_SetReferrerID vdssrid
			WHERE vdssrid.RecordState = 'I'
		END
		
		IF EXISTS (SELECT 1 FROM @vDataSet_SetReferrerID WHERE RecordState = 'U')		
		BEGIN
			UPDATE 
			  reid
			SET
				reid.RowID = tmp.RowID,
				reid.ReferrerProfileRID = tmp.ReferrerProfileRID,
				reid.IDType = tmp.IDType,
				reid.IDNo = tmp.IDNo,
				reid.IDNationality = tmp.IDNationality,
				reid.IDName = tmp.IDName,
				reid.UpdBy = tmp.UpdBy,
				reid.UpdDT = @sUpdDt
			FROM dbo.ReferrerID reid
			INNER JOIN @vDataSet_SetReferrerID tmp
				ON tmp.ReferrerProfileRID = reid.ReferrerProfileRID AND tmp.RowID = reid.RowID
			WHERE tmp.RecordState = 'U' 
		END
		
		IF EXISTS (SELECT 1 FROM @vDataSet_SetReferrerID WHERE RecordState = 'D')
		BEGIN
			UPDATE 
			  reid
			SET
			  reid.RecStatus = 'T',
			  reid.UpdBy = tmp.UpdBy,
			  reid.UpdDT = @sUpdDt
			FROM dbo.ReferrerID reid
			INNER JOIN @vDataSet_SetReferrerID tmp
				ON tmp.ReferrerProfileRID = reid.ReferrerProfileRID AND tmp.RowID = reid.RowID
			WHERE tmp.RecordState = 'D' 
		END

		-- Return RowID affected
		IF (@pReturnResultSet = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetReferrerID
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
