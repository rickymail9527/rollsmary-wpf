SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTableDtl_ByTableCodeIn] 
/*
   版面：貴賓房配置管理 ->貴賓房配置記錄
   EXEC [spq].[GetTableDtl_ByTableCodeIn]  '1000020036',20, 1
*/
	@pTableCodeIn VARCHAR(14),
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN

	WITH cteView
	AS (
		(
			SELECT 'BOOK' AS wType,
				t.wRoomCName,
				t.wTableCName,
				tt.RowID,
				tt.wCompNo,
				tt.wCustName,
				tt.wBookDateTime,
				tt.wTableCodeIn,
				tt.wStatus,
				tt.wInDateTime,
				tt.wRemark,
				tt.wCurrCode,
				tt.wFxRate,
				a.wAgentCodeIn,
				a.wAgentCode,
				a.wCName AS wAgentCName,
				a.wAgentCode_Display,
				tt.wCurDateTime,
				tt.wUpdBy,
				tt.wUpdDt,
				t.wGameRid,
				--(SELECT wCName FROM dbo.mGame WHERE RowID=t.wGameRid) AS wGameCName
				(SELECT wTitle FROM dbo.mLookUp WHERE wActive='Y' AND wSeqNo = t.wGameRid AND wType = 'GameType') AS wGameCName
			FROM eTableTran tt
			LEFT JOIN mTable t
				ON tt.wTableCodeIn = t.wTableCodeIn
			LEFT JOIN mAgent a
				ON tt.wAgentCodeIn = a.wAgentCodeIn
			WHERE tt.wStatus = 'O'
			)
		
		UNION
		
		(
			SELECT 'WINLOSS' AS wType,
				t.wRoomCName,
				t.wTableCName,
				cwt.RowID,
				rt.wCompNo,
				isnull(mc.wCustCName, '') AS wCustName,
				cwt.wStartTime,
				cwt.wTableCodeIn,
				'',
				rt.wInDateTime,
				'',
				cwt.wCurrCode,
				cwt.wFxRate,
				a.wAgentCodeIn,
				a.wAgentCode,
				a.wCName AS wAgentCName,
				a.wAgentCode_Display,
				NULL,
				cwt.wUpdBy,
				cwt.wUpdDt,
				t.wGameRid,
				--(SELECT wCName FROM dbo.mGame WHERE RowID=t.wGameRid) AS wGameCName
				(SELECT wTitle FROM dbo.mLookUp WHERE wActive='Y' AND wSeqNo = t.wGameRid AND wType = 'GameType') AS wGameCName
			FROM eCustWinLossTran cwt
			LEFT JOIN mTable t
				ON cwt.wTableCodeIn = t.wTableCodeIn
			LEFT JOIN dbo.eRollTran rt
				ON cwt.wRollTranNo = rt.wTranNo
			LEFT JOIN mAgent a
				ON rt.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN mCustomer mc
				ON cwt.wCustomerRid = mc.RowID
			WHERE cwt.wTableCodeIn IS NOT NULL
				AND cwt.wStatus = 'O'
				AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')
			)
		),
	tResult
	AS (
		SELECT *
		FROM cteView
		WHERE (
				ISNULL(@pTableCodeIn, '') = ''
				OR wTableCodeIn = @pTableCodeIn
				)
		),
	tCount
	AS (
		SELECT wRecordCount = COUNT(*)
		FROM tResult
		)
	SELECT tResult.wType,
           tResult.wRoomCName,
           tResult.wTableCName,
           tResult.RowID,
           tResult.wCompNo,
           tResult.wCustName,
           tResult.wBookDateTime,
           tResult.wTableCodeIn,
           tResult.wStatus,
           tResult.wInDateTime,
           tResult.wRemark,
           tResult.wCurrCode,
           tResult.wFxRate,
           tResult.wAgentCodeIn,
           tResult.wAgentCode,
           tResult.wAgentCName,
           tResult.wAgentCode_Display,
           tResult.wCurDateTime,
           tResult.wUpdBy,
           tResult.wUpdDt,
           tResult.wGameRid,
           tResult.wGameCName,
		wRecordCount
	FROM tResult,
		tCount
	ORDER BY wRoomCName,
		wTableCName DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
END


GO
