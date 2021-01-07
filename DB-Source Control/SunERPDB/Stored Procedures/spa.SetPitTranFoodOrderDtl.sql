SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranFoodOrderDtl]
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
        @sThisTableName			VARCHAR(50) = 'PitTranFoodOrderDtl', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranFoodOrderDtl TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		PitTranFoodOrderRID BIGINT, 
		OrderItemRID		BIGINT, 
		Qty					INT, 
		Amt					NUMERIC(18,4), 
		Remark				NVARCHAR(50), 
		RecStatus			CHAR(1),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranFoodOrderDtl
	(
	    RowID,
	    PitTranFoodOrderRID,
	    OrderItemRID,
	    Qty,
	    Amt,
	    Remark,
		RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID					= T.tmp.value('@RowID',					'BIGINT'), 
		PitTranFoodOrderRID		= T.tmp.value('@PitTranFoodOrderRID',	'BIGINT'), 
		OrderItemRID			= T.tmp.value('@OrderItemRID',			'BIGINT'), 
		Qty						= T.tmp.value('@Qty',					'INT'), 
		Amt						= T.tmp.value('@Amt',					'NUMERIC(18, 4)'), 
		Remark					= T.tmp.value('@Remark',				'NVARCHAR(50)'), 
		RecStatus				= T.tmp.value('@RecStatus',				'CHAR(1)'), 
		UpdBy					= T.tmp.value('@UpdBy',					'BIGINT'), 
		UpdDT					= T.tmp.value('@UpdDT',					'DATETIME2(7)'),
		RecordState				= T.tmp.value('@RecordState',			'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranFoodOrderDtl))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranFoodOrderDtl WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranFoodOrderDtl
					(
					    RowID,
					    PitTranFoodOrderRID,
					    OrderItemRID,
					    Qty,
					    Amt,
					    Remark,
						RecStatus,
					    UpdBy,
					    UpdDT
					)
					SELECT
                        @sRowID,
                        PitTranFoodOrderRID,
                        OrderItemRID,
                        Qty,
                        Amt,
                        Remark,
						RecStatus,
                        UpdBy,                       
                        @sUpdDt
					FROM
						@vDataSet_SetPitTranFoodOrderDtl 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetPitTranFoodOrderDtl SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranFoodOrderDtl where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE ptfod
					SET ptfod.RecStatus = vdssptfod.RecStatus,
					ptfod.UpdDT = vdssptfod.UpdDT,
					ptfod.UpdBy = vdssptfod.UpdBy
					FROM dbo.PitTranFoodOrderDtl ptfod
					INNER JOIN @vDataSet_SetPitTranFoodOrderDtl AS vdssptfod
					ON vdssptfod.RowID = ptfod.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranFoodOrderDtl where wRowNum = @sLoopStart) = 'D' BEGIN
											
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
			FROM @vDataSet_SetPitTranFoodOrderDtl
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
