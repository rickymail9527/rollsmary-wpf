SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranFoodOrder]
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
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
        @sThisTableName			VARCHAR(50) = 'PitTranFoodOrder', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranFoodOrder TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		OrderTranNo			VARCHAR(20), 
		AgentCodeIn			VARCHAR(14),
		CustType			VARCHAR(10), 
		CustReferRID		BIGINT, 
		CustName			NVARCHAR(50), 
		LocationName		NVARCHAR(500), -- updated on 16/04/2020
		RecStatus			CHAR(1), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranFoodOrder
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    OrderTranNo,
		AgentCodeIn,
	    CustType,
	    CustReferRID,
	    CustName,
	    LocationName, -- updated on 16/04/2020
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		CompNo			= T.tmp.value('@CompNo',		'INT'), 
		CageCodeIn		= T.tmp.value('@CageCodeIn',	'VARCHAR(14)'), 
		OrderTranNo		= T.tmp.value('@OrderTranNo',	'VARCHAR(20)'), 
		AgentCodeIn		= T.tmp.value('@AgentCodeIn',	'VARCHAR(14)'), 
		CustType		= T.tmp.value('@CustType',		'VARCHAR(10)'), 
		CustReferRID	= T.tmp.value('@CustReferRID',	'BIGINT'), 
		CustName		= T.tmp.value('@CustName',		'NVARCHAR(50)'), 
		LocationName	= T.tmp.value('@LocationName',	'NVARCHAR(500)'),  -- updated on 16/04/2020
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
        
        IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetPitTranFoodOrder SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetPitTranFoodOrder
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetPitTranFoodOrder SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.PitTranFoodOrder
			(
			    RowID,
			    CompNo,
			    CageCodeIn,
			    OrderTranNo,
				AgentCodeIn,
			    CustType,
			    CustReferRID,
			    CustName,
			    LocationName, -- updated on 16/04/2020
			    CrtTimestamp,
			    RecStatus,
			    UpdBy,
			    UpdDT
			)
			SELECT
                RowID,
                CompNo,
                CageCodeIn,
                OrderTranNo,
				AgentCodeIn,
                CustType,
                CustReferRID,
                CustName,
                LocationName, -- updated on 16/04/2020
				dbo.fnUTC8Now(),
                RecStatus,
                UpdBy,
                @sUpdDt
			FROM
				@vDataSet_SetPitTranFoodOrder
        END
        ELSE IF @pActionType = 'U' BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ptfo
            SET
				RecStatus = tmp.RecStatus, 
				UpdBy = tmp.UpdBy, 
				UpdDT = tmp.UpdDT
            FROM
            	dbo.PitTranFoodOrder ptfo
            INNER JOIN
            	@vDataSet_SetPitTranFoodOrder tmp ON ptfo.RowID = tmp.RowID
        END
        ELSE IF @pActionType = 'D' BEGIN

            SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
        END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM
        		@vDataSet_SetPitTranFoodOrder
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
