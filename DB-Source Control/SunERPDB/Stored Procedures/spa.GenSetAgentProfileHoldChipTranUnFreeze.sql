SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[GenSetAgentProfileHoldChipTranUnFreeze](
   /*
      版面: job - 自動解凍到期存款單(Queue 处理)

		DECLARE   @pErrCode INT = 0 ,
					@pErrMsg NVARCHAR(200);
		EXEC  [spa].[GenSetAgentProfileHoldChipTranUnFreeze] 0,@pErrCode OUTPUT, @pErrMsg OUTPUT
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
			@sCurDate			DATE = GETDATE();

    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';
    
	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID),RowID = CONVERT(BIGINT,0), RowID AS RefRowID,SpParam = CONVERT(VARCHAR(MAX),'')
	INTO #sData_GenSetAgentProfileHoldChipTranUnFreeze
	FROM  SUNERP.dbo.AgentProfileHoldChipTran
	WHERE HoldStatus = 'O' AND 
		  RecStatus = 'A' AND 
		  ExpiryType = 'ONETIME' AND
		  ISNULL(FreezeUUID,'') <> '' AND 
		  ExpiryDate <= @sCurDate

	BEGIN TRY	                
		IF EXISTS(SELECT 1 FROM #sData_GenSetAgentProfileHoldChipTranUnFreeze)
		BEGIN
			IF @sBeginTranCount = 0
			BEGIN
			   BEGIN TRAN;
			END;

			--QueProc處理
            SELECT @sRecCount = COUNT(*) FROM #sData_GenSetAgentProfileHoldChipTranUnFreeze
			WHILE @sCurrIndex <= @sRecCount BEGIN
				EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
				UPDATE #sData_GenSetAgentProfileHoldChipTranUnFreeze
				SET RowID = @sRowID,
					SpParam = '@pBaseJson=N''{
									"TestMode": "0",
									"NonceToken": "",
									"LastUpdDT": "",
									"UpdDataSource":"MARY_QUEUE_SET_HOLD_CHIP_TRAN_UNFREEZE"
								}''' +
					',@pJson=''' + (SELECT RefRowID AS RowID,FreezeType = 'U',LoginAgentCodeIn = '' FROM #sData_GenSetAgentProfileHoldChipTranUnFreeze WHERE RowNum = @sCurrIndex FOR JSON PATH) + '''' +
					', @pMainCompNo=10' +
					', @pReturnResultSet=''N''' +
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
					'AGENTPROFILE_HOLDCHIPTRAN_UNFREEZE',            -- wProcsType - varchar(50)
					'SUNERP.spa.SetProcessAgentProfileHoldChipTranFre',            -- wSpName - varchar(50)
					SpParam,               -- wSpParam - nvarchar(max)
					'O',                    -- wStatus - varchar(1)
					@sNow,                -- wCrtDt - datetime2(7)
					1000000000,             -- wCrtBy - bigint
					@sNow,                 -- wUpdDt - datetime2(7)
					1000000000,             -- wUpdBy - bigint
					N'',           -- wResponse - nvarchar(max)
					5              -- wPriority - int
		     FROM  #sData_GenSetAgentProfileHoldChipTranUnFreeze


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

	IF OBJECT_ID('tempdb..#sData_GenSetAgentProfileHoldChipTranUnFreeze') IS NOT NULL
        DROP TABLE #sData_GenSetAgentProfileHoldChipTranUnFreeze;	
END
GO
