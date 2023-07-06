SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRequestDtl]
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
        @sThisTableName			VARCHAR(50) = 'PitTranRequestDtl', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranRequestDtl TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		PitTranRequestRID	BIGINT, 
		ShowType			VARCHAR(5),
		RollTranNo			VARCHAR(14), 
		RollType			VARCHAR(20),
		ReferNo				VARCHAR(30), 
		CurrCode			VARCHAR(3), 
		Amt					NUMERIC(18,4), 
		ToAgentCodeIn		VARCHAR(14),
		SettleUUID			VARCHAR(30), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		IsEdited			VARCHAR(1),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranRequestDtl
	(
	    RowID,
	    PitTranRequestRID,
	    ShowType,
	    RollTranNo,
		RollType,
	    ReferNo,
	    CurrCode,
	    Amt,
		ToAgentCodeIn,
	    SettleUUID,
	    UpdBy,
	    UpdDT,
		IsEdited,
	    RecordState
	)
	SELECT
		RowID				= T.tmp.value('@RowID',				'BIGINT'), 
		PitTranRequestRID	= T.tmp.value('@PitTranRequestRID', 'BIGINT'), 
		ShowType			= T.tmp.value('@ShowType',			'VARCHAR(5)'), 
		RollTranNo			= T.tmp.value('@RollTranNo',		'VARCHAR(14)'), 
		RollType			= T.tmp.value('@RollType',			'VARCHAR(20)'),
		ReferNo				= T.tmp.value('@ReferNo',			'VARCHAR(30)'), 
		CurrCode			= T.tmp.value('@CurrCode',			'VARCHAR(3)'), 
		Amt					= T.tmp.value('@Amt',				'NUMERIC(18,4)'), 
		ToAgentCodeIn		= T.tmp.value('@ToAgentCodeIn',		'VARCHAR(14)'), 
		SettleUUID			= T.tmp.value('@SettleUUID',		'VARCHAR(30)'), 
		UpdBy				= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT				= T.tmp.value('@UpdDT',				'DATETIME2(7)'),
		IsEdited            =  T.tmp.value('@IsEdited',			'varchar(1)'),
		RecordState			= T.tmp.value('@RecordState',		'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranRequestDtl))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranRequestDtl WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranRequestDtl
					(
					    RowID,
					    PitTranRequestRID,
					    ShowType,
					    RollTranNo,
						RollType,
					    ReferNo,
					    CurrCode,
					    Amt,
						ToAgentCodeIn,
					    SettleUUID,
					    UpdBy,
					    UpdDT,
						IsEdited
					)
					SELECT
                        @sRowID,
                        PitTranRequestRID,
						ShowType,
                        RollTranNo,
						RollType,
                        ReferNo,
                        CurrCode,
                        Amt,
						ToAgentCodeIn,
						SettleUUID,
                        UpdBy,                        
                        @sUpdDt,
						ISNULL(IsEdited,'N')
					FROM
						@vDataSet_SetPitTranRequestDtl 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetPitTranRequestDtl SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranRequestDtl where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ptr
					SET
						
						ShowType = tmp.ShowType,
						RollType = tmp.RollType,
						ReferNo = tmp.ReferNo,
						CurrCode = tmp.CurrCode,
						Amt = tmp.Amt,
						ptr.ToAgentCodeIn = tmp.ToAgentCodeIn,
						SettleUUID = tmp.SettleUUID,
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt,
						IsEdited=ISNULL(tmp.IsEdited,ptr.IsEdited)
					FROM dbo.PitTranRequestDtl ptr
					INNER JOIN @vDataSet_SetPitTranRequestDtl tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptr.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranRequestDtl where wRowNum = @sLoopStart) = 'D' BEGIN
											
					--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
        			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM @vDataSet_SetPitTranRequestDtl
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
