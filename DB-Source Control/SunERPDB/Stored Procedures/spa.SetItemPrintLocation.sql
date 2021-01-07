SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetItemPrintLocation]
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'ItemPrintLocation', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetItemPrintLocation TABLE(
		wRowNum						BIGINT IDENTITY(1, 1) PRIMARY KEY,
        OrderItemRID				BIGINT,
		CompNo						INT,
		FoodPrintLocSettingRID		BIGINT,
		UpdBy						BIGINT, 
		UpdDT						DATETIME2(7),
		RecordState					VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetItemPrintLocation
	(
	    OrderItemRID,
	    CompNo,
	    FoodPrintLocSettingRID,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		OrderItemRID			= T.tmp.value('@OrderItemRID',				'BIGINT'), 
		CompNo					= T.tmp.value('@CompNo',					'INT'), 
		FoodPrintLocSettingRID	= T.tmp.value('@FoodPrintLocSettingRID',	'BIGINT'), 
		UpdBy					= T.tmp.value('@UpdBy',						'BIGINT'), 
		UpdDT					= T.tmp.value('@UpdDT',						'DATETIME2(7)'),
		RecordState				= T.tmp.value('@RecordState',				'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@OrderItemRID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetItemPrintLocation))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetItemPrintLocation WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								

					INSERT INTO dbo.ItemPrintLocation
					(
					    OrderItemRID,
						CompNo,
						FoodPrintLocSettingRID,
						UpdBy,
						UpdDT
					)
					SELECT
                        OrderItemRID,
						CompNo,
						FoodPrintLocSettingRID,
						UpdBy,                  
                        @sUpdDt
					FROM
						@vDataSet_SetItemPrintLocation 
					WHERE 
						wRowNum = @sLoopStart

					

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetItemPrintLocation where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ipl
					SET
						ipl.FoodPrintLocSettingRID = tmp.FoodPrintLocSettingRID,
						ipl.UpdBy = tmp.UpdBy,
						ipl.UpdDT = @sUpdDt
					FROM dbo.ItemPrintLocation ipl
					INNER JOIN @vDataSet_SetItemPrintLocation tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.OrderItemRID = ipl.OrderItemRID
						AND tmp.CompNo = ipl.CompNo

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetItemPrintLocation where wRowNum = @sLoopStart) = 'D' BEGIN
					
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);

				END

				Set @sLoopStart = @sLoopStart + 1
	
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
