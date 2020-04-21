SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetIsAccountTypeInRuleGroupV4]
(
/*
	 OP#32175, OP#34846 AccountType的層級是否在RuleGroup裏面
	 Update: 2019-12-09_10:11:41

	 select  [dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER','G01') AS GAMBLER_G01,
			[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER','N01') AS GAMBLER_N01,
			[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER','A01') AS GAMBLER_A01,
			[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER','S01') AS GAMBLER_S01,
			[dbo].[fnGetIsAccountTypeInRuleGroupV4]('AGENT','A01') AS AGENT_A01,
			[dbo].[fnGetIsAccountTypeInRuleGroupV4]('SHARE','A01') AS SHARE_A01,
			[dbo].[fnGetIsAccountTypeInRuleGroupV4]('SHARE','S01') AS SHARE_S01,
			[dbo].[fnGetIsAccountTypeInRuleGroupV4]('N01_NEWROLLING','N01') AS N01_NEWROLLING_N01
*/
	@pRuleGroup   VARCHAR(14), --RuleGroup: GAMBLER 玩家/AGENT 代理/SHARE 股東/N01_NEWROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組
	@pAccountType VARCHAR(14)
)
RETURNS CHAR(1)
AS
BEGIN
	DECLARE @sIsInRuleGroup CHAR(1) = 'N';

	IF @pRuleGroup = 'GAMBLER' AND @pAccountType IN('N01','G01','G02','G03','G04','G05','G06')
	BEGIN
		SET @sIsInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup = 'AGENT' AND @pAccountType IN('N01','A01','A02','A03','A04')
	BEGIN
		SET @sIsInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup = 'SHARE' AND @pAccountType IN('S01','S02')
	BEGIN
		SET @sIsInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup IN('N01_NEWROLLING','N01_OTHER','N01_COMP_ACC') AND @pAccountType IN('N01')
	BEGIN
		SET @sIsInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup IN('UN_GROUP') AND @pAccountType IN('N01')
	BEGIN
		SET @sIsInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup = 'UN_STATUS_T' AND @pAccountType IN('N01','A01','A02','A03','A04','G01','G02','G03','G04','G05','G06','S01','S02')
	BEGIN
		SET @sIsInRuleGroup = 'Y'
	END

	RETURN @sIsInRuleGroup

END

GO
GRANT EXECUTE ON  [dbo].[fnGetIsAccountTypeInRuleGroupV4] TO [ITUserSU]
GO
