SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--ref pRtRowId, pRt.pTelebetTranDtlRID, pRt.pCapitalType, pRt.pAmountChipB, pRt.pAmountMarker, pRt.pUpdDt,
CREATE  PROCEDURE [spa].[SetTelebetTranDtlExt] (
/*
	2019-07-17 現在E城的SP, 預設COMPNO 如果不是30的成30  例如說拿ROWID 的
*/
	@pRtRowId				BIGINT,
	@pTelebetTranDtlRID     BIGINT,
	@pCapitalType			VARCHAR(15),
	@pRatio					DECIMAL(18, 4),
	@pAmountChipB			DECIMAL(18, 4),
	@pAmountMarker			DECIMAL(18, 4),
	@pUpdBy					BIGINT,
    @pActionType			CHAR(1), -- I/U/D
    @pMainCompNo			INT,
	@pTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pReturnResultSet		CHAR(1) = 'N',
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT
	/* 
	exec [spa].[SetTelebetTranDtlExt] '<DataSet>
	  <Record RowID="10305" TelebetTranDtlRID="34000000010390" CrtTimestamp="2019-05-09T16:25:21.7695400" CapitalType="CHIPB_MARKER" AmountChipB="100000.0000" AmountMarker="50000.0000" UpdBy="1" UpdDT="2019-05-09T16:25:21.7695400" />
	  </DataSet>','I',0,0,'Y',0,'',0


	  exec [spa].[SetTelebetTranDtlExt] 0,34000000010390,"CHIPB_MARKER" ,"100000.0000","50000.0000","1"
	 ,'I',0,0,'Y',0,'',0

	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'TelebetTranDtlExt', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sCount                 INT = 0, --check 
		@sCustomerRID			BIGINT=0,
		@sRatio                 NUMERIC(18,4)=0

	SELECT @sCustomerRID= tt.CustomerRID,@sRatio=tt.Ratio FROM dbo.TelebetTranDtl ttd 
	INNER JOIN dbo.TelebetTran tt ON tt.AdmissionID=ttd.AdmissionID
	WHERE ttd.RowID=@pTelebetTranDtlRID

	IF (SELECT COUNT(1) FROM dbo.TelebetTran tt WHERE tt.CustomerRID = @sCustomerRID AND tt.SysStatus = 'O' AND tt.SysStage = '303') > 0
	BEGIN
		DECLARE @sCurRatio NUMERIC = 0
		SELECT @sCurRatio = tt.Ratio FROM dbo.TelebetTran tt WHERE tt.CustomerRID = @sCustomerRID AND tt.SysStatus = 'O' AND tt.SysStage = '303' ORDER BY tt.CrtTimestamp
	
		IF (@sCurRatio != ISNULL(@sRatio, 0))
		BEGIN
			SET @pErrCode = 7013
			SET @pErrMsg = N'佔成比例不正確'
			RETURN;
		END
	END

	-- Update TelebetTran.Ratio
	IF (SELECT COUNT(1) 
		FROM dbo.TelebetTranDtl ttd 
		INNER JOIN dbo.TelebetTran tt 
			ON tt.AdmissionID=ttd.AdmissionID
		WHERE ttd.RowID=@pTelebetTranDtlRID 
			AND tt.SysStage = '301'
			AND tt.TelbTranVer = 1
			AND tt.Ratio <> @pRatio
		) > 0
	BEGIN
		UPDATE tt
		SET tt.Ratio = @pRatio
		FROM dbo.TelebetTranDtl ttd 
		INNER JOIN dbo.TelebetTran tt 
			ON tt.AdmissionID=ttd.AdmissionID
		WHERE ttd.RowID=@pTelebetTranDtlRID 
			AND tt.SysStage = '301'
			AND tt.TelbTranVer = 1
			AND tt.Ratio <> @pRatio
	END
	
	DECLARE @vDataSet_SetTelebetTranDtlExt TABLE(
        wRowNum   BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
        TelebetTranDtlRID BIGINT,
		CrtTimestamp DATETIME2(7),
		CapitalType VARCHAR(15),
		AmountChipB DECIMAL(18, 4),
		AmountMarker DECIMAL(18, 4),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	--2019-07-17 現在E城的SP, 預設COMPNO 如果不是30的成30  例如說拿ROWID 的
	SET @pMainCompNo = 30;

	--check 是否存在TelebetTranDtlRID 
	SELECT @sCount=COUNT(RowID) FROM TelebetTranDtlExt WHERE TelebetTranDtlRID=@pTelebetTranDtlRID
	IF @sCount>0 BEGIN
		SET @pActionType='U'
		SELECT @pRtRowId=RowID  FROM TelebetTranDtlExt 
		      WHERE TelebetTranDtlRID=@pTelebetTranDtlRID
	END

	INSERT INTO @vDataSet_SetTelebetTranDtlExt
	(
		RowID ,
        TelebetTranDtlRID ,
		CrtTimestamp ,
		CapitalType ,
		AmountChipB ,
		AmountMarker ,
		UpdBy ,
		UpdDT
	)
	SELECT
		RowID =@pRtRowId,
		TelebetTranDtlRID = @pTelebetTranDtlRID ,
		CrtTimestamp = dbo.fnUTC8Now(),
		CapitalType = @pCapitalType,
		AmountChipB = @pAmountChipB,
		AmountMarker = @pAmountMarker,
		UpdBy =@pUpdBy,
		dbo.fnUTC8Now()
		--RowID = T.tmp.value('@RowID', 'BIGINT'),
		--TelebetTranDtlRID = T.tmp.value('@TelebetTranDtlRID', 'BIGINT'),
		--CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
		--CapitalType = T.tmp.value('@CapitalType', 'VARCHAR(15)'),
		--AmountChipB = T.tmp.value('@AmountChipB', 'DECIMAL(18, 4)'),
		--AmountMarker = T.tmp.value('@AmountMarker', 'DECIMAL(18, 4)'),
		--UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		--UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)')
  --  FROM @pXML.nodes('/DataSet/Record') T (tmp)

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
        IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetTelebetTranDtlExt SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetTelebetTranDtlExt
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC RollsMary.spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetTelebetTranDtlExt SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.TelebetTranDtlExt
			(
			    RowID ,
				TelebetTranDtlRID ,
				CrtTimestamp ,
				CapitalType ,
				AmountChipB ,
				AmountMarker ,
				UpdBy ,
				UpdDT
			)
			SELECT
				RowID,
			    TelebetTranDtlRID,
			    dbo.fnUTC8Now(),
			    CapitalType,
				AmountChipB ,
		        AmountMarker ,
			    UpdBy,
			    @sUpdDt
			FROM
				@vDataSet_SetTelebetTranDtlExt
        END
        ELSE IF @pActionType = 'U' BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ttd
            SET
				CapitalType = tmp.CapitalType,
	            AmountChipB = tmp.AmountChipB,
				AmountMarker = tmp.AmountMarker,
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt
            FROM
            	dbo.TelebetTranDtlExt ttd
            INNER JOIN
            	@vDataSet_SetTelebetTranDtlExt tmp ON ttd.RowID = tmp.RowID
				WHERE ttd.TelebetTranDtlRID=@pTelebetTranDtlRID
        END
        ELSE IF @pActionType = 'D' BEGIN
        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
        END

		-- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT
        		RowID = RowID
			FROM
        		@vDataSet_SetTelebetTranDtlExt
		END

		SELECT @pReturnRID = RowID FROM @vDataSet_SetTelebetTranDtlExt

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
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

		   

END



GO
