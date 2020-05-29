SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProcessPokerContact]
    (
		@pOwnerAgentCodeIn VARCHAR(14),	
		@pAgentCodeInLst NVARCHAR(MAX),
		@pRecordState VARCHAR(1),	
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
			@sSetPokerContact XML,
			@sThisTableName VARCHAR(50) = 'PokerContact';
			
				
		DECLARE  @sTmp_AgentCodeIn TABLE (
			AgentCodeIn VARCHAR(14)	
		)
		
		INSERT INTO @sTmp_AgentCodeIn
		SELECT AgentCodeIn AS AgentCodeIn
		FROM OPENJSON(@pAgentCodeInLst) 
		WITH (			 	  
			AgentCodeIn  VARCHAR(14) N'$.AgentCodeIn'             	
		);

		
    DECLARE @vDataSet_SetPokerContact  TABLE
    (
         RowNum      BIGINT,
         RowID  BIGINT,
         OwnerAgentCodeIn VARCHAR(14),
         AgentCodeIn VARCHAR(14),
         ChatID VARCHAR(64),
         RecStatus CHAR(1),
         UpdBy BIGINT,
         UpdDT DATETIME2(7),
         CrtBy BIGINT,
         CrtTimestamp DATETIME2(7),
		 RecordState VARCHAR(1)
    );
	
	

    SET @sBeginTranCount = @@trancount;

	BEGIN TRY;
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN
	END;
		
		IF @pRecordState='I' BEGIN
		/*	INSERT INTO dbo.PokerContact
			(
			    OwnerAgentCodeIn,
			    AgentCodeIn,
				RecStatus,
			    ChatID,
			    UpdBy,
			    UpdDT,
			    CrtBy,
			    CrtTimestamp
				
			)
			SELECT @pOwnerAgentCodeIn AS  OwnerAgentCodeIn,
				   sta.AgentCodeIn,
				   'A',
				   pa.ChatID,
				   0,
				   @sNow,
				   0,
				   @sNow
				FROM dbo.PokerAgent pa
				INNER JOIN @sTmp_AgentCodeIn sta ON pa.AgentCodeIn=sta.AgentCodeIn		*/

				
		
				;WITH ctePokerContact AS(
					SELECT 0 AS  RowID,
						   @pOwnerAgentCodeIn AS  OwnerAgentCodeIn,
						   stac.AgentCodeIn,
						   pa.ChatID,
						   'A' AS RecStatus,
						   0 AS UpdBy,
						   @sNow AS UpdDT,
						   0 AS CrtBy,
						   @sNow AS CrtTimestamp									   
					 FROM @sTmp_AgentCodeIn	 stac
					 INNER JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=stac.AgentCodeIn
				)
					SELECT @sSetPokerContact= (  
							SELECT ctepa.RowID,
                                   ctepa.OwnerAgentCodeIn,
                                   ctepa.AgentCodeIn,
                                   ctepa.ChatID,
                                   ctepa.RecStatus,
                                   ctepa.UpdBy,
                                   ctepa.UpdDT,
                                   ctepa.CrtBy,
                                   ctepa.CrtTimestamp,
								  'I' AS RecordState
					       	FROM ctePokerContact AS ctepa
							FOR XML RAW('Record'), ROOT('DataSet')
						)
                
               
				   EXEC spa.SetPokerContact @pXML = @sSetPokerContact,                 -- xml
											@pMainCompNo = @pMainCompNo,             -- int
											@pTestMode = 0,               -- int
											@pNonceToken = '',            -- varchar(64)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
               
		
		END

	
		IF @pRecordState='D' BEGIN
			;WITH ctePokerContact AS(
					SELECT pc.RowID AS  RowID,
						   @pOwnerAgentCodeIn AS  OwnerAgentCodeIn,
						   stac.AgentCodeIn,
						   pa.ChatID,
						   'A' AS RecStatus,
						   0 AS UpdBy,
						   @sNow AS UpdDT,
						   0 AS CrtBy,
						   @sNow AS CrtTimestamp									   
					 FROM @sTmp_AgentCodeIn	 stac
					 INNER JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=stac.AgentCodeIn
					 INNER JOIN dbo.PokerContact pc ON pc.AgentCodeIn=stac.AgentCodeIn AND pc.OwnerAgentCodeIn=@pOwnerAgentCodeIn
				)
					SELECT @sSetPokerContact= (  
							SELECT ctepa.RowID,
                                   ctepa.OwnerAgentCodeIn,
                                   ctepa.AgentCodeIn,
                                   ctepa.ChatID,
                                   ctepa.RecStatus,
                                   ctepa.UpdBy,
                                   ctepa.UpdDT,
                                   ctepa.CrtBy,
                                   ctepa.CrtTimestamp,
								  'D' AS RecordState
					       	FROM ctePokerContact AS ctepa
							FOR XML RAW('Record'), ROOT('DataSet')
						)
                
               
				   EXEC spa.SetPokerContact @pXML = @sSetPokerContact,                 -- xml
											@pMainCompNo = @pMainCompNo,             -- int
											@pTestMode = 0,               -- int
											@pNonceToken = '',            -- varchar(64)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			
		END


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
