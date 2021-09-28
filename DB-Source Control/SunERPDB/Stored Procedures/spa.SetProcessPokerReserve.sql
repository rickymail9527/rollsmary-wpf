SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessPokerReserve]
	@pXML XML,
	-- @pPokerReserveRID BIGINT,
    @pPokerTranRID BIGINT,
	@pAgentCodeIn VARCHAR(14),
	-- @pRecStage VARCHAR(10),
	-- @pRecordState VARCHAR(1),
	@pMainCompNo INT,
	@pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode    INT     = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
   	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		    @sBeginTranCount INT = 0,
			-- @sRowID BIGINT = ISNULL(@pPokerReserveRID, 0),
			@sSetPokerReserve XML;
			-- @sThisTableName VARCHAR(50) = 'PokerReserve';

    DECLARE @vDataSet_SetPokerReserve  TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,     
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
		UpdDT             DATETIME2(7),
        RecordState       VARCHAR(1),
		IsInsertInvite	  VARCHAR(1),
		CustPhoto         VARCHAR(50),
		CustNickName      NVARCHAR(50),
		CustName          NVARCHAR(50),
		CustID            VARCHAR(64),
		PokerCentreRID    BIGINT
    );

	


	INSERT INTO @vDataSet_SetPokerReserve
    (	RowNum,
        RowID,     
        GameType,
		PokerAgentRollRID,
		AgentCodeIn,
		CompNo,
		CageCodeIn,
		PokaiAppRID,
		PokerTranRID,
        PokerDate,
        ReservedDT,
        ReservedCount,
        RecStage ,
        CrtTimestamp,
		CrtBy,
		UpdBy, 
		UpdDT,
        RecordState,
		IsInsertInvite,
		CustPhoto,
		CustNickName,
		CustName,
		CustID,
		PokerCentreRID 
    )
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@PokerReserveRID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@PokerReserveRID', 'BIGINT')        AS RowID,      
           pt.GameType							            AS GameType,
		   0										        AS PokerAgentRollRID,
		   @pAgentCodeIn                                    AS AgentCodeIn,
		   pt.CompNo					                    AS CompNo,
		   pt.CageCodeIn							        AS CageCodeIn,
           ISNULL(pt.PokaiAppRID,'')			            AS PokaiAppRID,
		   pt.RowID							                AS PokerTranRID,
           pt.PokerDate						                AS PokerDate,
           pt.StartDT								        AS ReservedDT,
           1												AS ReservedCount,
           CASE WHEN T.tmp.value('@RecStage', 'VARCHAR(10)') = '' THEN pr.RecStage ELSE T.tmp.value('@RecStage', 'VARCHAR(10)') END        AS RecStage,
           @sNow											AS CrtTimestamp,
		   0												AS CrtBy,
		   0												AS UpdBy,
		   @sNow											AS UpdDT,
           T.tmp.value('@RecordState', 'VARCHAR(1)')        AS RecordState,
		   CASE WHEN T.tmp.value('@RecordState','VARCHAR(1)')='INVITE' THEN 'Y' ELSE 'N' END,
		   T.tmp.value('@CustPhoto', 'VARCHAR(50)')         AS CustPhone,
		   T.tmp.value('@CustNickName', 'NVARCHAR(50)')     AS CustNickName,
		   ''												AS CustName,
		   ''												AS CustID,
		   ''												AS PokerCentreRID
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
	INNER JOIN dbo.PokerTran pt ON pt.RowID=@pPokerTranRID
	LEFT JOIN dbo.PokerReserve pr ON pr.RowID=T.tmp.value('@PokerReserveRID', 'BIGINT')
    WHERE T.tmp.value('@PokerReserveRID', 'BIGINT') IS NOT NULL
	

	
--	SET @pMainCompNo= 	(SELECT  pt.CompNo  FROM dbo.PokerTran pt WHERE RowID=@pPokerTranRID);

/*
	IF(ISNULL(@sRowID,0) = 0) BEGIN
		EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
	END

	INSERT INTO @vDataSet_SetPokerReserve
	(	   
	    RowID,
	    GameType,
	    PokerAgentRollRID,
	    AgentCodeIn,
	    CompNo,
	    CageCodeIn,
	    PokaiAppRID,
	    PokerTranRID,
	    PokerDate,
	    ReservedDT,
	    ReservedCount,
	    RecStage,
	    CrtTimestamp,
	    CrtBy,
	    UpdBy,
	    UpdDT,
	    RecordState,
		IsInsertInvite,
	    CustPhoto,
		CustNickName,
		CustName,
		CustID,
		PokerCentreRID 
	)	
	SELECT @sRowID,
		pt.GameType,
		0 ,
		@pAgentCodeIn,
		pt.CompNo,
		pt.CageCodeIn,
		ISNULL(pt.PokaiAppRID,'') AS PokaiAppRID,
		pt.RowID,
		pt.PokerDate,
		pt.StartDT,
		1,
		@pRecStage,
		@sNow,
		0,
		0,
		@sNow,
		@pRecordState,
		CASE WHEN @pRecStage='INVITE' THEN 'Y' ELSE 'N' END,
		'',
		'',
		'',
		'',
		0
	FROM dbo.PokerTran pt WHERE RowID=@pPokerTranRID
*/

					
			
	BEGIN TRY;
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN
	END;

	     SET @sSetPokerReserve =
            (
                SELECT dsspr.RowID AS PokerReserveRID,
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
                       dsspr.UpdDT,
                       dsspr.RecordState,
					   dsspr.IsInsertInvite,
					   dsspr.CustPhoto,
		               dsspr.CustNickName,
		               dsspr.CustName,
		               dsspr.CustID,
		               dsspr.PokerCentreRID 
                FROM @vDataSet_SetPokerReserve AS dsspr
                FOR XML RAW('Record'), ROOT('DataSet')
            );

		
		EXEC spa.SetPokerReserve @pXML = @sSetPokerReserve,                 -- xml
		                         @pMainCompNo = @pMainCompNo,             -- int
		                         @pTestMode = 0,               -- int
		                         @pNonceToken = '',            -- varchar(64)
		                         @pErrCode = @pErrCode OUTPUT, -- int
		                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		SELECT *
        FROM dbo.PokerReserve WHERE PokerTranRID = @pPokerTranRID AND AgentCodeIn = @pAgentCodeIn AND RecStatus <> 'T'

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
