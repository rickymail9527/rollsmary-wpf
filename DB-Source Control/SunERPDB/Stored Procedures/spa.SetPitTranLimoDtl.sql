SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranLimoDtl]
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
        @sThisTableName			VARCHAR(50) = 'PitTranLimoDtl', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranLimoDtl TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		PitTranLimoRID		BIGINT, 
		SeqNo				INT, 
		PointName			NVARCHAR(200), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranLimoDtl
	(
	    RowID,
	    PitTranLimoRID,
	    SeqNo,
	    PointName,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID				= T.tmp.value('@RowID',				'BIGINT'), 
		PitTranLimoRID		= T.tmp.value('@PitTranLimoRID',	'BIGINT'), 
		SeqNo				= T.tmp.value('@SeqNo',				'INT'), 
		PointName			= T.tmp.value('@PointName',			'NVARCHAR(200)'), 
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranLimoDtl))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranLimoDtl WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranLimoDtl
					(
					    RowID,
					    PitTranLimoRID,
					    SeqNo,
					    PointName,
					    UpdBy,
					    UpdDT
					)
					SELECT
                        @sRowID,
                        PitTranLimoRID,
                        SeqNo,
                        PointName,
                        UpdBy,                     
                        @sUpdDt
					FROM
						@vDataSet_SetPitTranLimoDtl 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetPitTranLimoDtl SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranLimoDtl where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ptld
					SET 
						SeqNo = tmp.SeqNo, 
						PointName = tmp.PointName, 
						UpdBy = tmp.UpdBy, 
						UpdDT = @sUpdDt
					FROM dbo.PitTranLimoDtl ptld
					INNER JOIN @vDataSet_SetPitTranLimoDtl tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptld.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranLimoDtl where wRowNum = @sLoopStart) = 'D' BEGIN

        			DELETE ptld
					FROM dbo.PitTranLimoDtl ptld
					INNER JOIN @vDataSet_SetPitTranLimoDtl tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptld.RowID

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM @vDataSet_SetPitTranLimoDtl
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
