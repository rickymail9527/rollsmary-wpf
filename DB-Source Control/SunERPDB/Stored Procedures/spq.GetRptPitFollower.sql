SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptPitFollower]
	/*
		exec [spq].[GetRptPitFollower] 10 ,'1000000001', '2019-12-01 10:00:00.0000000', '2021-12-11 10:00:00.0000000'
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
	PitStaus				VARCHAR(1),  -- 狀態 -- added on 07/02/2020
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
	-- ,
	-- COMMENTED on 18/02/2021  -- OP上面果份無叫加,唔洗加住
	--PitDate					DATE, -- 入埸更期
	--Contact					NVARCHAR(2000), -- 聯絡方式
	--CustomerRemark			nvarchar(500), -- 客人備註
 --   MemberClubCode			nvarchar(200), -- 賭場會籍
 --   ID						NVARCHAR(100), -- 證件類型
	--Nationality				NVARCHAR(1000), -- 國藉
	--AdmissionID				BIGINT, -- 入場編號
	--IsNextShiftCheckOut		CHAR(1), -- 下更離場
	--WinLossOld				Numeric(18, 4), -- 前上下數
	--TableAmtOld				Numeric(18, 4), -- 前枱面數
	--OperateTypeDisplay		NVARCHAR(5),  -- 營運類型
	--PitRemark					NVARCHAR(500) -- 場面備註 -- OP# 43276 added on 05/11/2021
);

SELECT *
FROM @sRtn;
RETURN;
--*/


	/*  wOperationType:
		--new list as of 17/02/2020
		--1 更改座位 ChangeSeatType (@pIsConfirm)
		--2 確認更改座位 ChangeSeatType (@pIsConfirm)
		--3 拒絕/取消更改座位 ChangeSeatType (@pIsConfirm)
		--4 升紅 TableUpAmt
		--5 加彩/更改本金 CapitalRemark
		--6 枱面數  TableAmt
		--7 上下數 WinLoss
		--8 轉碼數  RollingAmt
		--9 新數入場  PitAuthType
		--10 離場  PitStatus
		--11 交接  FromFollowBy  ToFollowBy
		--12 重新入場  PitStatus
		--13 離枱數 LeaveRemark 
		--14 備註 Remark
		--15 SMS備註 SMSRemark
		--16 客人名稱 CustNickName
		--17 實名客人出生日期 CustBirthDate

		new list as of 17/02/2021
		1 更改座位 ChangeSeatType 
		2 確認更改座位 ChangeSeatType
		3 拒絕/取消更改座位 ChangeSeatType
		4 升紅 TableUpAmt
		5 加彩/更改本金 CapitalRemark
		6 枱面數  TableAmt
		7 上下數 WinLoss
		8 轉碼數  RollingAmt
		9 新數入場  
		10 離場  PitStatus
		11 交接  FromFollowBy  ToFollowBy
		12 重新入場  (PitStatus = A, OrgVal = 'T')
		13 離枱數 LeaveRemark 
		14 備註 Remark
		15 SMS備註 SMSRemark
		16 實名客人名稱 CustNickName/ CustName + CustType = 'CUST'
		17 實名客人出生日期 CustBirthDate
		18 編輯操作人/客人 (CustReferRID/ AuthName) and spname = SetProcessPitTranCustEdit
		19 刪除場面數記錄 (PitStatus = D)
		20 恢復埸面數記錄 (PitStatus = A, OrgVal = 'D')
		21 修改入埸更期 PitDate
		22 聯絡方式 Contact		 
		23 客人備註 CustomerRemark		
		24 賭場會籍 MemberClubCode
		25 實名客人特徵 CustRemark + CustType = 'CUST'
		26 證件類型 ID
		27 國藉 Nationality/ProvinceCode/CityCode/CountyCode
		28 入場編號 AdmissionID
		29 下更離場 IsNextShiftCheckOut
		30 入埸時間 StartDT
		31 離埸時間 EndDT
		32 街客名稱 CustNickName/ CustName + CustType = 'WALKIN'
		33 街客特徵 CustRemark + CustType = 'WALKIN'
		34 修改前上下數  (修改上更/之前的上下數)
		35 修改前枱面數	(修改上更/之前的枱面數)
		36 營運類型 OperateType 
		37 下更入場 IsNextShiftCheckIn
		38 場面備註 PitRemark 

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
		PitStaus				VARCHAR(1),  -- 狀態 -- added on 07/02/2020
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
		-- COMMENTED on 18/02/2021
		--PitDate					DATE, -- 入埸更期
		--Contact					NVARCHAR(2000), -- 聯絡方式
		--CustomerRemark			nvarchar(500), -- 客人備註
		--MemberClubCode			nvarchar(200), -- 賭場會籍
		--ID						NVARCHAR(100), -- 證件類型
		--Nationality				VARCHAR(3), -- 國藉
		--ProvinceCode			VARCHAR(14), -- 省
		--CityCode				VARCHAR(14), -- 市
		--CountyCode				VARCHAR(14), -- 縣
		--AdmissionID				BIGINT, -- 入場編號
		--IsNextShiftCheckOut		CHAR(1), -- 下更離場
		--WinLossOld				Numeric(18, 4), -- 前上下數 --null
		--TableAmtOld				Numeric(18, 4), -- 前枱面數 --null
		--PitRemark					NVARCHAR(500)	-- 場面備註 -- OP# 43276 added on 05/11/2021
	);
	
	--CREATE TABLE #sCountry (
	--	wCountryCode	CHAR(3),
	--	wCName			NVARCHAR(100)
	--)

	--CREATE TABLE #sCountryDtl (
	--	wCountryDtlCode	VARCHAR(14),
	--	wCName			NVARCHAR(120) -- wCName + wCSuffix
	--)

	--INSERT INTO #sCountry
	--(
	--    wCountryCode,
	--    wCName
	--)
	--SELECT
	--wCountryCode,
	--mc.wCName
	--FROM RollsMary.dbo.mCountry AS mc

	--INSERT INTO #sCountryDtl
	--(
	--    wCountryDtlCode,
	--    wCName
	--)
	--SELECT
	--wCountryDtlCode,
	--wCName + wCSuffix AS wCName
	--FROM ROllsMary.dbo.mCountryDtl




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
		-- commented on 19/02/2021
		--PitDate, -- 入埸更期
		--Contact, -- 聯絡方式
		--CustomerRemark, -- 客人備註
		--MemberClubCode, -- 賭場會籍
		--ID, -- 證件類型
		--Nationality, -- 國藉
		--ProvinceCode, -- 省
		--CityCode, -- 市
		--CountyCode, -- 縣
		--AdmissionID, -- 入場編號
		--IsNextShiftCheckOut, -- 下更離場
		--WinLossOld, -- 前上下數
		--TableAmtOld, -- 前枱面數
		-- PitRemark -- 場面備註 -- OP# 43276 added on 05/11/2021
	)
	SELECT -- DISTINCT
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
	ISNULL(pt.MemberCodeID,'') AS MemberCodeID, -- updated on 04/11/2020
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
	--,
	--ptl.PitDate,
	--ptl.Contact,
	--ptl.CustomerRemark, -- 客人備註
	--ptl.MemberClubCode, -- 賭場會籍
	--ptl.ID, -- 證件類型
	--ptl.Nationality, -- 國藉
	--ptl.ProvinceCode, -- 省
	--ptl.CityCode, -- 市
	--ptl.CountyCode, -- 縣
	--ptl.AdmissionID, -- 入場編號
	--ptl.IsNextShiftCheckOut, -- 下更離場
	--ptl.WinLossOld, -- 前上下數
	--ptl.TableAmtOld, -- 前枱面數
	-- PitRemark -- 場面備註 -- OP# 43276 added on 05/11/2021
	FROM dbo.PitTranLog ptl
	LEFT JOIN dbo.PitTran pt
		ON ptl.PitTranRID = pt.RowID
	LEFT JOIN dbo.PitTranCust ptc
		ON ptl.PitTranRID = ptc.PitTranRID AND ptc.CustType IN ('CUST', 'TELBCUST', 'WALKIN')
	LEFT JOIN RollsMary.dbo.eRollTran ert
		ON pt.RollTranNo = ert.wTranNo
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
			WHEN  17 THEN N'出生日期'
			-- 
			WHEN  18 THEN N'編輯操作人/客人'
			WHEN  19 THEN  N'刪除場面數記錄'
			WHEN  20 THEN  N'恢復埸面數記錄'
			WHEN  21 THEN  N'入埸更期'
			WHEN  22 THEN  N'聯絡方式'
			WHEN  23 THEN  N'客人備註'
			WHEN  24 THEN  N'賭場會籍'
			WHEN  25 THEN  N'客人特徵'
			WHEN  26 THEN  N'證件類型'
			WHEN  27 THEN  N'國藉'
			WHEN  28 THEN  N'入場編號'
			WHEN  29 THEN  N'下更離場'
			WHEN  30 THEN  N'入埸時間'
			WHEN  31 THEN  N'離埸時間'
			WHEN  32 THEN  N'街客名稱'
			WHEN  33 THEN  N'街客特徵'
			WHEN  34 THEN  N'前上下數'
			WHEN  35 THEN  N'前枱面數'
			WHEN  36 THEN  N'營運類型'
			WHEN  37 THEN  N'下更入場'
			WHEN  38 THEN N'場面備註' -- OP# 43276 added on 05/11/2021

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
            cots.OperationTypeValue IN (1,2,3,9,10,11,12,18,19,20)
			GROUP BY RowID
			UNION ALL
			SELECT
            RoWID,
			N'更改' + STRING_AGG(cots.Operation, N'、')
					AS OperationTypeDisplay
			FROM cteOperateTypeString cots
			WHERE
            cots.OperationTypeValue IN (4,6,7,8,13,14,15,16,17,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38)
			GROUP BY RowID
			UNION ALL
			SELECT 
			ptl1.RowID AS RowID,
			CASE WHEN  
			ptl1.CapitalRemark <> ptl2.CapitalRemark AND ptl1.CapitalAmt > ptl2.CapitalAmt 
			AND  ptl1.CapitalRemark IS NOT NULL AND ptl2.CapitalRemark IS NOT NULL
			AND  LEN(ptl1.CapitalRemark) > LEN(ptl2.CapitalRemark) 
			AND LEFT(ptl1.CapitalRemark,  LEN(ptl2.CapitalRemark)) = ptl2.CapitalRemark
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
		--,
		--cteIDs AS (
		--	SELECT 
		--	sptl.RowID,
		--	LEFT(value, CHARINDEX(':', value)-1)  AS IDType,
		--	RIGHT(value, LEN(value) - CHARINDEX(':', value) ) AS IDNo
		--	FROM #sPitTranLog AS sptl
		--	CROSS APPLY STRING_SPLIT(sptl.ID, N'、')
		--	WHERE sptl.ID <> N''
		--)
		---- SELECT * FROM cteIDs
		--,cteIDsWithNames AS (
		--	SELECT
		--	id.RowID,
  --          STRING_AGG( lui.Title + N':' + id.IDNo , N'、' ) AS ID 
		--	FROM cteIDs id
		--	INNER JOIN dbo.LookUpItem AS lui 
		--	ON id.IDType = lui.RecCode
		--	WHERE 
		--	lui.RecType = 'PIT_PASSPTTYPE' AND lui.RecStatus = 'A'
		--	GROUP BY id.RowID
		--)
		--,cteContact AS (
		--	SELECT 
		--	sptl.RowID,
		--	LEFT(value, CHARINDEX(':', value)-1)  AS ExtType,
		--	RIGHT(value, LEN(value) - CHARINDEX(':', value) ) AS ExtValue
		--	FROM #sPitTranLog AS sptl
		--	CROSS APPLY STRING_SPLIT(sptl.Contact, N'、')
		--	WHERE sptl.Contact <> N''
		--)
		--,cteContactWithNames AS (
		--	SELECT
		--	cc.RowID,
  --          STRING_AGG( CASE 
		--				WHEN cc.ExtType = 'EMAIL' THEN N'電郵'
		--				WHEN cc.ExtType = 'QQ' THEN N'QQ'
		--				WHEN cc.ExtType = 'WHATSAPP' THEN N'WhatsApp'
		--				WHEN cc.ExtType = 'TEL' THEN N'電話號碼'
		--				WHEN cc.ExtType = 'WECHAT' THEN N'微信'
		--				WHEN cc.ExtType = 'LINE' THEN N'Line'
		--				END + N':' + cc.ExtValue , N'、' ) AS Contact 
		--	FROM cteContact cc
		--	GROUP BY cc.RowID
		--)
	 --  	,cteMemberClubCode AS (
		--	SELECT 
		--	sptl.RowID,
		--	LEFT(sptl.MemberClubCode, CHARINDEX('-',sptl.MemberClubCode)-1) AS MemberClubCode,
		--	RIGHT(sptl.MemberClubCode, LEN(sptl.MemberClubCode) - CHARINDEX('-',sptl.MemberClubCode) ) AS MemberCodeID
		--	FROM #sPitTranLog AS sptl
		--	WHERE sptl.MemberClubCode <> N''
			
		--)
		--,cteMemberCludCodeParsed AS (
		--	SELECT
		--	cmcc.RowID,
		--	CASE	WHEN  cmcc.MemberClubCode = 'OTHERS' THEN 
		--			N'其他-' + cmcc.MemberCodeID
		--			ELSE 
		--				CASE 
		--				WHEN mlu.wTitle IS NOT NULL THEN
		--					mlu.wTitle + N'-' + cmcc.MemberCodeID 
		--				ELSE 
		--				N''
		--				END
		--	END AS MemberClubCode
		--	FROM cteMemberClubCode cmcc
		--	LEFT JOIN RollsMary.dbo.mLookUp AS mlu
		--	ON cmcc.MemberClubCode = mlu.wCode AND mlu.wType = 'MEMBERSHIP_CLUB'
		--)

		SELECT 
		PitTranRID,
		Step,
		AgentCodeDisplay,
		AgentCName,
		AuthName,
		IsNextShiftCheckIn,
		CASE WHEN ptl.PitTranRID <> 0 THEN PitStaus ELSE '' END AS PitStaus,
		RollTranStatus,
		OperationType,
		CASE	WHEN PitTranRID <> 0 THEN cots2.OperationTypeDisplay 
				ELSE cots2.OperationTypeDisplay + ISNULL( N': ' + CASE WHEN cfbc.FromFollowCName IS NOT NULL AND cfbc.ToFollowCName IS NOT NULL THEN cfbc.FromFollowCName + N' 交接至 ' +cfbc.ToFollowCName END, N'')
		END AS OperationTypeDisplay,
		CASE WHEN ptl.PitTranRID <> 0 THEN TableCName + ' (' + CASE WHEN SeatType = 'SIT' THEN CAST(SeatID AS VARCHAR(1)) ELSE N'企' END   + ')' ELSE '' END AS TableCName,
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
		CAST(RollingAmt/ 10000 AS NUMERIC(18, 4) )  AS RollingAmt,
		MemberCodeID,
		AgentTranType,
		CAST(WinLoss/ 10000 AS NUMERIC(18, 4) ) AS WinLoss,
		SMSRemark,
		Remark,
		RefNoBPlay,
		RefNoOperate,
		CAST(TableAmt/ 10000 AS NUMERIC(18, 4) )  AS TableAmt,
		CAST(TableUpAmt/ 10000 AS NUMERIC(18, 4) ) AS TableUpAmt,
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
		--,
		--ptl.PitDate,
		--ISNULL(ccwn.Contact, N'') AS Contact,
		--ptl.CustomerRemark,
		--CASE WHEN  ptl.PitTranRID <> 0 THEN 
		--	ISNULL( cmccp.MemberClubCode, N'不使用') 
		--ELSE N'' END AS MemberClubCode,
		--ISNULL(ciwn.ID, N'') AS ID,
		--CASE 
		--WHEN mc.wCName IS NOT NULL THEN
		--	mc.wCName + 
		--	CASE WHEN prov.wCName IS NOT NULL THEN 
		--		N' > ' + prov.wCName + 
		--		CASE WHEN city.wCName IS NOT NULL THEN
		--			N' > ' + city.wCName + CASE WHEN county.wCName IS NOT NULL THEN
		--				N' > ' + county.wCName
		--			ELSE
		--			N''
		--			END
		--		ELSE 
		--		N''
		--		END
		--	ELSE 
		--		N''
		--	END
		--ELSE 
		--N''
		--END AS Nationality,
		--ptl.AdmissionID, 
		--ptl.IsNextShiftCheckOut,
		--CAST(ptl.WinLossOld/ 10000 AS NUMERIC(18, 4) ) AS WinLossOld,
		--CAST(ptl.TableAmtOld/ 10000 AS NUMERIC(18, 4) ) AS TableAmtOld,
		--CASE WHEN ptl.PitTranRID <> 0 THEN ISNULL(mlu.wTitle, N'') ELSE N'' END AS OperateTypeDisplay,
		--ptl.PitRemark -- 場面備註 -- OP# 43276 added on 05/11/2021

		FROM #sPitTranLog ptl
		LEFT JOIN cteFollowByCName cfbc ON cfbc.RowID = ptl.RowID
		LEFT JOIN cteOperateTypeString2 cots2 ON cots2.RowID = ptl.RowID
		--LEFT JOIN cteIDsWithNames ciwn ON ciwn.RowID = ptl.RowID
		--LEFT JOIN #sCountry AS mc
		--	ON ptl.Nationality = mc.wCountryCode
		--LEFT JOIN #sCountryDtl AS prov
		--	ON ptl.ProvinceCode = prov.wCountryDtlCode
		--	AND mc.wCountryCode = 'CHN'
		--LEFT JOIN #sCountryDtl AS city
		--	ON ptl.CityCode = city.wCountryDtlCode
		--	AND mc.wCountryCode = 'CHN'
		--LEFT JOIN #sCountryDtl AS County
		--	ON ptl.CountyCode = County.wCountryDtlCode
		--	AND mc.wCountryCode = 'CHN'
		--LEFT JOIN cteContactWithNames ccwn 
		--	ON ccwn.RowID = ptl.RowID
		--LEFT JOIN RollsMary.dbo.mLookUp AS mlu
		--	ON ptl.OperateType = mlu.wCode AND mlu.wType = 'STAGE_OPER_TYPE'
		--LEFT JOIN cteMemberCludCodeParsed cmccp
		--	ON cmccp.RowID = ptl.RowID
		ORDER BY ptl.PitTranRID, ptl.Step



	   
	IF OBJECT_ID('tempdb..#sPitTranLog') IS NOT NULL
		DROP TABLE #sPitTranLog

	--IF OBJECT_ID('tempdb..#sCountry') IS NOT NULL
	--	DROP TABLE #sCountry
	--IF OBJECT_ID('tempdb..#sCountryDtl') IS NOT NULL
	--	DROP TABLE #sCountryDtl

END

GO
