SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetPokerReserveWithPokerNickName]
    @pXML        XML,
	@pPokerAgentCodeIn VARCHAR(14),
	@pPokerNickName NVARCHAR(50),
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
   	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sPokerReserveDocHandle		INT,
	     	@sPokerReserveXMLStr	    XML,
		    @sBeginTranCount INT = 0,
			@sAgentCodeIn BIGINT = 0,
			@sThisTableName VARCHAR(50) = 'PokerReserve';

    	--for dbml
	
	DECLARE @result table(
		pRowID BIGINT
	)
	/*SELECT * FROM @result
	RETURN;
	--*/
    


	EXEC sp_xml_preparedocument @sPokerReserveDocHandle	 OUTPUT,@pXML
			   
    	SELECT
		RowNum = ROW_NUMBER() OVER(ORDER BY PokerReserveRID), 
	    *
	INTO
		#sDataSetPokerReserve
	FROM OPENXML (@sPokerReserveDocHandle, 'DataSet/Record', 1)
	WITH (
        PokerReserveRID   BIGINT,     
        GameType          VARCHAR(15),
		PokerAgentRollRID BIGINT,
		AgentCodeIn		  VARCHAR(14),
		CompNo		      INT,
		CageCodeIn        VARCHAR(14),
		PokaiAppRID	      VARCHAR(36),
		PokerTranRID	  BIGINT,
        PokerDate         DATE,
        ReservedDT        DATETIME2(7),
        ReservedCount     INT,
        RecStage          VARCHAR(10),
        CrtTimestamp      DATETIME2(7),
		CrtBy             BIGINT,
		UpdBy             BIGINT,
		UptDT             DATETIME2(7),
        RecordState       VARCHAR(1),
		IsInsertInvite    VARCHAR(1),
		CustPhoto         VARCHAR(50),
		CustNickName      NVARCHAR(50),
		CustName          NVARCHAR(50),
		CustID            VARCHAR(64),
		PokerCentreRID    BIGINT
	)
			
		BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END


		SELECT @sPokerReserveXMLStr = (
			SELECT     dsspr.PokerReserveRID,
                       dsspr.GameType,
                       dsspr.PokerAgentRollRID,
                       dsspr.AgentCodeIn,
                       dsspr.CompNo,
                       dsspr.CageCodeIn,
                       dsspr.PokaiAppRID,
                       dsspr.PokerTranRID,
                       dsspr.PokerDate,
                       dsspr.ReservedDT,
                       dsspr.ReservedCount,
                       dsspr.RecStage,
                       dsspr.CrtTimestamp,
                       dsspr.CrtBy,
                       dsspr.UpdBy,
                       dsspr.UptDT,
                       dsspr.RecordState,
					   dsspr.IsInsertInvite,
					   dsspr.CustPhoto,
		               dsspr.CustNickName,
		               dsspr.CustName,
		               dsspr.CustID,
		               dsspr.PokerCentreRID   

                FROM #sDataSetPokerReserve dsspr
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
				
		EXEC spa.SetPokerReserve @pXML = @sPokerReserveXMLStr,                 -- xml
		                         @pMainCompNo = @pMainCompNo,             -- int
		                         @pTestMode = 0,               -- int
		                         @pNonceToken = '',            -- varchar(64)
		                         @pErrCode = @pErrCode OUTPUT, -- int
		                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

        
		IF(ISNULL((SELECT dsspr.AgentCodeIn FROM #sDataSetPokerReserve dsspr
		           INNER JOIN dbo.PokerAgent pa ON dsspr.AgentCodeIn = pa.AgentCodeIn
		           WHERE pa.AgentCodeIn = @pPokerAgentCodeIn),''))<>''
		BEGIN
		UPDATE dbo.PokerAgent SET PokerNickName = @pPokerNickName WHERE AgentCodeIn = @pPokerAgentCodeIn
		END
		ELSE 
		BEGIN
		INSERT INTO dbo.PokerAgent
		(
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
		    UpdDT
		)
		VALUES
		(   @pPokerAgentCodeIn,           -- AgentCodeIn - varchar(14)
		    @pPokerNickName,          -- PokerNickName - nvarchar(50)
		    'N',           -- IsActivatePoker - char(1)
		    'N',           -- IsInsurePoker - char(1)
		    'N',           -- IsPokerMNotic - char(1)
		    'N',           -- ExcludePokerComm - char(1)
		    'N',           -- PokerShowWinPercent - char(1)
		    '',           -- ProfilePic - varchar(50)
		    '',           -- PreferLang - varchar(50)
		    '',           -- ChatID - varchar(64)
		    '',           -- ChatPW - varchar(50)
		    '',           -- ChatToken - varchar(255)
		    '',           -- ChatAuth - varchar(255)
		    0,            -- UpdBy - bigint
		    SYSDATETIME() -- UpdDT - datetime2(7)
		    )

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
