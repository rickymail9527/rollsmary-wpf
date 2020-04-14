SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossTableStaffLst]
(
/*
	版面:  場面->枱號跟單員工管理
	Remark: 因為佢地有時無交數就收工, 所以佢地想人手清空經手人, 再重新assign過  20170919
	exec  [spq].[GetCustWinLossTableStaffLst] 10, '1000000001','O','O',1,20
*/
	@pCompNo		AS BIGINT ,
	@pCageCodeIn	AS VARCHAR(14),
	@pStatus		AS CHAR(1),
	@pSort			AS VARCHAR(20),
	@pPageNum		AS INT ,
	@pPageSize		AS INT 
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,0);
	SET @pStatus = ISNULL(@pStatus,'O');

	;WITH cteAllCustWinLossTableStaff AS (
		SELECT RowID, wStatus, wTableRID, wFollowBy, wUpdDt, wAuthBy FROM dbo.eCustWinLossTableStaff AS ecwlts WITH (nolock)
		UNION ALL
		SELECT RowID, wStatus, wTableRID, wFollowBy, wUpdDt, wAuthBy FROM arch.vwCustWinLossTableStaff AS vcwlts WITH (nolock)
	), cteData AS (
		SELECT cwts.RowID,cwts.wStatus ,t.wCompNo,cmp.wCName AS wCompCName,t.wCageCodeIn,c.wCName AS wCageCName,
		cwts.wTableRID,t.wTableCName,cwts.wFollowBy ,mu.wCName AS wFollowByCName,cwts.wUpdDt,cwts.wAuthBy,mau.wCName AS wAuthByCName
			FROM cteAllCustWinLossTableStaff AS cwts
			LEFT JOIN dbo.mTable AS t ON cwts.wTableRID = t.RowID 
			LEFT JOIN dbo.mUsr AS mu ON cwts.wFollowBy = mu.RowID	
			LEFT JOIN dbo.mUsr AS mau ON cwts.wAuthBy = mau.RowID
			LEFT JOIN dbo.mCompany AS cmp ON t.wCompNo = cmp.wCompNo 
			LEFT JOIN dbo.mCage AS c ON t.wCageCodeIn = c.wCageCodeIn
		WHERE cwts.wStatus = @pStatus
			AND (@pCompNo = 0 OR t.wCompNo = @pCompNo )
			AND (@pCageCodeIn = '' OR t.wCageCodeIn = @pCageCodeIn)
	
	),
	cteCnt AS (
		SELECT COUNT(0) AS wCnt FROM cteData 
	)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY

	
END

GO
