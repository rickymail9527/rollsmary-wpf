SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditGroup]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditGroup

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
	@sThisTableName			VARCHAR(50) = 'CreditGroup', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditGroup TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT,
		CrtTimestamp		DATETIME2(7),
		RecStatus			char(1),	
		GroupName			nvarchar(100),	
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


	INSERT INTO @vDataSet_SetCreditGroup
	(
	    RowID,
	    CrtTimestamp,
	    RecStatus,
	    GroupName,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT RowID,
		   CrtTimestamp,
		   RecStatus,
		   GroupName,
		   UpdBy,
		   UpdDT,
		   RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
		RecStatus	CHAR(1) '$.RecStatus',
		GroupName nvarchar(100) '$.GroupName',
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditGroup))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditGroup WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					INSERT INTO dbo.CreditGroup
					(
					    RowID,
					    CrtTimestamp,
					    RecStatus,
					    GroupName,
					    UpdBy,
					    UpdDT
					)	
					SELECT 
                           @sRowID,
                           vdssccld.CrtTimestamp,
						   vdssccld.RecStatus,
                           vdssccld.GroupName,
                           vdssccld.UpdBy,
                           @sUpdDt
						   FROM @vDataSet_SetCreditGroup AS vdssccld
						   WHERE wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditGroup SET RowID = @sRowID WHERE wRowNum = @sLoopStart
					

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditGroup where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						cg
					SET				   
					    RecStatus = tmp.RecStatus,
					    GroupName = tmp.GroupName,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
					FROM dbo.CreditGroup AS cg 
					INNER JOIN @vDataSet_SetCreditGroup AS tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cg.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditGroup where wRowNum = @sLoopStart) = 'D' BEGIN
					
					--Group內冇Agent先俾del
					IF (SELECT COUNT(1) FROM @vDataSet_SetCreditGroup AS vdsscg
						INNER JOIN dbo.CreditGroupAgent AS cga
						ON cga.GroupRID = vdsscg.RowID
						WHERE cga.RecStatus = 'A'
						) > 0 BEGIN
						SET @pErrCode = 1;
						SET @pErrMsg = N'此分類尚有户口, 不能刪除';
						RAISERROR(@pErrMsg, 11, 1);
						END

					UPDATE 
						cg
					SET				   					   
					    RecStatus = 'T',
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDt
					FROM dbo.CreditGroup AS cg 
					INNER JOIN @vDataSet_SetCreditGroup AS tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cg.RowID

				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditGroup AS vdsscga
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
