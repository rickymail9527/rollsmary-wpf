SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAcctTypeGamblerUsedRollingDtV4]
(
/*
		OP#35026  取得Gambler UsedRollingDt	


*/
	@pGamblersList NVARCHAR(MAX),
	@pDate  	DATETIME2(7) = null,
	@pTestMode  INT = 0,--0 r
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = ''  OUTPUT
/*
	2019-12-30_22:56:51 還要進一步處理 GetAgentAcctTypeGamblerUsedRollingDtV4
*/
)
AS
begin
	--GetAgentAcctTypeGamblerUsedRollingDtV4
	DECLARE @sNow   DATETIME2(7)  = dbo.fnUTC8Now(),
		@pStartDt	DATETIME2(7) = NULL;
	SET @pDate = ISNULL(@pDate,@sNow);

	SET @pStartDt = DATEADD(MONTH,-2, FORMAT(@pDate,'yyyy-MM-01'));

	CREATE TABLE #sAgentList_UsedRollingDtV4 (
		AgentCodeIn VARCHAR(14),
		AccountTypeOrg VARCHAR(10)
	);

	CREATE TABLE #sOrgAgentAccountTypeTranV2_UsedRollingDtV4 (
		RowID BIGINT,
		AgentCodeIn VARCHAR(14),
		AccountType  varchar(10),
		UsedRollingEndDt DATETIME2(7),
		UpdDt DATETIME2(7)
	)

	CREATE TABLE #sRtn_UsedRollingDtV4 (
		AgentCodeIn VARCHAR(14),
		AccountType  varchar(10),
		UsedRollingEndDt DATETIME2(7)
	)

	INSERT INTO #sAgentList_UsedRollingDtV4(AgentCodeIn, AccountTypeOrg)
		SELECT AgentCodeIn, AccountTypeOrg
			FROM OPENJSON(@pGamblersList)
			WITH(
				AgentCodeIn VARCHAR(14),
		AccountTypeOrg VARCHAR(10)
			);


	IF @pTestMode = 21
	BEGIN
		SELECT eaattv.RowID,eaattv.wAgentCodeIn,eaattv.wAccountTypeTo,wUsedRollingEndDt,eaattv.wUpdDt
		FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv
		INNER JOIN #sAgentList_UsedRollingDtV4 AS sal ON eaattv.wAgentCodeIn = sal.AgentCodeIn AND eaattv.wAccountTypeTo > sal.AccountTypeOrg
		LEFT JOIN SUNERP.dbo.AgentAccType AS aat on eaattv.wAgentCodeIn = aat.AgentCodeIn AND 
					aat.AccountType = eaattv.wAccountTypeTo AND aat.LevelDate  = eaattv.wLevelDate
		WHERE eaattv.wRuleGroupTo = 'GAMBLER' AND eaattv.wRecStatus = 'A' AND  eaattv.wUpdDt >= @pStartDt AND eaattv.wUsedRollingEndDt IS NOT NULL AND aat.AgentCodeIn IS NULL
	END

	INSERT INTO #sOrgAgentAccountTypeTranV2_UsedRollingDtV4(RowID, AgentCodeIn, AccountType, UsedRollingEndDt, UpdDt)
	SELECT eaattv.RowID,eaattv.wAgentCodeIn,eaattv.wAccountTypeTo,wUsedRollingEndDt,eaattv.wUpdDt
		FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv
		INNER JOIN #sAgentList_UsedRollingDtV4 AS sal ON eaattv.wAgentCodeIn = sal.AgentCodeIn AND eaattv.wAccountTypeTo > sal.AccountTypeOrg
		LEFT JOIN SUNERP.dbo.AgentAccType AS aat on eaattv.wAgentCodeIn = aat.AgentCodeIn AND 
					aat.AccountType = eaattv.wAccountTypeTo AND aat.LevelDate  = eaattv.wLevelDate
		WHERE eaattv.wRuleGroupTo = 'GAMBLER' AND eaattv.wRecStatus = 'A' AND  eaattv.wUpdDt >= @pStartDt AND eaattv.wUsedRollingEndDt IS NOT NULL AND aat.AgentCodeIn IS NULL

		INSERT INTO #sRtn_UsedRollingDtV4(AgentCodeIn, AccountType, UsedRollingEndDt)
			SELECT soaattv.AgentCodeIn, MAX(soaattv.AccountType) AS AccountType, MAX(soaattv.UsedRollingEndDt) AS UsedRollingEndDt
				FROM #sOrgAgentAccountTypeTranV2_UsedRollingDtV4 AS soaattv
				GROUP BY soaattv.AgentCodeIn

	IF @pRtnResult = 'Y'
	BEGIN
		SELECT r.AgentCodeIn, r.AccountType, r.UsedRollingEndDt FROM #sRtn_UsedRollingDtV4 r
	END
	ELSE 
	BEGIN
		SELECT @pResultJson =  (
			SELECT r.AgentCodeIn, r.AccountType, r.UsedRollingEndDt
			 FROM #sRtn_UsedRollingDtV4 r 
			 FOR JSON PATH
		 );
	END


	IF OBJECT_ID('tempdb..#sAgentList_UsedRollingDtV4') IS NOT NULL
		DROP TABLE #sAgentList_UsedRollingDtV4;
	IF OBJECT_ID('tempdb..#sOrgAgentAccountTypeTranV2_UsedRollingDtV4') IS NOT NULL
		DROP TABLE #sOrgAgentAccountTypeTranV2_UsedRollingDtV4;
	IF OBJECT_ID('tempdb..#sRtn_UsedRollingDtV4') IS NOT NULL
		DROP TABLE #sRtn_UsedRollingDtV4;
END
GO
