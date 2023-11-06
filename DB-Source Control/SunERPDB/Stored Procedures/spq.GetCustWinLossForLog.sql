SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCustWinLossForLog] (
/*
	版面：
	Remark: 獲取與日誌[dbo].[eCustWinLossTranLog]對應的column
	EXEC [spq].[GetCustWinLossForLog]  10000000021332
*/

	@pRowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	
		;WITH cteAllRollTran AS
		(
			SELECT wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
			UNION ALL
			SELECT wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		),
		ctePitTranCapitalAmt AS (
			SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
			FROM  dbo.PitTranCapital  ptc 
			WHERE ptc.RecType='CAPITAL'AND ptc.RecStatus='A' 
			GROUP BY ptc.PitTranRID
		),ctePitTranCapitalLeaveAmt AS (
			SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
			FROM  dbo.PitTranCapital  ptc 
			WHERE ptc.RecType='LEAVE' AND ptc.RecStatus='A' 
			GROUP BY ptc.PitTranRID
		),
		ctePitTranSummary AS (
			SELECT pt.RowID,(ISNULL(ptcla.LeaveAmt,0) - ISNULL(ptcca.CapitalAmt,0)) AS  WinLoss, ptr.Rolling,ptcca.CapitalAmt AS CapitalAmt
			FROM dbo.PitTran pt WITH (NOLOCK)
			LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN  ctePitTranCapitalAmt ptcca  ON ptcca.PitTranRID = pt.RowID
			LEFT JOIN  ctePitTranCapitalLeaveAmt ptcla  ON ptcla.PitTranRID = pt.RowID
			WHERE pt.RecStatus <> 'D'
		),
		cteAllBPlayTran AS
		(
			SELECT RowID, wRefNo FROM RollsMary.dbo.eBPlayTran AS ebpt WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wRefNo FROM RollsMary.arch.vwBPlayTran AS vbpt WITH (NOLOCK)
		),
		cteAllBPlayTranAgent AS
		(
			SELECT wAgentCodeIn, wBPlayTranRID, wRatio FROM RollsMary.dbo.eBPlayTranAgent AS ebpta WITH (NOLOCK)
			UNION ALL
			SELECT wAgentCodeIn, wBPlayTranRID, wRatio FROM RollsMary.arch.vwBPlayTranAgent AS vbpta WITH (NOLOCK)
		),cteData AS (
		SELECT DISTINCT pt.RowID,
			--mc.RowID AS wCustomerRid,
			'' AS wCapitalRemark,
			'' AS wLeaveRemark,
			 ISNULL(ma.wCName, ISNULL(ct.CustName,ptc.CustName)) AS wCustRemark,
			'' AS wLikeRemark,
			lpts.TableRID AS wTableCodeIn,
			pt.OperateType AS wOperateType,
			pt.PlayType AS wPlayType,
			pt.RecStatus AS wStatus,
			a.wNickName AS wAgentNickName,
			ptc.ReferRID AS wCustomerRid,
			rt.wAgentStaffName,
			lpts.SeatID AS wSeatID,
			lpts.SeatType AS wSeatType,
			lpts.OccupiedTable AS wOccupiedTable,
			'' AS wIpadRemark,
			0 AS wIpadWinLoss,
			'' AS wIpadStatus,
			'' AS wIpadEndTime,
			'' AS wIpadCapitalRemark,
			'' AS wIpadLeaveRemark,
			0 AS wTableFollowBy,
			pt.UpdBy AS wUpdBy,
			pt.UpdDT AS wUpdDt,
			ebpta.wRatio AS wPlayRatio,
			0.0000 AS wTopAmt,
			pt.Remark AS wRemark,
			pt.CheckInDT AS wStartTime,
			pt.CheckOutDT AS wEndTime,
			pt.CurrCode AS wCurrCode,
			pts.WinLoss AS WinLoss,
			pts.Rolling AS wRollingAmt,
			rt.wRefNoBPlay,
			ptc.CustName as wCustName
		FROM dbo.PitTran pt 		
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
		LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')	
		LEFT JOIN dbo.PitTranSeat  lpts ON lpts.PitTranRID=pt.RowID AND lpts.RecStatus='A'
		LEFT JOIN  ctePitTranSummary pts ON pts.RowID = pt.RowID 
		LEFT OUTER JOIN cteAllRollTran AS rt WITH (NOLOCK)	ON pt.RollTranNo = rt.wTranNo
	    LEFT JOIN cteAllBPlayTran AS ebpt 	ON ebpt.wRefNo = rt.wRefNoBPlay
		LEFT JOIN cteAllBPlayTranAgent AS ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = rt.wAgentCodeIn
		LEFT OUTER JOIN RollsMary.dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn	
--		LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS cwdr 	ON cwdr.wCustWinLossTranRID = pt.RowID
--		LEFT JOIN RollsMary.dbo.eCustWinLossTableStaff AS cwts 	ON lpts.TableRID  = CAST(cwts.wTableRID AS VARCHAR(14)) AND cwts.wStatus = 'O'
		WHERE pt.RowID = @pRowID 
		AND pt.RecStatus <>'D'	 
		),cteCapitalRemark AS (
			SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID AS RowID FROM cteData FOR XML PATH('XML'))AS XML) )		
		)
		SELECT  RowID	,
				CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE '' END as wCapitalRemark, 
				CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE '' END as wLeaveRemark,  
				wCustRemark	,
				wLikeRemark	,
				wTableCodeIn	,
				wOperateType	,
				wPlayType	,
				wStatus	,
				wAgentNickName	,
				wCustomerRid	,
				wAgentStaffName	,
				wSeatID	,
				wSeatType	,
				wOccupiedTable	,
				wIpadRemark	,
				wIpadWinLoss	,
				wIpadStatus	,
				wIpadEndTime	,
				wIpadCapitalRemark	,
				wIpadLeaveRemark	,
				wTableFollowBy	,
				wUpdBy	,
				wUpdDt	,
				wPlayRatio	,
				wTopAmt	,
				wRemark	,
				wStartTime	,
				wEndTime	,
				wCurrCode	,
				WinLoss	,
				wRollingAmt	,
				wRefNoBPlay	,
				wCustName	
		FROM cteData cd
		LEFT JOIN cteCapitalRemark cteRemark ON cteRemark.PitTranRID=cd.RowID					
	

		
END




GO
