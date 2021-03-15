SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetAgentFriendLst]
(
/*
	Finance App
	8.3 Set Agent Friend Lst 轉帳-新增好友

	/*
		EXEC [apiSet].[Finance_SetAgentFriendLst] '1000031235', '1000010053', '系UEAX', "Y", @pErrCode OUTPUT ,@pErrMsg OUTPUT;
		EXEC [apiSet].[Finance_SetAgentFriendLst] '1000031235', '1000010053',  '系UEAX',"Y", "1" ,"1";
		EXEC [apiSet].[Finance_SetAgentFriendLst] '1000031235', '1000010057',  'UEAXX','Y', "1" ,"1";
		EXEC [apiSet].[Finance_SetAgentFriendLst] '1000031235', '1000010058',  'UEAXX','Y', "1" ,"1";

		EXEC [apiSet].[Finance_SetAgentFriendLst] '10000000015857', '10000000015860', '李小恩 Ying',"Y", "1" ,"1";
	*/
*/
	
	@pAgentCodeIn			VARCHAR(14),
	@pAgentCodeIn_Friend	VARCHAR(14),
	@pAgentCName_Friend     NVARCHAR(30),
	@pSysStatus				VARCHAR(1) = 'Y',

	@pErrCode				INT = 0 OUTPUT ,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sAgentCodeIn			VARCHAR(14)  = @pAgentCodeIn,
	        @sAgentCodeIn_Friend	VARCHAR(14)  = @pAgentCodeIn_Friend,
			@sAgentCName_Friend		NVARCHAR(30) = @pAgentCName_Friend,
			@sSysStatus				VARCHAR(1)	 = ISNULL(@pSysStatus,'Y');

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY

		IF ISNULL(@sAgentCodeIn,'') = '' OR ISNULL(@sAgentCodeIn_Friend,'') = '' OR ISNULL(@sAgentCName_Friend,'') = '' OR ISNULL(@sSysStatus,'') = ''
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END	

		-- AgentCodeIn & AgentCodeIn_Friend cannot be the same
		IF @sAgentCodeIn = @sAgentCodeIn_Friend
		BEGIN
			SET @pErrCode = 7018;
			SET @pErrMsg = 'ERR_INVALID_INPUT_AGENTCODEIN_OR_AGENTCODEINFD';
			RAISERROR(@pErrMsg,16,1);
		END	

		-- SysStatus is not correct
		IF (@sSysStatus != 'Y' AND @sSysStatus != 'D')
		BEGIN
			SET @pErrCode = 7018;
			SET @pErrMsg = 'ERR_INVALID_INPUT_SYSSTATUS';
			RAISERROR(@pErrMsg,16,1);
		END	

		-- Agent checking AgentCodeIn exist
		IF (SELECT COUNT(ma.RowID) FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn) < 1
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
			RAISERROR(@pErrMsg,16,1);
		END	

		-- Agent checking AgentCodeIn_Friend exist
		IF (SELECT COUNT(ma.RowID) FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn_Friend) < 1
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_AGENT_FRIEND_NOT_FOUND';
			RAISERROR(@pErrMsg,16,1);
		END	

		-- AgentCodeIn_Friend already exist for this Agent
		IF (SELECT COUNT(aafl.RowID) FROM [SUNERP].[dbo].[FinanceAppsAgentFriendLst] aafl WHERE aafl.AgentCodeIn = @sAgentCodeIn AND aafl.AgentCodeIn_Friend = @sAgentCodeIn_Friend AND aafl.SysStatus = 'Y') > 0
		BEGIN
			SET @pErrCode = 8023;
			SET @pErrMsg = 'ERR_RECORDS_ALREADY_EXISTS_AGENTCODEIN_FRIEND';
			RAISERROR(@pErrMsg,16,1);
		END	;

		-- AgentCName_fd does it match with AgentCodeIn_Friend

		IF (SELECT COUNT(ma.RowID) FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn_Friend AND (ma.wCName = @sAgentCName_Friend)) < 1
		BEGIN
			SET @pErrCode = 9022;
			SET @pErrMsg = 'ERR_AGENTCNAME_FRIEND_NOT_MATCH_WITH_AGENTCODEIN_FRIEND';
			RAISERROR(@pErrMsg,16,1);
		END	

		-- Agent checking AgentCodeIn_Friend Status
		IF (SELECT COUNT(ma.RowID) FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn_Friend AND ma.wStatus <> 'A') > 0
		BEGIN
			SET @pErrCode = 8014;
			SET @pErrMsg = 'ERR_AGENT_IS_TERMINATE';
			RAISERROR(@pErrMsg,16,1);
		END	


		BEGIN
			INSERT [SUNERP].[dbo].[FinanceAppsAgentFriendLst]
			(
			    CrtTimestamp,
			    AgentCodeIn,
			    AgentCodeIn_Friend,
				AgentCName_Friend,
			    SysStatus
			)
			VALUES
			(   
				dbo.fnUTC8Now(), 
			    @sAgentCodeIn,           
			    @sAgentCodeIn_Friend,
				@sAgentCName_Friend,
			    @sSysStatus           
			)

		END 

    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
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

END


--SELECT @pErrMsg



GO
