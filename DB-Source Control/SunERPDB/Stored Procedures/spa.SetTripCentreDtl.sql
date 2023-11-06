SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTripCentreDtl]
/*
	Description:
	************
	This SP is used to insert or update dbo.TripCentreDtl

	Remarks: 
	********
	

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
	@sThisTableName			VARCHAR(50) = 'TripCentreDtl', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetTripCentreDtl TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CrtTimestamp		DATETIME2(7),
		TripCentreRID		BIGINT,
		RefTable			VARCHAR(50),
		RefRID				BIGINT,
		RefNo				VARCHAR(50),
		RecType				VARCHAR(20),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);
	--SELECT
 --       RowID
	--FROM @vDataSet_SetTripCentreDtl
	--RETURN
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



	INSERT INTO @vDataSet_SetTripCentreDtl
	(
	    RowID, 
		CrtTimestamp,
		TripCentreRID,
		RefTable,
		RefRID,
		RefNo,
		RecType,
		RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID, 
		CrtTimestamp,
		TripCentreRID,
		RefTable,
		RefRID,
		RefNo,
		RecType,
		RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
		TripCentreRID BIGINT '$.TripCentreRID', 
		RefTable	NVARCHAR(50) '$.RefTable',
		RefRID BIGINT '$.RefRID', 
		RefNo	NVARCHAR(50) '$.RefNo',
		RecType	NVARCHAR(20) '$.RecType',
		RecStatus	CHAR(1) '$.RecStatus',
		UpdBy	BIGINT	'$.UpdBy',
		UpdDT	DATETIME2(7)	'$.UpdDT',
		RecordState	VARCHAR(1)	'$.RecordState'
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetTripCentreDtl))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetTripCentreDtl WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.TripCentreDtl
					(
					    RowID, 
						CrtTimestamp,
						TripCentreRID,
						RefTable,
						RefRID,
						RefNo,
						RecType,
						RecStatus,
						UpdBy,
						UpdDT
					)
					SELECT
						@sRowID,
					    @sUpdDT AS CrtTimestamp,
						TripCentreRID,
						RefTable,
						RefRID,
						RefNo,
						RecType,
						RecStatus,
						UpdBy,
						@sUpdDT AS UpdDT

					FROM
						@vDataSet_SetTripCentreDtl
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetTripCentreDtl SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetTripCentreDtl where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						tc
					SET	
						RecStatus = tmp.RecStatus,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDT

					FROM dbo.TripCentreDtl tc
					INNER JOIN @vDataSet_SetTripCentreDtl tmp 
						ON tmp.RowID = tc.RowID
					WHERE tmp.wRowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetTripCentreDtl where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
							tc
						SET
							RecStatus = 'T',
							UpdBy = tmp.UpdBy,
							UpdDT = @sUpdDT						
					FROM dbo.TripCentreDtl tc
						INNER JOIN @vDataSet_SetTripCentreDtl tmp 
						ON tmp.RowID = tc.RowID
					WHERE tmp.wRowNum = @sLoopStart 
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetTripCentreDtl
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
