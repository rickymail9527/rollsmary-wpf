SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAccountTypeLabel] (
/*
	 版面: 查數易-積分概況-取得月結按XXX Label
	 2019-05-29 Snapshot跟現時不同就show,  以Snapshot爲準
	 EXEC [spq].[GetAgentAccountTypeLabel] '1000050315','201905'
*/
    @pAgentCodeIn VARCHAR(14),
    @pYearMth VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON;
	   DECLARE @sNow DATETIME2 = dbo.fnUTC8Now(),
	           @sYearMonth VARCHAR(6) =  '';

		IF ISNULL(@pYearMth, '') = '' BEGIN
		  SET @sYearMonth = CONVERT(VARCHAR(6),YEAR(@sNow)* 100 + MONTH(@sNow))
		END
		ELSE BEGIN
		  SET @sYearMonth = @pYearMth
		END

		SELECT ma.wAgentCodeIn,ll.wLabelCode
		FROM dbo.mAgent ma WITH (nolock) 
		INNER JOIN SUNERP.dbo.AgentAccTypeSnapshot aats ON ma.wAgentCodeIn = aats.AgentCodeIn AND aats.YearMth = @sYearMonth
		INNER JOIN dbo.mAgentLabel ll ON 1=1
		WHERE ma.wStatus <> 'T' AND LEFT(ma.wAccountType,1) <> LEFT(aats.AccountType,1) 
		--2019-05-29 Snapshot跟現時不同就show,  以Snapshot爲準
		-- AND LEFT(ma.wAccountType,1) = 'G' AND  LEFT(aats.AccountType,1) <> 'G'   --2019-05-28 由尊悅轉為其他會 Label才會出現
		 AND ma.wAgentCodeIn = @pAgentCodeIn 
		 AND ll.wLabelCode = CASE WHEN aats.AccountType IN ('G01','G02','G03') THEN 'MONTH_ACCOUNT_TYPE2' 
		                      WHEN aats.AccountType IN ('A01','A02','A03') THEN 'MONTH_ACCOUNT_TYPE3'
							  WHEN aats.AccountType IN ('S01','S02') THEN 'MONTH_ACCOUNT_TYPE4'
							  ELSE 'MONTH_ACCOUNT_TYPE1' END
END
GO
