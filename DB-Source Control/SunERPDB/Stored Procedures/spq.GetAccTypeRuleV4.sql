SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAccTypeRuleV4]
(
/*
	OP#35026  AccTypeRule 會籍層級計算的Rule, 從AgentAccTypeUpDownRule取Record出來

	exec SUNERP.spq.GetAccTypeRuleV4
*/
	@pRuleGroup VARCHAR(14) = '',
	@pRuleCheckTypeList VARCHAR(200)  = '',
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT
)
AS
BEGIN
		--轉碼層級Rule
	 CREATE TABLE #sAccTypeRule_GetAccTypeRuleV4 (
			RuleGroup VARCHAR(14),
			AccountType VARCHAR(10),
			AccountTypeRuleGade INT,
			RuleCheckType VARCHAR(50),
			RollingUpAmt NUMERIC(18,4),
			RollingUpAmtDesc NVARCHAR(50)
		);
		 DECLARE @s10K	NUMERIC(18,4) = 10000--萬

				--轉碼Rule

		INSERT INTO #sAccTypeRule_GetAccTypeRuleV4(RuleGroup, AccountType, AccountTypeRuleGade, RuleCheckType, RollingUpAmt, RollingUpAmtDesc)	
		 SELECT RuleGroup, aatudr.AccountType,SUNERP.dbo.fnGetAccountTypeRuleGadeV4(aatudr.AccountType),aatudr.RuleCheckType, aatudr.RollingUpAmt10K * @s10K, SUNERP.dbo.fnFormatAmtMinV4(aatudr.RollingUpAmt10K * @s10K)
			FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr
			WHERE aatudr.RuleGroup <>  'D_GAMBLER_AGENT' --AND aatudr.RuleCheckType = 'MONTH_ROLLING';

		INSERT INTO #sAccTypeRule_GetAccTypeRuleV4(RuleGroup, AccountType, AccountTypeRuleGade, RuleCheckType, RollingUpAmt, RollingUpAmtDesc)	
		 SELECT RuleGroup = 'AGENT', aatudr.AccountType,SUNERP.dbo.fnGetAccountTypeRuleGadeV4(aatudr.AccountType),aatudr.RuleCheckType, aatudr.RollingUpAmt10K * @s10K, SUNERP.dbo.fnFormatAmtMinV4(aatudr.RollingUpAmt10K * @s10K)
			FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr
			WHERE aatudr.RuleGroup =  'D_GAMBLER_AGENT' 

		INSERT INTO #sAccTypeRule_GetAccTypeRuleV4(RuleGroup, AccountType, AccountTypeRuleGade, RuleCheckType, RollingUpAmt, RollingUpAmtDesc)	
		 SELECT RuleGroup = 'GAMBLER', aatudr.AccountType,SUNERP.dbo.fnGetAccountTypeRuleGadeV4(aatudr.AccountType),aatudr.RuleCheckType, aatudr.RollingUpAmt10K * @s10K, SUNERP.dbo.fnFormatAmtMinV4(aatudr.RollingUpAmt10K * @s10K)
			FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr
			WHERE aatudr.RuleGroup =  'D_GAMBLER_AGENT' 

	IF @pRtnResult = 'Y'
	BEGIN
		SELECT satr.RuleGroup, satr.AccountType, satr.AccountTypeRuleGade, satr.RuleCheckType, satr.RollingUpAmt, satr.RollingUpAmtDesc 
			FROM #sAccTypeRule_GetAccTypeRuleV4 satr
			WHERE ISNULL(@pRuleGroup,'') = '' OR satr.RuleGroup = @pRuleGroup
			ORDER BY RuleGroup, satr.RuleCheckType, AccountTypeRuleGade
	END
	ELSE
	BEGIN
		SELECT @pResultJson = (
			SELECT satr.RuleGroup, satr.AccountType, satr.AccountTypeRuleGade, satr.RuleCheckType, satr.RollingUpAmt, satr.RollingUpAmtDesc 
			FROM #sAccTypeRule_GetAccTypeRuleV4 satr
			WHERE ISNULL(@pRuleGroup,'') = '' OR satr.RuleGroup = @pRuleGroup
			ORDER BY RuleGroup, AccountTypeRuleGade
			FOR JSON PATH	
		);
	END


	IF OBJECT_ID('tempdb..#sAccTypeRule_GetAccTypeRuleV4') IS NOT NULL
		DROP TABLE #sAccTypeRule_GetAccTypeRuleV4;



END
GO
