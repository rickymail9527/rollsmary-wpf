SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTableShift]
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
        @sThisTableName			VARCHAR(50) = 'PitTableShift', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRuningIndex			INT = 1,
		@sNow					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitShift TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		PitDate				DATE, 
		TableRID			BIGINT, 
		StartDT				DATETIME2(7), 
		EndDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitShift
	(
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    TableRID,
	    StartDT,
	    EndDT,
	    UpdBy,
	    UpdDT,
		RecordState
	)	
	SELECT
		CompNo			= T.tmp.value('@CompNo',		'INT'), 
		CageCodeIn		= T.tmp.value('@CageCodeIn',	'VARCHAR(14)'), 
		PitDate			= T.tmp.value('@PitDate',		'DATE'), 
		TableRID		= T.tmp.value('@TableRID',		'BIGINT'),	
		StartDT			= T.tmp.value('@StartDT',		'DATETIME2(7)'), 
		EndDT			= T.tmp.value('@EndDT',			'DATETIME2(7)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

        IF (SELECT COUNT(*) FROM @vDataSet_SetPitShift vdssps WHERE vdssps.RecordState = 'I') > 0
		BEGIN									
			-- MAIN Logic here, example here is inserting dataset
			INSERT INTO dbo.PitTableShift
			(
			    CompNo,
			    CageCodeIn,
			    PitDate,
			    TableRID,
			    PitYear,
			    PitMonth,
			    CrtTimestamp,
			    StartDT,
			    EndDT,
			    UpdBy,
			    UpdDT
			)			
			SELECT
                CompNo,
                CageCodeIn,
                PitDate,
                TableRID,
                YEAR(PitDate) AS PitYear,
				RIGHT('00' + CAST(MONTH(PitDate) AS VARCHAR(2)), 2) AS PitMonth,
				dbo.fnUTC8Now(),
                StartDT,
                EndDT,
                UpdBy,
                UpdDT
			FROM @vDataSet_SetPitShift
			WHERE 
				RecordState = 'I'
        END
        
		IF (SELECT COUNT(*) FROM @vDataSet_SetPitShift vdssps WHERE vdssps.RecordState = 'U') > 0
		BEGIN
        	UPDATE 
				ps
			SET
				EndDT = tmp.EndDT,
				UpdBy = tmp.UpdBy, 
				UpdDt = tmp.UpdDT
			FROM dbo.PitTableShift ps
			INNER JOIN @vDataSet_SetPitShift tmp 
				ON tmp.CompNo = ps.CompNo
				AND tmp.CageCodeIn = ps.CageCodeIn
				AND tmp.PitDate = ps.PitDate
				AND tmp.TableRID = ps.TableRID
			WHERE
				tmp.RecordState = 'U'
        END
        

		-- Return RowID affected
		--SELECT
  --      	RowID = RowID
  --      FROM
  --      	@vDataSet_SetPitShift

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
