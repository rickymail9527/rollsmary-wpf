SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetAcctTypeRuleGadeByGroupV4]
(
/*
	 OP#32175, OP#34846,OP#35026  取AccountType的層級BY  RuleGroup

	 select  SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4('AGENT','A01') AS AGENT_A01,
			  SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4('GAMBLER','G02') AS GAMBLER_G01,	
	        SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4('SHARE','s02') AS SHARE_S02,
			SUNERP.dbo.fnGetAcctTypeRuleGadeByGroupV4('AGENT','G02') AS AGENT_G01	 
*/
	@pRuleGroup   VARCHAR(20),
	@pAccountType VARCHAR(14)
)
RETURNS INT
AS
BEGIN
	DECLARE @sRuleGade INT = 0;
	IF @pRuleGroup = 'AGENT' AND @pAccountType IN('A01','A02','A03','A04')
	BEGIN
		SET @sRuleGade = CONVERT(int,RIGHT(@pAccountType, 2));
	END
	ELSE IF  @pRuleGroup = 'GAMBLER' AND @pAccountType IN('G01','G02','G03','G04','G05','G06')
	BEGIN
		SET @sRuleGade = CONVERT(int,RIGHT(@pAccountType, 2));
	END
	ELSE IF  @pRuleGroup = 'SHARE' AND @pAccountType  IN('S01','S02')
	BEGIN
		SET @sRuleGade = CONVERT(int,RIGHT(@pAccountType, 2));
	END

	RETURN @sRuleGade

END

GO
