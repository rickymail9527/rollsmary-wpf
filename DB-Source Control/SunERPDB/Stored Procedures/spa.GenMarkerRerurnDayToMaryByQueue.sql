SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[GenMarkerRerurnDayToMaryByQueue](
   /*
      版面: job - 同步回M數期至RollsMary罰息設定(Queue 处理)  OP#32369

		DECLARE   @pErrCode INT = 0 ,
					@pErrMsg NVARCHAR(200);
		EXEC  [spa].[GenMarkerRerurnDayToMaryByQueue] 1,@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS ErrCode, @pErrMsg AS ErrMsg
   */
	  @sTestMode INT = 0,  
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex			INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sCompCount INT = 0,
			@sLoopIndex INT = 1,
			@sCompNo    INT;

    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';
	  
	SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn),RowID = CONVERT(BIGINT,0),AgentCodeIn,SpParam = CONVERT(VARCHAR(MAX),'') 
	INTO #sData_GenMarkerRerurnDayToMaryByQueue   
	FROM (
	        SELECT CASE WHEN ProfileTranType = 'D' THEN cs.AgentCodeIn ELSE ma.wUpLvlAgentCodeIn END AS AgentCodeIn
			FROM SUNERP.dbo.AgentProfileConditionSet  cs
			LEFT JOIN  RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn =  cs.AgentCodeIn
			WHERE  RecStatus = 'A' 
	 ) AS data GROUP BY AgentCodeIn
	  
	BEGIN TRY
		IF EXISTS(SELECT 1 FROM #sData_GenMarkerRerurnDayToMaryByQueue)
		BEGIN
			IF @sBeginTranCount = 0
			BEGIN
			   BEGIN TRAN;
			END;

			--QueProc處理
            SELECT @sRecCount = COUNT(*) FROM #sData_GenMarkerRerurnDayToMaryByQueue
			WHILE @sCurrIndex <= @sRecCount BEGIN
				EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
				UPDATE #sData_GenMarkerRerurnDayToMaryByQueue
				SET RowID = @sRowID,
					SpParam =  '@pUplvlAgentCodeIn=''' + AgentCodeIn + '''' +
								', @pTestMode=0' +
								', @pErrCode=@pErrCode OUTPUT' +
								', @pErrMsg=@pErrMsg OUTPUT' 
				WHERE RowNum = @sCurrIndex
						      
				SET @sCurrIndex = @sCurrIndex + 1;
			END	
							
			INSERT INTO RollsMary.dbo.eQueProcs
				(
					RowID,
					wCompNo,
					wProcsType,
					wSpName,
					wSpParam,
					wStatus,
					wCrtDt,
					wCrtBy,
					wUpdDt,
					wUpdBy,
					wResponse,
					wPriority
				)
			SELECT    
					RowID,             -- RowID - bigint
					10,             -- wCompNo - int
					'SYNC_AGENTPROFILE_MARKERRERURNDAY',            -- wProcsType - varchar(50)
					'SUNERP.spa.GenMarkerRerurnDayToIOUPenaltySet',            -- wSpName - varchar(50)
					SpParam,               -- wSpParam - nvarchar(max)
					'O',                    -- wStatus - varchar(1)
					@sNow,                -- wCrtDt - datetime2(7)
					1000000000,             -- wCrtBy - bigint
					@sNow,                 -- wUpdDt - datetime2(7)
					1000000000,             -- wUpdBy - bigint
					N'',           -- wResponse - nvarchar(max)
					5              -- wPriority - int
		    FROM  #sData_GenMarkerRerurnDayToMaryByQueue
            
			IF @sTestMode = 1 BEGIN
				SELECT * FROM #sData_GenMarkerRerurnDayToMaryByQueue
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END
		END
    END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET  @sErrorNum = ERROR_NUMBER();
        SET	 @sCatchErrorMessage = ERROR_MESSAGE();
		SET	 @xstate = XACT_STATE();
        SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;
		
                -- Write Log
                EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW;
	END CATCH

	IF OBJECT_ID('tempdb..#sData_GenMarkerRerurnDayToMaryByQueue') IS NOT NULL
        DROP TABLE #sData_GenMarkerRerurnDayToMaryByQueue;	
END

GO
