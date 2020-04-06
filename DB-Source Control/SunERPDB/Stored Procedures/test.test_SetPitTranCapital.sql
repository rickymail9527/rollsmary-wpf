SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_SetPitTranCapital]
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
        @sThisTableName			VARCHAR(50) = 'PitTranCapital', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()


	DECLARE @vDataSet_SetPitTranCapital TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		PitTranRID			BIGINT, 
		SeqNo				INT, 
		PitDate				DATE, 
		RecType				VARCHAR(10), 
		LeaveAction			VARCHAR(10), 
		Amt					NUMERIC(18,4), 
		AmtType				VARCHAR(10), 
		IsAddCapital		CHAR(1), 
		RecStatus			CHAR(1),
		UUID				VARCHAR(30),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		VoidUUID			VARCHAR(30), 
		VoidBy				BIGINT,
		VoidDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranCapital
	(
	    RowID,
	    PitTranRID,
	    SeqNo,
	    PitDate,
	    RecType,
	    LeaveAction,
	    Amt,
	    AmtType,
	    IsAddCapital,
		RecStatus,
	    UUID,
	    UpdBy,
	    UpdDT,
		VoidUUID,
		VoidBy,
		VoidDT,
	    RecordState
	)
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		PitTranRID		= T.tmp.value('@PitTranRID',	'BIGINT'), 
		SeqNo			= T.tmp.value('@SeqNo',			'INT'), 
		PitDate			= T.tmp.value('@PitDate',		'DATE'), 
		RecType			= T.tmp.value('@RecType',		'VARCHAR(10)'), 
		LeaveAction		= T.tmp.value('@LeaveAction',	'VARCHAR(10)'), 
		Amt				= T.tmp.value('@Amt',			'NUMERIC(18,4)'), 
		AmtType			= T.tmp.value('@AmtType',		'VARCHAR(10)'), 
		IsAddCapital	= T.tmp.value('@IsAddCapital',	'CHAR(1)'), 
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		UUID			= T.tmp.value('@UUID',			'VARCHAR(30)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		VoidUUID		= T.tmp.value('@VoidUUID',		'VARCHAR(30)'), 
		VoidBy			= T.tmp.value('@VoidBy',		'BIGINT'),
		VoidDT			= T.tmp.value('@VoidDT',		'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
    
	CREATE TABLE #sPitShift (
		CompNo		INT,
		CageCodeIn	VARCHAR(14),
		PitDate		DATE,
		PitYear		VARCHAR(4),
		PitMonth	VARCHAR(2)
	)
    
	;WITH cteCompList AS (
		SELECT 
			DISTINCT
			pt.CompNo,
			pt.CageCodeIn,
			pt.PitDate
		FROM @vDataSet_SetPitTranCapital vdssptc
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = vdssptc.PitTranRID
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

	SELECT '#sPitShift',*
	FROM #sPitShift

	SELECT '@vDataSet_SetPitTranCapital',*
	FROM @vDataSet_SetPitTranCapital
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranCapital))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranCapital WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranCapital
					(
					    RowID,
					    PitTranRID,
					    SeqNo,
					    PitDate,
					    PitYear,
					    PitMonth,
					    CrtTimestamp,
					    RecType,
					    LeaveAction,
					    Amt,
					    AmtType,
					    IsAddCapital,
						RecStatus,
					    UUID,						
					    UpdBy,
					    UpdDT,
						VoidUUID,
						VoidBy,
						VoidDT
					)
					SELECT
                        @sRowID,
                        vdsptc.PitTranRID,
                        vdsptc.SeqNo,
                        vdsptc.PitDate,
                        ISNULL(sps.PitYear, ''),
						ISNULL(sps.PitMonth, ''),
						dbo.fnUTC8Now(),
                        vdsptc.RecType,
                        vdsptc.LeaveAction,
                        vdsptc.Amt,
                        vdsptc.AmtType,
                        vdsptc.IsAddCapital,
						'A',
                        vdsptc.UUID,						
                        vdsptc.UpdBy,
                        @sUpdDt,
						'',
						0,
						NULL
					FROM
						@vDataSet_SetPitTranCapital vdsptc
					INNER JOIN dbo.PitTran pt
						ON pt.RowID = vdsptc.PitTranRID
					INNER JOIN #sPitShift sps 
						ON sps.PitDate = vdsptc.PitDate
						AND sps.CompNo = pt.CompNo
						AND sps.CageCodeIn = pt.CageCodeIn
					WHERE 
						wRowNum = @sLoopStart

						UPDATE @vDataSet_SetPitTranCapital SET RowID = @sRowID WHERE wRowNum = @sLoopStart


					SELECT N'终于',
                        @sRowID,
                        vdsptc.PitTranRID,
                        vdsptc.SeqNo,
                        vdsptc.PitDate,
                        ISNULL(sps.PitYear, ''),
						ISNULL(sps.PitMonth, ''),
						dbo.fnUTC8Now(),
                        vdsptc.RecType,
                        vdsptc.LeaveAction,
                        vdsptc.Amt,
                        vdsptc.AmtType,
                        vdsptc.IsAddCapital,
						'A',
                        vdsptc.UUID,						
                        vdsptc.UpdBy,
                        @sUpdDt,
						'',
						0,
						NULL
					FROM
						@vDataSet_SetPitTranCapital vdsptc
					INNER JOIN dbo.PitTran pt
						ON pt.RowID = vdsptc.PitTranRID
					INNER JOIN #sPitShift sps 
						ON sps.PitDate = vdsptc.PitDate
						AND sps.CompNo = pt.CompNo
						AND sps.CageCodeIn = pt.CageCodeIn
					WHERE 
						wRowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranCapital where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ptc
					SET
						ptc.SeqNo = tmp.SeqNo, 
						ptc.PitDate = tmp.PitDate, 
						ptc.PitYear = ISNULL(sps.PitYear, '') ,
						ptc.PitMonth = ISNULL(sps.PitMonth, ''),
						ptc.RecType = tmp.RecType, 
						ptc.LeaveAction = tmp.LeaveAction, 
						ptc.Amt = tmp.Amt, 
						ptc.AmtType = tmp.AmtType, 
						ptc.IsAddCapital = tmp.IsAddCapital, 
						ptc.UUID = tmp.UUID, 
						ptc.UpdBy = tmp.UpdBy, 
						ptc.UpdDT = tmp.UpdDT
					FROM dbo.PitTranCapital ptc
					INNER JOIN @vDataSet_SetPitTranCapital tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptc.RowID
					INNER JOIN dbo.PitTran pt
						ON pt.RowID = tmp.PitTranRID
					INNER JOIN #sPitShift sps
						ON sps.PitDate = tmp.PitDate
						AND sps.CompNo = pt.CompNo
						AND sps.CageCodeIn = pt.CageCodeIn

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranCapital where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
						ptc
					SET
						RecStatus = tmp.RecStatus,
						VoidUUID = tmp.VoidUUID,
						VoidBy = tmp.VoidBy, 
						VoidDT = tmp.VoidDT
					FROM dbo.PitTranCapital ptc
					INNER JOIN @vDataSet_SetPitTranCapital tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptc.RowID
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END
	
		--	-- Return RowID affected
		--SELECT RowID = RowID
  --      FROM @vDataSet_SetPitTranCapital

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

	IF OBJECT_ID('tempdb..#sPitShift') IS NOT NULL
        DROP TABLE #sPitShift;
		   

END








GO
