SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SC_GetCustInfo] (
	/*
		版面: 場面app
		EXEC [apiGet].[SC_GetCustInfo] '', '','2016/07/05', '','',''
		EXEC [apiGet].[SC_GetCustInfo] '1000010277','', '2016/07/05', ''
	*/
	@pAgentCodeIn VARCHAR(14),
	@pRollTranNo VARCHAR(14),
	@pDate DATE,
	@pRecType VARCHAR(1), 	-- ''-All, '0'-Header, '1'-Detail
	@pTableCodeIn VARCHAR(14) = '', --枱號,ipad在登錄時有可能選取枱號
	@pCompNo INT = 0,   --登入的wCompNo，Updated On 2016-11-11 注：不應該睇到其他comp的場面record
	@pCageCodeIn VARCHAR(14) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	BEGIN TRY
		SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
		/*
		--dbml
		DECLARE @sRtnLst TABLE
		(
			wRowID					BIGINT,
			wRollAgentCodeIn		VARCHAR(14),
			wRollTranNo				VARCHAR(14),
			wAgentCode_Display		NVARCHAR(30),
			wAgentName				NVARCHAR(50),
    		wAccountType			NVARCHAR(120),
			wRollInDateTime			DATETIME2,
			wRollCurrCode			VARCHAR(3),
			wTotCapitalAmt			NUMERIC(38,4),
			wCustomerCount			INT,
			wBetType				NVARCHAR(3),
			wTotWinLoss				NUMERIC(38,4),
			wTotRollingAmt			NUMERIC(38,4),
			wRollStatus				NVARCHAR(2),
			wTableNo				NVARCHAR(30),
			wRoomNo					NVARCHAR(50),
			wSeatID					VARCHAR(10),
			wSeatType				VARCHAR(5),
			wNeedAssignSeat			VARCHAR(1),
			wNeedAssignSeatCount	INT,
			wCustCName				NVARCHAR(30),
			wCasioVIPInfo			NVARCHAR(30),
			wRealStartTime			DATETIME2,
			wCapitalAmt				NUMERIC(38,4),
			wRealEndTime			DATETIME2,
			wRemark					NVARCHAR(200),
			wFollowByCName			NVARCHAR(30),
			wWinLoss				NUMERIC(18,4),
			wLeaveAmt				NUMERIC(18,4),
			wRecType				VARCHAR(1)
		);
		SELECT * FROM @sRtnLst return
		--*/

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

	


		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pDate;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		;With cteAllRollTran AS
		(
			Select RowID, wTranNo, wAgentCodeIn from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn from RollsMary.dbo.eRollTran WITH (nolock)
		)
		SELECT 
			ptc.PitTranRID AS wCustWinLossTranRID,
			SUM(ptc.Amt)   AS wLeaveAmt 			
		INTO #WinLossLeaveAmt
		FROM dbo.PitTranCapital ptc 
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = ptc.PitTranRID 
		INNER JOIN cteAllRollTran rt WITH (nolock)
			ON rt.wTranNo = pt.RollTranNo
			INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
		WHERE 
			ptc.RecType = 'LEAVE'
			AND pt.PitDate = @pDate
			AND (@pAgentCodeIn = '' OR rt.wAgentCodeIn = @pAgentCodeIn) 
			AND (ISNULL(@pTableCodeIn,'') = '' OR pts.TableRID = @pTableCodeIn)
			AND (
				pt.CompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (
				@pCageCodeIn = ''
				OR pt.CageCodeIn = @pCageCodeIn  
				)
			AND ptc.RecStatus = 'A'
			AND pt.RecStatus <> 'D'
		GROUP BY ptc.PitTranRID
		CREATE CLUSTERED INDEX IDX_Agent_TranRID ON #WinLossLeaveAmt(wCustWinLossTranRID)

		;WITH ctePitTranCapitalAmt AS (
		    SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		    FROM  dbo.PitTranCapital  ptc 
		    WHERE ptc.RecType='Capital'
			AND ptc.RecStatus = 'A'
		    GROUP BY ptc.PitTranRID
		),
		ctePitTranLevelAmt AS (
			SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
			FROM  dbo.PitTranCapital  ptc 
			WHERE ptc.RecType='Leave'
			AND ptc.RecStatus = 'A'
			GROUP BY ptc.PitTranRID
	            ),
		ctePitTranSummary AS (
			SELECT pt.RowID, pt.RollTranNo, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling, ptc.CapitalAmt
			FROM dbo.PitTran pt WITH (NOLOCK)
			LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
			LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		    WHERE pt.RecStatus <>'D'
		),cteAllRollTran AS
		(
			Select rt.RowID, rt.wAgentCodeIn, rt.wCurrCode, rt.wInDateTime, rt.wStatus, rt.wShowType, rt.wRefNoBPlay, rt.wRefNoOperate, rt.wTelbSessionID,
			rt.wTranNo,ptsy.RowID AS PitTranRID ,ptsy.WinLoss,ptsy.Rolling,ptsy.CapitalAmt
			from RollsMary.arch.vwRollTran rt WITH (nolock) 
			LEFT JOIN ctePitTranSummary ptsy ON ptsy.RollTranNo=rt.wTranNo
			WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select ert.RowID, ert.wAgentCodeIn, ert.wCurrCode, ert.wInDateTime, ert.wStatus, ert.wShowType, ert.wRefNoBPlay, ert.wRefNoOperate, ert.wTelbSessionID,
			ert.wTranNo ,ptsy.RowID AS PitTranRID ,ptsy.WinLoss,ptsy.Rolling,ptsy.CapitalAmt
			from RollsMary.dbo.eRollTran ert  WITH (nolock)
			LEFT JOIN ctePitTranSummary ptsy ON ptsy.RollTranNo=ert.wTranNo
		)
		SELECT pt.RowID, pt.RollTranNo AS wRollTranNo, ptc.ReferRID AS wCustomerRid,  
		         (CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END)  AS  wCustCName, 
				rt.CapitalAmt AS wCapitalAmt, rt.Rolling AS wRollingAmt, rt.WinLoss AS wWinLoss, pt.CheckInDT AS wRealStartTime, pt.CheckOutDT AS wRealEndTime, 
				pt.remark AS wRemark, pt.UpdDT AS wUpdDt, pts.TableRID as wTableCodeIn, CONVERT(VARCHAR(10), pts.SeatID)  as wSeatID, pts.SeatType AS wSeatType,
				rt.wAgentCodeIn as wRollAgentCodeIn, rt.wCurrCode as wRollCurrCode, 
				rt.wInDateTime as wRollInDateTime, rt.wStatus as wRollStatus, rt.wShowType, rt.wRefNoOperate, rt.wTelbSessionID,
				(CASE	WHEN ISNULL(wRefNoOperate,'')!='' AND ISNULL(wShowType,'A')='B' THEN N'營B'
						WHEN ISNULL(wRefNoOperate,'')!='' THEN N'營'
						WHEN ISNULL(wTelbSessionID,'')!='' THEN N'電投'
						WHEN ISNULL(wShowType,'A')='BX' THEN N'偷食'
						WHEN ISNULL(wShowType,'A') In ('A','B') THEN ISNULL(wShowType,'A')
						WHEN wShowType='' THEN N'A'
				END) as wBetType
		INTO #WinLossTran
		FROM dbo.PitTran pt
	--	INNER JOIN #stemp_PitTranSummary ptsy ON ptsy.RowID=pt.RowID
		INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID =pt.RowID AND pts.RecStatus='A'
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
		LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
		LEFT JOIN RollsMary.dbo.mCustomer AS mcust ON ptc.ReferRID = mcust.RowID AND ptc.CustType = 'TELBCUST'
		INNER join cteAllRollTran rt WITH (nolock) on rt.wTranNo = pt.RollTranNo
		WHERE pt.PitDate = @pDate
			AND (@pAgentCodeIn = '' OR rt.wAgentCodeIn = @pAgentCodeIn) 
			AND (@pRollTranNo = '' OR pt.RollTranNo = @pRollTranNo)
			AND (ISNULL(@pTableCodeIn,'') = '' OR pts.TableRID = @pTableCodeIn)
			AND (
				pt.CompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (
				 @pCageCodeIn = ''
				 OR pt.CageCodeIn = @pCageCodeIn
				)
			AND pt.RecStatus <>'D'
		CREATE CLUSTERED INDEX IDX_Agent_TranNo ON #WinLossTran(wRollAgentCodeIn, wRollTranNo)
	--Select * from #WinLossTran
		----------------------------------------
		;WITH cteCapitalGroup AS (	
			SELECT ptc.PitTranRID AS wCustWinLossTranRID,ptc.PitDate as wDate, SUM(ptc.Amt) AS wCapitalAmt 
			FROM	dbo.PitTranCapital ptc
			WHERE ptc.IsAddCapital='Y' AND ptc.PitDate IS NULL
				AND ptc.PitTranRID  IN (SELECT RowID FROM #WinLossTran)
				AND RecType = 'CAPITAL'
				AND ptc.RecStatus = 'A'
			GROUP BY ptc.PitTranRID ,  ptc.PitDate
		) 
		,cteWinLossTranGroup AS (
			SELECT wRollAgentCodeIn, wRollTranNo, wRollCurrCode, wRollInDateTime, COUNT(*) AS wCustomerCount, wBetType,			
				SUM(ISNULL(cg.wCapitalAmt,0)) AS wTotCapitalAmt, SUM(ISNULL(wRollingAmt,0)) AS wTotRollingAmt, 
				SUM(ISNULL(wWinLoss,0)) AS wTotWinLoss, 
				SUM(CASE WHEN ISNULL(wSeatType,'') = '' OR (ISNULL(wSeatType,'') = 'SIT' AND ISNULL(wSeatID,'') = '') THEN 1 ELSE 0 END) AS wNeedAssignSeatCount,
				wRollStatus
			FROM #WinLossTran wl
			LEFT JOIN cteCapitalGroup cg ON cg.wCustWinLossTranRID = wl.RowID
			GROUP BY wRollAgentCodeIn, wRollTranNo, wRollCurrCode, wRollInDateTime, wBetType, wRollStatus
		)
		,cteCustWinLossStaff AS (
			SELECT wCustWinLossTranRID, wFollowBy FROM RollsMary.dbo.eCustWinLossStaff
			WHERE wStatus = 'O' 
				AND wCustWinLossTranRID IN (SELECT RowID FROM #WinLossTran)		
		)
		,cteAgentBal AS (
			SELECT mab.wAgentCodeIn, mab.wCurrCode,	SUM(mab.wStoreCashChip) AS wStoreCashChip, SUM(mab.wMthInterestAmt) AS wMthInterestAmt
			FROM RollsMary.dbo.mAgentBal AS mab
			WHERE mab.wAgentCodeIn IN (SELECT wRollAgentCodeIn FROM #WinLossTran)
			GROUP BY mab.wAgentCodeIn, mab.wCurrCode
		)
		,cteAgentCredit AS (
			SELECT wAgentCodeIn,
				SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN 
								wForeignCapitalAmt * wFxRate ELSE 0 END) AS wShareAmt
			FROM RollsMary.dbo.eCreditTran WITH (NOLOCK)
			WHERE wStatus = 'O' 
				AND wAgentCodeIn IN (SELECT wRollAgentCodeIn FROM #WinLossTran)
			GROUP BY wAgentCodeIn
		)
		SELECT 0 AS wRowID, cwlg.wRollAgentCodeIn, cwlg.wRollTranNo,
			a.wAgentCode_Display, (CASE WHEN a.wCName!='' THEN a.wCName ELSE a.wEName END) AS wAgentName, 
			(lup.wTitle + (CASE WHEN ISNULL(ab.wMthInterestAmt,0) >0 THEN ', ' + N'股息' ELSE '' END)
						+ (CASE WHEN ISNULL(ac.wShareAmt,0) >0 THEN ', ' + N'股東' ELSE '' END)					
						+ (CASE WHEN DATEDIFF(DAY, ISNULL(a.wCreateDate, GETDATE()), GETDATE())<=14 THEN ', ' + N'新開戶' ELSE '' END)
						+ (CASE WHEN ISNULL(ab.wStoreCashChip,0) > 5000000 THEN ', ' + N'大額' ELSE '' END)
						+ (CASE WHEN (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END)  != 'EMPTY' THEN lup2.wTitle ELSE '' END)
			) AS wAccountType, 
			cwlg.wRollInDateTime, cwlg.wRollCurrCode, ISNULL(cwlg.wTotCapitalAmt,0) AS wTotCapitalAmt, cwlg.wCustomerCount, cwlg.wBetType,	
			ISNULL(cwlg.wTotWinLoss,0) AS wTotWinLoss, ISNULL(cwlg.wTotRollingAmt,0) AS wTotRollingAmt,
			cwlg.wRollStatus,
			'' AS wTableNo, '' AS wRoomNo, '' AS wSeatID, '' AS wSeatType, '' AS wNeedAssignSeat, cwlg.wNeedAssignSeatCount, '' AS wCustCName, CONVERT(NVARCHAR(30), '') AS wCasioVIPInfo, 
			NULL AS wRealStartTime, NULL AS wCapitalAmt, NULL AS wRealEndTime, '' AS wRemark, '' AS wFollowByCName, NULL AS wWinLoss, NULL AS wLeaveAmt
			,'0' AS wRecType
		FROM cteWinLossTranGroup cwlg
			INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = cwlg.wRollAgentCodeIn
			LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON a.wAgentCodeIn = mae.wAgentCodeIn
			LEFT JOIN RollsMary.dbo.mAgentIdentity mi ON mi.wAgentCodeIn = a.wAgentCodeIn AND mi.wType = 'STAR'
			LEFT JOIN RollsMary.dbo.mLookUp lup ON lup.wType = 'AGENT_ACCT_TYPE' AND lup.wCode = a.wAccountType
			LEFT JOIN RollsMary.dbo.mLookUp lup2 ON lup2.wType = 'MarketLevelType' AND lup2.wCode = a.wAccountType
			LEFT JOIN cteAgentBal AS ab ON ab.wAgentCodeIn = cwlg.wRollAgentCodeIn AND ab.wCurrCode = cwlg.wRollCurrCode
			LEFT JOIN cteAgentCredit AS ac ON ac.wAgentCodeIn = cwlg.wRollAgentCodeIn
		WHERE (@pRecType='' OR @pRecType='0')

		UNION ALL

		SELECT wl.RowID AS wRowID, wl.wRollAgentCodeIn, wl.wRollTranNo, '' AS wAgentCode_Display, '' AS wAgentName, '' AS wAccountType, NULL AS wRollInDateTime, '' AS wRollCurrCode, 
			NULL AS wTotCapitalAmt, NULL AS wCustomerCount, '' AS wBetType, NULL AS wTotWinLoss, NULL AS wTotRollingAmt, '' AS wRollStatus,
			ISNULL(t.wTableCName,'') AS wTableNo, ISNULL(t.wRoomCName,'') AS wRoomNo, ISNULL(wl.wSeatID,'') AS wSeatID, ISNULL(wl.wSeatType,'') AS wSeatType, 
			CASE WHEN ISNULL(wl.wSeatType,'') = '' OR (ISNULL(wl.wSeatType,'') = 'SIT' AND ISNULL(wl.wSeatID,'') = '') THEN 'Y' ELSE '' END AS wNeedAssignSeat, NULL AS wNeedAssignSeatCount,
			wCustCName, CONVERT(NVARCHAR(30), '') AS wCasioVIPInfo,
			wl.wRealStartTime, cg.wCapitalAmt, wl.wRealEndTime, wl.wRemark, u.wCName AS wFollowByCName, wl.wWinLoss, ISNULL(wlla.wLeaveAmt, 0) AS wLeaveAmt
			,'1' AS wRecType
		FROM #WinLossTran wl
			LEFT JOIN RollsMary.dbo.mTable t ON t.wTableCodeIn = wl.wTableCodeIn
			LEFT JOIN cteCapitalGroup cg ON cg.wCustWinLossTranRID = wl.RowID
			LEFT JOIN cteCustWinLossStaff ws ON ws.wCustWinLossTranRID = wl.RowID
			LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = ws.wFollowBy
			LEFT JOIN #WinLossLeaveAmt wlla ON wlla.wCustWinLossTranRID = wl.RowID
		WHERE (@pRecType='' OR @pRecType='1')
		ORDER BY wRollAgentCodeIn, wRollTranNo, wRecType
		----------------------------------------
	END TRY
	BEGIN CATCH
	END CATCH

	-- 投注 = A / B /偷食/ 電投 (唔理A/B/偷食)  / 營 / 營+B
	IF OBJECT_ID('tempdb..#WinLossTran') IS NOT NULL
		DROP TABLE #WinLossTran	

	

END



GO
