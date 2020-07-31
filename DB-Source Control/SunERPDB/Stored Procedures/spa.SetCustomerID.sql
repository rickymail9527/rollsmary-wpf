SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerID]
	@pXML			XML,
    -- @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID CHAR(1),
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'CustomerID', -- For RowID
    	@sBeginTranCount		INT = 0,
        --@sRecCount				INT = 0,
        --@sRuningIndex			INT = 1,
		@sLoopStart				INT = 1,
        @sRowID					BIGINT = 0

	DECLARE @vDataSet_SetCustomerID TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CustomerRID			BIGINT, 		
		IDType				VARCHAR(10), 
		IDNo				VARCHAR(30), 
		IDNationality		VARCHAR(3), 
		IDName				NVARCHAR(50), 
		RecStatus			CHAR(1), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)

    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetCustomerID
	(
	    RowID,
		CustomerRID,
		IDType,
		IDNo,
		IDNationality,
		IDName,
		RecStatus,		
		UpdBy,
		UpdDT,
		RecordState			
	)
	 SELECT
		RowID			= T.tmp.value('@RowID',				'BIGINT'), 
		CustomerRID		= T.tmp.value('@CustomerRID',		'BIGINT'), 		 
		IDType			= T.tmp.value('@IDType',			'VARCHAR(10)'), 
		IDNo			= T.tmp.value('@IDNo',				'VARCHAR(30)'), 
		IDNationality	= T.tmp.value('@IDNationality',		'VARCHAR(3)'), 
		IDName			= T.tmp.value('@IDName',			'NVARCHAR(50)'), 
		RecStatus		= T.tmp.value('@RecStatus',			'CHAR(1)'), 
		UpdBy			= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',				'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'CHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END


		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCustomerID))
		BEGIN

			IF (SELECT RecordState FROM @vDataSet_SetCustomerID WHERE wRowNum = @sLoopStart) = 'I' BEGIN

				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				INSERT INTO dbo.CustomerID
				(
					RowID,
					CustomerRID,
					IDType,
					IDNo,
					IDNationality,
					IDName,
					RecStatus,		
					UpdBy,
					UpdDT
				)						
				SELECT							
                    @sRowID,
					CustomerRID,
					IDType,
					IDNo,
					IDNationality,
					IDName,
					RecStatus,		
					UpdBy,
					UpdDT                           
				FROM
					@vDataSet_SetCustomerID 
				WHERE 
					wRowNum = @sLoopStart
			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCustomerID where wRowNum = @sLoopStart) = 'U' BEGIN
				
				UPDATE 
					ci
				SET
					IDType = tmp.IDType, 
					IDNo = tmp.IDNo, 
					IDNationality = tmp.IDNationality, 
					IDName = tmp.IDName, 
					RecStatus = tmp.RecStatus, 
					UpdBy = tmp.UpdBy, 
					UpdDT = tmp.UpdDT
				FROM dbo.CustomerID ci
				INNER JOIN
            		@vDataSet_SetCustomerID tmp 
				ON tmp.RowID = ci.RowID 
				WHERE tmp.wRowNum = @sLoopStart 

			END
			ELSE IF (SELECT RecordState FROM @vDataSet_SetCustomerID where wRowNum = @sLoopStart) = 'D' BEGIN
				
				UPDATE 
					ci
				SET
					RecStatus = 'T', 
					UpdBy = tmp.UpdBy, 
					UpdDT = tmp.UpdDT
				FROM dbo.CustomerID ci
				INNER JOIN
            		@vDataSet_SetCustomerID tmp 
				ON tmp.RowID = ci.RowID 
				WHERE tmp.wRowNum = @sLoopStart 

			END

			Set @sLoopStart = @sLoopStart + 1
        END



		-- Return RowID affected
		IF @pIsReturnRID = 'Y' BEGIN
		SELECT
        	RowID = RowID
        FROM
        	@vDataSet_SetCustomerID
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
