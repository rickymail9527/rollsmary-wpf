SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerSignIn]
(	@pPokerSessionRID NVARCHAR(100),
	@pPokerAppName VARCHAR(24),
	@pAgentCodeIn VARCHAR(14),
	@pPokerNickName NVARCHAR(50),			
	@pIpAddr VARCHAR(100),
	@planguage  VARCHAR(50),   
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
		@sPokerAgent XML,
		@sPokerSession XML,
		@sPokerSessionRID BIGINT,
		@sIsNewPokerAgent BIT=0 ;

		--SET @pErrMsg =
		--	@pPokerSessionRID  + ' ' +
		--	@pPokerAppName + ' '  +
		--	@pAgentCodeIn + ' '  +
		--	@pPokerNickName + ' '		 +
		--	@pIpAddr + ' ' +
		--	@planguage  + ' '

		--	RETURN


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
				RecordState VARCHAR(1)
		);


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
	
		
	

    SET @sBeginTranCount = @@trancount;
	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		 IF (SELECT ps.UserType FROM dbo.PokerSession ps WHERE CAST(ps.RowID AS NVARCHAR(100))=@pPokerSessionRID )='guest' BEGIN

			IF ( SELECT pa.PokerNickName FROM sunerp.dbo.PokerAgent pa WHERE pa.AgentCodeIn=@pAgentCodeIn  OR ( pa.AgentCodeIn='' AND CAST(pa.RowID AS VARCHAR(14))=@pAgentCodeIn))='' BEGIN
							SET @sIsNewPokerAgent=1;
			END

			IF ( SELECT pa.Tel FROM sunerp.dbo.PokerAgent pa WHERE pa.AgentCodeIn=@pAgentCodeIn  OR ( pa.AgentCodeIn='' AND CAST(pa.RowID AS VARCHAR(14))=@pAgentCodeIn))='' BEGIN
							SET @sIsNewPokerAgent=1;
			END
            
			/*
		   IF(SELECT COUNT(1) FROM dbo.PokerAgent pa WHERE pa.AgentCodeIn=@pAgentCodeIn OR ( pa.AgentCodeIn='' AND pa.RowID=@pAgentCodeIn))=0 BEGIN

				WITH ctePokerAgent AS(
					SELECT @pAgentCodeIn AS  AgentCodeIn,
						   @pPokerNickName AS  PokerNickName,
						   'Y' AS IsActivatePoker,
						   'N' AS IsInsurePoker,
						   'N' AS IsPokerMNotic,
						   'N'AS  ExcludePokerComm,
						   'Y' AS   PokerShowWinPercent,
							SUBSTRING(CAST( FLOOR(RAND() * 174 + 1000) AS  varchar(4)),2,3)AS ProfilePic,
						   @planguage AS  PreferLang,
						   '' AS ChatID,
						   '' as ChatPW,
						   '' AS    ChatToken,
						   '' AS       ChatAuth,
							0 AS  UpdBy,
							@sNow AS   UpdDT 		
				)
					SELECT @sPokerAgent= (  
							SELECT ctepa.AgentCodeIn,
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
							   ctepa.UpdBy,
							   ctepa.UpdDT,
							   'I' AS RecordState
						FROM ctePokerAgent AS ctepa
						FOR XML RAW('Record'), ROOT('DataSet')
						)
                
                   INSERT INTO @sReturnRowID
				   EXEC spa.SetPokerAgent @pXML = @sPokerAgent,                 -- xml
											@pMainCompNo = @pMainCompNo,             -- int
											@pTestMode = 0,               -- int
											@pNonceToken = '',            -- varchar(64)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
               

			 END
			 
			*/
			-- IF ISNULL(@pPokerSessionRID,0)=0 BEGIN
		        EXEC spa.GetRowID @pMainCompNo,@sThisTableName,@sPokerSessionRID OUTPUT;
       --     END
	     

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
	                RecordState
	            )
	            VALUES
	            (  
	                @sPokerSessionRID,             -- RowID - bigint
	                @pAgentCodeIn,            -- AgentCodein - varchar(14)
	                @pPokerAppName,            -- AppName - varchar(24)
	                '',            -- ExtToken - varchar(500)
	                @pIpAddr,            -- IpAddr - varchar(100)
	                CASE WHEN ISNULL(@pAgentCodeIn,'')='' then 'guest' ELSE 'member' END ,            -- UserType - varchar(10)
	                'A',            -- RecStatus - varchar(1)
	                0,             -- UpdBy - bigint
	                SYSDATETIME(), -- UpdDT - datetime2(7)
	                0,             -- VoidBy - bigint
	                SYSDATETIME(), -- VoidDT - datetime2(7)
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
	  		                                  	                                                

	
																																  
		 END ELSE BEGIN
		   SET @pErrCode = 2107;
		   SET @pErrMsg = N'Invalid session';
		 --  RETURN;
		END

		SELECT CAST(ISNULL(pa.RowID,pa2.RowID) AS BIGINT) AS PokerAgentRID,
			   CAST(ps.RowID AS NVARCHAR(100)) AS PokerSessionRID,
               ps.AgentCodeIn ,
               ps.AppName,
			   ISNULL(pa.PokerNickName,pa2.PokerNickName) PokerNickName,		    
               ps.UserType,
			   ISNULL(pa.ProfilePic,pa2.ProfilePic) ProfilePic,         
			   @sIsNewPokerAgent AS IsNewPokerAgent,
			   ISNULL(pa.UserId,pa2.UserId) UserId
			   FROM dbo.PokerSession ps
			   LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn =ps.AgentCodeIn 
		       LEFT JOIN dbo.PokerAgent pa2 ON pa2.RowID=ps.AgentCodeIn
			   WHERE ps.RowID=@sPokerSessionRID
        

		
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
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);-- + 
			--@pPokerSessionRID  + ' ' +
			--@pPokerAppName + ' '  +
			--@pAgentCodeIn + ' '  +
			--@pPokerNickName + ' '		 +
			--@pIpAddr + ' ' +
			--@planguage  + ' '
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
      



    END CATCH
	

END






GO
