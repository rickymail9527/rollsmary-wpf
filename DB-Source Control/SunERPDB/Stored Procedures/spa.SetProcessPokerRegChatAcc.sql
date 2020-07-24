SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerRegChatAcc]
(	
	@pAgentCodeIn VARCHAR(14),
	@pChatID VARCHAR(64),			
	@pChatPW VARCHAR(50),
	@pChatToken  VARCHAR(255),  
	@pChatAuth  VARCHAR(255),   
    @pMainCompNo			INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PokerSession', -- For RowID
    	@sBeginTranCount		INT = 0,  
		@sNow					DATETIME2 = dbo.fnUTC8Now(),
		@sPokerAgent XML;
		



		DECLARE @vDataSet_SetPokerAgent  TABLE
		(
			RowNum      BIGINT,
			[AgentCodeIn] [varchar] (14),
			[PokerNickName] [nvarchar] (50),
			[IsActivatePoker] [char] (1),
			IsInsurePoker [char] (1)  ,
			IsPokerMNotic [char] (1)  ,
			[ExcludePokerComm] [char] (1),
			[PokerShowWinPercent] [char] (1),
			[ProfilePic] [varchar] (50) ,
			[PreferLang] [varchar] (50),
			[ChatID] [varchar] (64),
			[ChatPW] [varchar] (50),
			[ChatToken] [varchar] (50),
			[ChatAuth] [varchar] (50),
			[UpdBy] [BIGINT],
			[UpdDT] datetime2(7),
			RecordState VARCHAR(1)
		);
	
		
	
	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		 ;WITH ctePokerAgent AS(
			SELECT RowID,
				   AgentCodeIn,
                   PokerNickName,
                   IsActivatePoker,
                   IsInsurePoker,
                   IsPokerMNotic,
                   ExcludePokerComm,
                   PokerShowWinPercent,
                   ProfilePic,
                   PreferLang,
                   @pChatID AS  ChatID,
                   @pChatPW AS   ChatPW,
                   @pChatToken AS  ChatToken,
                   @pChatAuth AS ChatAuth,
				   RowID AS UserId,
                   0 as  UpdBy,
                   @sNow AS UpdDT,
				   'U' AS RecordState
				   FROM dbo.PokerAgent WHERE ((AgentCodeIn <> '' AND AgentCodeIn=@pAgentCodeIn) OR (AgentCodeIn = '' AND CAST(RowID AS VARCHAR(14))=@pAgentCodeIn))
		    )
				SELECT @sPokerAgent= (  
							SELECT ctepa.RowID,
							   ctepa.AgentCodeIn,
							   ctepa.PokerNickName,
							   ctepa.IsActivatePoker,
							   ctepa.IsInsurePoker,
							   ctepa.IsPokerMNotic,
							   ctepa.ExcludePokerComm,
							   ctepa.PokerShowWinPercent,
							   ctepa.ProfilePic,
							   ctepa.PreferLang,
							   ctepa.ChatID,
							   ctepa.ChatPW,
							   ctepa.ChatToken,
							   ctepa.ChatAuth,
							   ctepa.UserId,
							   ctepa.UpdBy,
							   ctepa.UpdDT,
							   'U' AS RecordState
						FROM ctePokerAgent AS ctepa
						FOR XML RAW('Record'), ROOT('DataSet')
						)
                

					   EXEC spa.SetPokerAgent @pXML = @sPokerAgent,                 -- xml
											@pMainCompNo = @pMainCompNo,             -- int
											@pTestMode = 0,               -- int
											@pNonceToken = '',            -- varchar(64)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
               



		

	 IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
		
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
      



    END CATCH
	

END





GO
