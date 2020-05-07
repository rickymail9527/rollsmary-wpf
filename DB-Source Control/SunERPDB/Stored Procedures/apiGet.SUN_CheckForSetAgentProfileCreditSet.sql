SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE PROCEDURE [apiGet].[SUN_CheckForSetAgentProfileCreditSet]

(
   /*
	 API>SUN  18.6.5 CheckForSetAgentProfileCreditSet  Check 下線獨立戶口設置 ->批額多貨幣設定
	 2019-07-29 14:41:50 Create SP
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,   
	  @pReturnResultSet CHAR(1) = 'N',   
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

/*	  
	 DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC [apiGet].[SUN_CheckForSetAgentProfileCreditSet]
		N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	    }',
		N' [{
			"AgentCodeIn": "1000010181",
			"List":[{
				"CurrCode": "HKD",   
				"CreditAmtTemp": 500,
				"CreditStatus":"O" },
			   {
				"CurrCode": "USD",   
				"CreditAmtTemp": 322,
				"CreditStatus":"O"
				}]
        }]'
		,'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
	   SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 

 */
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED; 
		        
        BEGIN TRY
		    SELECT @pBaseJson = (
				SELECT TestMode = 1
				  FOR JSON PATH
			);
            EXEC [apiSet].[SUN_SetAgentProfileCreditSet] @pBaseJson=@pBaseJson, -- nvarchar(max)
                @pJson= @pJson, -- nvarchar(max)
                @pReturnResultSet='N', -- char(1)
                @pErrCode=@pErrCode OUTPUT, -- int
                @pErrMsg=@pErrMsg OUTPUT -- nvarchar(200)
            
						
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
		
	    END CATCH

END
GO
