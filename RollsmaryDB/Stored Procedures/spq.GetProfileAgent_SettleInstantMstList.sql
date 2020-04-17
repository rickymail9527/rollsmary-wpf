SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_SettleInstantMstList]
(
/*
		版面: OP#23173 即出條件管理  (master) List
		exec [spq].[GetProfileAgent_SettleInstantMstList] 'INSTANTSETTLE', '', 0, '', ''
		exec [spq].[GetProfileAgent_SettleInstantMstList] 'INSTANTSETTLE', 'MACAU', 0, '', ''
		exec [spq].[GetProfileAgent_SettleInstantMstList] 'INSTANTSETTLE', 'MACAU', 10, '', ''
		exec [spq].[GetProfileAgent_SettleInstantMstList]'INSTANTSETTLE', 'MACAU', 10, '', 'CNY'
		exec [spq].[GetProfileAgent_SettleInstantMstList] 'INSTANTSETTLE', 'MACAU', 10, '1000000001', 'CNY'
*/
	@pSetType	VARCHAR(30), --INSTANTSETTLE  即出
	@pRegionGrp	VARCHAR(15), --地點
	@pCompNo	INT,  --公司
	@pCageCodeIn	VARCHAR (14),--Cage
	@pCurrCode VARCHAR(3) --貨幣
)
AS
BEGIN
	SET NOCOUNT ON;


	SET @pSetType = ISNULL(@pSetType,'')
	SET @pRegionGrp = ISNULL(@pRegionGrp, '')
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '')
	SET @pCurrCode = ISNULL(@pCurrCode, '')

	;WITH cteProfileGroup AS (					
		SELECT pamth.wRegionGrp,pareg.wLocGrp, MIN(wLocSeq) AS wLocSeq, pareg.wCompNo, pareg.wCageCodeIn, cg.wCName AS wCageName, pamth.wCurrCode,MAX(pamth.wUpdBy) AS wUpdBy,MAX(pamth.wUpdDt) AS wUpdDt
		FROM dbo.mProfileAgent_SettleInstant pamth				
		LEFT JOIN dbo.mProfileAgent_RegionSet pareg ON pamth.wRegionRID = pareg.RowID  --因為后來mProfileAgent_MthEnd加了一個wRegionRID,  所以改了JOIN  pareg.wSetType = @pSetType AND pareg.wCompNo = pamth.wCompNo AND pareg.wCageCodeIn = pamth.wCageCodeIn				
		LEFT JOIN dbo.mCage cg ON cg.wCompNo = pamth.wCompNo AND cg.wCageCodeIn = pamth.wCageCodeIn	
		WHERE pareg.wSetType = @pSetType AND 
			(@pRegionGrp = '' OR pamth.wRegionGrp = @pRegionGrp)  AND 
			(@pCompNo  = -1 OR @pCompNo = 0 OR pamth.wCompNo = @pCompNo) AND 
			(@pCageCodeIn = '' OR pamth.wCageCodeIn = @pCageCodeIn) AND 
			(@pCurrCode = '' OR pamth.wCurrCode = @pCurrCode)
		GROUP BY pamth.wRegionGrp,pareg.wLocGrp, pareg.wCompNo, pareg.wCageCodeIn, cg.wCName, pamth.wCurrCode				
	)					
	SELECT pg.wRegionGrp,
           pg.wLocGrp,
           pg.wLocSeq,
           pg.wCompNo,
           pg.wCageCodeIn,
           pg.wCageName,
           pg.wCurrCode,
		   pmc1.wCommBase AS wInstant_CommBase, pmc1.wPointBase AS wInstant_PointBase, 
		   --pmc2.wCommBase AS wClass2_CommBase, pmc2.wPointBase AS wClass2_PointBase, 
		   --pmc3.wCommBase AS wClass3_CommBase, pmc3.wPointBase AS wClass3_PointBase,
		   pg.wUpdBy,
		   u.wCName AS wUpdByCName, 
           pg.wUpdDt		
	FROM cteProfileGroup pg					
	LEFT JOIN dbo.mProfileAgent_SettleInstant pmc1 ON pmc1.wRegionGrp=pg.wRegionGrp AND pmc1.wCompNo = pg.wCompNo AND pmc1.wCageCodeIn = pg.wCageCodeIn AND pmc1.wCurrCode = pg.wCurrCode AND pmc1.wGradeType='INSTANT' AND pmc1.wTreatmentGrade='CLASS_3'		
	--LEFT JOIN dbo.mProfileAgent_MthEnd pmc4 ON pmc4.wRegionGrp=pg.wRegionGrp AND pmc4.wCompNo = pg.wCompNo AND pmc4.wCageCodeIn = pg.wCageCodeIn AND pmc4.wCurrCode = pg.wCurrCode AND pmc4.wGradeType='CASH' AND pmc4.wTreatmentGrade='CLASS_1'			
	--LEFT JOIN dbo.mProfileAgent_MthEnd pmc2 ON pmc2.wRegionGrp=pg.wRegionGrp AND pmc2.wCompNo = pg.wCompNo AND pmc2.wCageCodeIn = pg.wCageCodeIn AND pmc2.wCurrCode = pg.wCurrCode AND pmc2.wGradeType='CASH' AND pmc2.wTreatmentGrade='CLASS_2'					
	--LEFT JOIN dbo.mProfileAgent_MthEnd pmc3 ON pmc3.wRegionGrp=pg.wRegionGrp AND pmc3.wCompNo = pg.wCompNo AND pmc3.wCageCodeIn = pg.wCageCodeIn AND pmc3.wCurrCode = pg.wCurrCode AND pmc3.wGradeType='MARKER' AND pmc3.wTreatmentGrade='CLASS_3'	
	
	LEFT JOIN dbo.mUsr u ON pg.wUpdBy = u.RowID
	ORDER BY pg.wLocSeq, pg.wRegionGrp, pg.wLocGrp, pg.wCageName, pg.wCurrCode	

END
GO
