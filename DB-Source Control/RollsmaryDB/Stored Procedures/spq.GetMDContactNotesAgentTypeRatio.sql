SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetMDContactNotesAgentTypeRatio] '1000010180'
--Old ver. [spq].[GetAgentTypeRatio_bak]
CREATE PROCEDURE [spq].[GetMDContactNotesAgentTypeRatio]
(
	@pAgentCodeIn varchar(14)--,
	--@pEndMonth varchar(2) = '',
	--@pEndYear varchar(4),
	--@pNumOfMonth int = 3
)
AS
BEGIN
		SET NOCOUNT ON;
	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int
	)
	SELECT * FROM @sRtn sr RETURN
	--*/

	--CREATE TABLE #sTmpGrpLevelList (
	--	wAgentCodeIn VARCHAR(14),
	--	wLvlAgentCodeIn VARCHAR(14)
 --       PRIMARY KEY (wAgentCodeIn, wLvlAgentCodeIn)
	--);

---------------------------------------------------------------------------------
	--get 本戶連下線
			--Declare @sCurYearMth varchar(7) = RIGHT(REPLICATE('0', 4) + CAST(YEAR(GETDATE()) as VARCHAR), 4) +
			--								  RIGHT(REPLICATE('0', 2) + CAST(MONTH(GETDATE()) as VARCHAR), 2);

			--INSERT 
			--	#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn)
			--SELECT 
			--	mal.wAgentCodeIn, mal.wLvlAgentCodeIn
			--FROM 
			--	mAgentLevel mal
			--WHERE 
			--	wEffectYearMth <= @sCurYearMth
			--	AND (
			--		wExpireYearMth = ''
			--		OR wExpireYearMth >= @sCurYearMth
			--		)
			--	AND 
			--		mal.wLvlAgentCodeIn = @pAgentCodeIn
				
   --         GROUP BY
   --             mal.wAgentCodeIn, mal.wLvlAgentCodeIn;
----------------------------------------------------------------------                    
	WITH cteData AS( 
	SELECT @pAgentCodeIn AS wAgentCodeIn, 
			--SUM(CASE WHEN cn.wMDAgentType = 'AGENT' THEN 1 ELSE 0 END) AS wAgentCount, 
			--SUM(CASE WHEN cn.wMDAgentType = 'GAMBLERS' THEN 1 ELSE 0 END) AS wGamblersCount
			(CASE WHEN cn.wMDAgentType = 'AGENT' THEN 1 ELSE 0 END) AS wAgentCount, 
			(CASE WHEN cn.wMDAgentType = 'GAMBLERS' THEN 1 ELSE 0 END) AS wGamblersCount
	FROM  
		dbo.eMDContactNotes cn INNER JOIN dbo.eRollTran rt ON rt.wTranNo = cn.wRollTranNo
	WHERE 
		cn.wMDAgentType IS NOT NULL 
		AND rt.wAgentCodeIn = @pAgentCodeIn
	--GROUP BY gl.wAgentCodeIn
	--ORDER BY gl.wAgentCodeIn
	),
	cteResult AS (
		SELECT wAgentCodeIn, SUM(wAgentCount) AS wAgentCount, SUM(wGamblersCount) AS wGamblersCount
		FROM cteData
		GROUP BY wAgentCodeIn
	)
	SELECT wAgentCodeIn,wAgentCount,wGamblersCount 
	FROM cteResult
	ORDER BY wAgentCodeIn
----------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
		DROP TABLE #sTmpGrpLevelList



END
GO
