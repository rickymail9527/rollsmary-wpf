SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--select *  from ut.dbo.CodeChanges where ObjectName = 'GetRemark_InReading_PLACE' order by EventDate desc


CREATE PROCEDURE [spq].[GetRemark_InReading_PLACE] (
/* 
	版面：IPad抄錶
	Remark:本金備注有寫入抄錶紙的Remark

	EXEC [spq].[GetRemark_InReading_PLACE] 10000000019424,'CAPITAL',999999,1
*/
	@pCustWinLossTranRID BIGINT,
	@pRemarkType VARCHAR(10),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT c.[RowID],
			c.[wCustWinLossTranRID],
		   'CAPITAL' AS [wRemarkType],
			'' AS [wAction],
			wRolling_NN AS wAmt,
		    c.[wAmtType] ,
			CAST(c.[wSeqNo] AS smallint) AS wSeqNo,
			c.[wUpdDt],
			CAST(wCurDateTime AS date)  AS wDate,
			c.wIsCapital AS [wIsAddCapital],
			c.wStatus
		FROM dbo.eCustWinLossReading c 
		WHERE c.wCustWinLossTranRID = @pCustWinLossTranRID  AND wAmtType <> '' AND wStatus = 'A'
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wDate,
		wSeqNo DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END
GO
