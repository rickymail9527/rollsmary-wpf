SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRecover]
	/*
		exec [spa].[SetPitTranRecover] 80000000010046, 33000000010001, 10, 0, 0, ''
	*/
    @pPitTranRID    BIGINT,
	@pUpdBy			BIGINT,
    @pMainCompNo    INT,
    @pTestMode      INT, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
    
    SET @pErrCode = 0;
    SET @pErrMsg  = '';
        
	
    DECLARE  
        @sBeginTranCount INT          = 0,               
        @sUpdDT          DATETIME2(7) = dbo.fnUTC8Now(),  
		@sTableName		 VARCHAR(30) = 'PitTran',
		@sAgentLineGrp	 NVARCHAR(10) = ''

    SET @sBeginTranCount = @@trancount;
		
    BEGIN TRY
        IF @sBeginTranCount = 0 
        BEGIN
        	BEGIN TRAN

			-- checking: PitTran -> RecStatus 唔係D 既就唔RECOVER
			IF (SELECT COUNT(*) FROM dbo.PitTran pt WHERE pt.RowID = @pPitTranRID AND pt.RecStatus <> 'D') > 0 BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = N'記錄沒有被刪除/已恢復, 所以不能恢愎此場面數';
				RAISERROR(@pErrMsg, 11, 1);
			END

			
			UPDATE pt
			SET RecStatus = 'A', UpdBy = @pUpdBy, UpdDT = @sUpdDT
			FROM dbo.PitTran pt
			WHERE pt.RowID = @pPitTranRID	
			
			
			--Syn Record To Other LineGrp , AgentLineGrp = V 先Syn
			SELECT @sAgentLineGrp = wLineGrp 
			FROM RollsMary.dbo.mAgent ma
			INNER JOIN dbo.PitTran pt ON pt.AgentCodeIn = ma.wAgentCodeIn
			WHERE pt.RowID = @pPitTranRID
			IF @sAgentLineGrp = 'V' 
			BEGIN
			EXEC RollsMary.spa.SynRecToOthLineGrp @pCompMainNo = @pMainCompNo ,    -- int
												   @pTableName = @sTableName ,     -- varchar(100)
												   @pRowId = @pPitTranRID ,        -- bigint
												   @pActionType = 'U' ,            -- varchar(10)
												   @pAgentLineGrp = @sAgentLineGrp , -- nvarchar(10)
												   @pSyncType = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'     -- varchar(10)
												   @pIsPostNow = 0 ,                -- bit
												   @pErrCode = @pErrCode OUTPUT ,   -- int
												   @pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)
			 IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
			END
			
					
					
			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
				   COMMIT;
		
			END	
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
        SET @pErrMsg = @sCatchErrorMessage;
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			PRINT @pErrMsg  
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	
	
		END
		ELSE
				THROW
    END CATCH

END










GO
