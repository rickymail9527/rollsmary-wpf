
--OP#36926 [新會籍] 需要把2月到期的積分和級別日期順延

DECLARE @pTestModel int = 1 --1=try run,  0= run


SELECT IIF(@pTestModel <> 0,'Try run','begin run');

declare @pErrCode INT , @pErrMsg NVARCHAR(200),
		 @sJson NVARCHAR(MAX), @sNow DATETIME2 = dbo.fnUTC8Now(), @sBaseJson NVARCHAR(MAX);


    CREATE TABLE #temptable (
				wUpdateOp  VARCHAR(10),
				wAgentCode nvarchar(20),wRemark NVARCHAR(500), wAccountTypeOrg varchar(10), wAccountTypeNew varchar(10),
				wMemberDateNew DATETIME2,wLevelDateNew DATETIME2,
		wRowNum INT,wAgentCodeIn varchar(14),RowID bigint, wAgentLabelElite nvarchar(200)
		);

    INSERT INTO #temptable(wAgentCodeIn, wAccountTypeNew, wAccountTypeOrg, wLevelDateNew, wMemberDateNew, wRowNum)
	SELECT wAgentCodeIn = aat.AgentCodeIn,wAccountTypeNew = ma.wAccountType,wAccountTypeOrg =  ma.wAccountType,
	       wLevelDateNew = CASE WHEN aat.LevelDate = '2020-03-31 23:59:59' THEN '2020-03-31 23:59:59' ELSE aat.LevelDate END,
		   wMemberDateNew = CASE WHEN aat.MemberDate < '2020-03-31 23:59:59' THEN '2020-03-31 23:59:59' ELSE aat.MemberDate END,
	       wRowNum = ROW_NUMBER() OVER ( ORDER BY wAgentCode) 
	FROM [SUNERP].[dbo].[AgentAccType] aat
	INNER JOIN [RollsMary].dbo.mAgent ma ON aat.AgentCodeIn = ma.wAgentCodeIn
	WHERE aat.LevelDate = '2020-02-29 23:59:59' OR aat.MemberDate = '2020-02-29 23:59:59'

  UPDATE t 
		SET t.wRemark = N'因為鑑於本澳現況導致太陽城會員2月份到澳之行程受影響而延期',
			t.wUpdateOp = 'OP#36926'
	  FROM #temptable AS t 

SELECT * FROM #temptable

SELECT @sBaseJson = (
	SELECT pDate = @sNow, TestModel= @pTestModel,UpdDataSource = 'OP#36926_Update_AccountType_Manual.sql',UpdDataAction = 'MANUAL_CHG_ACCT_TYPE',UpdDataTableName = '',UpdDataTableRid = '',
	   Remark = N'因為鑑於本澳現況導致太陽城會員2月份到澳之行程受影響而延期', SysRemark = CONCAT(N'因為鑑於本澳現況導致太陽城會員2月份到澳之行程受影響而延期_OP#36926_Update_AccountType_Manual.sql ',@sNow)
	FOR JSON PATH
);
SELECT @sJson = (SELECT t.wAgentCodeIn , wDate = @sNow 
			,wAccountTypeFm = t.wAccountTypeOrg, wAccountTypeTo = t.wAccountTypeNew, wLevelDate_New = t.wLevelDateNew,wMemberDate_New = ISNULL(t.wMemberDateNew,@sNow),wIsResetMemberLevelDt = 'N'
			FROM #temptable t
			INNER JOIN SUNERP.dbo.AgentAccType AS aat ON t.wAgentCodeIn = aat.AgentCodeIn
			 FOR JSON PATH);
BEGIN TRAN

exec Rollsmary.[spa].[ManualChangeAgentAccountTypeUpDownV4] @pBaseJson = @sBaseJson,
	@pJson= @sJson,
	@pErrCode = @pErrCode OUTPUT,
	@pErrMsg = @pErrMsg OUTPUT
SELECT @pErrCode as ErrCode, @pErrMsg  AS ErrMsg

SELECT IIF(@pTestModel <> 0,'Try run Done','Update Done');


SELECT  'Will Update' AS wUpdateType,t.wUpdateOp,RuleGroup = CASE WHEN aat.RuleGroup = 'GAMBLER' THEN N'玩家' WHEN aat.RuleGroup = 'AGENT' THEN N'代理' ELSE  aat.RuleGroup END,
t.wAgentCodeIn,t.wAgentCode, ma.wCName,eaattv.wAccountTypeFm AS AccountTypeFrom, eaattv.wAccountTypeTo AS wAccountTypeTo,
eaattv.wLevelDateOrg AS　LevelDateFrom, eaattv.wLevelDate AS wLevelDateTo,eaattv.wMemberDate,eaattv.wRemark
INTO #sResultUpdate
	FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv
	INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = eaattv.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.AgentAccType AS aat ON eaattv.wAgentCodeIn = aat.AgentCodeIn
	LEFT JOIN #temptable AS t ON t.wAgentCodeIn = eaattv.wAgentCodeIn 
	WHERE eaattv.wUpdDt >= @sNow
	ORDER BY t.wAgentCode

SELECT eaattv.*
FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv
WHERE  eaattv.wUpdDt >= @sNow 

SELECT * FROM #sResultUpdate
ORDER BY RuleGroup,wUpdateType desc

--2月到期的積分延期到3月
SELECT 'Will update BFTran',wExpirePeriod,wExpirePeriodNew = '202003',* FROM Rollsmary.dbo.eBFTran WHERE wExpirePeriod = '202002'

UPDATE Rollsmary.dbo.eBFTran set wExpirePeriod = '202003',wUpdDt = @sNow WHERE wExpirePeriod = '202002'

IF @pTestModel = 0
	COMMIT
ELSE
	ROLLBACK

IF OBJECT_ID('tempdb..#temptable') IS NOT NULL
	DROP TABLE #temptable
IF OBJECT_ID('tempdb..#sResultUpdate') IS NOT NULL
	DROP TABLE #sResultUpdate;


