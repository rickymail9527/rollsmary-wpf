SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTourDtlByRID]
	@pRowID		BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	SET @pRowID = ISNULL(@pRowID,-1);
	WITH cteView
	AS(
		select ftDtl.RowID,ft.wAgentCodeIn,ag.wCName as wAgentCName, ft.wTourType, ft.wForeignTourNo, ftDtl.wForeignTourRID,l.wTitle as wGameSiteName,
			   ftDtl.wCapitalAmt,ftDtl.wCapitalType,
			   ftDtl.wCustomerRid,m.wCustCName,
			   (CASE WHEN isnull(ftDtl.wCustomerRid,0) = 0 THEN wCustExtName  ELSE  m.wCustCName END ) as wCustName ,
			   ftDtl.wCustExtID,ftDtl.wCustExtName,
			   ftDtl.wRemark,ftDtl.wStatus,ftDtl.wTerminatedDateTime,
			   ft.wCompNo,ft.wCageCodeIn, ftDtl.wUpdBy, p.wCName as wCName,ft.wUpdDt
			From mForeignTourDtl ftDtl
			INNER JOIN mForeignTour ft ON ftDtl.wForeignTourRID = ft.RowID
			LEFT JOIN mUsr p on p.RowId = ftDtl.wUpdBy
			LEFT JOIN mLookup l on ft.wGameSite = l.wCode and l.wType = 'F_GAMESITE'
			LEFT JOIN mCustomer m ON m.RowID = ftDtl.wCustomerRid
			LEFT JOIN mAgent ag ON ag.wAgentCodeIn = ft.wAgentCodeIn
	)
	SELECT *
	FROM cteView
	WHERE RowID = @pRowID
END
GO
