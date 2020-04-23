SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitShift]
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
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),
		@sTableName				VARCHAR(100),
		@sCompNo				INT,
		@sLineGrp				NVARCHAR(10),
		@sFirstRecCount			INT = 0,
		@sFirstRuningIndex		INT = 1

	DECLARE @vDataSet_SetPitShift TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,        
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		PitDate				DATE,
		StartDT				DATETIME2(7), 
		EndDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		IsShiftSumPeriod	CHAR(1),
		RecordState			VARCHAR(1)
    );

	 CREATE TABLE #sCompanyLineGrp(
	   RowNum INT,
	   LineGrp NVARCHAR(10)
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitShift
	(
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    StartDT,
	    EndDT,
	    UpdBy,
	    UpdDT,
		IsShiftSumPeriod,
		RecordState
	)	
	SELECT
		CompNo					= T.tmp.value('@CompNo',			'INT'), 
		CageCodeIn				= T.tmp.value('@CageCodeIn',		'VARCHAR(14)'), 
		PitDate					= T.tmp.value('@PitDate',			'DATE'),		
		StartDT					= T.tmp.value('@StartDT',			'DATETIME2(7)'), 
		EndDT					= T.tmp.value('@EndDT',				'DATETIME2(7)'), 
		UpdBy					= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT					= T.tmp.value('@UpdDT',				'DATETIME2(7)'),
		IsShiftSumPeriod		= T.tmp.value('@IsShiftSumPeriod',	'CHAR(1)'),
		RecordState				= T.tmp.value('@RecordState',		'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@CompNo', 'INT') IS NOT NULL

	SELECT TOP 1 @sCompNo = CompNo FROM @vDataSet_SetPitShift

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		INSERT INTO #sCompanyLineGrp 
		( RowNum ,
			LineGrp )
		SELECT ROW_NUMBER() OVER ( ORDER BY RowID ),
			   wLineGrp
		FROM RollsMary.[dbo].[mCompanyLineGrp]
		WHERE wExpireYearMth = ''
			  AND wLineGrp != ''
			  AND wCompNo = @sCompNo;

        IF (SELECT COUNT(*) FROM @vDataSet_SetPitShift vdssps WHERE vdssps.RecordState = 'I') > 0
		BEGIN									
			-- MAIN Logic here, example here is inserting dataset
			INSERT INTO dbo.PitShift
			(
			    CompNo,
			    CageCodeIn,
			    PitDate,
			    PitYear,
			    PitMonth,
			    CrtTimestamp,
			    StartDT,
			    EndDT,
			    UpdBy,
			    UpdDT,
				IsShiftSumPeriod
			)			
			SELECT
                CompNo,
                CageCodeIn,
                PitDate,
                CAST(YEAR(DATEADD(DAY, 1, PitDate)) AS VARCHAR(4)),
				RIGHT('00' + CAST(MONTH(DATEADD(DAY, 1, PitDate)) AS VARCHAR(2)), 2),
				dbo.fnUTC8Now(),
                StartDT,
                EndDT,
                UpdBy,
                @sNow,
				IsShiftSumPeriod
			FROM @vDataSet_SetPitShift
			WHERE 
				RecordState = 'I'

			---Syn Record To Other LineGrp 
			SELECT @sTableName = 'PitShift_' + CageCodeIn + '_' + LEFT(CONVERT(VARCHAR, PitDate, 120), 10) 
			FROM @vDataSet_SetPitShift WHERE RecordState = 'I'

			SELECT @sFirstRecCount = COUNT(*)
			FROM #sCompanyLineGrp

			SET @sFirstRuningIndex = 1;
			WHILE @sFirstRuningIndex <= @sFirstRecCount
			BEGIN
				SELECT @sLineGrp = LineGrp
				FROM #sCompanyLineGrp
				WHERE RowNum = @sFirstRuningIndex;

		 		
				EXEC RollsMary.spa.SynRecToOthLineGrp @pCompMainNo = @sCompNo ,             -- int
											   @pTableName = @sTableName ,             -- varchar(100)
											   @pRowId = 0 ,                  -- bigint
											   @pActionType = 'I' ,            -- varchar(10)
											   @pAgentLineGrp = @sLineGrp ,         -- nvarchar(10)
											   @pSyncType = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'     -- varchar(10)
											   @pIsPostNow = 0 ,           -- bit
											   @pErrCode = @pErrCode OUTPUT , -- int
											   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			 IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

				SET @sFirstRuningIndex = @sFirstRuningIndex + 1;
			END
        
        END
        
		IF (SELECT COUNT(*) FROM @vDataSet_SetPitShift vdssps WHERE vdssps.RecordState = 'U') > 0
		BEGIN
        	UPDATE 
				ps
			SET
				EndDT = tmp.EndDT,
				UpdBy = tmp.UpdBy, 
				UpdDt = @sNow,
				IsShiftSumPeriod = tmp.IsShiftSumPeriod
			FROM dbo.PitShift ps
			INNER JOIN @vDataSet_SetPitShift tmp 
				ON tmp.CompNo = ps.CompNo
				AND tmp.CageCodeIn = ps.CageCodeIn
				AND tmp.PitDate = ps.PitDate
			WHERE
				tmp.RecordState = 'U'

			---Syn Record To Other LineGrp 

			SELECT @sTableName = 'PitShift_' + CageCodeIn + '_' + LEFT(CONVERT(VARCHAR, PitDate, 120), 10) 
			FROM @vDataSet_SetPitShift WHERE RecordState = 'U'

			SELECT @sFirstRecCount = COUNT(*)
			FROM #sCompanyLineGrp

			SET @sFirstRuningIndex = 1;
			WHILE @sFirstRuningIndex <= @sFirstRecCount
			BEGIN
				SELECT @sLineGrp = LineGrp
				FROM #sCompanyLineGrp
				WHERE RowNum = @sFirstRuningIndex;

		 		
				EXEC RollsMary.spa.SynRecToOthLineGrp @pCompMainNo = @sCompNo ,             -- int
											   @pTableName = @sTableName ,             -- varchar(100)
											   @pRowId = 0 ,                  -- bigint
											   @pActionType = 'U' ,            -- varchar(10)
											   @pAgentLineGrp = @sLineGrp ,         -- nvarchar(10)
											   @pSyncType = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'     -- varchar(10)
											   @pIsPostNow = 0 ,           -- bit
											   @pErrCode = @pErrCode OUTPUT , -- int
											   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			 IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

				SET @sFirstRuningIndex = @sFirstRuningIndex + 1;
			END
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
		END
		ELSE
				THROW
    END CATCH

		 
		 
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') IS NOT NULL 
		DROP TABLE #sCompanyLineGrp
  

END












GO
