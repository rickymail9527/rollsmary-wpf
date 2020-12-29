SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetAccTypeYearMthFmToV4]
(
/*
	 OP#32175, OP#34846,OP#35026 AccountType要算的月份
	 Update: 2019-12-09_10:11:41

	 select  SUNERP.dbo.fnGetAccTypeYearMthFmToV4('GAMBLER',NULL,'Y') AS GAMBLER_Now_YearMth_Fm,SUNERP.dbo.fnGetAccTypeYearMthFmToV4('GAMBLER',null,'N') AS GAMBLER_Now_YearMth_To;
	select SUNERP.dbo.fnGetAccTypeYearMthFmToV4('GAMBLER','2019-12-31','Y') AS GAMBLER_1231_YearMth_Fm, SUNERP.dbo.fnGetAccTypeYearMthFmToV4('GAMBLER','2019-12-31','N') AS GAMBLER_1231_YearMth_To

	select  SUNERP.dbo.fnGetAccTypeYearMthFmToV4('AGENT',NULL,'Y') AS AGENT_Now_YearMth_Fm,SUNERP.dbo.fnGetAccTypeYearMthFmToV4('AGENT',null,'N') AS AGENT_Now_YearMth_To;
	select SUNERP.dbo.fnGetAccTypeYearMthFmToV4('AGENT','2019-12-31','Y') AS AGENT_1231_YearMth_Fm, SUNERP.dbo.fnGetAccTypeYearMthFmToV4('AGENT','2019-12-31','N') AS AGENT_1231_YearMth_To;

	select  SUNERP.dbo.fnGetAccTypeYearMthFmToV4('SHARE',NULL,'Y') AS SHARE_Now_YearMth_Fm,SUNERP.dbo.fnGetAccTypeYearMthFmToV4('SHARE',null,'N') AS SHARE_Now_YearMth_To;
	select SUNERP.dbo.fnGetAccTypeYearMthFmToV4('SHARE','2019-12-31','Y') AS SHARE_1231_YearMth_Fm, SUNERP.dbo.fnGetAccTypeYearMthFmToV4('SHARE','2019-12-31','N') AS SHARE_1231_YearMth_To
*/
	@pRuleGroup   VARCHAR(14), --RuleGroup: GAMBLER 玩家/AGENT 代理/SHARE 股東/N01_NEWROLLING 新轉碼/N01_OTHER 外線/N01_COMP_ACC 公司戶口/UN_STATUS_T 停用戶口/UN_GROUP 未分組
	@pDate		DATE = null,
	@pIsFm 	  CHAR(1) = 'Y' --@pIsFm = 'Y', 取得From YearMth,  'N'取得To YearMth
)
RETURNS VARCHAR(6)
AS
BEGIN
	DECLARE @sYearMth VARCHAR(6) = '',
			@sNow	  DATE = dbo.fnUTC8Now(),
			@sDateFm  DATE;
	SET @pDate = ISNULL(@pDate, @sNow);

	--IIF(DATEDIFF(DAY,EOMONTH(al.RollDateTimeEnd),al.RollDateTimeEnd)
	IF ISNULL(@pIsFm,'') <> 'Y'
	BEGIN
		SET @sYearMth = FORMAT(@pDate, 'yyyyMM');
	END
	ELSE 
	BEGIN
	    --除了玩家, 別的都算當月+ 向前1個月(如果是月底, 則只算本月)
		SET @sDateFm = IIF(DATEDIFF(DAY,EOMONTH(@pDate),@pDate) = 0, @pDate, DATEADD(MONTH,-1, @pDate))
		IF @pRuleGroup = 'GAMBLER'
		BEGIN
			--本月 + 向前2個月(如果是月底, 則只算本月+向前一個月)
			SET @sDateFm = IIF(DATEDIFF(DAY,EOMONTH(@pDate),@pDate) = 0, DATEADD(MONTH,-1, @pDate), DATEADD(MONTH,-2, @pDate))
		END
		--ELSE IF @pRuleGroup IN('AGENT','SHARE')
		--BEGIN
		--	SET @sYearMth = ''
		--END
	
		--ELSE IF @pRuleGroup IN('N01_NEWROLLING','N01_OTHER','N01_COMP_ACC')
		--BEGIN
		--	SET @sYearMth = ''
		--END
		--ELSE IF @pRuleGroup IN('UN_GROUP')
		--BEGIN
		--	SET @sYearMth = ''
		--END
		--ELSE IF @pRuleGroup = 'UN_STATUS_T' 
		--BEGIN
		--	SET @sYearMth = ''
		--END

		SET @sYearMth = FORMAT(@sDateFm, 'yyyyMM')
	END
	RETURN @sYearMth

END

GO
