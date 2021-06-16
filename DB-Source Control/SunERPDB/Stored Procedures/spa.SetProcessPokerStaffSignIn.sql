SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerStaffSignIn]
(
	@pPokerAppName VARCHAR(24),
	@pUserRId BIGINT,		
	@pIpAddr VARCHAR(100),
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
		@sPokerUser XML,
		@sPokerSession XML,
		@sPokerSessionRID BIGINT,
		@sIsNewPokerAgent BIT=0 ;


		 DECLARE @sReturnRowID TABLE (
	    		RowID		BIGINT
		 )

		--SELECT RowID from @sReturnRowID
		--RETURN 

		CREATE TABLE #tempSignIn(
				PokerSessionRID BIGINT,
				PokerAppName VARCHAR(24),
				AgentCodeIn VARCHAR(14),
				AgentNickName NVARCHAR(50),			
				IpAddr VARCHAR(100),
				language  VARCHAR(50)
		)
				


    DECLARE @vDataSet_SetPokerSession  TABLE
    (			
			RowID BIGINT,
			AgentCodein VARCHAR(14),
			AppName VARCHAR(24),
            ExtToken VARCHAR(500),
            IpAddr VARCHAR(100),
			UserType VARCHAR(10),
            RecStatus VARCHAR(1),
            UpdBy BIGINT,
            UpdDT DATETIME2(7),
            VoidBy BIGINT,
            VoidDT DATETIME2(7),
			UsrRID BIGINT,
			RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
			IF(SELECT COUNT(1) FROM dbo.PokerUser WHERE UsrRID=@pUserRId )=0 BEGIN
			


	

				WITH ctePokerUser AS(
					SELECT @pUserRId AS UsrRID,
						   mu.wUsrId AS NickName,
						  CASE WHEN  ISNULL(mu.wSysLang,'')='' THEN 'zh-TW' ELSE mu.wSysLang END AS PreferLang,
						  'A' AS RecStatus,
						  'I' AS RecordState
					FROM RollsMary.dbo.mUsr mu
					WHERE mu.RowID=@pUserRId
				)
					SELECT @sPokerUser= (  
							SELECT ctepU.UsrRID,
                                   ctepU.NickName,
                                   ctepU.PreferLang,
                                   ctepU.RecStatus,
                                   ctepU.RecordState
						FROM ctePokerUser AS ctepu
						FOR XML RAW('Record'), ROOT('DataSet')
						)
                       			

				   EXEC spa.SetPokerUser @pXML = @sPokerUser,                 -- xml
				                         @pMainCompNo = @pMainCompNo,             -- int
				                         @pTestMode = 0,               -- int
				                         @pNonceToken = '',            -- varchar(64)
				                         @pErrCode = @pErrCode OUTPUT, -- int
				                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
								


			END
            
	
		        EXEC spa.GetRowID @pMainCompNo,@sThisTableName,@sPokerSessionRID OUTPUT;
    
	     

	            INSERT INTO   @vDataSet_SetPokerSession
	            (	               
	                RowID,
	                AgentCodein,
	                AppName,
	                ExtToken,
	                IpAddr,
	                UserType,
	                RecStatus,
	                UpdBy,
	                UpdDT,
	                VoidBy,
	                VoidDT,
					UsrRID,
	                RecordState
	            )
	            VALUES
	            (  
	                @sPokerSessionRID,             -- RowID - bigint
	                '',            -- AgentCodein - varchar(14)
	                @pPokerAppName,            -- AppName - varchar(24)
	                '',            -- ExtToken - varchar(500)
	                @pIpAddr,            -- IpAddr - varchar(100)
	                'admin' ,            -- UserType - varchar(10)
	                'A',            -- RecStatus - varchar(1)
	                0,             -- UpdBy - bigint
	                SYSDATETIME(), -- UpdDT - datetime2(7)
	                0,             -- VoidBy - bigint
	                SYSDATETIME(), -- VoidDT - datetime2(7)
					@pUserRId,
	                'I'             -- RecordState - varchar(1)
					)
					
			SET @sPokerSession=(  SELECT dssps.RowID,
											dssps.AgentCodein,
											dssps.AppName,
											dssps.ExtToken,
											dssps.IpAddr,
											dssps.UserType,
											dssps.RecStatus,
											dssps.UpdBy,
											dssps.UpdDT,
											dssps.VoidBy,
											dssps.VoidDT,
											dssps.UsrRID,
											dssps.RecordState
									FROM @vDataSet_SetPokerSession AS dssps
									FOR XML RAW('Record'), ROOT('DataSet')
									)
												  
	
			  EXEC spa.SetPokerSession @pXML = @sPokerSession,                 -- xml
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = 0,               -- int
									   @pNonceToken = '',            -- varchar(64)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	  		                                  	                                                


	
																																  
	

		SELECT  ps.RowID AS PokerSessionRID,		
				ps.UsrRID,	
			    mu.wUsrId AS UsrId,
				ps.AppName,
				ISNULL(mu.wCName,'') AS Nickname,				  
				ps.UserType              
			   FROM dbo.PokerSession ps		
			   LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ps.UsrRID	 
			   WHERE ps.RowID=@sPokerSessionRID AND ps.RecStatus='A'
			
			   
        

		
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
