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
				(SELECT wTitle FROM RollsMary.dbo.mLookUp WHERE wActive='Y' AND wSeqNo = t.wGameRid AND wType = 'GameType') AS wGameCName
			FROM RollsMary.dbo.eTableTran tt
			LEFT JOIN RollsMary.dbo.mTable t
				ON tt.wTableCodeIn = t.wTableCodeIn
			LEFT JOIN RollsMary.dbo.mAgent a
				ON tt.wAgentCodeIn = a.wAgentCodeIn
			WHERE tt.wStatus = 'O'
			)
		
		UNION
		
		(
			SELECT 'WINLOSS' AS wType,
				t.wRoomCName,
				t.wTableCName,
				pt.RowID,
				rt.wCompNo,
				ISNULL(ma.wCName, ISNULL(c.CustName,ptc.CustName))  AS wCustName,
				pt.CheckInDT AS wStartTime,
				CAST(pts.TableRID AS VARCHAR(14)) AS wTableCodeIn,
				'',
				rt.wInDateTime,
				'',
				pt.CurrCode AS wCurrCode,
				pt.FxRate AS wFxRate,
				a.wAgentCodeIn,
				a.wAgentCode,
				a.wCName AS wAgentCName,
				a.wAgentCode_Display,
				NULL,
				pt.UpdBy AS wUpdBy,
				pt.UpdDT AS wUpdDt,
				t.wGameRid,
				--(SELECT wCName FROM dbo.mGame WHERE RowID=t.wGameRid) AS wGameCName
				(SELECT wTitle FROM RollsMary.dbo.mLookUp WHERE wActive='Y' AND wSeqNo = t.wGameRid AND wType = 'GameType') AS wGameCName
			FROM dbo.PitTran pt
			INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
			LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
			LEFT JOIN RollsMary.dbo.mTable t
				ON pts.TableRID = t.wTableCodeIn
			LEFT JOIN RollsMary.dbo.eRollTran rt
				ON pt.RollTranNo = rt.wTranNo
			LEFT JOIN RollsMary.dbo.mAgent a
				ON rt.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN dbo.Customer c ON ptc.ReferRID = c.RowID AND ptc.CustType = 'CUST'
			LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
			WHERE pts.TableRID IS NOT NULL
				AND pt.RecStatus = 'O'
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
	SELECT tResult.*,
		wRecordCount
	FROM tResult,
		tCount
	ORDER BY wRoomCName,
		wTableCName DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;


	
END



GO
