SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUN_SetAgentProfileOverdueApproval]
(
	/*
	 *******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA *********

	 版面:個人化設定API-下線過期貸款批示

	 DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
	 exec  [apiSet].[SUN_SetAgentProfileOverdueApproval] 
	       N'<DataSet><Record AgentCodeIn="1000010180" EnableOverdueApproval="Y" ConditionOverdueDay="10" ConditionOverAmout="20000" ApproveRolling="Y" ApproveWithdrawal="Y"/></DataSet>'
	        ,0, @pErrCode OUTPUT, @pErrMsg OUTPUT
     SELECT @pErrCode, @pErrMsg 
	*/
      @pXML XML ,      
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileExt', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
		DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			AgentCodeIn VARCHAR(14),EnableOverdueApproval VARCHAR(1), ConditionOverdueDay INT, ConditionOverAmout NUMERIC(18,4), ApproveRolling VARCHAR(1), ApproveWithdrawal VARCHAR(1), 
			RecordState VARCHAR(1)
		)
        
		INSERT INTO @vDataSet_TemDataForSet(
			AgentCodeIn ,EnableOverdueApproval , ConditionOverdueDay , ConditionOverAmout , ApproveRolling , ApproveWithdrawal ,
			RecordState 
		)
	    SELECT AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), REnableOverdueApproval	 = T.tmp.value('@EnableOverdueApproval', 'VARCHAR(1)'), ConditionOverdueDay	 = T.tmp.value('@ConditionOverdueDay', 'INT'), ConditionOverAmout	 = T.tmp.value('@ConditionOverAmout', 'NUMERIC(18,4)'), ApproveRolling	 = T.tmp.value('@ApproveRolling', 'VARCHAR(1)'), ApproveWithdrawal	 = T.tmp.value('@ApproveWithdrawal', 'VARCHAR(1)'), 
			   RecordState  = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXML.nodes('/DataSet/Record') T (tmp)
		        
        BEGIN TRY
		    
			DECLARE @sAgentCodeIn VARCHAR(14),
			        @sEnableOverdueApproval VARCHAR(1),
					@sConditionOverdueDay INT,
					@sConditionOverAmout NUMERIC(18,4),
					@sApproveRolling VARCHAR(1),
					@sApproveWithdrawal VARCHAR(1),
					@sEnableAppsSetting VARCHAR(1);

            SELECT @sAgentCodeIn = AgentCodeIn,@sEnableOverdueApproval = EnableOverdueApproval, 
			       @sConditionOverdueDay = ConditionOverdueDay,@sConditionOverAmout =ConditionOverAmout,
			       @sApproveRolling =ApproveRolling,@sApproveWithdrawal = ApproveWithdrawal
			FROM @vDataSet_TemDataForSet 

			SELECT @sEnableAppsSetting = EnableAppsSetting FROM dbo.AgentProfileExt WHERE AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A'

			IF ISNULL(@sEnableAppsSetting , '') <> 'Y' BEGIN 
			   SET @pErrCode = 100005;
               SET @pErrMsg = N'未開通APP戶口個人化設定，不能儲存';
			   RETURN;
			END

			IF ISNULL(@sEnableOverdueApproval,'') NOT IN ('Y','N')
			BEGIN
			   SET @pErrCode = 100006;
               SET @pErrMsg = N'EnableOverdueApproval must be ''Y'' or ''N''';
			   RETURN;
			END  

			IF ISNULL(@sApproveRolling,'') NOT IN ('Y','N')
			BEGIN
			   SET @pErrCode = 100006;
               SET @pErrMsg = N'ApproveRolling must be ''Y'' or ''N''';
			   RETURN;
			END  

			IF ISNULL(@sApproveWithdrawal,'') NOT IN ('Y','N')
			BEGIN
			   SET @pErrCode = 100006;
               SET @pErrMsg = N'ApproveWithdrawal must be ''Y'' or ''N''';
			   RETURN;
			END  

			IF ISNULL(@sConditionOverdueDay,0) <= 0
			BEGIN
			   SET @pErrCode = 100006;
               SET @pErrMsg = N'ConditionOverdueDay must be greater than zero';
			   RETURN;
			END  

			IF ISNULL(@sConditionOverAmout,0) <= 0
			BEGIN
			   SET @pErrCode = 100006;
               SET @pErrMsg = N'ConditionOverAmout must be greater than zero';
			   RETURN;
			END  
			                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
			UPDATE dbo.AgentProfileExt 
			      SET EnableOverdueApproval = @sEnableOverdueApproval, ConditionOverdueDay = @sConditionOverdueDay, 
			          ConditionOverAmout = @sConditionOverAmout, ApproveRolling = @sApproveRolling, ApproveWithdrawal = @sApproveWithdrawal
			WHERE AgentCodeIn = @sAgentCodeIn AND RecStatus = 'A'					
	        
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
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH
END

GO
