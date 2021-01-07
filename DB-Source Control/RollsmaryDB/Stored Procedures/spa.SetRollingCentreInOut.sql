SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetRollingCentreInOut]
	@pXML				XML,
    @pMainCompNo		INT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken		VARCHAR(64), 
	@pReturnResultSet	CHAR(1) = 'N',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'eRollingCentreInOut', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	--SELECT @sRowID AS RowID
	--RETURN

	DECLARE @vDataSet_SetRollingCentreInOut TABLE
	(
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		wCurDateTime DATETIME2(7),
		wBatchGuid VARCHAR(30),
		wGuid VARCHAR(30),
		wTranNo	VARCHAR(14),
		wInOutType VARCHAR(5),
		wAmount NUMERIC(18,4),
		wRemark NVARCHAR(500),
		wUpdDt DATETIME2(7),
		wUpdBy BIGINT,
		wStatus CHAR(1),
		RecordState VARCHAR(1)
	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetRollingCentreInOut
	(
	    RowID,
		wCurDateTime,
	    wBatchGuid,
		wGuid,
		wTranNo,
	    wInOutType,
	    wAmount,
	    wRemark,
	    wUpdDt,
	    wUpdBy,
		wStatus,
		RecordState
	)
	SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
		   wCurDateTime = T.tmp.value('@wCurDateTime', 'DATETIME2(7)'),
		   wBatchGuid = T.tmp.value('@wBatchGuid', 'VARCHAR(30)'),
		   wGuid = T.tmp.value('@wGuid','VARCHAR(30)'),
		   wTranNo = T.tmp.value('@wTranNo', 'VARCHAR(14)'),
		   wInOutType = T.tmp.value('@wInOutType', 'VARCHAR(5)'),
		   wAmount = T.tmp.value('@wAmount', 'NUMERIC(18,4)'),
		   wRemark = T.tmp.value('@wRemark', 'NVARCHAR(500)'),
		   wUpdDt = T.tmp.value('@wUpdDt', 'DATETIME2(7)'),
		   wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT'),
		   wStatus = T.tmp.value('@wStatus', 'CHAR(1)'),
		   RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
	FROM @pXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;




	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
        
       IF EXISTS (SELECT 1 FROM @vDataSet_SetRollingCentreInOut WHERE RecordState = 'I') BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetRollingCentreInOut SET RowID = 0 WHERE RecordState = 'I';;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetRollingCentreInOut
		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM @vDataSet_SetRollingCentreInOut WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE @vDataSet_SetRollingCentreInOut SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;  
			
			
			INSERT INTO dbo.eRollingCentreInOut
			(
			    RowID,
				wCurDateTime,
			    wBatchGuid,
				wGuid,
				wTranNo,
			    wInOutType,
			    wAmount,
			    wRemark,
			    wUpdDt,
			    wUpdBy,
			    wStatus
			)		
			SELECT 
                  RowID,
				  dbo.fnUTC8Now(),
                  wBatchGuid,
				  wGuid,
				  wTranNo,
                  wInOutType,
                  wAmount,
                  wRemark,
                  @sUpdDt,
                  wUpdBy,
				  wStatus FROM @vDataSet_SetRollingCentreInOut WHERE RecordState = 'I'
        END
   --     IF EXISTS (SELECT 1 FROM @vDataSet_SetRollingCentreInOut WHERE RecordState = 'U') BEGIN
   --     	-- Comment field(s) not allow to update
   --     	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			--UPDATE eci
			--SET eci.wBatchGuid = tmp.wBatchGuid,
			--	eci.wGuid = tmp.wGuid,
			--	eci.wTranNo = tmp.wTranNo,
			--	eci.wInOutType = tmp.wInOutType,
			--	eci.wAmount = tmp.wAmount,
			--	eci.wRemark = tmp.wRemark,
			--	eci.wUpdDt = @sUpdDt,
			--	eci.wUpdBy = tmp.wUpdBy,
			--	eci.wStatus = tmp.wStatus
			--FROM dbo.eRollingCentreInOut eci
			--INNER JOIN @vDataSet_SetRollingCentreInOut tmp
			--ON eci.RowID = tmp.RowID
           
   --     END

        IF EXISTS (SELECT 1 FROM @vDataSet_SetRollingCentreInOut WHERE RecordState = 'D') BEGIN
        	UPDATE eci
			SET eci.wStatus = 'T',
				eci.wUpdDt = @sUpdDt,
				eci.wUpdBy = tmp.wUpdBy
			FROM dbo.eRollingCentreInOut eci
			INNER JOIN @vDataSet_SetRollingCentreInOut tmp
			ON eci.RowID = tmp.RowID
        END

		-- Return RowID affected
		IF @pReturnResultSet = 'Y' BEGIN
		SELECT
        	RowID = RowID
        FROM
        	@vDataSet_SetRollingCentreInOut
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
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;		        
        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END
		ELSE
				THROW
    END CATCH



END







GO
