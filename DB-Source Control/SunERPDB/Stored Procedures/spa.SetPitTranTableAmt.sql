SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranTableAmt]
	@pXML			XML,
    @pMainCompNo	INT,     
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sXML_Roll				XML,
		@sXML_SMS				XML,
        @sLoopStart				INT = 1,
		@sUUID					VARCHAR(30),
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranRoll TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		PitTranRID			BIGINT,
		InputType			VARCHAR(10),
		PitDate				DATE,
		TableAmt			NUMERIC(18,4),
		WinLoss				NUMERIC(18,4),
		MacAddress			VARCHAR(100),
		UpdBy				BIGINT
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranRoll
	(	    
	    PitTranRID,
		InputType,
		PitDate,
		TableAmt,	
		WinLoss,
		MacAddress,    
	    UpdBy
	)
	SELECT
		PitTranRID		= T.tmp.value('@PitTranRID',	'BIGINT'), 		
		InputType		= T.tmp.value('@InputType',		'VARCHAR(10)'), 
		PitDate			= T.tmp.value('@PitDate',		'DATE'), 	
		TableAmt		= T.tmp.value('@TableAmt',		'NUMERIC(18,4)'), 
		WinLoss			= T.tmp.value('@WinLoss',		'NUMERIC(18,4)'), 
		MacAddress		= T.tmp.value('@MacAddress',		'VARCHAR(100)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@PitTranRID', 'BIGINT') IS NOT NULL
    
	CREATE TABLE #sPitTranRoll (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		PitDate			DATE, 
		CrtTimestamp	DATETIME2(7), 
		Rolling			NUMERIC(18,4), 
		WinLoss			NUMERIC(18,4), 
		TableAmt		NUMERIC(18,4), 
		UUID			VARCHAR(30), 
		RecStatus		CHAR(1), 
		IsShiftSum		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	CREATE TABLE #sPitTranSMS (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CrtTimestamp	DATETIME2(7), 
		InputType		VARCHAR(10), 
		CheckInSMS		CHAR(1), 
		CheckOutSMS		CHAR(1), 
		EditSMS			CHAR(1), 
		AddCapitalSMS	CHAR(1), 
		PotentialSMS	CHAR(1), 
		FollowSMS		CHAR(1), 
		RecStatus		CHAR(1), 
		UUID			VARCHAR(30), 
		MacAddress	VARCHAR(100), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranRoll))
			BEGIN
				
				SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')

				TRUNCATE TABLE #sPitTranSMS
				TRUNCATE TABLE #sPitTranRoll

				;WITH ctePitTranSMS AS (
					SELECT 
						0 AS RowID,
						vdssptr.PitTranRID,
						dbo.fnUTC8Now() AS CrtTimestamp,
						vdssptr.InputType,						
						'N' AS CheckInSMS,
						'N' AS CheckOutSMS,
						'N' AS EditSMS,
						'N' AS AddCapitalSMS,
						'N' AS PotentialSMS,
						'N' AS FollowSMS,
						'A' AS RecStatus,
						@sUUID AS UUID,
						vdssptr.MacAddress,
						vdssptr.UpdBy,
						@sUpdDT AS UpdDT,
						'I' AS RecordState
					FROM @vDataSet_SetPitTranRoll vdssptr
					WHERE
						vdssptr.wRowNum = @sLoopStart

					UNION ALL
                    
					SELECT 
						pts.RowID,
                        pts.PitTranRID,
                        pts.CrtTimestamp,
                        pts.InputType,
                        pts.CheckInSMS,
                        pts.CheckOutSMS,
                        pts.EditSMS,
                        pts.AddCapitalSMS,
                        pts.PotentialSMS,
                        pts.FollowSMS,
                        'T' AS RecStatus,
                        pts.UUID,
						pts.MacAddress,
                        pts.UpdBy,
                        pts.UpdDT,
						'U' AS RecordState
					FROM @vDataSet_SetPitTranRoll vdssptr
					INNER JOIN dbo.PitTranSMS pts
						ON pts.PitTranRID = vdssptr.PitTranRID
					WHERE 
						pts.RecStatus = 'A'
						AND vdssptr.wRowNum = @sLoopStart
				)
				INSERT INTO #sPitTranSMS
				(
				    RowID,
				    PitTranRID,
				    CrtTimestamp,
				    InputType,
				    CheckInSMS,
				    CheckOutSMS,
				    EditSMS,
				    AddCapitalSMS,
				    PotentialSMS,
				    FollowSMS,
				    RecStatus,
				    UUID,
					MacAddress,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
					pr.RowID,
                    pr.PitTranRID,
					pr.CrtTimestamp,
                    pr.InputType,              
                    pr.CheckInSMS,
                    pr.CheckOutSMS,
                    pr.EditSMS,
                    pr.AddCapitalSMS,
                    pr.PotentialSMS,
                    pr.FollowSMS,
                    pr.RecStatus,
                    pr.UUID,
					pr.MacAddress,
                    pr.UpdBy,
                    pr.UpdDT,
                    pr.RecordState 
				FROM ctePitTranSMS pr
				

				;WITH ctePitTranRoll AS (
					SELECT 
						TOP 1
						vdssptr.PitTranRID,
						ptr.Rolling
					FROM @vDataSet_SetPitTranRoll vdssptr					
					LEFT JOIN dbo.PitTranRoll ptr
						ON ptr.PitTranRID = vdssptr.PitTranRID
						AND ptr.RecStatus = 'A'
					WHERE 
						vdssptr.wRowNum = @sLoopStart
					ORDER BY 
						ptr.CrtTimestamp desc
				)
				INSERT INTO #sPitTranRoll
				(
				    RowID,
				    PitTranRID,
				    PitDate,
				    CrtTimestamp,
				    Rolling,
				    WinLoss,
				    TableAmt,
				    UUID,
				    RecStatus,
				    IsShiftSum,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
					0 AS RowID,
					vdssptr.PitTranRID,
					vdssptr.PitDate,
					dbo.fnUTC8Now() AS CrtTimestamp,
					ISNULL(ptr.Rolling, 0) AS Rolling,
                    ISNULL(vdssptr.WinLoss, 0) AS WinLoss,
                    vdssptr.TableAmt,
                    @sUUID AS UUID,
                    'A' AS RecStatus,
                    'N' AS IsShiftSum,
                    vdssptr.UpdBy,
					@sUpdDT AS UpdDT,
					'I' AS RecordState
				FROM @vDataSet_SetPitTranRoll vdssptr
				INNER JOIN dbo.PitTran pt
					ON pt.RowID = vdssptr.PitTranRID
				LEFT JOIN ctePitTranRoll ptr
					ON ptr.PitTranRID = vdssptr.PitTranRID
				WHERE 
					vdssptr.wRowNum = @sLoopStart

				INSERT INTO #sPitTranRoll
				(
				    RowID,
				    PitTranRID,
				    PitDate,
				    CrtTimestamp,
				    Rolling,
				    WinLoss,
				    TableAmt,
				    UUID,
				    RecStatus,
				    IsShiftSum,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 
					ptr.RowID,
                    ptr.PitTranRID,
                    ptr.PitDate,
                    ptr.CrtTimestamp,
                    ptr.Rolling,
                    ptr.WinLoss,
                    ptr.TableAmt,
                    ptr.UUID,
                    'T' AS RecStatus,
                    ptr.IsShiftSum,
                    ptr.UpdBy,
                    ptr.UpdDT,
					'U' AS RecordState
				FROM @vDataSet_SetPitTranRoll vdssptr
				INNER JOIN dbo.PitTranRoll ptr
					ON ptr.PitTranRID = vdssptr.PitTranRID
				WHERE 
					ptr.RecStatus = 'A'
					AND ptr.IsShiftSum = 'N'
					AND vdssptr.wRowNum = @sLoopStart

				SET @sXML_SMS = '';					
				SELECT @sXML_SMS = (
					SELECT 
						spts.RowID,
                        spts.PitTranRID,
                        spts.CrtTimestamp,
                        spts.InputType,
                        spts.CheckInSMS,
                        spts.CheckOutSMS,
                        spts.EditSMS,
                        spts.AddCapitalSMS,
                        spts.PotentialSMS,
                        spts.FollowSMS,
                        spts.RecStatus,
                        spts.UUID,
						spts.MacAddress,
                        spts.UpdBy,
                        spts.UpdDT,
                        spts.RecordState
					FROM #sPitTranSMS spts

					FOR XML RAW('Record'),
						ROOT('DataSet')
					);
				
				EXEC spa.SetPitTranSMS @pXML = @sXML_SMS,                 -- xml
				                       @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = @pTestMode,
				                       @pNonceToken = '',            -- varchar(64)
				                       @pErrCode = @pErrCode OUTPUT, -- int
				                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				
				SET @sXML_Roll = ''
				SELECT @sXML_Roll = (
					SELECT 
						sptr.RowID,
                        sptr.PitTranRID,
                        sptr.PitDate,
                        sptr.CrtTimestamp,
                        sptr.Rolling,
                        sptr.WinLoss,
                        sptr.TableAmt,
                        sptr.UUID,
                        sptr.RecStatus,
                        sptr.IsShiftSum,
                        sptr.UpdBy,
                        sptr.UpdDT,
                        sptr.RecordState 
					FROM #sPitTranRoll sptr

					FOR XML RAW('Record'),
						ROOT('DataSet')
					);	

				EXEC spa.SetPitTranRoll @pXML = @sXML_Roll,                 -- xml
				                       @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = @pTestMode,
				                       @pNonceToken = '',            -- varchar(64)
				                       @pErrCode = @pErrCode OUTPUT, -- int
				                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END


		--IF @pIsReturnRID = 'Y' BEGIN
		---- Return RowID affected
		--SELECT RowID_SMS = RowID
  --      FROM #sPitTranSMS
		--SELECT RowID_Roll = RowID
  --      FROM #sPitTranRoll
		--END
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

	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL 
		DROP TABLE #sPitTranRoll

	IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL 
		DROP TABLE #sPitTranSMS

END




GO
