SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[UpdatePitTranRollAction]
	@pRolling		NUMERIC(18,4), 
	@pRollTranTranNo varchar(14),
	@pRollTranSection	INT,
	@pUpdBy			BIGINT,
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

	CREATE TABLE #sPitTranRoll (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		PitDate			DATE, 
		PitYear			varchar(4),
		PitMonth		varchar(2),
		CrtTimestamp	DATETIME2(7), 
		Rolling			NUMERIC(18,4), 
		WinLoss			NUMERIC(18,4), 
		TmpTableAmt		NUMERIC(18,4), 
		TableAmt		NUMERIC(18,4), 
		UUID			VARCHAR(30), 
		RecStatus		CHAR(1), 
		IsShiftSum		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	CREATE TABLE #sAffectedRowIDs (
	RowID				BIGINT,
	PitTranRID			BIGINT)

	DECLARE
    	@sBeginTranCount		INT = 0,
		@sAffectedRowID			BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML_Roll				XML;


	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			INSERT INTO #sPitTranRoll
			(
			    RowID,
			    PitTranRID,
			    PitDate,
			    PitYear,
			    PitMonth,
			    CrtTimestamp,
			    Rolling,
			    WinLoss,
			    TmpTableAmt,
			    TableAmt,
			    UUID,
			    RecStatus,
			    IsShiftSum,
			    UpdBy,
			    UpdDT,
			    RecordState
			)
			SELECT ptr.RowID,
                   ptr.PitTranRID,
                   ptr.PitDate,
                   ptr.PitYear,
                   ptr.PitMonth,
                   ptr.CrtTimestamp,
                   @pRolling,
                   ptr.WinLoss,
                   ptr.TmpTableAmt,
                   ptr.TableAmt,
                   ptr.UUID,
                   ptr.RecStatus,
                   ptr.IsShiftSum,
                   @pUpdBy,
                   @sUpdDt, 
				   'U'
                    FROM sunerp.dbo.PitTranRoll ptr
			INNER JOIN SUNERP.dbo.PitTran pt ON pt.RollTranNo = @pRollTranTranNo AND pt.RowID = ptr.PitTranRID AND pt.RollTranSection = @pRollTranSection
			WHERE ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			
			INSERT INTO #sAffectedRowIDs
			(
			    RowID,
			    PitTranRID
			)			
			SELECT RowID, PitTranRID FROM #sPitTranRoll		

	
			--帳房轉碼離場射轉碼數去PitTranRoll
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
			EXEC sunerp.spa.SetPitTranRoll @pXML = @sXML_Roll,                 -- xml
			                               @pMainCompNo = @pMainCompNo,             -- int
			                               @pTestMode = 0 ,               -- int -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			                               @pNonceToken = @pNonceToken,            -- varchar(64)
			                               @pErrCode = @pErrCode OUTPUT, -- int
			                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg, 11, 1);
				END

		
		IF (SELECT COUNT(ptr.RowID) FROM dbo.PitTranRoll ptr
		INNER JOIN SUNERP.dbo.PitTran pt ON pt.RollTranNo = @pRollTranTranNo AND pt.RowID = ptr.PitTranRID
		INNER JOIN #sAffectedRowIDs sarid ON sarid.PitTranRID = ptr.PitTranRID AND sarid.RowID = ptr.RowID
		WHERE ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N') != (SELECT COUNT(RowID) FROM #sAffectedRowIDs)
		BEGIN
			SET @pErrMsg = N'系統偵測到有數據更新'
			RAISERROR(@pErrMsg, 11, 1)
		END
			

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

	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL
        DROP TABLE #sPitTranRoll;   

	IF OBJECT_ID('tempdb..#sAffectedRowIDs') IS NOT NULL
        DROP TABLE #sAffectedRowIDs;  
END



GO
