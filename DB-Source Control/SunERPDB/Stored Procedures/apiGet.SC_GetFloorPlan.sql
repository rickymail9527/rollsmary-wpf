SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SC_GetFloorPlan] (
	@pCompNo INT,
	@pType VARCHAR(50),
	@pShowType VARCHAR(5),		-- C: Get Compay List, F: Get FloorPlan, W: Get WinLoss List 
	@pPageSize INT = 10,
	@pPageNum INT = 1

	-- EXEC [apiGet].[SC_GetFloorPlan] 0, '', 'C'
	-- EXEC [apiGet].[SC_GetFloorPlan] 10, '', 'F', 1000, 1
	-- EXEC [apiGet].[SC_GetFloorPlan] 10, '', 'W'
	)
AS
BEGIN
	SET NOCOUNT ON;
	
/*	-- For DBML
	SELECT
		wCompNo	= CAST(1000 AS INT)
		,wTableCodeIn = CAST('' AS	VARCHAR(14))
		,wRemark = CAST('' AS	NVARCHAR(500))
		,wStatus = CAST('' AS	VARCHAR(10))
		,wRoomEName = CAST('' AS	NVARCHAR(50))
		,wRoomCName = CAST('' AS	NVARCHAR(50))
		,wTableEName = CAST('' AS	NVARCHAR(40))
		,wTableCName = CAST('' AS	NVARCHAR(30))
		,wWinLossRowID = CAST(0 AS	BIGINT)
		,wSeatID = CAST(0 AS	INT)
		,wShowType = CAST('' AS	VARCHAR(3))
		,wOperateType = CAST('' AS	VARCHAR(5))
		,wCustCapital = CAST(0 AS	DECIMAL(18,4))
		,wCustWinLoss = CAST(0 AS	DECIMAL(18,4))
		,wCustRolling = CAST(0 AS	DECIMAL(22,4))
		,wCustName = CAST('' AS	NVARCHAR(30))
		,wCurrCode = CAST('' AS	VARCHAR(3))
		,wPlayType = CAST('' AS	VARCHAR(10))
		,wStartTime = CAST(GETDATE() AS	DATETIME2(7))
		,wEndTime = CAST(GETDATE() AS	DATETIME2(7))
		,RowID = CAST(0 AS	BIGINT)
		,wType = CAST('' AS	VARCHAR(50))
		,wName = CAST('' AS	VARCHAR(50))
		,wLeft = CAST(0 AS	INT)
		,wTop = CAST(0 AS	INT)
		,wRotation = CAST(0 AS	INT)
		,wWidth = CAST(0 AS	INT)
		,wHeight = CAST(0 AS	INT)
		,wUpdBy = CAST(0 AS	BIGINT)
		,wUpdDt = CAST(GETDATE() AS	DATETIME2(7))
		,wBookingCount = CAST(0 AS	INT)
		,wCustCount = CAST(0 AS	INT)
		,wCompCName = CAST('' AS	NVARCHAR(30))
		,wCompEName = CAST('' AS	NVARCHAR(40))
		,wCompSeq = CAST(0 AS	INT	)
		,wUpdCName = CAST('' AS	NVARCHAR(30))
		,wUpdEName = CAST('' AS	NVARCHAR(40))
		,wAgentCodeIn = CAST('' AS	VARCHAR(14))
		,wAgentCode = CAST('' AS	NVARCHAR(20))
		,wCName = CAST('' AS	NVARCHAR(50))
		,wAccountType = CAST('' AS	VARCHAR(10))
		,wAgentType = CAST('' AS	VARCHAR(15))
		,wLevelType = CAST('' AS	VARCHAR(50))
		,wCreateDate = CAST(GETDATE() AS	DATETIME2(7))
		,wStoreLock = CAST('' AS	VARCHAR(1))
		,wStoreCashChip = CAST(0 AS	DECIMAL(18,4))
		,wCapitalAmt = CAST(0 AS	DECIMAL(18,4))
		,wMthInterestAmt = CAST(0 AS	DECIMAL(18,4))
		,wCapitalRemark = CAST('' AS	NVARCHAR(1000))
		,wLeaveRemark = CAST('' AS	NVARCHAR(200))
		,wCnt = CAST(0 AS	INT)
		--ext for GetCompany
		,wLocation = CAST('' AS	VARCHAR(15))
		,wLocationCName = CAST('' AS NVARCHAR(50))
		--ext for GetFloorPlan
		,wAccountTypeName = CAST('' AS NVARCHAR(10))
		,wIsShare = CAST('' AS VARCHAR(1))
		,wIsHighDeposit = CAST('' AS VARCHAR(1))
		,wIsMthInterest = CAST('' AS VARCHAR(1))
		,wIsNewAcct = CAST('' AS VARCHAR(1))
		,wIsStoreLock = CAST('' AS VARCHAR(1))
		,wBPlayRefNo = CAST('' AS VARCHAR(15))
	RETURN
--*/
	create table #sTmp
	(
		wCompNo	INT
		,wTableCodeIn	VARCHAR(14)	
		,wRemark	NVARCHAR(500)
		,wStatus	VARCHAR(10)
		,wRoomEName	NVARCHAR(50)
		,wRoomCName	NVARCHAR(50)
		,wTableEName	NVARCHAR(40)
		,wTableCName	NVARCHAR(30)
		,wWinLossRowID	BIGINT
		,wSeatID	INT
		,wShowType	VARCHAR(3)
		,wRefNoBPlay	VARCHAR(15)
		,wOperateType	VARCHAR(5)
		,wCustCapital	DECIMAL(18,4)
		,wCustWinLoss	DECIMAL(18,4)
		,wCustRolling	DECIMAL(22,4)
		,wCustName	NVARCHAR(30)
		,wCurrCode	VARCHAR(3)
		,wPlayType	VARCHAR(10)
		,wStartTime	DATETIME2(7)
		,wEndTime	DATETIME2(7)
		,RowID	BIGINT
		,wType	VARCHAR(50)
		,wName	VARCHAR(50)
		,wLeft	INT
		,wTop	INT
		,wRotation	INT
		,wWidth	INT
		,wHeight	INT
		,wUpdBy	BIGINT
		,wUpdDt	DATETIME2(7)
		,wBookingCount	INT
		,wCustCount	INT
		,wCompCName	NVARCHAR(30)
		,wCompEName	NVARCHAR(40)
		,wCompSeq	INT	
		,wUpdCName	NVARCHAR(30)
		,wUpdEName	NVARCHAR(40)
		,wAgentCodeIn	VARCHAR(14)
		,wAgentCode	NVARCHAR(20)
		,wCName	NVARCHAR(50)
		,wAccountType	VARCHAR(10)
		,wAgentType	VARCHAR(15)
		,wLevelType	VARCHAR(50)
		,wCreateDate	DATETIME2(7)
		,wStoreLock	VARCHAR(1)
		,wStoreCashChip	DECIMAL(18,4)
		,wCapitalAmt	DECIMAL(18,4)
		,wMthInterestAmt	DECIMAL(18,4)
		,wCapitalRemark	NVARCHAR(1000)
		,wLeaveRemark NVARCHAR(200)
		--,wCnt	INT
	)

	---------------------------------------------------------------------------------------------------------------
	
	-- From [spq].[GetFloorPlan]
	;WITH cteTable
	AS (
		SELECT t.RowID,
			t.wCompNo,
			t.wRoomCName,
			t.wRoomEName,
			t.wTableCodeIn,
			t.wTableCName,
			t.wTableEName,
			t.wRemark,
			t.wStatus,
			t.wUpdBy
		FROM RollsMary.dbo.mTable t WITH (NOLOCK)
		WHERE (
				t.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND t.wStatus = 'O'
		),
	cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wShowType, wRefNoBPlay, wTranNo from RollsMary.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wShowType, wRefNoBPlay, wTranNo from RollsMary.dbo.eRollTran WITH (nolock)
	),
	cteTableTran
	AS (
		SELECT tt.wTableCodeIn,
			COUNT(*) AS wBookingCount
		FROM RollsMary.dbo.eTableTran tt
		WHERE tt.wStatus = 'O'
			AND (
				tt.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
		GROUP BY tt.wTableCodeIn
		),
	ctePitTranCapitalAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	),
	ctePitTranLeaveAmt AS (
	    SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	),
	ctePitTranSummary AS (
		SELECT pt.RowID,(ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling, ptc.CapitalAmt
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
		LEFT JOIN  ctePitTranLeaveAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <> 'D'
	),
	cteWinLoss
	AS (
		SELECT pt.RowID,
			pts.TableRID AS wTableCodeIn,
			rt.wAgentCodeIn,
			pts.SeatID AS wSeatID,
			1 AS wCustCount,
			(CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END)  AS wCustName,
			ISNULL(rt.wShowType, '') AS wShowType,
			ISNULL(rt.wRefNoBPlay, '') AS wRefNoBPlay,
			ISNULL(pt.PlayType, '') AS wPlayType,
			ISNULL(pt.OperateType, '') AS wOperateType,
			ISNULL(ptsy.CapitalAmt, 0) AS wCustCapital, -- will change to sum of details
			ISNULL(ptsy.WinLoss, 0) AS wCustWinLoss, -- will change to sum of details
			ISNULL(ptsy.Rolling, 0) AS wCustRolling, -- will change to sum of details
			pt.CurrCode AS wCurrCode,
			'' AS wCapitalRemark,
			'' As wLeaveRemark,
			pt.CheckInDT AS wStartTime,
			pt.CheckOutDT AS wEndTime
		FROM PitTran pt WITH (NOLOCK)
		left JOIN PitTranSeat pts
		    ON pt.RowID = pts.PitTranRID AND pts.RecStatus = 'A'
		left JOIN ctePitTranSummary ptsy 
		    ON ptsy.RowID=pt.RowID  
        LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
		LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
		LEFT JOIN RollsMary.dbo.mCustomer mcust ON ptc.ReferRID = mcust.RowID AND ptc.CustType = 'TELBCUST'
		LEFT JOIN cteAllRollTran rt
			ON pt.RollTranNo = rt.wTranNo
		WHERE pt.RecStatus = 'O'
			AND (
				pt.CompNo = @pCompNo
				OR @pCompNo = 0
				) 		
			--GROUP BY cwlt.wTableCodeIn
		),
	cteAgent
	AS (
		SELECT a.wAgentCodeIn,
			a.wAgentCode,
			a.wCName,
			a.wAccountType,
			a.wAgentType,
			a.wLevelType,
			a.wCreateDate,
			a.wStoreLock,
			sum(ISNULL(ab.wStoreCashChip, 0)) AS wStoreCashChip,
			sum(ISNULL(ab.wCapitalAmt, 0)) AS wCapitalAmt,
			sum(ISNULL(ab.wMthInterestAmt, 0)) AS wMthInterestAmt
		FROM RollsMary.dbo.mAgent a WITH (NOLOCK)
		LEFT JOIN RollsMary.dbo.mAgentBal ab WITH (NOLOCK)
			ON a.wAgentCodeIn = ab.wAgentCodeIn
		GROUP BY a.wAgentCodeIn,
			a.wAgentCode,
			a.wCName,
			a.wAccountType,
			a.wAgentType,
			a.wLevelType,
			a.wCreateDate,
			a.wStoreLock
		),
	cteData
	AS (
		SELECT t.wCompNo,
			t.wTableCodeIn,
			t.wRemark,
			t.wStatus,
			t.wRoomEName,
			t.wRoomCName,
			t.wTableEName,
			t.wTableCName,
			cteWL.RowID AS wWinLossRowID,
			cteWL.wSeatID,
			cteWL.wShowType,
			cteWL.wRefNoBPlay,
			cteWL.wOperateType,
			cteWL.wCustCapital,
			cteWL.wCustWinLoss,
			cteWL.wCustRolling,
			cteWL.wCustName,
			cteWL.wCurrCode,
			cteWL.wPlayType,
			cteWL.wStartTime,
			cteWL.wEndTime,
			ISNULL(fp.RowID, 0) AS RowID,
			CASE WHEN ISNULL(fp.wType, '') = '' THEN 'PLACE_TABLE' ELSE fp.wType END AS wType,
			CASE WHEN ISNULL(fp.wName, '') = '' THEN 'PLACE_TABLE' ELSE fp.wName END AS wName,
			ISNULL(fp.wLeft, 0) AS wLeft,
			ISNULL(fp.wTop, 0) AS wTop,
			ISNULL(fp.wRotation, 0) AS wRotation,
			ISNULL(fp.wWidth, 0) AS wWidth,
			ISNULL(fp.wHeight, 0) AS wHeight,
			fp.wUpdBy,
			fp.wUpdDt,
			ISNULL(tt.wBookingCount, 0) AS wBookingCount,
			ISNULL(cteWL.wCustCount, 0) AS wCustCount,
			c.wCName AS wCompCName,
			c.wEName AS wCompEName,
			c.wSortSeq AS wCompSeq,
			p.wCName AS wUpdCName,
			p.wName AS wUpdEName,
			cteA.wAgentCodeIn,
			cteA.wAgentCode,
			cteA.wCName,
			cteA.wAccountType,
			cteA.wAgentType,
			cteA.wLevelType,
			cteA.wCreateDate,
			cteA.wStoreLock,
			cteA.wStoreCashChip,
			cteA.wCapitalAmt,
			cteA.wMthInterestAmt,
			cteWL.wCapitalRemark,
			cteWL.wLeaveRemark	
		FROM cteTable t
		LEFT JOIN RollsMary.dbo.mFloorPlan fp
			ON (
					fp.wType = @pType
					OR @pType = ''
					)
				AND t.wTableCodeIn = fp.wRefRID
		LEFT JOIN cteTableTran tt
			ON tt.wTableCodeIn = t.wTableCodeIn
		LEFT JOIN cteWinLoss cteWL
			ON t.wTableCodeIn = cteWL.wTableCodeIn
		LEFT JOIN RollsMary.dbo.mCompany c WITH (NOLOCK)
			ON c.wCompNo = t.wCompNo
		LEFT JOIN RollsMary.dbo.mUsr p WITH (NOLOCK)
			ON p.RowId = t.wUpdBy
		LEFT JOIN cteAgent cteA
			ON cteWL.wAgentCodeIn = cteA.wAgentCodeIn
		),cteCapitalRemark AS (
			SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT wWinLossRowID AS RowID FROM cteData FOR XML PATH('XML'))AS XML) )		
	)
	INSERT INTO #sTmp
	SELECT  wCompNo	,
			wTableCodeIn	,
			wRemark	,
			wStatus	,
			wRoomEName	,
			wRoomCName	,
			wTableEName	,
			wTableCName	,
			wWinLossRowID	,
			wSeatID	,
			wShowType	,
			wRefNoBPlay	,
			wOperateType	,
			wCustCapital	,
			wCustWinLoss	,
			wCustRolling	,
			wCustName	,
			wCurrCode	,
			wPlayType	,
			wStartTime	,
			wEndTime	,
			RowID	,
			wType	,
			wName	,
			wLeft	,
			wTop	,
			wRotation	,
			wWidth	,
			wHeight	,
			wUpdBy	,
			wUpdDt	,
			wBookingCount	,
			wCustCount	,
			wCompCName	,
			wCompEName	,
			wCompSeq	,
			wUpdCName	,
			wUpdEName	,
			wAgentCodeIn	,
			wAgentCode	,
			wCName	,
			wAccountType	,
			wAgentType	,
			wLevelType	,
			wCreateDate	,
			wStoreLock	,
			wStoreCashChip	,
			wCapitalAmt	,
			wMthInterestAmt	,
			CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE cd.wCapitalRemark END AS 	 wCapitalRemark	,
			CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE cd.wLeaveRemark END AS 	 wLeaveRemark
	FROM cteData cd
	LEFT JOIN cteCapitalRemark  cteRemark ON cd.RowID=cteRemark.PitTranRID
	ORDER BY wType,
		wTop,
		wLeft DESC --OFFSET @pPageSize * (@pPageNum - 1) ROWS

	--FETCH NEXT @pPageSize ROWS ONLY
	--EXEC [spq].[GetFloorPlan] @pCompNo, @pType, @pPageSize, @pPageNum
	---------------------------------------------------------------------------------------------------------------

	--grouping according to ShowType
	IF (@pShowType = 'C')
	BEGIN
		SELECT tmp.wCompNo, mc.wLocation, lu.wTitle AS wLocationCName, wCompCName, wCompEName, wCompSeq,
				--fake data below
				'' AS wTableCodeIn, '' AS wRemark, '' AS wStatus, '' AS wRoomEName, '' AS wRoomCName, '' AS wTableEName, '' AS wTableCName,
				NULL AS wWinLossRowID, NULL AS wSeatID, '' AS wShowType, '' AS wOperateType, NULL AS wCustCapital, NULL AS wCustWinLoss, NULL AS wCustRolling,
				'' AS wCustName, '' AS wCurrCode, '' AS wPlayType, NULL AS wStartTime, NULL AS wEndTime, 
				NULL AS RowID, NULL AS wType, NULL AS wName, NULL AS wLeft, NULL AS wTop, NULL AS wRotation, NULL AS wWidth, NULL AS wHeight, NULL AS wUpdBy, NULL AS wUpdDt,
				NULL AS wBookingCount, NULL AS wCustCount, '' AS wUpdCName, '' AS wUpdEName, '' AS wAgentCodeIn,  '' AS wAgentCode, '' AS wCName, 
				'' AS wAccountType, '' AS wAgentType, '' AS wLevelType,  NULL AS wCreateDate, '' AS wStoreLock,
				NULL AS wStoreCashChip, NULL AS wCapitalAmt, NULL AS wMthInterestAmt,  NULL AS wCapitalRemark, NULL AS wLeaveRemark, NULL AS wCnt,
				'' AS wAccountTypeName, '' AS wIsShare, '' AS wIsHighDeposit, '' AS wIsMthInterest, '' AS wIsNewAcct, '' AS wIsStoreLock, '' AS wBPlayRefNo
		FROM #sTmp tmp
			INNER JOIN RollsMary.dbo.mCompany mc ON tmp.wCompNo = mc.wCompNo
			LEFT JOIN RollsMary.dbo.mLookup lu ON mc.wLocation = lu.wCode AND lu.wType='COUNTRY'
			GROUP BY wCompSeq, tmp.wCompNo, mc.wLocation, lu.wTitle, wCompCName, wCompEName
			ORDER BY wCompSeq
	END

	ELSE IF (@pShowType = 'F')
	BEGIN
		;WITH cteRtn AS
		(
		SELECT ROW_NUMBER() OVER (PARTITION BY t.RowID ORDER BY t.wStartTime DESC) AS rn
				,t.wCompNo, t.RowID, t.wType, wName, wRoomCName, wRoomEName, wTableCName, wTableEName, wSeatID, wLeft, wTop, wRotation, wWidth, wHeight, t.wRemark
				,t.wAgentCodeIn, wAgentCode, wCName ,wAccountType
				,wAccountTypeName = luAccountType.wTitle
				,wIsShare = CASE WHEN t.wCapitalAmt > 0 THEN 'Y' ELSE 'N' END
				,wIsHighDeposit  = CASE WHEN ISNULL(t.wCapitalAmt, 0) >= 10000000 THEN 'Y' ELSE 'N' END
				,wIsMthInterest = CASE WHEN ISNULL(wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END
				,wIsNewAcct = CASE WHEN DATEDIFF(hh, wCreateDate, GETDATE()) <= 15 THEN 'Y' ELSE 'N' END
				,ISNULL(wStoreLock, 'N') AS wIsStoreLock
				,wBPlayRefNo = t.wRefNoBPlay
				,wCapitalRemark = t.wCapitalRemark
				,wLeaveRemark = t.wLeaveRemark
				,wCustWinLoss = t.wCustWinLoss
				,wCustRolling = t.wCustRolling
				,wWinLossRowID = t.wWinLossRowID,
				t.wTableCodeIn AS wTableCodeIn, t.wStatus AS wStatus,
				t.wShowType AS wShowType, t.wOperateType AS wOperateType, t.wCustCapital AS wCustCapital,
				t.wCustName AS wCustName, t.wCurrCode AS wCurrCode, t.wPlayType AS wPlayType, t.wStartTime AS wStartTime, t.wEndTime AS wEndTime, 
				t.wUpdBy AS wUpdBy, t.wUpdDt AS wUpdDt,
				t.wBookingCount AS wBookingCount, t.wCustCount AS wCustCount, '' AS wUpdCName, '' AS wUpdEName,  
				t.wAgentType AS wAgentType, t.wLevelType AS wLevelType,  t.wCreateDate AS wCreateDate, t.wStoreLock AS wStoreLock,
				t.wStoreCashChip AS wStoreCashChip, t.wCapitalAmt AS wCapitalAmt, t.wMthInterestAmt AS wMthInterestAmt, 0 AS wCnt
		FROM #sTmp t
			LEFT JOIN RollsMary.dbo.mLookUp luAccountType
				ON wAccountType = luAccountType.wCode
					AND luAccountType.wType = 'AGENT_ACCT_TYPE'
					AND luAccountType.wActive = 'Y'
		)
		SELECT *
		FROM cteRtn
		WHERE rn = 1
		ORDER BY wCompNo, RowID
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
	END

	ELSE IF (@pShowType = 'W')
	BEGIN
		SELECT 0 AS rn
				,t.wCompNo, t.RowID, t.wType, wName, wRoomCName, wRoomEName, wTableCName, wTableEName, wSeatID, wLeft, wTop, wRotation, wWidth, wHeight, t.wRemark
				,t.wAgentCodeIn, wAgentCode, wCName ,wAccountType
				,wAccountTypeName = luAccountType.wTitle
				,wIsShare = CASE WHEN t.wCapitalAmt > 0 THEN 'Y' ELSE 'N' END
				,wIsHighDeposit  = CASE WHEN ISNULL(t.wCapitalAmt, 0) >= 10000000 THEN 'Y' ELSE 'N' END
				,wIsMthInterest = CASE WHEN ISNULL(wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END
				,wIsNewAcct = CASE WHEN DATEDIFF(hh, wCreateDate, GETDATE()) <= 15 THEN 'Y' ELSE 'N' END
				,ISNULL(wStoreLock, 'N') AS wIsStoreLock
				,wBPlayRefNo = t.wRefNoBPlay
				,wCapitalRemark = t.wCapitalRemark
				,wLeaveRemark = t.wLeaveRemark
				,wCustWinLoss = t.wCustWinLoss
				,wCustRolling = t.wCustRolling
				,wWinLossRowID = t.wWinLossRowID,
				t.wTableCodeIn AS wTableCodeIn, t.wStatus AS wStatus,
				t.wShowType AS wShowType, t.wOperateType AS wOperateType, t.wCustCapital AS wCustCapital,
				t.wCustName AS wCustName, t.wCurrCode AS wCurrCode, t.wPlayType AS wPlayType, t.wStartTime AS wStartTime, t.wEndTime AS wEndTime, 
				t.wUpdBy AS wUpdBy, t.wUpdDt AS wUpdDt,
				t.wBookingCount AS wBookingCount, t.wCustCount AS wCustCount, '' AS wUpdCName, '' AS wUpdEName,  
				t.wAgentType AS wAgentType, t.wLevelType AS wLevelType,  t.wCreateDate AS wCreateDate, t.wStoreLock AS wStoreLock,
				t.wStoreCashChip AS wStoreCashChip, t.wCapitalAmt AS wCapitalAmt, t.wMthInterestAmt AS wMthInterestAmt, 0 AS wCnt
		FROM #sTmp t
			LEFT JOIN RollsMary.dbo.mLookUp luAccountType
				ON wAccountType = luAccountType.wCode
					AND luAccountType.wType = 'AGENT_ACCT_TYPE'
					AND luAccountType.wActive = 'Y'		
		ORDER BY wStartTime DESC
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
	END
	
	DROP TABLE #sTmp
	

END






GO
