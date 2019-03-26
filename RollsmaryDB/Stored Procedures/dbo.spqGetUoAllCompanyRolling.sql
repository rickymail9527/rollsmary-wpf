SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetUoAllCompanyRolling]
(
	@pMonth varchar(6)
)
AS
BEGIN
	SET NOCOUNT ON
	SELECT 
		e.wCompNo,(case when m.wCName is null then N'總計' else m.wCName end) as CompName,e.rolling 
	FROM 
		   (SELECT '0' as wCompNo, SUM(r.wRolling) as rolling
				FROM eRollTran r
				LEFT JOIN dbo.mSettlePeriod sp ON  r.wPeriodCodeIn = sp.wPeriodCodeIn
				WHERE 
					--dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') =  @pMonth
					sp.wMonth = @pMonth
					AND ISNULL(wShowType,'') in ('','BX','E')
			UNION
			SELECT r.wCompNo, SUM(r.wRolling) as rolling 
				FROM eRollTran r
				LEFT JOIN dbo.mSettlePeriod sp ON  r.wPeriodCodeIn = sp.wPeriodCodeIn
				WHERE		
					--dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') =  @pMonth
					r.wCompNo IN (10,16,40,50)
					AND sp.wMonth = @pMonth
					AND ISNULL(wShowType,'') in ('','BX','E')
			GROUP BY r.wCompNo
		) e
		LEFT JOIN mCompany m ON e.wCompNo = m.wCompNo
	WHERE e.wCompNo = 10 or e.wCompNo = 16 or e.wCompNo = 40 or e.wCompNo = 50  or e.wCompNo = 0 
	

END




GO
