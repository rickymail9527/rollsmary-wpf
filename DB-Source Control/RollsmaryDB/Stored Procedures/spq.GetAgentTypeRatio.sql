SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetAgentTypeRatio] '1000010180'
--Old ver. [spq].[GetAgentTypeRatio_bak]
CREATE PROCEDURE [spq].[GetAgentTypeRatio]
(
	@pAgentCodeIn varchar(14)--,
	--@pEndMonth varchar(2) = '',
	--@pEndYear varchar(4),
	--@pNumOfMonth int = 3
)
AS
BEGIN
		SET NOCOUNT ON
	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wYearMonth varchar(6)
	)
	SELECT * FROM @sRtn sr RETURN
	--*/

	CREATE TABLE #sTmpGrpLevelList (
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14)
        PRIMARY KEY (wAgentCodeIn, wLvlAgentCodeIn)
	)

---------------------------------------------------------------------------------
	--get 本戶連下線
			Declare @sCurYearMth varchar(7) = RIGHT(REPLICATE('0', 4) + CAST(YEAR(GETDATE()) as VARCHAR), 4) +
											  RIGHT(REPLICATE('0', 2) + CAST(MONTH(GETDATE()) as VARCHAR), 2)
			INSERT 
				#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT 
				mal.wAgentCodeIn, mal.wLvlAgentCodeIn
			FROM 
				mAgentLevel mal
			WHERE 
				wEffectYearMth <= @sCurYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @sCurYearMth
					)
				AND 
					mal.wLvlAgentCodeIn = @pAgentCodeIn
				
            GROUP BY
                mal.wAgentCodeIn, mal.wLvlAgentCodeIn;
----------------------------------------------------------------------                    
	SELECT @pAgentCodeIn AS wAgentCodeIn, SUM(wAgentCount) AS wAgentCount, SUM(wGamblersCount) AS wGamblersCount, 
			SUM(wAgentCapital) AS wAgentCapital, SUM(wGamblersCapital) AS wGamblersCapital, wYearMonth  
	FROM  #sTmpGrpLevelList gl 
	INNER JOIN mAgentTypeRatio atr
	ON gl.wAgentCodeIn = atr.wAgentCodeIn
	GROUP BY wYearMonth
	ORDER BY wYearMonth DESC
	
----------------------------------------------------------------------------
	
	IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	DROP TABLE #sTmpGrpLevelList



END
GO
GRANT EXECUTE ON  [spq].[GetAgentTypeRatio] TO [ITUserSU]
GO
