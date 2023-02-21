SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAccountTypeUpComp]
(
	/*
		版面：R#65941,OP#35317,[新會籍]Sunpeople會籍部升降級推送，新會籍客人升降级提醒(場館)

		用途：獲取SMS的內容

		exec [spq].[GetSMSAccountTypeUpComp] 10000000016094
	*/
	@pAgentAccountTypeTranV2RowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtn TABLE(
		AccountCard VARCHAR(1) NOT NULL, --G/A/S
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		AgentNickName NVARCHAR(40),
		AccountSubTypeFmName NVARCHAR(50),
		AccountSubTypeToName NVARCHAR(50),
		UpdDt DATETIME2(7) NOT NULL
	)

	INSERT INTO @sRtn
	(
		AccountCard,
	    AgentCodeIn,
	    AgentCode_Display,
	    AgentCName,
	    AgentNickName,
	    AccountSubTypeFmName,
	    AccountSubTypeToName,
	    UpdDt
	)
	SELECT IIF(LEFT(aattv.wAccountTypeFm,1) IN ('G','A','S'),LEFT(aattv.wAccountTypeFm,1),LEFT(aattv.wAccountTypeTo,1)),
		   aattv.wAgentCodeIn, 
		   ma.wAgentCode_Display,
		   ma.wCName,
		   ma.wNickName,
		   CASE WHEN CHARINDEX('-',mlufm.wTitle) = 0 THEN '' ELSE RIGHT(mlufm.wTitle, LEN(mlufm.wTitle) - CHARINDEX('-',mlufm.wTitle)) END AS wAccountSubTypeFmName,
		   CASE WHEN CHARINDEX('-',mluto.wTitle) = 0 THEN '' ELSE RIGHT(mluto.wTitle, LEN(mluto.wTitle) - CHARINDEX('-',mluto.wTitle)) END AS wAccountSubTypeToName,
		   aattv.wUpdDt
	FROM RollsMary.dbo.eAgentAccountTypeTranV2 aattv
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = aattv.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlufm ON mlufm.wType = 'AGENT_ACCT_TYPE' AND mlufm.wCode = aattv.wAccountTypeFm
	LEFT JOIN RollsMary.dbo.mLookUp mluto ON mluto.wType = 'AGENT_ACCT_TYPE' AND mluto.wCode = aattv.wAccountTypeTo
	WHERE aattv.RowID = @pAgentAccountTypeTranV2RowID;

	SELECT *
	FROM @sRtn
END
GO
