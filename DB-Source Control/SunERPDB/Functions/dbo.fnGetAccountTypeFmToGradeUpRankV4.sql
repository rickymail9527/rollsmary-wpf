SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetAccountTypeFmToGradeUpRankV4]
(
/*
	 OP#32175, OP#34846 根據現To的RuleGroup ,計算pAccountTypeFm 到 AccountTypeTo 是升級(1)或降級(-1)或平級(0), 或 AccountTypeTo不屬於RuleGroup(-2)
	 Update: 2019-12-09_10:11:41

	 select  [dbo].[fnGetAccountTypeFmToGradeUpRankV4]('GAMBLER','G01','G03') AS GAMBLER_G01_G03,
			[dbo].[fnGetAccountTypeFmToGradeUpRankV4]('GAMBLER','N01','A01') AS GAMBLER_N01_A01,
			[dbo].[fnGetAccountTypeFmToGradeUpRankV4]('GAMBLER','A01','G02') AS GAMBLER_A01_G02,
			[dbo].[fnGetAccountTypeFmToGradeUpRankV4]('GAMBLER','S01','S02') AS GAMBLER_S01_S02,
			[dbo].[fnGetAccountTypeFmToGradeUpRankV4]('AGENT','A01','N01') AS AGENT_A01_N01,
			[dbo].[fnGetAccountTypeFmToGradeUpRankV4]('SHARE','A01','S01') AS SHARE_A01,
		    [dbo].[fnGetAccountTypeFmToGradeUpRankV4]('SHARE','S01','S02') AS SHARE_S01,
			[dbo].[fnGetAccountTypeFmToGradeUpRankV4]('N01_NEWROLLING','N01','A03') AS N01_NEWROLLING_N01
*/
	@pRuleGroup   VARCHAR(14), --RuleGroup To: GAMBLER 玩家/AGENT 代理/SHARE 股東/N01_NEWROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組
	@pAccountTypeFm VARCHAR(14),
	@pAccountTypeTo VARCHAR(14)
)
RETURNS INT --1升級, 0平級 降級 -1
AS
BEGIN
	DECLARE @sIsFmInRuleGroup CHAR(1) = 'N',
			@sIsToInRuleGroup CHAR(1) = 'N',
			@sUpDownRank  INT = 0,
			@sFmGrade   INT = -2,
			@sToGrade   INT = -2;

	IF @pRuleGroup = 'GAMBLER' AND @pAccountTypeFm IN('G01','G02','G03','G04','G05','G06')
	BEGIN
		SET @sIsFmInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup = 'AGENT' AND @pAccountTypeFm IN('A01','A02','A03','A04')
	BEGIN
		SET @sIsFmInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup = 'SHARE' AND @pAccountTypeFm IN('S01','S02')
	BEGIN
		SET @sIsFmInRuleGroup = 'Y'
	END

	IF @sIsFmInRuleGroup = 'Y'
	BEGIN
		SELECT @sFmGrade = CONVERT(INT, RIGHT(@pAccountTypeFm,2));
	END

	IF @pAccountTypeFm = 'N01' AND @pRuleGroup <> 'SHARE'
	BEGIN
		SELECT @sFmGrade = 0;
	END

	--To
	IF @pRuleGroup = 'GAMBLER' AND @pAccountTypeTo IN('G01','G02','G03','G04','G05','G06')
	BEGIN
		SET @sIsToInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup = 'AGENT' AND @pAccountTypeTo IN('A01','A02','A03','A04')
	BEGIN
		SET @sIsToInRuleGroup = 'Y'
	END
	ELSE IF @pRuleGroup = 'SHARE' AND @pAccountTypeTo IN('S01','S02')
	BEGIN
		SET @sIsToInRuleGroup = 'Y'
	END

	IF @sIsToInRuleGroup = 'Y'
	BEGIN
		SELECT @sToGrade = CONVERT(INT, RIGHT(@pAccountTypeTo,2));
	END

	IF @pAccountTypeTo = 'N01' AND @pRuleGroup <> 'SHARE'
	BEGIN
		SELECT @sToGrade = 0;
	END

	IF @sToGrade = -2
	BEGIN
		SET @sUpDownRank = -2
	END
	ELSE IF @sFmGrade = @sToGrade
	BEGIN
		SET @sUpDownRank = 0
	END
	ELSE IF @sToGrade > @sFmGrade
	BEGIN
		SET @sUpDownRank = 1
	END
	ELSE IF @sToGrade < @sFmGrade
	BEGIN
		SET @sUpDownRank = -1
	END	

	RETURN @sUpDownRank

END

GO
GRANT EXECUTE ON  [dbo].[fnGetAccountTypeFmToGradeUpRankV4] TO [ITUserSU]
GO
