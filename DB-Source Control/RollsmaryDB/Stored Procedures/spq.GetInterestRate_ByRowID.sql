SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetInterestRate_ByRowID]
(	
	@pRowID Bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT  b.wYear, b.RowId, b.wMonth, b.wInterestRate, b.wCurrCode, mc.wCName AS wCurrCodeName, b.wLocation, b.wUserLineGrp,
			ml.wTitle AS wLocationName, b.wUpdDt, b.wUpdBy, b.wCanModify, p.wCName AS wUpdCName
	FROM    dbo.mInterestRate AS b LEFT OUTER JOIN
			dbo.mUsr AS p ON p.RowID = b.wUpdBy LEFT OUTER JOIN
			dbo.mLookUp AS ml ON b.wLocation = ml.wCode AND ml.wType = 'COUNTRY' LEFT OUTER JOIN
			dbo.mCurrency AS mc ON b.wCurrCode = mc.wCurrCode
	WHERE b.RowId = @pRowID;

END
GO
