SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCompTable] (
/*
	版面:		場面管理->客人
	Remark :					@LoadData  function
			exec  [spq].[GetCompTable] 10,'1000000001','',20,1
*/
	@pCompNo INT
	,@pCageCodeIn VARCHAR(14)
	,@pStatus VARCHAR(1)
	,@pPageSize INT = 20
	,@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT t.RowID
			,t.wCompNo
			,t.wTableCodeIn
			,t.wRoomCName
			,t.wRoomEName
			,t.wTableCName
			,t.wTableEName
			,t.wRemark
			,t.wStatus
			,t.wUpdBy
			,t.wUpdDt
			,ISNULL(tt.wBookingCount, 0) AS wBookingCount
			,ISNULL(cwt.wCustomerCount, 0) AS wCustomerCount
			,c.wCName AS wCompCName
			,c.wEName AS wCompEName
			,c.wSortSeq AS wCompSeq
			,p.wCName AS wUpdCName
			,p.wName AS wUpdEName
			,t.wGameRid
			--,(SELECT wCName FROM dbo.mGame WHERE RowID=t.wGameRid) AS wGameCName
			,(SELECT wTitle FROM RollsMary.dbo.mLookUp WHERE wSeqNo = t.wGameRid AND  wType = 'GameType' AND wActive='Y') AS wGameCName
			,cwts.wFollowBy AS wTableFollowStaffRID
			,tsu.wCName AS wTableFollowStaffCName
		FROM RollsMary.dbo.mTable AS t
		LEFT OUTER JOIN (
			SELECT wTableCodeIn
				,COUNT(*) AS wBookingCount
			FROM RollsMary.dbo.eTableTran
			WHERE (wStatus = 'O')
			GROUP BY wTableCodeIn
			) AS tt
			ON tt.wTableCodeIn = t.wTableCodeIn
		LEFT OUTER JOIN (
			SELECT wTableCodeIn
				,COUNT(*) AS wCustomerCount
			FROM RollsMary.dbo.eCustWinLossTran WITH (NOLOCK)
			WHERE (wStatus = 'O')
			GROUP BY wTableCodeIn
			) AS cwt
			ON t.wTableCodeIn = cwt.wTableCodeIn
		LEFT OUTER JOIN RollsMary.dbo.mCompany AS c
			ON c.wCompNo = t.wCompNo
		LEFT OUTER JOIN RollsMary.dbo.mUsr AS p WITH (NOLOCK)
			ON p.RowID = t.wUpdBy
		LEFT JOIN RollsMary.dbo.eCustWinLossTableStaff AS cwts 
			ON  (cwts.wTableRID = t.RowID AND cwts.wStatus = 'O')
		LEFT JOIN RollsMary.dbo.mUsr AS tsu 
			ON cwts.wFollowBy = tsu.RowID
		WHERE t.wStatus = 'O'
			AND t.wCompNo = @pCompNo
			AND t.wCageCodeIn = @pCageCodeIn
		)
		,cteCnt
	AS (
		SELECT COUNT(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd
		,cteCnt cc
	ORDER BY wRoomCName
		,wTableCName DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END




GO
