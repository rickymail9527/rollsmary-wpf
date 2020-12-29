SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_SettleInstantMstDtlList]
(
/*版面: OP#23173 即出條件Master Dtl  List
  exec [spq].[GetProfileAgent_SettleInstantMstDtlList] 'INSTANTSETTLE', 'mac001'
*/
	@pSetType	VARCHAR(30), --INSTANTSETTLE  即出
	@pLocGrp VARCHAR(15) --按一組編輯
)
AS
BEGIN
;WITH cteProfileGroup AS (					
		SELECT pamth.wRegionGrp,pareg.wLocGrp, MIN(wLocSeq) AS wLocSeq, pareg.wCompNo, pareg.wCageCodeIn, cg.wCName AS wCageName, pamth.wCurrCode,MAX(pamth.wUpdBy) AS wUpdBy,MAX(pamth.wUpdDt) AS wUpdDt
		FROM dbo.mProfileAgent_SettleInstant pamth				
		LEFT JOIN dbo.mProfileAgent_RegionSet pareg ON pamth.wRegionRID = pareg.RowID  --因為后來mProfileAgent_MthEnd加了一個wRegionRID,  所以改了JOIN  pareg.wSetType = @pSetType AND pareg.wCompNo = pamth.wCompNo AND pareg.wCageCodeIn = pamth.wCageCodeIn				
		LEFT JOIN dbo.mCage cg ON cg.wCompNo = pamth.wCompNo AND cg.wCageCodeIn = pamth.wCageCodeIn	
		WHERE pareg.wSetType = @pSetType AND 
			  pareg.wLocGrp = @pLocGrp
		GROUP BY pamth.wRegionGrp,pareg.wLocGrp, pareg.wCompNo, pareg.wCageCodeIn, cg.wCName, pamth.wCurrCode				
	)					
	SELECT pg.wRegionGrp,
           pg.wLocGrp,
           pg.wCurrCode,
		  MIN( pmc1.wCommBase) AS wInstant_CommBase, MIN(pmc1.wPointBase) AS wInstant_PointBase	
	FROM cteProfileGroup pg					
	LEFT JOIN dbo.mProfileAgent_SettleInstant pmc1 ON pmc1.wRegionGrp = pg.wRegionGrp AND pmc1.wCompNo = pg.wCompNo AND pmc1.wCageCodeIn = pg.wCageCodeIn AND pmc1.wCurrCode = pg.wCurrCode AND pmc1.wGradeType='INSTANT' AND pmc1.wTreatmentGrade='CLASS_3'					
	LEFT JOIN dbo.mUsr u ON pg.wUpdBy = u.RowID
	GROUP BY pg.wRegionGrp,
           pg.wLocGrp,
		    pg.wCurrCode
	ORDER BY pg.wRegionGrp, pg.wLocGrp,  pg.wCurrCode	

END
GO
