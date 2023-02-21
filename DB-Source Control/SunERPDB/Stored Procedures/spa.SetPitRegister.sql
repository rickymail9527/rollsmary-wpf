SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitRegister]
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PitRegister', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0

	DECLARE @vDataSet_SetPitRegister TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		MacAddress			VARCHAR(100), 
		MachineName			NVARCHAR(100), 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitRegister
	(
	    RowID,
	    MacAddress,
	    MachineName,
	    CompNo,
	    CageCodeIn,
	    UpdBy,
	    UpdDT
	)
	 SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		MacAddress		= T.tmp.value('@MacAddress',	'VARCHAR(100)'), 
		MachineName		= T.tmp.value('@MachineName',	'NVARCHAR(100)'), 
		CompNo			= T.tmp.value('@CompNo',		'INT'), 
		CageCodeIn		= T.tmp.value('@CageCodeIn',	'VARCHAR(14)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL 
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
		
		-- Check Duplicate
		IF (SELECT COUNT(1)
			FROM dbo.PitRegister pr
			INNER JOIN @vDataSet_SetPitRegister vdsspr
				ON vdsspr.MacAddress = pr.MacAddress) > 0 AND @pActionType = 'I' BEGIN
			RAISERROR ('Duplicate record', 16, 1);
		END
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

        
        IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetPitRegister SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetPitRegister
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetPitRegister SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.PitRegister
			(
			    RowID,
			    MacAddress,
			    MachineName,
			    CompNo,
			    CageCodeIn,
			    UpdBy,
			    UpdDT
			)
			SELECT
                RowID,
                MacAddress,
                MachineName,
                CompNo,
                CageCodeIn,
                UpdBy,
                UpdDT
			FROM
				@vDataSet_SetPitRegister
        END
        ELSE IF @pActionType = 'U' BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				pr
            SET
				MachineName = tmp.MachineName, 
				CompNo = tmp.CompNo, 
				CageCodeIn = tmp.CageCodeIn, 
				UpdBy = tmp.UpdBy, 
				UpdDT = tmp.UpdDT
            FROM
            	dbo.PitRegister pr
            INNER JOIN
            	@vDataSet_SetPitRegister tmp ON pr.MacAddress = tmp.MacAddress
        END
        ELSE IF @pActionType = 'D' BEGIN        	
        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			UPDATE 
				pr
            SET
				MachineName = tmp.MachineName, 
				CompNo = 0, 
				CageCodeIn = '', 
				UpdBy = tmp.UpdBy, 
				UpdDT = tmp.UpdDT
            FROM
            	dbo.PitRegister pr
            INNER JOIN
            	@vDataSet_SetPitRegister tmp ON pr.MacAddress = tmp.MacAddress

            SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
        END

		-- Return RowID affected
		SELECT
        	RowID = RowID
        FROM
        	@vDataSet_SetPitRegister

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
        
		--SELECT 
        	SET @sErrorNum = ERROR_NUMBER()
            SET @sCatchErrorMessage = ERROR_MESSAGE()
            SET @xstate = XACT_STATE()
		    SET  @sProcedureName = OBJECT_NAME(@@PROCID)
		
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
                END;
            ELSE
                THROW;
        END CATCH;


END


GO
