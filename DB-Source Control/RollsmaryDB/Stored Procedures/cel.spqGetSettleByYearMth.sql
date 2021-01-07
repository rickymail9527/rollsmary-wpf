SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [cel].[spqGetSettleByYearMth]
(
	/*
		exec cel.spqGetSettleByYearMth '201211'
	*/
	@YearMth As nvarchar(10)
)
As
Begin
	SELECT wYearMth
		,sd.wAgentCodeIn
		,sd.wSettleCompNo
		,c.wCName
		,a.wAgentCode_Display
		,(
			CASE 
				WHEN c.wDrinkGrp = '0'
					THEN N'共用'
				ELSE N'不共用'
				END
			) AS DrinkGroup
		,COALESCE((wBFDrink), 0) AS BFDrink
		,COALESCE((wCurTotDrink), 0) AS wCurTotDrink
		,COALESCE((wCurTotExp), 0) AS wCurTotExp
		,COALESCE((wCurTotExp_Card), 0) AS wCurTotExp_Card
		,COALESCE((wDrinkToNextMonth), 0) AS wDrinkToNextMonth
		,COALESCE((wDrinkToCash), 0) AS wDrinkToCash
	FROM eSettleTranDtl sd
	LEFT JOIN mAgent a ON sd.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN mCompany c ON sd.wSettleCompNo = c.wCompNo
	WHERE wTranType = 'H' AND wYearMth = @YearMth
	ORDER BY wYearMth, a.wSort1, a.wSort2, a.wSort3, c.wDrinkGrp, c.wSortSeq

END


GO
GRANT EXECUTE ON  [cel].[spqGetSettleByYearMth] TO [ITUserSU]
GO
