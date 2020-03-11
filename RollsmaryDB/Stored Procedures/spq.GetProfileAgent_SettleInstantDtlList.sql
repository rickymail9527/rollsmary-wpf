SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProfileAgent_SettleInstantDtlList]
(
/*
 版面: OP#23173 Agent 個人化設定Dtl->agent 即出

 exec  [spq].[GetProfileAgent_SettleInstantDtlList] 'INSTANTSETTLE', '1000010180'


*/
	@pProfileSetType	VARCHAR(30), --INSTANTSETTLE 即出
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	 --dbml
	 /*
		DECLARE @sRtn AS TABLE (
			wAgentCodeIn VARCHAR(14),
			wSetType VARCHAR(10),
			wRegionGrp VARCHAR(15),
			wGroupName NVARCHAR(20),
			wLocSeq INT,
			wCash_Grade VARCHAR(15),
			wCash_Comm_Base NUMERIC(18, 4),
			wCash_Point_Base NUMERIC(18, 4),
			wCash_Comm_Adj NUMERIC(18, 4),
			wCash_Point_Adj NUMERIC(18, 4),
			wMarker_Grade VARCHAR(15),
			wMarker_Comm_Base NUMERIC(18, 4),
			wMarker_Point_Base NUMERIC(18, 4),
			wMarker_Comm_Adj NUMERIC(18, 4),
			wMarker_Point_Adj NUMERIC(18, 4),
			wInstant_Grade VARCHAR(15),
			wInstant_Comm_Base NUMERIC(18, 4),
			wInstant_Point_Base NUMERIC(18, 4),
			wInstant_Comm_Adj NUMERIC(18, 4),
			wInstant_Point_Adj NUMERIC(18, 4)
			
		)

		SELECT * FROM @sRtn RETURN;
	*/
	SET @pProfileSetType = 'MTHEND';

	CREATE TABLE #sRegionGrp (
		wRegionGrp VARCHAR(15),
		wGroupName NVARCHAR(20),
		wLocSeq int
	)

	CREATE TABLE #sSetType (
		wSetType varchar(10) --AGENT & AGENTDN
	)
	INSERT INTO #sSetType ( wSetType )
	VALUES ( 'AGENT' -- wSetType - varchar(10)
		),('AGENTDN')

	;WITH cteRegionGrp AS (
		SELECT pfar.wRegionGrp,MAX(pfar.wGroupName) AS wGroupName,MIN(pfar.wLocSeq) AS wLocSeq
			FROM dbo.mProfileAgent_RegionSet pfar
			WHERE pfar.wSetType = @pProfileSetType
			GROUP BY pfar.wRegionGrp
	)
	INSERT INTO #sRegionGrp ( wRegionGrp,
							  wGroupName,wLocSeq )
	SELECT rg.wRegionGrp, 
			rg.wGroupName,
			rg.wLocSeq
		FROM cteRegionGrp AS rg;

	;WITH cteResult AS (
		SELECT st.wSetType, rg.wRegionGrp, rg.wGroupName,rg.wLocSeq
			FROM #sSetType st, #sRegionGrp rg
	), cteCashGrade AS (
		SELECT pfa.wSetType,pfa.wRegionGrp, pfa.wGradeType, 
			pfa.wTreatmentGrade AS wCash_Grade,
			MIN(pfa.wComm_Base) AS wCash_Comm_Base,
			MIN(pfa.wPoint_Base) AS wCash_Point_Base,
			MIN(pfa.wComm_Adj) AS wCash_Comm_Adj,
			MIN(pfa.wPoint_Adj) AS wCash_Point_Adj
			FROM dbo.eProfileAgent_MthEnd pfa 
			WHERE pfa.wAgentCodeIn = @pAgentCodeIn AND pfa.wGradeType = 'CASH' AND pfa.wTreatmentGrade = 'CLASS_1'
			GROUP BY pfa.wSetType,pfa.wRegionGrp,pfa.wGradeType,pfa.wTreatmentGrade
	),cteMarkerGrade AS (
		SELECT pfa.wSetType,pfa.wRegionGrp, pfa.wGradeType, 
			pfa.wTreatmentGrade AS wMarker_Grade,
			MIN(pfa.wComm_Base) AS wMarker_Comm_Base,
			MIN(pfa.wPoint_Base) AS wMarker_Point_Base,
			MIN(pfa.wComm_Adj) AS wMarker_Comm_Adj,
			MIN(pfa.wPoint_Adj) AS wMarker_Point_Adj
			FROM dbo.eProfileAgent_MthEnd pfa 
			WHERE pfa.wAgentCodeIn = @pAgentCodeIn AND pfa.wGradeType = 'MARKER' AND pfa.wTreatmentGrade = 'CLASS_3'
			GROUP BY pfa.wSetType,pfa.wRegionGrp,pfa.wGradeType,pfa.wTreatmentGrade
	),cteInstantGrade AS (
		SELECT pfa.wSetType,pfa.wRegionGrp, pfa.wGradeType, 
			pfa.wTreatmentGrade AS wInstant_Grade,
			MIN(pfa.wComm_Base) AS wInstant_Comm_Base,
			MIN(pfa.wPoint_Base) AS wInstant_Point_Base,
			MIN(pfa.wComm_Adj) AS wInstant_Comm_Adj,
			MIN(pfa.wPoint_Adj) AS wInstant_Point_Adj
			FROM dbo.eProfileAgent_MthEnd pfa 
			WHERE pfa.wAgentCodeIn = @pAgentCodeIn AND pfa.wGradeType = 'MARKER' AND pfa.wTreatmentGrade = 'CLASS_3'
			GROUP BY pfa.wSetType,pfa.wRegionGrp,pfa.wGradeType,pfa.wTreatmentGrade
	),cteCashGradeBase AS (
		SELECT mpfa.wRegionGrp, mpfa.wGradeType, 
		    mpfa.wTreatmentGrade AS wCash_Grade, 
			MIN(mpfa.wCommBase) AS wCash_CommBase,
			MIN(mpfa.wPointBase) AS wCash_PointBase
			FROM dbo.mProfileAgent_MthEnd  mpfa
			INNER JOIN dbo.mProfileAgent_RegionSet rs ON mpfa.wRegionRID = rs.RowID 
			WHERE rs.wSetType = @pProfileSetType AND mpfa.wGradeType = 'CASH' AND mpfa.wTreatmentGrade = 'CLASS_1' AND mpfa.wStatus = 'A' AND rs.wStatus = 'A'
			GROUP BY mpfa.wRegionGrp, mpfa.wGradeType, mpfa.wTreatmentGrade
	),cteMarkerGradeBase AS (
		SELECT mpfa.wRegionGrp, mpfa.wGradeType, 
			 mpfa.wTreatmentGrade AS wMarker_Grade, 
			MIN(mpfa.wCommBase) AS wMarker_CommBase,
			MIN(mpfa.wPointBase) AS wMarker_PointBase
			FROM dbo.mProfileAgent_MthEnd  mpfa
			INNER JOIN dbo.mProfileAgent_RegionSet rs ON mpfa.wRegionRID = rs.RowID 
			WHERE rs.wSetType = @pProfileSetType AND mpfa.wGradeType = 'MARKER' AND mpfa.wTreatmentGrade = 'CLASS_3' AND mpfa.wStatus = 'A' AND rs.wStatus = 'A'
			GROUP BY mpfa.wRegionGrp, mpfa.wGradeType, mpfa.wTreatmentGrade
	),cteInstantGradeBase AS (
		SELECT mpfa.wRegionGrp, mpfa.wGradeType, 
			 mpfa.wTreatmentGrade AS wInstant_Grade, 
			MIN(mpfa.wCommBase) AS wInstant_CommBase,
			MIN(mpfa.wPointBase) AS wInstant_PointBase
			FROM dbo.mProfileAgent_MthEnd  mpfa
			INNER JOIN dbo.mProfileAgent_RegionSet rs ON mpfa.wRegionRID = rs.RowID 
			WHERE rs.wSetType = @pProfileSetType AND mpfa.wGradeType = 'MARKER' AND mpfa.wTreatmentGrade = 'CLASS_3' AND mpfa.wStatus = 'A' AND rs.wStatus = 'A'
			GROUP BY mpfa.wRegionGrp, mpfa.wGradeType, mpfa.wTreatmentGrade
	)
	SELECT @pAgentCodeIn AS wAgentCodeIn, r.wSetType, r.wRegionGrp, r.wGroupName, r.wLocSeq,
		  IIF(cg.wRegionGrp IS NULL,cgb.wCash_Grade, cg.wCash_Grade) AS wCash_Grade,
		  IIF(cg.wRegionGrp IS NULL,cgb.wCash_CommBase,cg.wCash_Comm_Base) AS wCash_Comm_Base,
		  IIF(cg.wRegionGrp IS NULL,cgb.wCash_PointBase, cg.wCash_Point_Base) AS wCash_Point_Base, 
		  ISNULL(cg.wCash_Comm_Adj, 0) AS wCash_Comm_Adj,
		  ISNULL(cg.wCash_Point_Adj, 0) AS wCash_Point_Adj,
		  IIF(mg.wRegionGrp IS NULL, mgb.wMarker_Grade, mg.wMarker_Grade) AS wMarker_Grade,
		  IIF(mg.wRegionGrp IS NULL, mgb.wMarker_CommBase, mg.wMarker_Comm_Base) AS wMarker_Comm_Base,
		  IIF(mg.wRegionGrp IS NULL, mgb.wMarker_PointBase, mg.wMarker_Point_Base) AS wMarker_Point_Base,
		  ISNULL(mg.wMarker_Comm_Adj, 0) AS wMarker_Comm_Adj,
		  ISNULL(mg.wMarker_Point_Adj, 0) AS wMarker_Point_Adj,
		   IIF(mg.wRegionGrp IS NULL, mgb.wMarker_Grade, mg.wMarker_Grade) AS wInstant_Grade,
		  IIF(mg.wRegionGrp IS NULL, mgb.wMarker_CommBase, mg.wMarker_Comm_Base) AS wInstant_Comm_Base,
		  IIF(mg.wRegionGrp IS NULL, mgb.wMarker_PointBase, mg.wMarker_Point_Base) AS wInstant_Point_Base,
		  ISNULL(mg.wMarker_Comm_Adj, 0) AS wInstant_Comm_Adj,
		  ISNULL(mg.wMarker_Point_Adj, 0) AS wInstant_Point_Adj
		FROM cteResult  AS r
		LEFT JOIN cteCashGrade cg ON r.wSetType = cg.wSetType AND r.wRegionGrp = cg.wRegionGrp
		LEFT JOIN cteMarkerGrade mg ON r.wSetType = mg.wSetType AND r.wRegionGrp = mg.wRegionGrp
		LEFT JOIN cteInstantGrade ig ON r.wSetType = ig.wSetType AND r.wRegionGrp = ig.wRegionGrp
		LEFT JOIN cteCashGradeBase cgb ON r.wRegionGrp = cgb.wRegionGrp 
		LEFT JOIN cteMarkerGradeBase mgb ON r.wRegionGrp = mgb.wRegionGrp
		LEFT JOIN cteInstantGradeBase igb ON r.wRegionGrp = igb.wRegionGrp

		ORDER BY r.wSetType, r.wLocSeq


	IF OBJECT_ID('tempdb..#sRegionGrp') IS NOT NULL
		DROP TABLE #sRegionGrp

	IF OBJECT_ID('tempdb..#sSetType') IS NOT NULL
		DROP TABLE #sSetType


END
GO
