SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTourDtlByTourRID]
	@pTourNoRID		BIGINT,
	@pPageNum		INT = 1,
	@pPageSize		INT = 10
AS
BEGIN
	SET NOCOUNT ON;
	SET @pTourNoRID = ISNULL(@pTourNoRID,-1);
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
	),cteData
	AS(
		SELECT * 
		FROM cteView
		WHERE wForeignTourRID = @pTourNoRID 
	),cteCnt
	AS(
		SELECT COUNT(RowID) AS wCnt
		FROM cteData
	)
	SELECT cd.*,cc.wCnt
	FROM cteData AS cd,
		cteCnt AS cc
	ORDER BY RowID ASC
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
