SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessUpdatePokerUser]
(	
	@pUsrRID	 BIGINT,
	@pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PokerSession', -- For RowID
    	@sBeginTranCount		INT = 0,  
		@sNow					DATETIME2 = dbo.fnUTC8Now(),
		@sPokerUser XML,
		@sPokerSession XML,
		@sPokerSessionRID BIGINT,
		@sIsNewPokerAgent BIT=0 ;




    SET @sBeginTranCount = @@trancount;
	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END


		
		EXEC spa.SetPokerUser @pXML = @pXML,                 -- xml
		                      @pMainCompNo = @pMainCompNo,             -- int
		                      @pTestMode = 0,               -- int
		                      @pNonceToken = @pNonceToken,            -- varchar(64)
		                      @pErrCode = @pErrCode OUTPUT, -- int
		                      @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
	


		    SELECT mu.wUsrId AS UsrId,
				   pu.UsrRID,
				   'admin'AS UserType,
				   pu.NickName,		 
				   pu.PreferLang,
				   pu.RecStatus
			FROM dbo.PokerUser pu
			INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID=pu.UsrRID			
			WHERE pu.UsrRID=@pUsrRID
				
        

		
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
