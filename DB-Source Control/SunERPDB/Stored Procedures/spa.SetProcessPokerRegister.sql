SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerRegister]
	@pNickName nvarchar(50),
	@pProfilePic varchar(50),
	@pPwd varchar(50),
	@pPhone nvarchar(50),
	@pFirstname nvarchar(50),
	@pPassport varchar(64),
	@pBirthDate DATE,
	@pPokerSessionRID　BIGINT,
	@pAppName VARCHAR(24),
	@pIpAddr VARCHAR(100),
	@pMainCompNo INT,
	@pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sSetPokerAgent XML,
			@sSetPokerSession XML,
			@sSessID BIGINT,
			@sBeginTranCount INT = 0,
			@sSessionTableName VARCHAR(50) = 'PokerSession',
			@sPokerAgentTableName VARCHAR(50) = 'PokerAgent',
			@sPokerSessionRID BIGINT,
			@sPokerAgentRID BIGINT;

	CREATE TABLE #tmpSetPokerAgent (
		RowID nvarchar(50),
		AgentCodeIn VARCHAR(14),
		PokerNickName nvarchar(50),
		IsActivatePoker char(1),
		IsInsurePoker char(1),
		IsPokerMNotic char(1),
		ExcludePokerComm char(1),
		PokerShowWinPercent char(1),
		ProfilePic varchar(50),
		PreferLang varchar(50),
		ChatID varchar(64),
		ChatPW varchar(50),
		ChatToken varchar(255),
		ChatAuth varchar(255),
		IsActivateAgent char(1),
		UserId varchar(64),
		Password varchar(50),
		Tel nvarchar(50),
		PassportName nvarchar(50),
		PassportId varchar(64),
		BirthDate Date,
		UpdBy bigint,
		UpdDT datetime2(7),
		RecordState VARCHAR(1)
	)
	CREATE TABLE #tmpSetPokerSession (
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
	)

	SET @sBeginTranCount = @@trancount;

	BEGIN TRY;
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN
	END;

	-- create new poker agent

	EXEC spa.GetRowID @pMainCompNo, @sPokerAgentTableName, @sPokerAgentRID OUTPUT;
	INSERT INTO #tmpSetPokerAgent (
		RowID,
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
		IsActivateAgent,
		UserId,
		Password,
		Tel,
		PassportName,
		PassportId,
		BirthDate,
		UpdBy,
		UpdDT,
		RecordState
	) VALUES (
		@sPokerAgentRID,
		'',
		@pNickName,
		'Y',
		'',
		'',
		'',
		'',
		@pProfilePic,
		'',
		'',
		'',
		'',
		'',
		'N',
		'',
		@pPwd,
		@pPhone,
		@pFirstname,
		@pPassport,
		@pBirthDate,
		0,
		SYSDATETIME(),
		'I'
	)

	SET @sSetPokerAgent =
	(
		SELECT	tmp.RowID,
				tmp.AgentCodeIn,
				tmp.PokerNickName,
				tmp.IsActivatePoker,
				tmp.IsInsurePoker,
				tmp.IsPokerMNotic,
				tmp.ExcludePokerComm,
				tmp.PokerShowWinPercent,
				tmp.ProfilePic,
				tmp.PreferLang,
				tmp.ChatID,
				tmp.ChatPW,
				tmp.ChatToken,
				tmp.ChatAuth,
				tmp.IsActivateAgent,
				tmp.UserId,
				tmp.Password,
				tmp.Tel,
				tmp.PassportName,
				tmp.PassportId,
				tmp.BirthDate,
				tmp.UpdBy,
				tmp.UpdDT,
				tmp.RecordState
		FROM #tmpSetPokerAgent AS tmp
		FOR XML RAW('Record'), ROOT('DataSet')
	);

	-- Create new session and set recStatus of old session as 'T' 
	UPDATE dbo.PokerSession
	SET RecStatus = 'T', UpdDT = SYSDATETIME()
	WHERE RowID = @pPokerSessionRID

	EXEC spa.GetRowID @pMainCompNo,@sSessionTableName,@sPokerSessionRID OUTPUT;
	INSERT INTO #tmpSetPokerSession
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
	    @sPokerAgentRID,            -- AgentCodein - varchar(14)
	    @pAppName,            -- AppName - varchar(24)
	    '',            -- ExtToken - varchar(500)
	    @pIpAddr,            -- IpAddr - varchar(100)
	    'member',            -- UserType - varchar(10)
	    'A',            -- RecStatus - varchar(1)
	    0,             -- UpdBy - bigint
	    SYSDATETIME(), -- UpdDT - datetime2(7)
	    0,             -- VoidBy - bigint
	    SYSDATETIME(), -- VoidDT - datetime2(7)
	    'I'             -- RecordState - varchar(1)
	)

	SET @sSetPokerSession=(  
		SELECT	sess.RowID,
				sess.AgentCodein,
				sess.AppName,
				sess.ExtToken,
				sess.IpAddr,
				sess.UserType,
				sess.RecStatus,
				sess.UpdBy,
				sess.UpdDT,
				sess.VoidBy,
				sess.VoidDT,
				sess.RecordState
		FROM #tmpSetPokerSession AS sess
		FOR XML RAW('Record'), ROOT('DataSet')
	)

	EXEC spa.SetPokerAgent @pXML = @sSetPokerAgent,			-- xml
						   @pMainCompNo = 0,				-- int
						   @pTestMode = 0,					--int
						   @pNonceToken = '',               -- varchar(64)
						   @pErrCode = @pErrCode OUTPUT,    -- int
						   @pErrMsg = @pErrMsg OUTPUT;      -- nvarchar(200)

	
	EXEC spa.SetPokerSession @pXML = @sSetPokerSession,   -- xml
							@pMainCompNo = 0,  -- int
							@pTestMode = 0,               -- int
							@pNonceToken = '',            -- varchar(64)
							@pErrCode = @pErrCode OUTPUT, -- int
							@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	-- Return PokerAgentRID, PokerSessionRID
	SELECT	agent.RowID,
			sess.RowID AS PokerSessionRID
	FROM dbo.PokerAgent AS agent, dbo.PokerSession AS sess
	WHERE agent.RowID = @sPokerAgentRID AND sess.RowID = @sSessID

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
