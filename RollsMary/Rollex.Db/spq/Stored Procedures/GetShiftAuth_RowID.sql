CREATE PROCEDURE [spq].[GetShiftAuth_RowID]
(
		@pRowID				BIGINT
		)
AS
BEGIN
	SET NOCOUNT ON;

		SELECT 
 			sa.RowID, sa.wCageCodeIn, sa.wCompNo, sa.wDate, sa.wLineGrp, sa.wAuthCompNo, sa.wAuthCageCodeIn, sa.wShift, sa.wUpdBy, sa.wUpdDt, sa.wUserRID,
			c.wCName AS wCompCName, c.wEName AS wCompEName,
			cc.wCName AS wAuthCompCName, cc.wEName AS wAuthCompEName,
			u.wUsrId AS wAuthUsrId, u.wCName AS wAuthCName,
			uu.wCName AS wUpdByCName, 
			mc.wCName AS wCageCName, mc2.wCName AS wAuthCageCName
		  FROM
		  	eShiftAuth sa
		  LEFT JOIN
		  	mCompany c ON c.wCompNo = sa.wCompNo
		  LEFT JOIN
		  	mCompany cc ON sa.wAuthCompNo = cc.wCompNo
		  LEFT JOIN
		  	musr u ON sa.wUserRID = u.RowID
		  LEFT JOIN
		  	musr uu ON sa.wUpdBy = uu.RowID
		  LEFT JOIN 
		    dbo.mCage AS mc ON mc.wCageCodeIn = sa.wCageCodeIn
	      LEFT JOIN 
		    dbo.mCage AS mc2 ON mc.wCageCodeIn = sa.wAuthCageCodeIn
		  WHERE sa.RowID = @pRowID
END