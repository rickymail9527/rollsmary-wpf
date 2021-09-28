SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProcessPokerUpdatePreferLang]
    (
		@pAgentCodeIn VARCHAR(14),
		@pPreferLang VARCHAR(10),
		@pMainCompNo INT,
		@pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@pErrCode    INT     = 0 OUTPUT,
		@pErrMsg     NVARCHAR(200) OUTPUT
    )
AS 
    BEGIN	  

	   	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		    @sBeginTranCount INT = 0,
			@sRowID BIGINT = 0,
			@sSetPokerAgent XML,
			@sThisTableName VARCHAR(50) = 'PokerAgent';
			
	

		DECLARE @vDataSet_SetPokerAgent  TABLE
		(
			RowNum      BIGINT,
			RowID       BIGINT,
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
			[ChatToken] [varchar] (255),
			[ChatAuth] [varchar] (255),
			[UpdBy] [BIGINT],
			[UpdDT] datetime2(7),
			RecordState VARCHAR(1)
		);
		

    SET @sBeginTranCount = @@trancount;

	BEGIN TRY;
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN
	END;
	
	       INSERT INTO   @vDataSet_SetPokerAgent
	            (	
					RowID,
	                AgentCodeIn,
	                PokerNickName,
	                IsActivatePoker,
	                IsInsurePoker,
	                IsPokerMNotic,
	                ExcludePokerComm,
	                PokerShowWinPercent,
	                ProfilePic,
	                PreferLang,
	                ChatID,
	                ChatPW,
	                ChatToken,
	                ChatAuth,
	                UpdBy,
	                UpdDT,
	                RecordState
	            )	          
	          SELECT RowID, 
			         AgentCodeIn,
                     PokerNickName,
                     IsActivatePoker,
                     IsInsurePoker,
                     IsPokerMNotic,
                     ExcludePokerComm,
                     PokerShowWinPercent AS PokerShowWinPercent,
                     ProfilePic,
                     @pPreferLang AS  PreferLang,
                     ChatID,
                     ChatPW,
                     ChatToken,
                     ChatAuth,
                     UpdBy,
                     @sNow,
					 'U' AS RecordState
			  FROM dbo.PokerAgent pa 
			  WHERE @pAgentCodeIn= CASE WHEN ISNULL(pa.AgentCodeIn,'')='' THEN CAST(pa.RowID AS VARCHAR(14)) ELSE pa.AgentCodeIn END AND ISNULL(@pAgentCodeIn,'')!=''

			SET @sSetPokerAgent=(  SELECT dsspa.RowID,
										  dsspa.AgentCodeIn,
                                          dsspa.PokerNickName,
                                          dsspa.IsActivatePoker,
                                          dsspa.IsInsurePoker,
                                          dsspa.IsPokerMNotic,
                                          dsspa.ExcludePokerComm,
                                          dsspa.PokerShowWinPercent,
                                          dsspa.ProfilePic,
                                          dsspa.PreferLang,
                                          dsspa.ChatID,
                                          dsspa.ChatPW,
                                          dsspa.ChatToken,
                                          dsspa.ChatAuth,
                                          dsspa.UpdBy,
                                          dsspa.UpdDT,
                                          dsspa.RecordState
									FROM @vDataSet_SetPokerAgent AS dsspa
									FOR XML RAW('Record'), ROOT('DataSet')
									)
									
	 EXEC spa.SetPokerAgent @pXML = @sSetPokerAgent,                 -- xml
	                        @pMainCompNo = @pMainCompNo,             -- int
	                        @pTestMode = 0,               -- int
	                        @pNonceToken = '',            -- varchar(64)
	                        @pErrCode = @pErrCode OUTPUT, -- int
	                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	 
	  		                                  	                  																                                                          
				 

   
	IF @sBeginTranCount = 0
		AND @@trancount > 0
	BEGIN		
	--ROLLBACK	
		COMMIT
	END
	END TRY
	
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg
	END CATCH

    END;















GO
