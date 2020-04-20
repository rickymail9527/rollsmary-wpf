SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetItemChoiceRelate]
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID	CHAR(1) = 'Y',
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'ItemChoiceRelate', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetItemChoiceRelate TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		ItemChoiceRID		BIGINT, 
		ItemChoiceDtlRID	BIGINT, 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetItemChoiceRelate
	(
	    RowID,
	    ItemChoiceRID,
	    ItemChoiceDtlRID,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID				= T.tmp.value('@RowID',				'BIGINT'), 
		ItemChoiceRID		= T.tmp.value('@ItemChoiceRID',		'BIGINT'), 
		ItemChoiceDtlRID	= T.tmp.value('@ItemChoiceDtlRID',  'BIGINT'), 
		UpdBy				= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT				= T.tmp.value('@UpdDT',				'DATETIME2(7)'),
		RecordState			= T.tmp.value('@RecordState',		'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetItemChoiceRelate))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetItemChoiceRelate WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.ItemChoiceRelate
					(
					    RowID,
					    ItemChoiceRID,
					    ItemChoiceDtlRID,
					    UpdBy,
					    UpdDT
					)
					SELECT
                        @sRowID,
                        ItemChoiceRID,
                        ItemChoiceDtlRID,
                        UpdBy,
                        @sUpdDt
					FROM
						@vDataSet_SetItemChoiceRelate 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetItemChoiceRelate SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetItemChoiceRelate where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						icr
					SET
						ItemChoiceRID = tmp.ItemChoiceRID,
						ItemChoiceDtlRID = tmp.ItemChoiceDtlRID
					FROM dbo.ItemChoiceRelate icr
					INNER JOIN @vDataSet_SetItemChoiceRelate tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = icr.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetItemChoiceRelate where wRowNum = @sLoopStart) = 'D' BEGIN
					
					DELETE icr
					FROM dbo.ItemChoiceRelate icr
					INNER JOIN @vDataSet_SetItemChoiceRelate tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = icr.RowID

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM @vDataSet_SetItemChoiceRelate
		END

	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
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
