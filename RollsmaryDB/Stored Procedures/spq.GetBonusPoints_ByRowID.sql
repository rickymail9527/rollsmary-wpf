SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBonusPoints_ByRowID]
	@pRowID	Bigint
AS
	SET NOCOUNT ON;
	;WITH cteAllBonusPoints AS (
	   SELECT
		  ebp.RowID, ebp.wYearMth, ebp.wCurDateTime, ebp.wCompNo, ebp.wLineGrp, ebp.wAgentCodeIn, ebp.wLineRolling, ebp.wPoints, ebp.wExpired, ebp.wRemark,
		  ebp.wUpdBy, ebp.wUpdDt, ebp.wSettlePoints
	   FROM dbo.eBonusPoints AS ebp
	--    UNION ALL
	--    SELECT
	-- 	  vbp.RowID, vbp.wYearMth, vbp.wCurDateTime, vbp.wCompNo, vbp.wLineGrp, vbp.wAgentCodeIn, vbp.wLineRolling, vbp.wPoints, vbp.wExpired, vbp.wRemark,
	-- 	  vbp.wUpdBy, vbp.wUpdDt, vbp.wSettlePoints
	--    FROM arch.vwBonusPoints AS vbp
	),
	cteData
	AS(
	   SELECT        bp.RowID, bp.wYearMth, bp.wCurDateTime, bp.wCompNo,-- bp.wCageCodeIn,
						 bp.wLineGrp, bp.wAgentCodeIn, bp.wLineRolling, bp.wPoints, bp.wExpired, DATEADD(DAY, - 1, 
                         DATEADD(MONTH, bp.wExpired, CONVERT(date, bp.wYearMth + '01', 102))) AS wExpireDate, bp.wRemark, bp.wUpdBy, bp.wUpdDt,bp.wSettlePoints, ag.wAgentCode, ag.wCName, 
                         Usr.wCName AS wUpdByCName, ag.wAgentCode_Old
       FROM          cteAllBonusPoints AS bp INNER JOIN
                         dbo.mAgent AS ag ON ag.wAgentCodeIn = bp.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS Usr ON bp.wUpdBy = Usr.RowID
	)
	SELECT *
	FROM cteData
	WHERE RowID = @pRowID;
RETURN 0
GO
