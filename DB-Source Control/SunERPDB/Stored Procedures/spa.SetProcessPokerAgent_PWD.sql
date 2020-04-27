SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerAgent_PWD]
/*
*/
(
    @pRowID					BIGINT,
	@pPassword				VARCHAR(50),	
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sPokerAgentXML			XML,
		@sNow DATETIME2(7) = dbo.fnUTC8Now();

	--for dbml		
    /*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

			SET @sPokerAgentXML = (
				SELECT @pRowID AS RowID,
					pa.AgentCodeIn,
					pa.PokerNickName,
					pa.IsActivatePoker,
					pa.IsInsurePoker,
					pa.IsPokerMNotic,
					pa.ExcludePokerComm,
					pa.PokerShowWinPercent,
					pa.ProfilePic,
					pa.PreferLang,
					pa.ChatID,
					pa.ChatPW,
					pa.ChatToken,
					pa.ChatAuth,
					pa.IsActivateAgent,
					pa.UserId,
					@pPassword AS [Password],
					pa.Tel,
					pa.PassportName,
					pa.PassportId,
					pa.BirthDate,
					pa.UpdBy,
					@sNow AS UpdDT,
					pa.RecStatus,
					pa.CrtTimestamp,
					'U' AS RecordState
				FROM dbo.PokerAgent AS pa WHERE RowID = @pRowID
				FOR XML RAW('Record'), ROOT('DataSet')
			) 

			EXEC spa.SetPokerAgent @pXML = @sPokerAgentXML,                 -- xml
			                       @pMainCompNo = 10,             -- int
			                       @pTestMode = 0,               -- int
			                       @pNonceToken = '',            -- varchar(64)
			                       @pErrCode = @pErrCode OUTPUT, -- int
			                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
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
