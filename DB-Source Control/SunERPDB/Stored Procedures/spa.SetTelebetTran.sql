SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetTran] (
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
	@pReturnResultSet CHAR(1) = 'N',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'TelebetTran', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetTelebetTran TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CageDate DATE,
		CageShift CHAR(1),
		PitDate DATE,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
		CrtTimestamp DATETIME2(7),
		CheckOutDT DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		CustomerRID BIGINT,
		TelbTranVer INT,
		AdmissionID BIGINT,
		CurrCode VARCHAR(3),
		Ratio NUMERIC(18,6),
		IsSCGunner CHAR(1),
		SysStatus CHAR(1),
		SysStage VARCHAR(5),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetTelebetTran
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    CageDate,
	    CageShift,
		PitDate,
		PitYear,
		PitMonth,
	    CrtTimestamp,
	    CheckOutDT,
	    AgentCodeIn,
	    CustomerRID,
	    TelbTranVer,
	    AdmissionID,
	    CurrCode,
	    Ratio,
		IsSCGunner,
	    SysStatus,
	    SysStage,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		CompNo = T.tmp.value('@CompNo', 'INT'),
		CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
		CageDate = T.tmp.value('@CageDate', 'DATE'),
		CageShift = T.tmp.value('@CageShift', 'CHAR(1)'),
		PitDate = T.tmp.value('@PitDate', 'DATE'),
		PitYear = T.tmp.value('@PitYear', 'VARCHAR(4)'),
		PitMonth = T.tmp.value('@PitMonth', 'VARCHAR(2)'),
		CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
		CheckOutDT = T.tmp.value('@CheckOutDT', 'DATETIME2(7)'),
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		CustomerRID = T.tmp.value('@CustomerRID', 'BIGINT'),
		TelbTranVer = T.tmp.value('@TelbTranVer', 'INT'),
		AdmissionID = T.tmp.value('@AdmissionID', 'BIGINT'),
		CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		Ratio = T.tmp.value('@Ratio', 'NUMERIC(18,4)'),
		IsSCGunner = T.tmp.value('@IsSCGunner', 'CHAR(1)'),
		SysStatus = T.tmp.value('@SysStatus', 'CHAR(1)'),
		SysStage = T.tmp.value('@SysStage', 'VARCHAR(5)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0 
		BEGIN
        	BEGIN TRAN
        END
        
        IF @pActionType = 'I' 
		BEGIN
			IF (
					SELECT COUNT(1)
					FROM @vDataSet_SetTelebetTran vdsstt
					INNER JOIN dbo.TelebetTran tt
						ON tt.AdmissionID = vdsstt.AdmissionID
					) > 0
			BEGIN
				SET @pErrCode = 7013
				SET @pErrMsg = 'ERR_RECORD_NOT_MATCH'
				RAISERROR ('ERR_RECORD_NOT_MATCH', 16, 1);
			END

			DECLARE @sUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(@pMainCompNo,'TBT')

			-- Set RowID by Sequence
			UPDATE @vDataSet_SetTelebetTran SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetTelebetTran
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetTelebetTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.TelebetTran
			(
			    RowID,
			    CompNo,
			    CageCodeIn,
			    CageDate,
			    CageShift,
				PitDate,
				PitYear,
				PitMonth,
			    CrtTimestamp,
			    CheckOutDT,
			    AgentCodeIn,
			    CustomerRID,
			    TelbTranVer,
			    AdmissionID,
			    CurrCode,
			    Ratio,
				IsSCGunner,
			    SysStatus,
			    SysStage,
			    UpdBy,
			    UpdDT,
				UUID
			)
			SELECT
				RowID,
			    CompNo,
			    CageCodeIn,
			    CageDate,
			    CageShift,
				PitDate,
				PitYear,
				PitMonth,
				dbo.fnUTC8Now(),
			    CheckOutDT,
			    AgentCodeIn,
			    CustomerRID,
			    TelbTranVer,
			    AdmissionID,
			    CurrCode,
			    Ratio,
				IsSCGunner,
			    SysStatus,
			    SysStage,
			    UpdBy,
			    @sUpdDt,
				@sUUID
			FROM
				@vDataSet_SetTelebetTran
        END
        ELSE IF @pActionType = 'U' 
		BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE tt
            SET
				CompNo = tmp.CompNo,
				CageCodeIn = tmp.CageCodeIn,
				CageDate = tmp.CageDate,
				CageShift = tmp.CageShift,
				PitDate	= tmp.PitDate,
				PitYear	= tmp.PitYear,
				PitMonth	= tmp.PitMonth,
				CrtTimestamp = tmp.CrtTimestamp,
				CheckOutDT = tmp.CheckOutDT,
				AgentCodeIn = tmp.AgentCodeIn,
				CustomerRID = tmp.CustomerRID,
				TelbTranVer = tmp.TelbTranVer,
				AdmissionID = tmp.AdmissionID,
				CurrCode = tmp.CurrCode,
				Ratio = tmp.Ratio,
				IsSCGunner = tmp.IsSCGunner,
				SysStatus = tmp.SysStatus,
				SysStage = tmp.SysStage,
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt
			FROM 
				dbo.TelebetTran tt
			INNER JOIN 
				@vDataSet_SetTelebetTran tmp
					ON tt.RowID = tmp.RowID
        END
        ELSE IF @pActionType = 'D' BEGIN
        	--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
        END

		-- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT RowID = RowID FROM @vDataSet_SetTelebetTran
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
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
