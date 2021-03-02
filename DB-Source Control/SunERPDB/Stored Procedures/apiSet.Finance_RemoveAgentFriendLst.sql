SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_RemoveAgentFriendLst] ( 
	/*
		Finance App
		8.4 Delete Agent Friend Lst 轉帳-刪除好友

		EXEC [apiSet].[Finance_RemoveAgentFriendLst] '1000031235', '1000010500', 0, '0'

	*/
	@pAgentCodeIn			VARCHAR(14),
	@pAgentCodeIn_Friend	VARCHAR(14),

	@pErrCode				INT = 0 OUTPUT ,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	
	DECLARE @sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
	        @sAgentCodeIn_Friend	VARCHAR(14) = @pAgentCodeIn_Friend;

	DECLARE @sBeginTranCount	INT = 0,
	        @sMainCompNo		INT = 33;

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
	
		IF Isnull(@sAgentCodeIn, '') = ''  OR Isnull(@sAgentCodeIn_Friend, '') = '' 
		  BEGIN 
			  SET @pErrCode = 1000; 
			  SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING'; 

			  RAISERROR(@pErrMsg,16,1); 
		  END; 

		-- AgentCodeIn not find in agent friends list
		IF (SELECT Count(agentcodein) FROM [SUNERP].[dbo].[FinanceAppsAgentFriendLst] aafl WHERE  aafl.agentcodein = @sAgentCodeIn AND aafl.sysstatus = 'Y') < 1 
		  BEGIN 
			  SET @pErrCode = 8020; 
			  SET @pErrMsg = 'ERR_AGENCODEIN_RECORDS_NOT_EXISTS'; 

			  RAISERROR(@pErrMsg,16,1); 
		  END; 

		--AgentCodeIn_Friend not find for this Agent in agent friends list
		IF (SELECT Count(agentcodein) FROM [SUNERP].[dbo].[FinanceAppsAgentFriendLst] aafl WHERE  aafl.agentcodein = @sAgentCodeIn  AND aafl.agentcodein_friend = @sAgentCodeIn_Friend AND aafl.sysstatus = 'Y') < 1 
		  BEGIN 
			  SET @pErrCode = 8020; 
			  SET @pErrMsg = 'ERR_AGENCODEIN_FRIEND_RECORDS_NOT_EXISTS'; 

			  RAISERROR(@pErrMsg,16,1); 
		  END; 

		UPDATE [SUNERP].[dbo].[FinanceAppsAgentFriendLst] 
			SET    sysstatus = 'D' 
			WHERE  agentcodein = @sAgentCodeIn 
				   AND agentcodein_friend = @sAgentCodeIn_Friend 
				   AND sysstatus = 'Y'; 

	END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage	NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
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

	 SELECT @pErrMsg
END
GO
