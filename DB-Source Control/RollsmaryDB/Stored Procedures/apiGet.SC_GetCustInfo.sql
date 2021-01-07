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
	@pCageCodeIn varchar(14) = ''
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
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		;With cteAllRollTran AS
		(
			Select RowID, wTranNo, wAgentCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wAgentCodeIn from dbo.eRollTran WITH (nolock)
		)
		SELECT 
			wCustWinLossTranRID,
			SUM(ecwlr.wAmt) * 10000 AS wLeaveAmt 
		INTO #WinLossLeaveAmt
		FROM dbo.eCustWinLossRemark ecwlr 
		INNER JOIN dbo.eCustWinLossTran ecwlt
			ON ecwlt.RowID = ecwlr.wCustWinLossTranRID
		INNER JOIN cteAllRollTran rt WITH (nolock)
			ON rt.wTranNo = ecwlt.wRollTranNo
		WHERE 
			ecwlr.wRemarkType = 'LEAVE'
			AND ecwlt.wDate = @pDate
			AND (@pAgentCodeIn = '' OR rt.wAgentCodeIn = @pAgentCodeIn) 
			AND (ISNULL(@pTableCodeIn,'') = '' OR ecwlt.wTableCodeIn = @pTableCodeIn)
			AND (
				ecwlt.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (
				@pCageCodeIn = ''
				OR ecwlt.wCageCodeIn = @pCageCodeIn  
				)
		GROUP BY wCustWinLossTranRID
		CREATE CLUSTERED INDEX IDX_Agent_TranRID ON #WinLossLeaveAmt(wCustWinLossTranRID)

		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wCurrCode, wInDateTime, wStatus, wShowType, wRefNoBPlay, wRefNoOperate, wTelbSessionID,
			wTranNo
			from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCurrCode, wInDateTime, wStatus, wShowType, wRefNoBPlay, wRefNoOperate, wTelbSessionID,
			wTranNo 
			from dbo.eRollTran WITH (nolock)
		)
		SELECT cwl.RowID, cwl.wRollTranNo, cwl.wCustomerRid, cu.wCustCName as wCustCName, cwl.wCapitalAmt, cwl.wRollingAmt, cwl.wWinLoss, cwl.wRealStartTime, cwl.wRealEndTime, 
				cwl.wRemark, cwl.wUpdDt, cwl.wTableCodeIn, CONVERT(VARCHAR(10), ecwld.wSeatID) as wSeatID, cwl.wSeatType,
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
		FROM dbo.eCustWinLossTran cwl
		LEFT JOIN dbo.eCustWinLossDtl ecwld ON ecwld.wCustWinLossTranRID = cwl.RowID
		LEFT JOIN dbo.mCustomer cu ON cu.RowID = cwl.wCustomerRid
		INNER join cteAllRollTran rt WITH (nolock) on rt.wTranNo = cwl.wRollTranNo
		WHERE cwl.wDate = @pDate
			AND (@pAgentCodeIn = '' OR rt.wAgentCodeIn = @pAgentCodeIn) 
			AND (@pRollTranNo = '' OR cwl.wRollTranNo = @pRollTranNo)
			AND (ISNULL(@pTableCodeIn,'') = '' OR cwl.wTableCodeIn = @pTableCodeIn)
			AND (
				cwl.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (
				 @pCageCodeIn = ''
				 OR cwl.wCageCodeIn = @pCageCodeIn
				)
		CREATE CLUSTERED INDEX IDX_Agent_TranNo ON #WinLossTran(wRollAgentCodeIn, wRollTranNo)
	--Select * from #WinLossTran
		----------------------------------------
		;With cteCapitalGroup AS (	
			SELECT wCustWinLossTranRID, wDate, SUM(wAmt) as wCapitalAmt 
			FROM eCustWinLossRemark 
			Where wIsAddCapital='Y' AND wDate IS NULL
				AND wCustWinLossTranRID In (SELECT RowID FROM #WinLossTran)
			Group by wCustWinLossTranRID, wDate
		) 
		,cteWinLossTranGroup AS (
			SELECT wRollAgentCodeIn, wRollTranNo, wRollCurrCode, wRollInDateTime, COUNT(*) as wCustomerCount, wBetType,			
				SUM(ISNULL(cg.wCapitalAmt,0)) as wTotCapitalAmt, SUM(ISNULL(wRollingAmt,0)) as wTotRollingAmt, 
				SUM(ISNULL(wWinLoss,0)) as wTotWinLoss, 
				SUM(CASE WHEN ISNULL(wSeatType,'') = '' OR (ISNULL(wSeatType,'') = 'SIT' AND ISNULL(wSeatID,'') = '') THEN 1 ELSE 0 END) AS wNeedAssignSeatCount,
				wRollStatus
			FROM #WinLossTran wl
			LEFT JOIN cteCapitalGroup cg ON cg.wCustWinLossTranRID = wl.RowID
			GROUP BY wRollAgentCodeIn, wRollTranNo, wRollCurrCode, wRollInDateTime, wBetType, wRollStatus
		)
		,cteCustWinLossStaff AS (
			SELECT wCustWinLossTranRID, wFollowBy FROM eCustWinLossStaff
			Where wStatus = 'O' 
				AND wCustWinLossTranRID In (SELECT RowID FROM #WinLossTran)		
		)
		,cteAgentBal AS (
			SELECT mab.wAgentCodeIn, mab.wCurrCode,	SUM(mab.wStoreCashChip) AS wStoreCashChip, SUM(mab.wMthInterestAmt) AS wMthInterestAmt
			FROM dbo.mAgentBal AS mab
			WHERE mab.wAgentCodeIn In (SELECT wRollAgentCodeIn FROM #WinLossTran)
			GROUP BY mab.wAgentCodeIn, mab.wCurrCode
		)
		,cteAgentCredit AS (
			SELECT wAgentCodeIn,
				SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN 
								wForeignCapitalAmt * wFxRate ELSE 0 END) AS wShareAmt
			FROM dbo.eCreditTran WITH (NOLOCK)
			WHERE wStatus = 'O' 
				AND wAgentCodeIn In (SELECT wRollAgentCodeIn FROM #WinLossTran)
			GROUP BY wAgentCodeIn
		)
		SELECT 0 as wRowID, cwlg.wRollAgentCodeIn, cwlg.wRollTranNo,
			a.wAgentCode_Display, (CASE WHEN a.wCName!='' THEN a.wCName ELSE a.wEName END) as wAgentName, 
			(lup.wTitle + (CASE WHEN ISNULL(ab.wMthInterestAmt,0) >0 THEN ', ' + N'股息' ELSE '' END)
						+ (CASE WHEN ISNULL(ac.wShareAmt,0) >0 THEN ', ' + N'股東' ELSE '' END)					
						+ (CASE WHEN DATEDIFF(day, ISNULL(a.wCreateDate, GETDATE()), GETDATE())<=14 THEN ', ' + N'新開戶' ELSE '' END)
						+ (CASE WHEN ISNULL(ab.wStoreCashChip,0) > 5000000 THEN ', ' + N'大額' ELSE '' END)
						+ (CASE WHEN (CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END)  != 'EMPTY' THEN lup2.wTitle ELSE '' END)
			) as wAccountType, 
			cwlg.wRollInDateTime, cwlg.wRollCurrCode, ISNULL(cwlg.wTotCapitalAmt,0) as wTotCapitalAmt, cwlg.wCustomerCount, cwlg.wBetType,	
			ISNULL(cwlg.wTotWinLoss,0) as wTotWinLoss, ISNULL(cwlg.wTotRollingAmt,0) as wTotRollingAmt,
			cwlg.wRollStatus,
			'' as wTableNo, '' as wRoomNo, '' as wSeatID, '' AS wSeatType, '' AS wNeedAssignSeat, cwlg.wNeedAssignSeatCount, '' as wCustCName, CONVERT(NVARCHAR(30), '') AS wCasioVIPInfo, 
			null as wRealStartTime, null as wCapitalAmt, null as wRealEndTime, '' as wRemark, '' as wFollowByCName, null as wWinLoss, NULL AS wLeaveAmt
			,'0' as wRecType
		FROM cteWinLossTranGroup cwlg
			INNER JOIN dbo.mAgent a on a.wAgentCodeIn = cwlg.wRollAgentCodeIn
			LEFT JOIN dbo.mAgentExt AS mae ON a.wAgentCodeIn = mae.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi ON mi.wAgentCodeIn = a.wAgentCodeIn AND mi.wType = 'STAR'
			LEFT JOIN dbo.mLookUp lup on lup.wType = 'AGENT_ACCT_TYPE' And lup.wCode = a.wAccountType
			LEFT JOIN dbo.mLookUp lup2 on lup2.wType = 'MarketLevelType' And lup2.wCode = a.wAccountType
			LEFT JOIN cteAgentBal AS ab ON ab.wAgentCodeIn = cwlg.wRollAgentCodeIn AND ab.wCurrCode = cwlg.wRollCurrCode
			LEFT JOIN cteAgentCredit AS ac ON ac.wAgentCodeIn = cwlg.wRollAgentCodeIn
		WHERE (@pRecType='' OR @pRecType='0')

		UNION ALL

		SELECT wl.RowID as wRowID, wl.wRollAgentCodeIn, wl.wRollTranNo, '' as wAgentCode_Display, '' as wAgentName, '' as wAccountType, null as wRollInDateTime, '' as wRollCurrCode, 
			null as wTotCapitalAmt, null as wCustomerCount, '' as wBetType, null as wTotWinLoss, null as wTotRollingAmt, '' as wRollStatus,
			ISNULL(t.wTableCName,'') as wTableNo, ISNULL(t.wRoomCName,'') as wRoomNo, ISNULL(wl.wSeatID,'') as wSeatID, ISNULL(wl.wSeatType,'') AS wSeatType, 
			CASE WHEN ISNULL(wl.wSeatType,'') = '' OR (ISNULL(wl.wSeatType,'') = 'SIT' AND ISNULL(wl.wSeatID,'') = '') THEN 'Y' ELSE '' END AS wNeedAssignSeat, NULL AS wNeedAssignSeatCount,
			wCustCName, CONVERT(NVARCHAR(30), '') AS wCasioVIPInfo,
			wl.wRealStartTime, cg.wCapitalAmt, wl.wRealEndTime, wl.wRemark, u.wCName as wFollowByCName, wl.wWinLoss, ISNULL(wlla.wLeaveAmt, 0) AS wLeaveAmt
			,'1' as wRecType
		FROM #WinLossTran wl
			LEFT JOIN mTable t ON t.wTableCodeIn = wl.wTableCodeIn
			LEFT JOIN cteCapitalGroup cg ON cg.wCustWinLossTranRID = wl.RowID
			LEFT JOIN cteCustWinLossStaff ws ON ws.wCustWinLossTranRID = wl.RowID
			LEFT JOIN dbo.mUsr u ON u.RowID = ws.wFollowBy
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
GRANT EXECUTE ON  [apiGet].[SC_GetCustInfo] TO [ITUserSU]
GO
