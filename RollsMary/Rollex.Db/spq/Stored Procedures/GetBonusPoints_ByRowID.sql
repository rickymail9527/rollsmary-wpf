CREATE PROCEDURE [spq].[GetBonusPoints_ByRowID]
	@pRowID	Bigint
AS
	SET NOCOUNT ON;
	;WITH cteData
	AS(
	   SELECT        bp.RowID, bp.wYearMth, bp.wCurDateTime, bp.wCompNo, bp.wLineGrp, bp.wAgentCodeIn, bp.wLineRolling, bp.wPoints, bp.wExpired, DATEADD(DAY, - 1, 
                         DATEADD(MONTH, bp.wExpired, CONVERT(date, bp.wYearMth + '01', 102))) AS wExpireDate, bp.wRemark, bp.wUpdBy, bp.wUpdDt,bp.wSettlePoints, ag.wAgentCode, ag.wCName, 
                         Usr.wCName AS wUpdByCName, ag.wAgentCode_Old
       FROM          dbo.eBonusPoints AS bp INNER JOIN
                         dbo.mAgent AS ag ON ag.wAgentCodeIn = bp.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS Usr ON bp.wUpdBy = Usr.RowID
	)
	SELECT *
	FROM cteData
	WHERE RowID = @pRowID;
RETURN 0