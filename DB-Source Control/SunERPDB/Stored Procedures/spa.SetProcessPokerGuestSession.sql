SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProcessPokerGuestSession]
    (
		@pAgentCodeIn  VARCHAR(14),
		@pAppName VARCHAR(24),
		@pPokerSessionRID BIGINT,
		@pIpAddr VARCHAR(100),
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
			@sSetPokerSession XML,
			@sThisTableName VARCHAR(50) = 'PokerSession';
			

			DECLARE @vDataSet_SetPokerSession  TABLE
    (
			RowNum      BIGINT,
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
	
	

    SET @sBeginTranCount = @@trancount;

	BEGIN TRY;
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN
	END;





	IF (SELECT COUNT(1) FROM dbo.PokerSession ps WHERE ps.RowID=@pPokerSessionRID) =0  BEGIN

		IF ISNULL(@pPokerSessionRID,0)=0 BEGIN
		        EXEC spa.GetRowID @pMainCompNo,@sThisTableName,@pPokerSessionRID OUTPUT;
          END
	     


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
	                @pPokerSessionRID,             -- RowID - bigint
	                @pAgentCodeIn,            -- AgentCodein - varchar(14)
	                @pAppName,            -- AppName - varchar(24)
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
					
			SET @sSetPokerSession=(  SELECT dssps.RowID,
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
												  
	 
			  EXEC spa.SetPokerSession @pXML = @sSetPokerSession,                 -- xml
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = 0,               -- int
									   @pNonceToken = '',            -- varchar(64)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	  		                                  	                                                                          
				 

   END
   

			 SELECT ps.RowID AS PokerSessionRID,
					ps.AgentCodeIn,
					ps.AppName,
					ISNULL(pa.PokerNickName,'') AS PokerNickName,
					ps.UserType,
					ISNULL(pa.ProfilePic,'') AS   ProfilePic           
			FROM dbo.PokerSession ps
			LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=ps.AgentCodeIn
			WHERE ps.RowID=@pPokerSessionRID





   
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
