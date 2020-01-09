SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_MthEndMstDtlList]
(
/*版面: OP#23173 月結Master Dtl  List
  exec [spq].[GetProfileAgent_MthEndMstDtlList] 'MTHEND', 'mac001'
*/
	@pSetType	VARCHAR(30), --MTHEND  月結
	@pLocGrp VARCHAR(15) --按一組編輯
)
AS
BEGIN
;WITH cteProfileGroup AS (					
		SELECT pamth.wRegionGrp,pareg.wLocGrp, MIN(wLocSeq) AS wLocSeq, pareg.wCompNo, pareg.wCageCodeIn, cg.wCName AS wCageName, pamth.wCurrCode,MAX(pamth.wUpdBy) AS wUpdBy,MAX(pamth.wUpdDt) AS wUpdDt
		FROM dbo.mProfileAgent_MthEnd pamth				
		LEFT JOIN dbo.mProfileAgent_RegionSet pareg ON pamth.wRegionRID = pareg.RowID  --因為后來mProfileAgent_MthEnd加了一個wRegionRID,  所以改了JOIN  pareg.wSetType = @pSetType AND pareg.wCompNo = pamth.wCompNo AND pareg.wCageCodeIn = pamth.wCageCodeIn				
		LEFT JOIN dbo.mCage cg ON cg.wCompNo = pamth.wCompNo AND cg.wCageCodeIn = pamth.wCageCodeIn	
		WHERE pareg.wSetType = @pSetType AND 
			  pareg.wLocGrp = @pLocGrp
		GROUP BY pamth.wRegionGrp,pareg.wLocGrp, pareg.wCompNo, pareg.wCageCodeIn, cg.wCName, pamth.wCurrCode				
	)					
	SELECT pg.wRegionGrp,
           pg.wLocGrp,
           pg.wCurrCode,
		  MIN( pmc1.wCommBase) AS wClass1_CommBase, MIN(pmc1.wPointBase) AS wClass1_PointBase, 
		   MIN(pmc2.wCommBase) AS wClass2_CommBase, MIN(pmc2.wPointBase) AS wClass2_PointBase, 
		  MIN( pmc3.wCommBase) AS wClass3_CommBase, MIN(pmc3.wPointBase) AS wClass3_PointBase		
	FROM cteProfileGroup pg					
	LEFT JOIN dbo.mProfileAgent_MthEnd pmc1 ON pmc1.wRegionGrp=pg.wRegionGrp AND pmc1.wCompNo = pg.wCompNo AND pmc1.wCageCodeIn = pg.wCageCodeIn AND pmc1.wCurrCode = pg.wCurrCode AND pmc1.wGradeType='CASH' AND pmc1.wTreatmentGrade='CLASS_1'					
	LEFT JOIN dbo.mProfileAgent_MthEnd pmc2 ON pmc2.wRegionGrp=pg.wRegionGrp AND pmc2.wCompNo = pg.wCompNo AND pmc2.wCageCodeIn = pg.wCageCodeIn AND pmc2.wCurrCode = pg.wCurrCode AND pmc2.wGradeType='CASH' AND pmc2.wTreatmentGrade='CLASS_2'					
	LEFT JOIN dbo.mProfileAgent_MthEnd pmc3 ON pmc3.wRegionGrp=pg.wRegionGrp AND pmc3.wCompNo = pg.wCompNo AND pmc3.wCageCodeIn = pg.wCageCodeIn AND pmc3.wCurrCode = pg.wCurrCode AND pmc3.wGradeType='MARKER' AND pmc3.wTreatmentGrade='CLASS_3'	
	LEFT JOIN dbo.mUsr u ON pg.wUpdBy = u.RowID
	GROUP BY pg.wRegionGrp,
           pg.wLocGrp,
		    pg.wCurrCode
	ORDER BY pg.wRegionGrp, pg.wLocGrp,  pg.wCurrCode	

END
GO
