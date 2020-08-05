SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptPitFollower]
	/*
		exec [spq].[GetRptPitFollower] 10 ,'1000000001', '2019-02-01 10:00:00.0000000', '2020-03-11 10:00:00.0000000'
	*/
	@pCompNo			INT,
	@pCageCodeIn		varchar(14),
	@pStartDT			DATETIME2(7),
	@pEndDT				DATETIME2(7)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


--DECLARE
--@pCompNo			INT = 10,
--@pCageCodeIn		varchar(14) = '1000000001',
--@pStartDT			DATETIME2(7) = '2018-01-03 00:00:00',
--@pEndDT				DATETIME2(7) = '2020-06-01 23:59:59'


/*
DECLARE @sRtn TABLE
(
    PitTranRID BIGINT,
    Step INT,
    AgentCodeDisplay		NVARCHAR(30), -- 戶口號碼
    AgentCName				NVARCHAR(50), -- 戶口名稱
    AuthName				NVARCHAR(50), -- 操作人
	IsNextShiftCheckIn		CHAR(1), -- 下更入場 -- added on 07/02/2020
	PitStaus				CHAR(1),  -- 狀態 -- added on 07/02/2020
	RollTranStatus			CHAR(1), -- 帳房狀態 -- added on 07/02/2020
    OperationType			VARCHAR(400),
    OperationTypeDisplay	NVARCHAR(300), --操作內容 -- added on 07/02/2020
    --PitAuthType			VARCHAR(10),
    --AgentType				VARCHAR(15),
    TableCName				NVARCHAR(30), -- 枱號
    --SeatType				VARCHAR(5),
    --SeatID					INT,
    --SeatStatus				CHAR(10),
	CustName				NVARCHAR(200), -- 客人
	CustRemark				NVARCHAR(500), -- 客人特徵 -- added on 07/02/2020
	StartDT					DATETIME2(7), -- 入場時間
	PlayType				VARCHAR(10), -- 投注方式 -- added on 07/02/2020
	CurrCode				VARCHAR(3), -- 貨幣 -- added on 07/02/2020
    CapitalRemark			NVARCHAR(1000), -- 本金 
	LastTableAmt			NUMERIC(18, 4), -- 後數  -- added on 07/02/2020
	EndDT					DATETIME2(7), -- 離場時間
    LeaveRemark				NVARCHAR(400), -- 離枱
    RollingAmt				NUMERIC(18, 4),  --null -- 轉碼數(萬)
	MemberCodeID			VARCHAR(50), -- 賭場會員號碼  -- added on 07/02/2020
	AgentTranType			VARCHAR(1), -- 產品  -- added on 07/02/2020
    WinLoss					NUMERIC(18, 4), --null -- 輸贏數
    SMSRemark				NVARCHAR(500), -- 訊息備註 -- added on 07/02/2020
	Remark					NVARCHAR(500), -- 內部備註 -- added on 07/02/2020
	RefNoBPlay				VARCHAR(200), -- B數編號 -- added on 07/02/2020
	RefNoOperate			VARCHAR(200), -- 營運編號 -- added on 07/02/2020
    TableAmt				NUMERIC(18, 4),   --null
    -- TmpTableAmt				NUMERIC(18, 4),   --null
    TableUpAmt				NUMERIC(18, 4),  --null -- 升紅
	CustomerPreference		VARCHAR(500), -- 喜好 -- added on 07/02/2020
    SunFacePhoto			VARCHAR(1000), -- 配相(SUNFACE) -- added on 07/02/2020
	IsEnableContact			CHAR(1), -- 場面接觸
	HandOverRemark			NVARCHAR(100), -- from old sp
    OperateType				VARCHAR(5),
	TableFollowUsrId		VARCHAR(15),
    TableFollowStaff		NVARCHAR(200), 
	UdByCName				NVARCHAR(30), -- 經手人
	CustBirthDate			DATE, -- added on 29/06/2020
	CustType				VARCHAR(10), -- added on 29/06/2020
	CustTypeDisplay			NVARCHAR(50), -- added on 29/06/2020
    UpdDT					DATETIME2(7)
    
    
);

SELECT *
FROM @sRtn;
RETURN;
--*/


	/*  wOperationType:
		--1	位置類型  SeatType
		--2	位置  SeatID
		--3	位置status  SeatStatus, TableRID
		--4	升紅  TableUpAmt
		--5	本金 CapitalRemark
		--6	枱面數  TableAmt
		--7 	上下數  WinLoss
		--8	轉碼數  RollingAmt
		--9	新增客人  PitAuthType
		--10 	離場 PitStatus
		--11	交接  FromFollowBy  ToFollowBy
		--12	重新入場		PitStatus

		new list as of 17/02/2020
		1 更改座位 ChangeSeatType (@pIsConfirm)
		2 確認更改座位 ChangeSeatType (@pIsConfirm)
		3 拒絕/取消更改座位 ChangeSeatType (@pIsConfirm)
		4 升紅 TableUpAmt
		5 加彩/更改本金 CapitalRemark
		6 枱面數  TableAmt
		7 上下數 WinLoss
		8 轉碼數  RollingAmt
		9 新數入場  PitAuthType
		10 離場  PitStatus
		11 交接  FromFollowBy  ToFollowBy
		12 重新入場  PitStatus
		13 離枱數 LeaveRemark 
		14 備註 Remark
		15 SMS備註 SMSRemark
		16 客人名稱 CustNickName
		17 實名客人出生日期 CustBirthDate
	*/

	CREATE TABLE #sPitTranLog
	(	
		RowID BIGINT,
		PitTranRID BIGINT,
		Step INT,
		AgentCodeDisplay		NVARCHAR(30), -- 戶口號碼
		AgentCName				NVARCHAR(50), -- 戶口名稱
		AuthName				NVARCHAR(50), -- 操作人
		IsNextShiftCheckIn		CHAR(1), -- 下更入場 -- added on 07/02/2020
		PitStaus				CHAR(1),  -- 狀態 -- added on 07/02/2020
		RollTranStatus			CHAR(1), -- 帳房狀態 -- added on 07/02/2020
		OperationType			VARCHAR(400),
		-- OperationTypeDisplay	NVARCHAR(300), --操作內容 -- added on 07/02/2020
		TableCName				NVARCHAR(30), -- 枱號
		SeatType				VARCHAR(5),
		SeatID					INT,
		CustName				NVARCHAR(50), -- 客人
		CustNickName			NVARCHAR(50), -- added on 07/02/2020
		CustRemark				NVARCHAR(500), -- 客人特徵 -- added on 07/02/2020
		StartDT					DATETIME2(7), -- 入場時間
		PlayType				VARCHAR(10), -- 投注方式 -- added on 07/02/2020
		CurrCode				VARCHAR(3), -- 貨幣 -- added on 07/02/2020
		CapitalRemark			NVARCHAR(1000), -- 本金 
		LastTableAmtDisplay			NVARCHAR(500), -- 後數  -- added on 07/02/2020
		EndDT					DATETIME2(7), -- 離場時間
		LeaveRemark				NVARCHAR(400), -- 離枱
		RollingAmt				NUMERIC(18, 4),  --null -- 轉碼數(萬)
		MemberCodeID			VARCHAR(2000), -- 賭場會員號碼  -- added on 07/02/2020
		AgentTranType			VARCHAR(1), -- 產品  -- added on 07/02/2020
		WinLoss					NUMERIC(18, 4), --null -- 輸贏數
		SMSRemark				NVARCHAR(500), -- 訊息備註 -- added on 07/02/2020
		Remark					NVARCHAR(500), -- 內部備註 -- added on 07/02/2020
		RefNoBPlay				VARCHAR(200), -- B數編號 -- added on 07/02/2020
		RefNoOperate			VARCHAR(200), -- 營運編號 -- added on 07/02/2020

		TableAmt				NUMERIC(18, 4), -- from old sp   --null
		TmpTableAmt				NUMERIC(18, 4), -- from old sp --null
		TableUpAmt				NUMERIC(18, 4),  --null -- 升紅
		CapitalAmt				NUMERIC(18, 4),  --  added on 18/02/2020
		CustomerPreference		VARCHAR(500), -- 喜好 -- added on 07/02/2020
		SunFacePhoto			VARCHAR(1000), -- 配相(SUNFACE) -- added on 07/02/2020
		IsEnableContact			CHAR(1), -- 場面接觸
		FromFollowBy			BIGINT,
		ToFollowBy				BIGINT,
		OperateType				VARCHAR(5),
		TableFollowUsrId		VARCHAR(15),
		TableFollowStaff		NVARCHAR(200), 
		UdByCName				NVARCHAR(30), -- 經手人
		CustBirthDate			DATE, -- added on 29/06/2020
		CustType				VARCHAR(10), -- added on 29/06/2020
		UpdDT					DATETIME2(7)
	);

	;WITH cteMemberClubIDs AS (
		SELECT
		ptl.PitTranRID,
		STRING_AGG(MemberCodeID, ', ') AS MemberCodeID
		FROM dbo.PitTranLog ptl 
		INNER JOIN dbo.PitTranCust ptc
			ON ptl.PitTranRID = ptc.PitTranRID AND ptc.CustType IN ('CUST', 'TELBCUST', 'WALKIN')
		INNER JOIN dbo.CustomerMemberClub cmc
			ON ptc.ReferRID = cmc.CustomerRID AND cmc.RecStatus = 'A'
		WHERE (ptl.CompNo = @pCompNo OR @pCompNo = 0) 
		AND (ptl.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '') 
		AND ptl.UpdDT >= @pStartDT 
		AND ptl.UpdDT < = @pEndDT
		GROUP BY ptl.PitTranRID
	)
	INSERT INTO #sPitTranLog
	(
		RowID,
		PitTranRID,
		Step,
		AgentCodeDisplay,
		AgentCName,
		AuthName,
		IsNextShiftCheckIn,
		PitStaus,
		RollTranStatus,
		OperationType,
		-- OperationTypeDisplay,
		TableCName,
		SeatType,
		SeatID,
		CustName,
		CustNickName,
		CustRemark,
		StartDT,
		PlayType,
		CurrCode,
		CapitalRemark,
		LastTableAmtDisplay,
		EndDT,
		LeaveRemark,
		RollingAmt,
		MemberCodeID,
		AgentTranType,
		WinLoss,
		SMSRemark,
		Remark,
		RefNoBPlay,
		RefNoOperate,
		TableAmt, --
		TmpTableAmt, -- 
		TableUpAmt,
		CapitalAmt, -- added on 17/02/2020
		CustomerPreference,
		SunFacePhoto,
		IsEnableContact,
		FromFollowBy,
		ToFollowBy,
		OperateType,
		TableFollowUsrId,
		TableFollowStaff,
		UdByCName,
		CustBirthDate, -- added on 29/06/2020
		CustType, -- added on 29/06/2020
		UpdDT
	)
	SELECT
	ptl.RowID,
	ptl.PitTranRID,
	ISNULL(ptl.Step, 0) AS Step,
	ISNULL(ma.wAgentCode_Display, '') AS AgentCodeDisplay,
	CASE WHEN ma.wNickName <> '' AND ma.wNickName IS NOT NULL THEN ma.wCName + ' (' + ma.wNickName + ')' ELSE ma.wCName END AS AgentCName,
	ISNULL(ptl.AuthName, '') AS AuthName,  
	ISNULL(pt.IsNextShiftCheckIn, '') AS IsNextShiftCheckIn, 
	ptl.PitStatus,
	ISNULL(ert.wStatus, '') AS RollTranStatus, 
	ISNULL(ptl.OperationType, '') AS OperationType,
	ISNULL(mt.wTableCName, N'') AS TableCName,
	ISNULL(ptl.SeatType, '') AS SeatType,
    ISNULL(ptl.SeatID,0) AS SeatID,
	ISNULL(ptl.CustName, '') AS CustName,
	ISNULL(ptl.CustNickName,'') AS CustNickName, 
	ISNULL(ptc.CustRemark, N'') AS CustRemark,
	ptl.StartDT,
	ISNULL(pt.PlayType, '') AS PlayType,
	ISNULL(ptl.CurrCode, '') AS CurrCode,
	ISNULL(ptl.CapitalRemark, '') AS CapitalRemark,
	'' AS LastTableAmtDisplay,
	ptl.EndDT,
	ISNULL(ptl.LeaveRemark, '') AS LeaveRemark,
	ptl.RollingAmt,
	ISNULL(cmci.MemberCodeID,'') AS MemberCodeID, -- can change , need log
	CASE WHEN ISNULL(ert.wRefNoOperate, '') <> '' THEN 'Y' WHEN ISNULL(ert.wRefNoBPlay, '') <> '' THEN 'B' WHEN ISNULL(ert.wCurrCode, '') = 'CNY' THEN 'R' ELSE '' END AS AgentTranType, -- need to check if it can change
	ptl.WinLoss,
	ISNULL(ptl.SMSRemark, N'') AS SMSRemark,
	ISNULL(ptl.Remark, N'') AS Remark,
	ISNULL(ert.wRefNoBPlay, ''),
	ISNULL(ert.wRefNoOperate, ''),
	ptl.TableAmt,
	ptl.TmpTableAmt,
	ptl.TableUpAmt,
	ptl.CapitalAmt,
	'' AS CustomerPreference,
	'' AS SunFacePhoto,
	pt.IsEnableContact AS IsEnableContact,
	ISNULL(ptl.FromFollowBy,0) AS FromFollowBy,
	ISNULL(ptl.ToFollowBy,0) AS ToFollowBy,
	ISNULL(ptl.OperateType,'') AS OperateType,
	mu2.wUsrId AS TableFollowUsrId,
	mu2.wCName AS TableFollowByCName,
	ISNULL(mu.wCName, '') AS UdByCName,
	ptl.CustBirthDate,
	ptl.CustType,
    ptl.UpdDT
	FROM dbo.PitTranLog ptl
	LEFT JOIN dbo.PitTran pt
		ON ptl.PitTranRID = pt.RowID
	LEFT JOIN dbo.PitTranCust ptc
		ON ptl.PitTranRID = ptc.PitTranRID AND ptc.CustType IN ('CUST', 'TELBCUST', 'WALKIN')
	LEFT JOIN RollsMary.dbo.eRollTran ert
		ON pt.RollTranNo = ert.wTranNo
	LEFT JOIN cteMemberClubIDs cmci
		ON cmci.PitTranRID = ptl.PitTranRID
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ptl.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID = ptl.FollowBy
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = ptl.UpdBy 
	LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID = ptl.TableRID
	WHERE (ptl.CompNo = @pCompNo OR @pCompNo = 0) 
	AND (ptl.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '') 
	AND ptl.UpdDT >= @pStartDT 
	AND ptl.UpdDT < = @pEndDT

	--
	--SELECT * FROM #sPitTranLog

	;WITH cteOperateType AS( 
	SELECT RowID, OperationType, value 
	FROM #sPitTranLog 
	 CROSS APPLY STRING_SPLIT(OperationType, ',')),
	
		cteOperateTypeString AS (
			SELECT 
			cteOperateType.RowID,
			cteOperateType.OperationType,
			cteOperateType.value AS OperationTypeValue,
			CASE cteOperateType.value 
			WHEN  1 THEN N'更改座位' 
			WHEN  2 THEN N'確認更改座位' 
			WHEN  3 THEN N'拒絕/取消更改座位' 
			WHEN  4 THEN N'升紅' 
			WHEN  5 THEN N'加彩' 
			WHEN  6 THEN N'枱面數' 
			WHEN  7 THEN N'上下數' 
			WHEN  8 THEN N'轉碼數' 
			WHEN  9 THEN N'新數入場' 
			WHEN  10 THEN N'離場'
			WHEN  11 THEN N'交接'
			WHEN  12 THEN N'重新入場'
			WHEN  13 THEN N'離枱數'
			WHEN  14 THEN N'備註'
			WHEN  15 THEN N'SMS備註'
			WHEN  16 THEN N'客人名稱'
			WHEN  17 THEN N'實名客人出生日期'
			END AS Operation
			FROM cteOperateType  
		),
		cteOperateTypeString1 AS (
			SELECT
            RowID,
			STRING_AGG(cots.Operation, N',')
					AS OperationTypeDisplay
			FROM cteOperateTypeString cots
			WHERE
            cots.OperationTypeValue IN (1,2,3,9,10,11,12)
			GROUP BY RowID
			UNION ALL
			SELECT
            RoWID,
			N'更改' + STRING_AGG(cots.Operation, N'、')
					AS OperationTypeDisplay
			FROM cteOperateTypeString cots
			WHERE
            cots.OperationTypeValue IN (4,6,7,8,13,14,15,16,17)
			GROUP BY RowID
			UNION ALL
			SELECT 
			ptl1.RowID AS RowID,
			CASE WHEN  ptl1.CapitalRemark <> ptl2.CapitalRemark AND ptl1.CapitalAmt > ptl2.CapitalAmt
			THEN 
				N'加彩' + RIGHT(ptl1.CapitalRemark , (LEN(ISNULL(ptl1.CapitalRemark, N'')) - LEN(ISNULL(ptl2.CapitalRemark, N'')) - 3) ) 
			ELSE 
				N'更改本金'
			END AS OperationTypeDisplay
			FROM #sPitTranLog ptl1
			LEFT JOIN #sPitTranLog ptl2
				ON	ptl1.Step = ptl2.Step + 1 
					AND 
					ptl1.PitTranRID = ptl2.PitTranRID
			INNER JOIN cteOperateTypeString cots
				ON cots.RowID = ptl1.RowID
			WHERE
            cots.OperationTypeValue = 5
			AND ptl2.step IS NOT NULL
			
		),
		cteOperateTypeString2 AS (
			SELECT	
			spctl.RowID,	
			STRING_AGG(spctl.OperationTypeDisplay, N', ')
					AS OperationTypeDisplay
			FROM cteOperateTypeString1 spctl
			GROUP BY RowID
		),
		cteFollowByCName AS (
			SELECT sptl.RowID,mu.wCName AS FromFollowCName,
			mu2.wCName AS ToFollowCName
			 FROM #sPitTranLog sptl
			INNER JOIN RollsMary.dbo.mUsr mu ON sptl.FromFollowBy  = mu.RowID
			INNER JOIN RollsMary.dbo.mUsr mu2 ON sptl.ToFollowBy  = mu2.RowID
			WHERE sptl.FromFollowBy !=0 AND sptl.ToFollowBy != 0
		)

	   	

		SELECT 
		PitTranRID,
		Step,
		AgentCodeDisplay,
		AgentCName,
		AuthName,
		IsNextShiftCheckIn,
		PitStaus,
		RollTranStatus,
		OperationType,
		cots2.OperationTypeDisplay,
		TableCName + ' (' + CASE WHEN SeatType = 'SIT' THEN CAST(SeatID AS VARCHAR(1)) ELSE N'企' END   + ')' AS TableCName,
		CASE WHEN ptl.CustNickName <> '' AND ptl.CustNickName IS NOT NULL THEN CustName + ' (' + ptl.CustNickName + ')'
		ELSE CustName END AS CustName,
		CustRemark,
		StartDT,
		PlayType,
		CurrCode,
		CapitalRemark,
		Cast(FORMAT(ISNULL(ptl.TmpTableAmt, 0 ) / 10000, '0.####') AS NVARCHAR(20)) + ' + ' + Cast(FORMAT(ISNULL(ptl.CapitalAmt, 0 ) / 10000, '0.####') AS NVARCHAR(20))  AS LastTableAmtDisplay,
		CASE WHEN CONVERT(DATE, ptl.EndDT) = '1900-01-01' THEN NULL ELSE ptl.EndDT END  AS EndDT,
		LeaveRemark,
		RollingAmt,
		MemberCodeID,
		AgentTranType,
		WinLoss,
		SMSRemark,
		Remark,
		RefNoBPlay,
		RefNoOperate,
		TableAmt,
		TableUpAmt,
		CustomerPreference,
		SunFacePhoto,
		IsEnableContact,
		CASE WHEN cfbc.FromFollowCName IS NOT NULL AND cfbc.ToFollowCName IS NOT NULL THEN cfbc.FromFollowCName + N' 交接至 ' +cfbc.ToFollowCName END AS HandOverRemark,
		OperateType,
		TableFollowUsrId,
		TableFollowStaff,
		UdByCName,
		CustBirthDate,
		CustType,
		CASE WHEN ptl.CustType = 'OWNER' THEN N'戶主' 
			WHEN  ptl.CustType = 'AUTH' THEN N'授權人'
			WHEN  ptl.CustType = 'BOSS' THEN N'幕老'
			WHEN  ptl.CustType = 'TELBCUST' THEN N'電投客人'
			WHEN  ptl.CustType = 'CUST' THEN N'實名客人'
			WHEN  ptl.CustType = 'WALKIN' THEN N'街客'
			ELSE '' END AS CustTypeDisplay,
		UpdDT
       
		FROM #sPitTranLog ptl
		LEFT JOIN cteFollowByCName cfbc ON cfbc.RowID = ptl.RowID
		LEFT JOIN cteOperateTypeString2 cots2 ON cots2.RowID = ptl.RowID
		ORDER BY ptl.PitTranRID, ptl.Step



	   
	 IF OBJECT_ID('tempdb..#sPitTranLog') IS NOT NULL
	 DROP TABLE #sPitTranLog

END
GO
