SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetShiftUser_RowID]
(
		@pRowID				BIGINT
		)
AS
BEGIN
	SET NOCOUNT ON;

		;WITH cteAllShiftUser AS (
			SELECT RowID, wCageCodeIn, wCompNo, wDate, wLineGrp, wDutyCompNo, wShift, wUpdBy, wUpdDt, wUserRID, wStartDt, wEndDt, wOperateLocationGrp FROM dbo.eShiftUser AS esu WITH (nolock)
			UNION ALL
			SELECT RowID, wCageCodeIn, wCompNo, wDate, wLineGrp, wDutyCompNo, wShift, wUpdBy, wUpdDt, wUserRID, wStartDt, wEndDt, wOperateLocationGrp FROM arch.vwShiftUser AS vsu WITH (nolock)
		)
		SELECT 
 			su.RowID, su.wCageCodeIn, su.wCompNo, su.wDate, su.wLineGrp, su.wDutyCompNo, su.wShift, su.wUpdBy, su.wUpdDt, su.wUserRID,
			c.wCName AS wCompCName, c.wEName AS wCompEName,
			cc.wCName AS wDutyCompCName, cc.wEName AS wDutyCompEName,
			u.wUsrId AS wShiftUsrId, u.wCName AS wUserCName,
			uu.wCName AS wUpdByCName, su.wStartDt, su.wEndDt,su.wOperateLocationGrp
		  FROM
		  	cteAllShiftUser su
		  LEFT JOIN
		  	mCompany c ON c.wCompNo = su.wCompNo
		  LEFT JOIN
		  	mCompany cc ON su.wDutyCompNo = cc.wCompNo
		  LEFT JOIN
		  	musr u ON su.wUserRID = u.RowID
		  LEFT JOIN
		  	musr uu ON su.wUpdBy = uu.RowID
		  WHERE su.RowID = @pRowID
END


GO
