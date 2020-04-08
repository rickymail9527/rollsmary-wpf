SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRoll]
	@pXML			XML,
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
        @sThisTableName			VARCHAR(50) = 'PitTranRoll', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranRoll TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		PitTranRID			BIGINT, 
		PitDate				DATE, 
		Rolling				NUMERIC(18,4), 
		WinLoss				NUMERIC(18,4), 
		TableAmt			NUMERIC(18,4), 
		TmpTableAmt			NUMERIC(18,4), 
		UUID				VARCHAR(30), 
		RecStatus			CHAR(1), 
		IsShiftSum			CHAR(1), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	CREATE TABLE #sPitShift (
		CompNo		INT,
		CageCodeIn	VARCHAR(14),
		PitDate		DATE,
		PitYear		VARCHAR(4),
		PitMonth	VARCHAR(2)
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranRoll
	(
	    RowID,
	    PitTranRID,
	    PitDate,
	    Rolling,
	    WinLoss,
		TableAmt,
		TmpTableAmt,
	    UUID,
	    RecStatus,
	    IsShiftSum,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		PitTranRID		= T.tmp.value('@PitTranRID',	'BIGINT'), 
		PitDate			= T.tmp.value('@PitDate',		'DATE'), 
		Rolling			= T.tmp.value('@Rolling',		'NUMERIC(18,4)'), 
		WinLoss			= T.tmp.value('@WinLoss',		'NUMERIC(18,4)'), 
		TableAmt		= T.tmp.value('@TableAmt',		'NUMERIC(18,4)'), 
		TmpTableAmt		= T.tmp.value('@TmpTableAmt',		'NUMERIC(18,4)'), 
		UUID			= T.tmp.value('@UUID',			'VARCHAR(30)'), 
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		IsShiftSum		= T.tmp.value('@IsShiftSum',	'CHAR(1)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

	;WITH cteCompList AS (
		SELECT 
			DISTINCT
			pt.CompNo,
			pt.CageCodeIn,
			vdssptr.PitDate
		FROM @vDataSet_SetPitTranRoll vdssptr
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = vdssptr.PitTranRID
	)
	INSERT INTO #sPitShift
	(
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    PitYear,
	    PitMonth
	)
	SELECT 
		ccl.CompNo,
        ccl.CageCodeIn,
        ccl.PitDate,
		ISNULL(pts.PitYear, YEAR(DATEADD(DAY, 1, ccl.PitDate))),
		ISNULL(pts.PitMonth, RIGHT('00' + CAST(MONTH(DATEADD(DAY, 1, ccl.PitDate)) AS VARCHAR(2)), 2))
	FROM cteCompList ccl
	LEFT JOIN dbo.PitShift pts 
		ON pts.CompNo = ccl.CompNo
		AND pts.CageCodeIn = ccl.CageCodeIn
		AND pts.PitDate = ccl.PitDate
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranRoll))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranRoll WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranRoll
					(
					    RowID,
					    PitTranRID,
					    PitDate,
					    PitYear,
					    PitMonth,
					    CrtTimestamp,
					    Rolling,
					    WinLoss,
						TableAmt,
						TmpTableAmt,
					    UUID,
					    RecStatus,
					    IsShiftSum,
					    UpdBy,
					    UpdDT
					)				
					SELECT
                        @sRowID,
                        vdsptr.PitTranRID,
                        vdsptr.PitDate,
                        ISNULL(sps.PitYear, ''),
						ISNULL(sps.PitMonth, ''),
						dbo.fnUTC8Now(),
                        vdsptr.Rolling,
                        vdsptr.WinLoss,
						vdsptr.TableAmt,
						ISNULL(vdsptr.TmpTableAmt, 0),
                        vdsptr.UUID,
                        vdsptr.RecStatus,
                        vdsptr.IsShiftSum,
                        vdsptr.UpdBy,
                        @sUpdDt
					FROM
						@vDataSet_SetPitTranRoll vdsptr
						INNER JOIN dbo.PitTran pt
						ON pt.RowID = vdsptr.PitTranRID
						INNER JOIN #sPitShift sps 
						ON sps.PitDate = vdsptr.PitDate
						AND sps.CompNo = pt.CompNo
						AND sps.CageCodeIn = pt.CageCodeIn
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetPitTranRoll SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranRoll where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ptr
					SET
						PitDate = tmp.PitDate, 
						PitYear = ISNULL(sps.PitYear, '') ,
						PitMonth = ISNULL(sps.PitMonth, ''),
						RecStatus = tmp.RecStatus,
						WinLoss = tmp.WinLoss,
						Rolling = tmp.Rolling,
						UpdDT = tmp.UpdDT,
						UpdBy = tmp.UpdBy
					FROM dbo.PitTranRoll ptr
					INNER JOIN @vDataSet_SetPitTranRoll tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptr.RowID
					INNER JOIN dbo.PitTran pt
						ON pt.RowID = tmp.PitTranRID
						INNER JOIN #sPitShift sps 
						ON sps.PitDate = tmp.PitDate
						AND sps.CompNo = pt.CompNo
						AND sps.CageCodeIn = pt.CageCodeIn

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranRoll where wRowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END
		---- Return RowID affected
		--SELECT
  --      	RowID = RowID
  --      FROM @vDataSet_SetPitTranRoll

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
	    DECLARE @sErrorNum INT ,
        @sCatchErrorMessage NVARCHAR(4000) ,
        @xstate INT ,
        @sProcedureName VARCHAR(100) ,
        @sRtnCodeLog INT ,
        @sErrMessageLog NVARCHAR(4000),
		@sErrorMessage		NVARCHAR(4000);
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
			SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
                    IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;  
        -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
				 ELSE
                THROW;
    END CATCH

	IF OBJECT_ID('tempdb..#sPitShift') IS NOT NULL
        DROP TABLE #sPitShift;   

END













GO
