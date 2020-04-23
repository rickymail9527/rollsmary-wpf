SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetProcessPokerTranAgentLst]
	(
		@pPokaiAppRID VARCHAR(36)='',
		@pPokerTranRID BIGINT=0
	)
AS
BEGIN
	DECLARE @vDataSet_GetPokerTranAgentLst TABLE(
		RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		PokerTranAgentRollRID BIGINT,
        PokerAgentRollRID BIGINT,
        TableRID BIGINT,
        CompNo INT,
        CageCodeIn VARCHAR(14),
        RoomCName NVARCHAR(50),
        wRoomEName NVARCHAR(50),
        TableCName NVARCHAR(30),
        TableEName NVARCHAR(40),
        PokerTranRID BIGINT,
        PokaiAppRID VARCHAR(36),
        AgentCodeIn VARCHAR(14),
        SeatID INT,
        SeatType VARCHAR(5),
        AgentCode_Display NVARCHAR(30),
        Agent_CName NVARCHAR(50),
        Agent_NickName NVARCHAR(40),
        PokerNickName NVARCHAR(50),
        AuthAgentCodeIn VARCHAR(14),
        AuthAgentCode_Display NVARCHAR(30),
        AuthAgent_CName NVARCHAR(50),
        AuthAgent_NickName NVARCHAR(40),
        CapitalAmt NUMERIC(18,4),
        ChipAmt NUMERIC(18,4),
        PendingAmount NUMERIC(18,4),
        TableChipAmt NUMERIC(18,4),
        WinLossAmt NUMERIC(18,4),
        SysRemark NVARCHAR(200),
        SMSRemark NVARCHAR(200),
        StartDT DATETIME2(7),
        EndDT DATETIME2(7),
        PokerTranAgentRollStatus CHAR(1),
        RecStage VARCHAR(10),
        UpdBy BIGINT,
        UpdByCName NVARCHAR(30),
        UpdDT DATETIME2(7),
        CompCommRate NUMERIC(18,4),
        AgentCommRate NUMERIC(18,4),
        IsOwner CHAR(1),
        CrtTimestamp DATETIME2(7),
        CrtBy BIGINT,
        HasSendSMS CHAR(1),
        CurrCode VARCHAR(3),
        ChipCode VARCHAR(10),
        FxRate NUMERIC(12,6),
        RollingCentreBatchGuid VARCHAR(30),
        RollingCentreRefNo VARCHAR(30),
        CrtByCName NVARCHAR(30),
        AccountType VARCHAR(10),
        isReservePlayer CHAR(1),
        PokerReserveRID BIGINT,
        IsHighly_Valued VARCHAR(1),
        MthInterestAmt NUMERIC(18,6),
        StoreCashChip NUMERIC(18,6),
        AgentIdentity VARCHAR(20),
        wCreateDate DATETIME2(7),
        MarketLevelType VARCHAR(10)
	)

	DECLARE @vDataSet_GetPokerReserveLst TABLE (
		RowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		PokerReserveRID　BIGINT,
		GameType VARCHAR(15),
		PokerAgentRollRID BIGINT,
		AgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		CompNo INT,
		CageCodeIn VARCHAR(14),
		TableRID BIGINT,
		TableCName NVARCHAR(30),
		CompCName NVARCHAR(30),
		CompEName NVARCHAR(40),
		PokerTranRID BIGINT,
		RefNo VARCHAR(20),
		PokerDate DATE,
		ReservedDT DATETIME2(7),
		ReservedCount INT,
		RecStatus CHAR(1),
		RecStage VARCHAR(14),
		CrtBy BIGINT,
		CrtTimestamp DATETIME2(7),
		UpdByCName NVARCHAR(30),
		UptDT DATETIME2(7),
		RankingOrder BIGINT
	)

	INSERT INTO @vDataSet_GetPokerTranAgentLst
	EXEC spq.GetPokerTranAgentLst	@pPokaiAppRID = @pPokaiAppRID,
									@pPokerTranRID =0,
									@pTableRID=0,
									@pCompNo=0,
									@pCageCodeIn='',
									@pShowLeavePlayer=1, --true:show all場面數  false:只Show最後一條條場面數 
									@pShowReservePlayer=1

	INSERT INTO @vDataSet_GetPokerReserveLst
	EXEC spq.GetPokerReserveLst @PokaiAppRID = @pPokaiAppRID,        -- varchar(36)
	                            @PokerTranRID = @pPokerTranRID,        -- bigint
	                            @AgentCodeIn = '',        -- varchar(14)
	                            @CompNo = 0,              -- int
	                            @CageCodeIn = '',         -- varchar(14)
	                            @GameType = '',           -- varchar(15)
	                            @PokerDate = null -- date

	SELECT d.PokerTranRID,
           d.AgentCodeIn,
           d.AgentCode_Display,
           d.Agent_CName,
           d.Agent_NickName,
           d.PokerNickName,
           d.RecStage,
		   d.PokerTranAgentRollStatus,
           d.IsOwner,
		   agent.ProfilePic,
		   (CASE WHEN pr.RecStage = 'INVITE' THEN 'Y' ELSE 'N' END) AS IsInvited,
		   lvl.RecLevel,
		   lvl.RecExp,
		   elvl.FromExp,
		   elvl.ToExp,
		   pr.ReservedDT AS JoinedAt
	FROM (SELECT tmp.AgentCodeIn, MAX(tmp.RowNum) AS MaxRowNum
		FROM @vDataSet_GetPokerTranAgentLst tmp
		GROUP BY tmp.AgentCodeIn) groupAgent
	INNER JOIN @vDataSet_GetPokerTranAgentLst d ON d.AgentCodeIn = groupAgent.AgentCodeIn AND d.RowNum = groupAgent.MaxRowNum
	LEFT JOIN dbo.PokerAgent agent ON agent.AgentCodeIn = d.AgentCodeIn
	LEFT JOIN dbo.PokerLevel lvl ON lvl.AgentCodeIn = d.AgentCodeIn
	LEFT JOIN dbo.PokerExpLevel elvl ON elvl.RecLevel = lvl.RecLevel
	LEFT JOIN (
		SELECT pr.PokerTranRID, pr.RecStage, pr.ReservedDT, pr.AgentCodeIn
		FROM (SELECT MAX(tmppr.RowNum) AS MaxRowNum
			FROM @vDataSet_GetPokerReserveLst tmppr 
			GROUP BY tmppr.PokerTranRID) grouppr 
		INNER JOIN @vDataSet_GetPokerReserveLst pr ON pr.RowNum = grouppr.MaxRowNum
	) pr ON pr.PokerTranRID = d.PokerTranRID AND pr.AgentCodeIn = d.AgentCodeIn

END

GO
