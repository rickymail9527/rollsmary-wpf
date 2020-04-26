SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerPreference]
	@pXML				XML,
    @pMainCompNo		INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID CHAR(1),
    @pNonceToken		VARCHAR(64), 
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'CustomerPreference', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
		@sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetCustomerPreference TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CustomerRID			BIGINT, 
		PreferenceCode		VARCHAR(50), 
		PreferenceValue		NVARCHAR(1000), 
		RecStatus			CHAR(1), 
		CrtBy				BIGINT, 
		CrtDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetCustomerPreference
	(
	    RowID,
	    CustomerRID,
	    PreferenceCode,
	    PreferenceValue,
	    RecStatus,
	    CrtBy,
	    CrtDT,
	    UpdBy,
	    UpdDT,
	    RecordState
	)	
	SELECT
		RowID			= T.tmp.value('@RowID',				'BIGINT'), 
		CustomerRID		= T.tmp.value('@CustomerRID',		'BIGINT'), 
		PreferenceCode	= T.tmp.value('@PreferenceCode',	'VARCHAR(50)'), 
		PreferenceValue	= T.tmp.value('@PreferenceValue',	'NVARCHAR(1000)'), 
		RecStatus		= T.tmp.value('@RecStatus',			'CHAR(1)'), 
		CrtBy			= T.tmp.value('@CrtBy',				'BIGINT'), 
		CrtDT			= T.tmp.value('@CrtDT',				'DATETIME2(7)'), 
		UpdBy			= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',				'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',		'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
			IF EXISTS (SELECT 1 FROM @vDataSet_SetCustomerPreference WHERE RecordState = 'I' )
            BEGIN
				-- Set RowID by Sequence
                UPDATE @vDataSet_SetCustomerPreference SET RowID = 0 WHERE RecordState = 'I';
                SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetCustomerPreference;

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS ( SELECT 1 FROM @vDataSet_SetCustomerPreference WHERE RecordState = 'I' AND wRowNum = @sRuningIndex )
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                        UPDATE @vDataSet_SetCustomerPreference SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
                    END;
                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.CustomerPreference
                (
                    RowID,
                    CustomerRID,
                    PreferenceCode,
                    PreferenceValue,
                    RecStatus,
                    CrtBy,
                    CrtDT,
                    UpdBy,
                    UpdDT
                )
                SELECT
                    RowID,
                    CustomerRID,
                    PreferenceCode,
                    PreferenceValue,
                    RecStatus,
                    CrtBy,
                    @sUpdDt,
                    UpdBy,
                    @sUpdDt
                FROM @vDataSet_SetCustomerPreference
                WHERE RecordState = 'I';
            END;
			
            IF EXISTS ( SELECT 1 FROM @vDataSet_SetCustomerPreference WHERE RecordState = 'U' )
            BEGIN
                UPDATE cp
                SET
					CustomerRID = tmp.CustomerRID, 
					PreferenceCode = tmp.PreferenceCode, 
					PreferenceValue = tmp.PreferenceValue, 
					RecStatus = tmp.RecStatus, 
					CrtBy = tmp.CrtBy, 
					CrtDT = @sUpdDt, 
					UpdBy = tmp.UpdBy, 
					UpdDT = @sUpdDt
                FROM dbo.CustomerPreference cp
                INNER JOIN @vDataSet_SetCustomerPreference tmp 
					ON cp.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT 1 FROM @vDataSet_SetCustomerPreference WHERE RecordState = 'D' )
            BEGIN
                --;THROW 70002, 'Deleted operation is not allowed', 1;
                UPDATE cp
                SET 
					RecStatus = 'T',
                    UpdDt = @sUpdDt
                FROM dbo.CustomerPreference cp
                INNER JOIN @vDataSet_SetCustomerPreference tmp 
					ON cp.RowID = tmp.RowID
                WHERE tmp.RecordState = 'D';
            END;          

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

             --return RID
			 IF @pIsReturnRID = 'Y' BEGIN  
            SELECT RowID FROM @vDataSet_SetCustomerPreference
            END
    END TRY
    BEGIN CATCH
		DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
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
                END;
            ELSE
                THROW;
        END CATCH;

		   

END



GO
