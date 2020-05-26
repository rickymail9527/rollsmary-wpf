SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetInvitePokerReserve]
    @pPokerTranRID BIGINT,
	@pAgentCodeIn VARCHAR(14),
	@pMainCompNo INT,
	@pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode    INT     = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
   	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		    @sBeginTranCount INT = 0,
			@sSetPokerReserve XML,
			@sPokerReserveRID BIGINT,
			@sTableName VARCHAR(50) = 'PokerReserve';

	DECLARE @sProfilePic VARCHAR(50) = '000',
			@sPokerNickName NVARCHAR(50) = '';

	SELECT @sProfilePic = ProfilePic,
		   @sPokerNickName = PokerNickName
	FROM dbo.PokerAgent
	WHERE (AgentCodeIn = @pAgentCodeIn AND IsActivateAgent='Y') OR (IsActivateAgent='N' AND RowID = CAST(@pAgentCodeIn AS BIGINT))

    CREATE TABLE #tmpSetPokerReserve (
        PokerReserveRID		BIGINT,
		RecStage			VARCHAR(10),
		RecordState			VARCHAR(1),
		CustPhoto			VARCHAR(50),
		CustNickName		NVARCHAR(50)
    );
	EXEC spa.GetRowID @pMainCompNo, @sTableName, @sPokerReserveRID OUTPUT;

	INSERT INTO #tmpSetPokerReserve (
		PokerReserveRID,
		RecStage,
		RecordState,
		CustPhoto,
		CustNickName
	) VALUES (
		@sPokerReserveRID,
		'INVITE',
		'I',
		@sProfilePic,
		@sPokerNickName
	)
			
	BEGIN TRY;
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN
	END;

		SET @sSetPokerReserve =
		(
			SELECT tmp.PokerReserveRID				AS PokerReserveRID,
					pt.GameType						AS GameType,
					0								AS PokerAgentRollRID,
					@pAgentCodeIn					AS AgentCodeIn,
					pt.CompNo						AS CompNo,
					pt.CageCodeIn					AS CageCodeIn,
					ISNULL(pt.PokaiAppRID, '')		AS PokaiAppRID,
					@pPokerTranRID					AS PokerTranRID, 
					pt.PokerDate					AS PokerDate,
					SYSDATETIME()					AS ReservedDT,
					1								AS ReservedCount,
					tmp.RecStage					AS RecStage,
					SYSDATETIME()					AS CrtTimestamp,
					0								AS CrtBy,
					0								AS UpdBy,
					SYSDATETIME()					AS UpdDT,
					tmp.RecordState					AS RecordState,
					'Y'								AS IsInsertInvite,
					tmp.CustPhoto					AS CustPhoto,
					tmp.CustNickName				AS CustNickName,
					''							AS CustName,
					''							AS CustID,
					''							AS PokerCentreRID
			FROM #tmpSetPokerReserve AS tmp
			INNER JOIN dbo.PokerTran pt ON pt.RowID = @pPokerTranRID
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		
		EXEC spa.SetPokerReserve @pXML = @sSetPokerReserve,                 -- xml
								 @pMainCompNo = @pMainCompNo,             -- int
		                         @pTestMode = 0,               -- int
		                         @pNonceToken = '',            -- varchar(64)
		                         @pErrCode = @pErrCode OUTPUT, -- int
		                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		SELECT RowID, AgentCodeIn, RecStage, UpdBy, UpdDT
        FROM dbo.PokerReserve
		WHERE RowID = @sPokerReserveRID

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
