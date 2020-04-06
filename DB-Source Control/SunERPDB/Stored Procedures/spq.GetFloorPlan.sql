SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFloorPlan] (
	/*
	版面：場面平面圖， Ipad場面平面圖

	EXEC [spq].[GetFloorPlan] 10, '1000000002','','',1,1,1,0,'','','','',20,1
	*/

	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pType VARCHAR(50) = 'PLACE_TABLE', --默認是獲取枱
	@pSeatType VARCHAR(5) = '', -- SIT / STAND
	@pIsShowCustNoIn BIT = 0, --是否顯示未進場客人,ipad需要顯示
	@pIsShowCustInTable BIT = 0, 
	@pIsShowCustInLobby BIT = 0, --是否顯示場面客人（大堂）,ipad需要顯示
	@pIsShowPlaceSeat BIT = 0, --是否顯示沒客人座位的文本內容,ipad是不需要顯示的
	@pTableCodeIn VARCHAR(14) = '', --枱號,ipad在登錄時有可能選取枱號
	@pRoomCName NVARCHAR(50) = '',--枱號,ipad在登錄時有可能選取房間號
	--@pIPADOrgCageCodeIn VARCHAR(14),  --ipad未入場客人需要Filter
	@pLineGrp NVARCHAR(10), --ipad未入場客人需要Filter
	@pPlaceExcludeLineGrp NVARCHAR(10), --ipad未入場客人需要Filter
	@pFollowStaffRid BIGINT = NULL,
	@pPageSize INT = 20,
	@pPageNum INT = 1	
	)
AS
BEGIN
	SET NOCOUNT ON;

	--為了提高效率,採用臨時表的方式
	DECLARE @sData TABLE(
		wCompNo INT NOT NULL,
		wCageCodeIn VARCHAR(14),
		wCageCName	NVARCHAR(60),
		wCageEName	NVARCHAR(80),
		wTableCodeIn VARCHAR (14),
		wRemark NVARCHAR (200),
		wStatus CHAR (1),
		wRoomEName NVARCHAR (50),
		wRoomCName NVARCHAR (50),
		wTableEName NVARCHAR (40),
		wTableCName NVARCHAR (30),
		wWinLossRowID BIGINT,
		wSeatID INT,
		wShowType VARCHAR (3),
		wOperateType VARCHAR (5),
		wCustCapital NUMERIC(18,4),
		wCustWinLoss NUMERIC(18,4),
		wCustRolling NUMERIC(18,4),
		wCustName NVARCHAR (30),
		wCurrCode VARCHAR (3),
		wPlayType VARCHAR (10),
		wSetType	VARCHAR(5),	--客人List果到, 新加黃色的定義, 如果果位客人的轉碼卡最後果次係加彩, 就全行show黃色 20170622
		wStartTime DATETIME2 (7),
		wEndTime DATETIME2 (7),
		wRollTypeCode VARCHAR (5),
		RowID BIGINT NOT NULL,
		wRollTranRID BIGINT,	 --另外增加,用以顯示eRollTran 的RowID 20170622
		wType VARCHAR (50),
		wName VARCHAR (50),
		wLeft INT NOT NULL,
		wTop INT NOT NULL,
		wRotation INT NOT NULL,
		wWidth INT NOT NULL,
		wHeight INT NOT NULL,
		wUpdBy BIGINT,
		wUpdDt DATETIME2 (7),
		wBookingCount INT NOT NULL,
		wCustCount INT NOT NULL,
		wCompCName NVARCHAR (30),
		wCompEName NVARCHAR (40),
		wCompSeq INT,
		wUpdCName NVARCHAR (30),
		wUpdEName NVARCHAR (40),
		wAgentCodeIn VARCHAR (14),
		wAgentCode NVARCHAR (30),
		wCName NVARCHAR (50),
		wNickName NVARCHAR(80),
		wAccountType VARCHAR (10),
		wAgentType VARCHAR (15),
		wLevelType VARCHAR (50),
		wCreateDate DATETIME2 (7),
		wStoreLock CHAR (1),
		wStoreCashChip NUMERIC (22, 6),
		wCapitalAmt NUMERIC (22, 6),
		wMthInterestAmt NUMERIC (22, 6),
		wCapitalRemark NVARCHAR (1000),
		wIsGambleTableUp CHAR (1),
		wGambleTableUpAmt NUMERIC (22, 4),
		wIsShareGame CHAR (1),
		wCustRemark NVARCHAR (200),
		wLikeRemark NVARCHAR (200),
		wWLRemark NVARCHAR (200),
		wFollowStaffRID BIGINT ,
		wFollowStaff NVARCHAR(200),
		wTableFollowStaffRID BIGINT,
		wTableFollowStaff NVARCHAR(200),
		wCardCode NVARCHAR (5),
		wBCName VARCHAR(4),
		wPotentialSMS CHAR (1),
		wCheckInCapitalAmt NUMERIC (22, 4),
		wUsagedStatus VARCHAR(9),
		wUsagedStatusCName NVARCHAR(3),
		wUsagedStatusColorRed INT,
		wUsagedStatusColorGreen INT,
		wUsagedStatusColorBlue INT,
		wSMSRemark NVARCHAR(200),
		wShowSMSRemark CHAR(1),
		wSeatType VARCHAR(5),
		wTableAmt_NN NUMERIC (18, 4),
		wTableAmt_Cash NUMERIC (18, 4),
		wReadingCapitalAmt NUMERIC (18, 4),
		wIsShowNoIn BIT,
		IsCustInLobby BIT,
		wSeatLeft INT NOT NULL,
		wSeatTop INT NOT NULL,
		wObjectId BIGINT,
		wShareAmt NUMERIC(38,4),
		wMarketLevelType VARCHAR(20) NOT NULL,
		wAgentTranType VARCHAR(1),
						
		--20171010 客人詳細 新修改
		wIpadWinLoss NUMERIC(18,4),
		wIpadStatus CHAR(1),
		wIpadEndTime datetime2,
		wIpadRemark NVARCHAR(800),
		wMemberCardNo VARCHAR(50), --ipad, for create QRCode,20180326

		wSortSeq	INT,		-- 客人List預設Sorting

		wOnSiteContactBy BIGINT,
		wFollowBy BIGINT
	)

	--SELECT *,CAST(NULL AS INT ) AS wCnt FROM @sData;
	--RETURN;
		
	

	CREATE TABLE #sTable (
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn	VARCHAR(14),
		wRoomCName NVARCHAR(50),
		wRoomEName NVARCHAR(50),
		wTableCodeIn VARCHAR(14),
		wTableCName NVARCHAR(30),
		wTableEName NVARCHAR(40),
		wRemark NVARCHAR(200),
		wStatus CHAR(1),
		wUpdBy BIGINT,
		wBookingCount INT,
		wCustomerCount INT,
		wUsagedStatus VARCHAR(20),
		wUsagedStatusCName NVARCHAR(20),
		wUsagedStatusColorRed INT,
		wUsagedStatusColorGreen INT,
		wUsagedStatusColorBlue INT
	)
	CREATE CLUSTERED INDEX idx_sTable ON #sTable(RowID)


	CREATE TABLE #sAgentLst (
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(80),
		wAccountType VARCHAR(10),
		wAgentType VARCHAR(15),
		wLevelType VARCHAR(50),
		wAgentTranType VARCHAR(1),
		wCreateDate DATETIME2,
		wStoreLock CHAR(1),
		wLineGrp NVARCHAR(10),
		wViewGrp NVARCHAR(10),
		wType VARCHAR(50),
		wStoreCashChip NUMERIC(22, 4),
		wCapitalAmt NUMERIC(22, 4),
		wMthInterestAmt NUMERIC(22, 4),
		wMarketLevelType VARCHAR(20),
		wMemberCardNo VARCHAR(50)
	)
	CREATE CLUSTERED INDEX idx_sAgentLst ON #sAgentLst(wAgentCodeIn)


	CREATE TABLE #sWinLoss (
		RowID BIGINT,
        wTableCodeIn VARCHAR(14),
		wAgentCodeIn VARCHAR(14),
		wRollTranRID	BIGINT,
		wRollTranNo VARCHAR(14),
		wSeatID INT,
		wCustCount INT,
		wCustName NVARCHAR(50),
		wBCName VARCHAR(10),
		wShowType VARCHAR(3),
		wPlayType VARCHAR(10),
		wSetType	VARCHAR(5),
		wOperateType VARCHAR(5),
		wCustCapital NUMERIC(18, 4),
		wCustWinLoss NUMERIC(18, 4),
		wCustRolling NUMERIC(18, 4),
		wCurrCode VARCHAR(3),
		wCapitalRemark NVARCHAR(1000),
		wStartTime DATETIME2,
		wEndTime DATETIME2,
		wIsGambleTableUp CHAR(1),
		wGambleTableUpAmt NUMERIC(18, 4),
		wIsShareGame CHAR(1),
		wCustRemark NVARCHAR(200),
		wLikeRemark NVARCHAR(200),
		wWLRemark NVARCHAR(200),
		wCardCode NVARCHAR(5),
		wPotentialSMS CHAR(1),
		wCheckInCapitalAmt NUMERIC(22, 4),
		wSMSRemark NVARCHAR(200),
		wShowSMSRemark CHAR(1),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wSeatType VARCHAR(5),
		wShareAmt NUMERIC(22, 4),
		wAgentTranType VARCHAR(1),
		wAgentType	VARCHAR(15)
	)
	CREATE CLUSTERED INDEX idx_sWinLoss ON #sWinLoss(RowID)


	CREATE TABLE #sAgentRollLst(
		wAgentCodeIn VARCHAR(14),
		wRollTranRID	BIGINT,
		wTranNo VARCHAR(14),
		wCardCode NVARCHAR(5),
		wShowType VARCHAR(3),
		wSetType	VARCHAR(5),
		wRefNoOperate VARCHAR(200),
		wRefNoBPlay VARCHAR(200),
		wCurrCode NVARCHAR(5),
		wAgentTranType VARCHAR(1)
	)
	CREATE CLUSTERED INDEX idx_sAgentRollLst ON #sAgentRollLst(wAgentCodeIn)

	CREATE TABLE #sAgentShareAmt(
		wAgentCodeIn VARCHAR(14),
		wCapitalAmt NUMERIC(22, 4)
	)
	CREATE CLUSTERED INDEX idx_sAgentShareAmt ON #sAgentShareAmt(wAgentCodeIn)

	CREATE TABLE #sExcludeLineGrp (
		wPlaceExcludeLineGrp	NVARCHAR(10)
	)

	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');

	INSERT INTO #sExcludeLineGrp	
	EXEC RollsMary.spq.GetPlaceExcludeLineGrp @pCompNo = @pCompNo,      -- int
                                @pCageCodeIn = @pCageCodeIn, -- varchar(14)
                                @pLineGrp = @pLineGrp,   -- nvarchar(10)
                                @pYearMth = ''     -- varchar(6)

	SELECT TOP 1 @pPlaceExcludeLineGrp = selg.wPlaceExcludeLineGrp FROM #sExcludeLineGrp selg

	INSERT INTO #sAgentRollLst
	( 
		wAgentCodeIn ,
		wRollTranRID,
	    wTranNo ,
	    wCardCode ,
	    wShowType,
		wSetType,
		wRefNoOperate,
		wRefNoBPlay,
		wCurrCode ,
		wAgentTranType 
	)
	SELECT 
		ert.wAgentCodeIn,
		ert.RowID,
		ert.wTranNo,
		ert.wCardCode,
		ISNULL(ert.wShowType, '') AS wShowType,
		--(SELECT TOP 1 wSetType FROM dbo.eRollTranDtl WHERE wTranNo = ert.wTranNo ORDER BY wSeqNo DESC),
		--客人List果到, 要改做:做過1次以上既Rolling, 而最後果次Rolling係加彩先會有黃色highlight 20171101
		CASE WHEN (SELECT COUNT(*) FROM RollsMary.dbo.eRollTranDtl WHERE wTranNo = ert.wTranNo) > 1 THEN (SELECT TOP 1 wSetType FROM RollsMary.dbo.eRollTranDtl WHERE wTranNo = ert.wTranNo ORDER BY wSeqNo DESC) ELSE 'NORM' END,
		ert.wRefNoOperate,
		ert.wRefNoBPlay,
		ert.wCurrCode,
		(CASE WHEN ISNULL(ert.wRefNoOperate,'') <> '' THEN 'Y' WHEN ISNULL(ert.wRefNoBPlay,'') <> '' THEN 'B' WHEN ISNULL(ert.wCurrCode,'') = 'CNY' THEN 'R' END)
	FROM RollsMary.dbo.eRollTran ert
	WHERE 
		(ISNULL(ert.wStatus_SMS, '') = ''
		OR ISNULL(ert.wStatus_Place, '') = '')
		AND ert.wCompNo = @pCompNo
		AND (@pCageCodeIn = '' OR ert.wCageCodeIn = @pCageCodeIn)

	;WITH cteBookingCount AS (
		SELECT
			wTableCodeIn, 
			COUNT(*) AS wBookingCount
		FROM RollsMary.dbo.eTableTran 
		WHERE 
			wStatus = 'O'
			AND wCompNo = @pCompNo
		GROUP BY wTableCodeIn
	),
	cteOccupiedCount AS (
		SELECT	
			pts.TableRID AS wTableCodeIn, 
			COUNT(*) AS wCustomerCount,
			SUM(CASE WHEN pts.OccupiedTable = 'Y' THEN 1 ELSE 0 END) AS wOccupiedCount
		FROM dbo.PitTran pt WITH (NOLOCK)
		INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
		WHERE 
			pt.RecStatus = 'O'
			AND pt.CompNo = @pCompNo AND (@pCageCodeIn = '' OR pt.CageCodeIn = @pCageCodeIn)
		GROUP BY pts.TableRID
	),
    ctePitTranCapitalAmt AS (
	    SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
	    FROM  dbo.PitTranCapital  ptc 
	    WHERE ptc.RecType='Capital'
		AND ptc.RecStatus ='A'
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
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling, ptc.CapitalAmt
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
		LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <> 'D'
	)		
		
	INSERT INTO #sTable 
	(	
		RowID,
		wCompNo,
		wCageCodeIn,
		wRoomCName,
		wRoomEName,
		wTableCodeIn,
		wTableCName,
		wTableEName,
		wRemark,
		wStatus,
		wUpdBy,
		wBookingCount,
		wCustomerCount,
		wUsagedStatus,
		wUsagedStatusCName,
		wUsagedStatusColorRed,
		wUsagedStatusColorGreen,
		wUsagedStatusColorBlue
	)
	SELECT 
		t.RowID,
		t.wCompNo,
		t.wCageCodeIn,
		t.wRoomCName,
		t.wRoomEName,
		t.wTableCodeIn,
		t.wTableCName,
		t.wTableEName,
		t.wRemark,
		t.wStatus,
		t.wUpdBy,
		ISNULL(tt.wBookingCount, 0) AS wBookingCount, 
		ISNULL(cwt.wCustomerCount, 0) AS wCustomerCount,
		CASE 
			WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 THEN 'OCC_TABLE'
			WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN 'OCCUPIED'
			WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN 'BOOKED'
			ELSE 'EMPTY' END wUsagedStatus,
		CASE 
			WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 THEN N'包枱'
			WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN N'使用中'
			WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN N'已預訂'
			ELSE N'閒置' END wUsagedStatusCName,
		/*
			OCC_TABLE	R 239	G 249	B 66
			OCCUPIED	R 125	G 177	B 89
			BOOKED		R 249	G 90	B 66
			EMPTY		R 195	G 195	B 192
		*/
		CASE
			WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 -- 包枱(紅)
				THEN 239
			WHEN ISNULL(cwt.wCustomerCount, 0)<>0 -- 使用中(紅)
				THEN 125
				WHEN ISNULL(tt.wBookingCount, 0)<>0  -- 已預訂(紅)
				THEN 249
				ELSE								  -- 閒置(紅)
				195
				END wUsagedStatusColorRed,
		CASE 
			WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 -- 包枱(綠)
				THEN 249
			WHEN ISNULL(cwt.wCustomerCount, 0)<>0 -- 使用中(綠)
				THEN 177
				WHEN ISNULL(tt.wBookingCount, 0)<>0  -- 已預訂(綠)
				THEN 90
			ELSE 								  -- 閒置(綠)
				195
			END wUsagedStatusColorGreen,
		CASE 
			WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 -- 包枱(藍)
				THEN 66
			WHEN ISNULL(cwt.wCustomerCount, 0)<>0 -- 使用中(藍)
				THEN 89
				WHEN ISNULL(tt.wBookingCount, 0)<>0  -- 已預訂(藍)
				THEN 66
			ELSE 								  -- 閒置(藍)
				192 
			END wUsagedStatusColorBlue
	FROM RollsMary.dbo.mTable t WITH (NOLOCK)
	LEFT JOIN cteBookingCount tt 
		ON tt.wTableCodeIn = t.wTableCodeIn
	LEFT JOIN cteOccupiedCount cwt 
		ON t.wTableCodeIn = cwt.wTableCodeIn
	WHERE (
			t.wCompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND (@pCageCodeIn = '' OR t.wCageCodeIn = @pCageCodeIn)
		AND t.wStatus = 'O'
		AND (ISNULL(@pTableCodeIn,'') = '' OR t.wTableCodeIn = @pTableCodeIn)
		AND (ISNULL(@pRoomCName,'') = '' OR t.wRoomCName = @pRoomCName)

	--參考[spq].[GetCustWinLossTranByComp]
	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus 
		FROM RollsMary.dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus  
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	INSERT INTO #sAgentShareAmt	( wAgentCodeIn, wCapitalAmt )
	SELECT 
		ect.wAgentCodeIn,
		SUM(CASE WHEN ect.wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN ect.wCurrCode <> 'HKD' THEN 
						wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt	
	FROM cteAllCreditTran ect WITH (NOLOCK)
	INNER JOIN #sAgentRollLst sarl
		ON sarl.wAgentCodeIn = ect.wAgentCodeIn
	WHERE 
		wStatus = 'O'
	GROUP BY 
		ect.wAgentCodeIn


	INSERT INTO #sAgentLst
	( 
		wAgentCodeIn ,
	    wAgentCode_Display ,
	    wCName ,
		wNickName,
	    wAccountType ,
	    wAgentType ,
	    wLevelType ,
		--wAgentTranType,
	    wCreateDate ,
	    wStoreLock ,
	    wLineGrp ,
		wViewGrp,
	    wType ,
	    wStoreCashChip ,
	    wCapitalAmt ,
	    wMthInterestAmt ,
	    wMarketLevelType,
      wMemberCardNo
	)	
	SELECT 
		a.wAgentCodeIn,
		a.wAgentCode_Display,
		a.wCName,
		a.wNickName,
		a.wAccountType,
		a.wAgentType,
		a.wLevelType,
		--sarl.wAgentTranType,
		a.wCreateDate,
		a.wStoreLock,
		a.wLineGrp,
		a.wViewGrp,
		a.wType,
		sum(ISNULL(ab.wStoreCashChip, 0)) AS wStoreCashChip,
		sum(ISNULL(ab.wCapitalAmt, 0)) AS wCapitalAmt,
		sum(ISNULL(ab.wMthInterestAmt, 0)) AS wMthInterestAmt,
		CASE WHEN ISNULL(mi.wValue,'N') = 'Y' then 'STAR' else 'EMPTY' end AS wMarketLevelType, --ipad需要用來判斷市場星級
    a.wMemberCardNo
	FROM #sAgentRollLst sarl
	INNER join RollsMary.dbo.mAgent a WITH (NOLOCK)
		ON a.wAgentCodeIn = sarl.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgentBal ab WITH (NOLOCK)
		ON a.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgentExt mae WITH (NOLOCK)
		ON a.wAgentCodeIn = mae.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgentIdentity mi 
		ON a.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
	GROUP BY 
		a.wAgentCodeIn,
		a.wAgentCode_Display,
		a.wCName,
		a.wNickName,
		a.wAccountType,
		a.wAgentType,
		a.wLevelType,
		--sarl.wAgentTranType,
		a.wCreateDate,
		a.wStoreLock,
		a.wLineGrp,
		a.wViewGrp,
		a.wType,
		CASE WHEN ISNULL(mi.wValue,'N') = 'Y' then 'STAR' else 'EMPTY' end,
    a.wMemberCardNo

	SELECT 
		pt.RowID,
		SUM(ISNULL(ptc.Amt, 0)) AS wCheckInCapitalAmt --金額連加彩
	INTO #sWinLossCheckIn
	FROM  dbo.PitTran pt WITH (NOLOCK)
	INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
	LEFT JOIN dbo.PitTranCapital ptc WITH (NOLOCK)
		ON ptc.PitTranRID = pt.RowID		
	WHERE pt.RecStatus = 'O'
		AND (
			pt.CompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND (@pCageCodeIn = '' OR pt.CageCodeIn = @pCageCodeIn)
		AND (ISNULL(pts.SeatType, 'SIT') = @pSeatType OR
			@pSeatType = '')
		AND ptc.RecType = 'CAPITAL' 
		AND ptc.IsAddCapital = 'Y'
	GROUP BY pt.RowID

	-- 拎場面時間
	DECLARE
		@sPlaceShiftDate	DATE;


	SELECT TOP 1 @sPlaceShiftDate = pts.PitDate FROM dbo.PitTableShift pts
	WHERE 
		pts.CompNo = @pCompNo
		AND pts.CageCodeIn = @pCageCodeIn	
	ORDER BY pts.PitDate DESC;
	/*SELECT TOP 1 @sPlaceShiftDate = eps.wDate FROM RollsMary.dbo.ePlaceShift eps
	WHERE 
		eps.wCompNo = @pCompNo
		AND eps.wCageCodeIn = @pCageCodeIn
		AND eps.wComplete = 0
	ORDER BY eps.wDate desc
	*/

	-- 在場客人, 有跟單人的客人


	 WITH ctePitTranCapitalAmt AS (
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
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling, ptc.CapitalAmt
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
		LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <>'D'
	),cteData as(
		SELECT 
		pt.RowID,
		lpts.TableRID AS wTableCodeIn,
		rt.wAgentCodeIn,
		rt.wRollTranRID,
		pt.RollTranNo AS wRollTranNo,
		pts.SeatID AS wSeatID,
		1 AS wCustCount,
		(CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN c.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END) AS CustName,
		substring(convert(varchar(10), c.BirthDate, 112),5,4) AS wBCName,--客人生日 0212
		ISNULL(rt.wShowType, '') AS wShowType,
		ISNULL(pt.PlayType, '') AS wPlayType,
		rt.wSetType,
		ISNULL(pt.OperateType, '') AS wOperateType,
		ptsy.CapitalAmt AS wCustCapital, -- will change to sum of details
		ISNULL(ptsy.WinLoss, 0) AS wCustWinLoss, -- will change to sum of details
		ISNULL(ptsy.Rolling, 0) AS wCustRolling, -- will change to sum of details
		pt.CurrCode AS wCurrCode,
		''  AS wCapitalRemark,
		pt.CheckInDT AS wStartTime,
		pt.CheckOutDT AS wEndTime,
		lpts.IsTableUp AS wIsGambleTableUp,--升紅
		lpts.TableUpAmt AS wGambleTableUpAmt,--升紅數值
		'' AS wIsShareGame,  --股東自賭
		c.CustRemark AS wCustRemark,--客人特徵
		'' AS wLikeRemark,  --客人喜好
		pt.Remark AS wWLRemark,  --備註
		rt.wCardCode,    --  賭場卡
		ptsms.PotentialSMS AS wPotentialSMS, --是否為潛質客戶（'Y'是）
		cwlc.wCheckInCapitalAmt, --金額連加彩
		pt.SMSRemark AS wSMSRemark,
		'' AS wShowSMSRemark,
		pt.CompNo AS wCompNo,
		pt.CageCodeIn AS wCageCodeIn,
		ISNULL(lpts.SeatType , 'SIT') AS wSeatType, --ipad需要的座位類型
		ISNULL(ct.wCapitalAmt, 0) AS wShareAmt ,--ipad需要用來判斷是否為股東身份
		rt.wAgentTranType,
		pt.AgentType AS  wAgentType
		FROM dbo.PitTran pt WITH (NOLOCK)
		INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
		INNER JOIN dbo.PitTranSeat lpts ON lpts.PitTranRID=pt.RowID AND lpts.RecStatus='A'
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
		--INNER JOIN dbo.Customer c ON c .RowID = ptc.ReferRID
		INNER JOIN dbo.PitTranSMS ptsms ON ptsms.PitTranRID=pt.RowID AND ptsms.RecStatus='A'
		LEFT JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID
	--	LEFT JOIN RollsMary.dbo.eCustWinLossDtl cwld WITH (NOLOCK)
		--	ON pt.RowID = cwld.wCustWinLossTranRID--
		LEFT JOIN #sAgentRollLst rt
			ON pt.RollTranNo = rt.wTranNo
		LEFT JOIN dbo.Customer c ON c .RowID = ptc.ReferRID AND ptc.CustType = 'CUST'
	    LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
	    LEFT JOIN RollsMary.dbo.mCustomer mcust ON  ptc.ReferRID = mcust.RowID AND ptc.CustType  ='TELBCUST'	
		LEFT JOIN #sWinLossCheckIn cwlc
			ON cwlc.RowID = pt.RowID
		LEFT JOIN #sAgentShareAmt ct
			ON rt.wAgentCodeIn = ct.wAgentCodeIn
		WHERE 
			pt.RecStatus = 'O'
			AND (
				pt.CompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (@pCageCodeIn = '' OR pt.CageCodeIn = @pCageCodeIn)
			AND (ISNULL(lpts.SeatType, 'SIT') = @pSeatType OR
				@pSeatType = '')
			AND pt.PitDate = @sPlaceShiftDate
	)
	,cteCapitalRemark AS (
			SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT RowID AS RowID FROM cteData FOR XML PATH('XML'))AS XML) )		
	)
	INSERT INTO #sWinLoss
	( 
		RowID ,
	    wTableCodeIn ,
	    wAgentCodeIn ,
		wRollTranRID,
	    wRollTranNo ,
	    wSeatID ,
	    wCustCount ,
	    wCustName ,
	    wBCName ,
	    wShowType ,
	    wPlayType ,
		wSetType,
	    wOperateType ,
	    wCustCapital ,
	    wCustWinLoss ,
	    wCustRolling ,
	    wCurrCode ,
	    wCapitalRemark ,
	    wStartTime ,
	    wEndTime ,
	    wIsGambleTableUp ,
	    wGambleTableUpAmt ,
	    wIsShareGame ,
	    wCustRemark ,
	    wLikeRemark ,
	    wWLRemark ,
	    wCardCode ,
	    wPotentialSMS ,
	    wCheckInCapitalAmt ,
	    wSMSRemark ,
	    wShowSMSRemark ,
	    wCompNo ,
		wCageCodeIn,
	    wSeatType ,
	    wShareAmt,
		wAgentTranType,
		wAgentType
	)	
	SELECT 	RowID	,
			wTableCodeIn	,
			wAgentCodeIn	,
			wRollTranRID	,
			wRollTranNo	,
			wSeatID	,
			wCustCount	,
			wCustName	,
			wBCName	,
			wShowType	,
			wPlayType	,
			wSetType	,
			wOperateType	,
			wCustCapital	,
			wCustWinLoss	,
			wCustRolling	,
			wCurrCode	,
			CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE '' END as wCapitalRemark,
			wStartTime	,
			wEndTime	,
			wIsGambleTableUp	,
			wGambleTableUpAmt	,
			wIsShareGame	,
			wCustRemark	,
			wLikeRemark	,
			wWLRemark	,
			wCardCode	,
			wPotentialSMS	,
			wCheckInCapitalAmt	,
			wSMSRemark	,
			wShowSMSRemark	,
			wCompNo	,
			wCageCodeIn	,
			wSeatType	,
			wShareAmt	,
			wAgentTranType	,
			wAgentType	
	 FROM cteData cd
	 LEFT JOIN cteCapitalRemark cteRemark ON cteRemark.PitTranRID=cd.RowID
    



	IF (ISNULL(@pIsShowCustInTable,0) = 1 ) BEGIN
		;WITH cteAllRollTranDtlRatio AS (
			SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
			UNION ALL
			SELECT wRollTypeCode, wReferRID, wRollRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr
		),
		cteRollTranDtl
		AS (
			SELECT 
				DISTINCT 
				ertd.wTranNo, 
				ertdr.wRollTypeCode
			FROM RollsMary.dbo.eRollTranDtl ertd
			LEFT JOIN cteAllRollTranDtlRatio ertdr
				ON ertd.RowID = ertdr.wReferRID
        AND ertdr.wRollTypeCode = 'C'
			WHERE
				ertd.wCompNo = @pCompNo
				AND ertdr.wRollRatio > 0
				AND (@pCageCodeIn = '' OR ertd.wCageCodeIn = @pCageCodeIn)
		),
		cteTableTran
		AS (
			SELECT 
				tt.wTableCodeIn,
				COUNT(*) AS wBookingCount
			FROM RollsMary.dbo.eTableTran tt
			WHERE tt.wStatus = 'O'
				AND (
					tt.wCompNo = @pCompNo
					OR @pCompNo = 0
					)
			GROUP BY tt.wTableCodeIn
		),	
		cteWinLoss
		AS (
			SELECT 
				cwlt.RowID,
				rt.RowID AS wRollTranRID,
                cwlt.wTableCodeIn,
                cwlt.wAgentCodeIn,
				cwlt.wAgentType,
				cteRoll.wRollTypeCode,
                cwlt.wRollTranNo,
				cwlt.wSetType,
                cwlt.wSeatID,
                cwlt.wCustCount,
                cwlt.wCustName,
                cwlt.wBCName,
                cwlt.wShowType,
                cwlt.wPlayType,
                cwlt.wOperateType,
                cwlt.wCustCapital,
                cwlt.wCustWinLoss,
                cwlt.wCustRolling,
                cwlt.wCurrCode,
                cwlt.wCapitalRemark,
                cwlt.wStartTime,
                cwlt.wEndTime,
                cwlt.wIsGambleTableUp,
                cwlt.wGambleTableUpAmt,
                cwlt.wIsShareGame,
                cwlt.wCustRemark,
                cwlt.wLikeRemark,
                cwlt.wWLRemark,
                cwlt.wCardCode,
                cwlt.wPotentialSMS,
                cwlt.wCheckInCapitalAmt,
                cwlt.wSMSRemark,
                cwlt.wShowSMSRemark,
                cwlt.wCompNo,
                cwlt.wSeatType,
                cwlt.wShareAmt	,
				(CASE WHEN ISNULL(rt.wRefNoOperate,'') <> '' THEN 'Y' WHEN ISNULL(rt.wRefNoBPlay,'') <> '' THEN 'B' WHEN ISNULL(rt.wCurrCode,'') = 'CNY' THEN 'R' END ) AS wAgentTranType					
			FROM #sWinLoss cwlt WITH (NOLOCK)		
			LEFT JOIN RollsMary.dbo.eRollTran AS rt ON cwlt.wRollTranNo = rt.wTranNo		
			LEFT JOIN cteRollTranDtl cteRoll
				ON cteRoll.wTranNo = cwlt.wRollTranNo
			),
		cteReadingCapitalAmt
		AS (
			SELECT 
				cwlr.wCustWinLossTranRID,
				SUM(ISNULL(cwlr.wRolling_NN,0)) AS wReadingCapitalAmt
			FROM RollsMary.dbo.eCustWinLossReading cwlr
			WHERE 
				wStatus = 'A' 
				AND wIsCapital = 'Y'
			GROUP BY cwlr.wCustWinLossTranRID
			),
		cteReading
		AS (
			SELECT 
				cwlr.wCustWinLossTranRID, 
				cwlr.wTableCodeIn,
				cwlr.wTableAmt_NN, --枱面數 - 泥碼 
				cwlr.wTableAmt_Cash --枱面數 - 現金碼
			FROM RollsMary.dbo.eCustWinLossReading cwlr
			INNER JOIN (
					SELECT cwlr.wCustWinLossTranRID,
						cwlr.wTableCodeIn,
						MAX(cwlr.wSeqNo) AS wSeqNo
					FROM RollsMary.dbo.eCustWinLossReading cwlr
					GROUP BY cwlr.wCustWinLossTranRID,cwlr.wTableCodeIn
				) cteMR 
				ON cteMR.wCustWinLossTranRID = cwlr.wCustWinLossTranRID 
				AND cteMR.wTableCodeIn = cwlr.wTableCodeIn 
				AND cteMR.wSeqNo = cwlr.wSeqNo
			),
		cteWinTblStaff AS (
			SELECT DISTINCT wTableRID,wFollowBy,wStatus
			FROM RollsMary.dbo.eCustWinLossTableStaff  
			WHERE wStatus = 'O'
		)
		INSERT INTO @sData
				( wCompNo ,
				  wCageCodeIn,
				  wCageCName,
				  wCageEName,
				  wTableCodeIn ,
				  wRemark ,
				  wStatus ,
				  wRoomEName ,
				  wRoomCName ,
				  wTableEName ,
				  wTableCName ,
				  wWinLossRowID ,
				  wSeatID ,
				  wShowType ,
				  wOperateType ,
				  wCustCapital ,
				  wCustWinLoss ,
				  wCustRolling ,
				  wCustName ,
				  wCurrCode ,
				  wPlayType ,
				  wSetType,
				  wStartTime ,
				  wEndTime ,
				  wRollTypeCode ,
				  RowID ,
				  wRollTranRID,
				  wType ,
				  wName ,
				  wLeft ,
				  wTop ,
				  wRotation ,
				  wWidth ,
				  wHeight ,
				  wUpdBy ,
				  wUpdDt ,
				  wBookingCount ,
				  wCustCount ,
				  wCompCName ,
				  wCompEName ,
				  wCompSeq ,
				  wUpdCName ,
				  wUpdEName ,
				  wAgentCodeIn ,
				  wAgentCode ,
				  wCName ,
				  wNickName,
				  wAccountType ,
				  wAgentType ,
				  wLevelType ,
				  wCreateDate ,
				  wStoreLock ,
				  wStoreCashChip ,
				  wCapitalAmt ,
				  wMthInterestAmt ,
				  wCapitalRemark ,
				  wIsGambleTableUp ,
				  wGambleTableUpAmt ,
				  wIsShareGame ,
				  wCustRemark ,
				  wLikeRemark ,
				  wWLRemark ,
				  wFollowStaffRID,
				  wFollowStaff,
				  wTableFollowStaffRID,
				  wTableFollowStaff,
				  wCardCode ,
				  wBCName ,
				  wPotentialSMS ,
				  wCheckInCapitalAmt ,
				  wUsagedStatus ,
				  wUsagedStatusCName ,
				  wUsagedStatusColorRed ,
				  wUsagedStatusColorGreen ,
				  wUsagedStatusColorBlue ,
				  wSMSRemark ,
				  wShowSMSRemark ,
				  wSeatType ,
				  wTableAmt_NN ,
				  wTableAmt_Cash ,
				  wReadingCapitalAmt ,
				  wIsShowNoIn ,
				  IsCustInLobby ,
				  wSeatLeft ,
				  wSeatTop ,
				  wObjectId,
				  wShareAmt,
				  wMarketLevelType,
				  wAgentTranType,
				  wIpadWinLoss,
				  wIpadStatus,
				  wIpadRemark,
				  wIpadEndTime,
				  wMemberCardNo,
				  wSortSeq,
				  wOnSiteContactBy,
				  wFollowBy
				)
		SELECT 
			t.wCompNo,
			t.wCageCodeIn,
			cg.wCName AS wCageCName,
			cg.wEName AS wCageEName,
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
			cteWL.wOperateType,
			cteWL.wCustCapital,
			cteWL.wCustWinLoss,
			cteWL.wCustRolling,
			cteWL.wCustName,
			cteWL.wCurrCode,
			cteWL.wPlayType,
			cteWL.wSetType,		--客人List果到, 新加黃色的定義, 如果果位客人的轉碼卡最後果次係加彩, 就全行show黃色 20170622
			cteWL.wStartTime,
			cteWL.wEndTime,
			cteWL.wRollTypeCode,
			ISNULL(fp.RowID, 0) AS RowID,
			cteWL.wRollTranRID,	 --另外增加,用以顯示eRollTran 的RowID 20170622
			CASE WHEN ISNULL(fp.wType, '') = '' THEN 'PLACE_TABLE' ELSE fp.wType END AS wType,
			CASE WHEN ISNULL(fp.wName, '') = '' THEN 'PLACE_TABLE' ELSE fp.wName END AS wName,
			CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE' THEN ISNULL(fp.wLeft,0) ELSE 0 END AS wLeft,
			CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE' THEN ISNULL(fp.wTop,0) ELSE 0 END AS wTop,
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
			cteA.wAgentCode_Display AS wAgentCode,
			cteA.wCName,
			cteA.wNickName,
			cteA.wAccountType,
			cteWL.wAgentType,
			cteA.wLevelType,
			cteA.wCreateDate,
			cteA.wStoreLock,
			cteA.wStoreCashChip,
			cteA.wCapitalAmt,
			cteA.wMthInterestAmt,
			cteWL.wCapitalRemark,
			cteWL.wIsGambleTableUp,--升紅
			cteWL.wGambleTableUpAmt,--升紅數值
			cteWL.wIsShareGame,  --股東自賭
			cteWL.wCustRemark,--客人特徵
			cteWL.wLikeRemark,  --客人喜好
			cteWL.wWLRemark,  --備註
			(SELECT RowId FROM RollsMary.[dbo].[fnGetCustWinLossFollowStaff] (cteWL.RowID)) AS wFollowStaffRID, -- 跟單員工
			(SELECT wFollowBy FROM RollsMary.[dbo].[fnGetCustWinLossFollowStaff] (cteWL.RowID)) AS wFollowStaff,			
			--[dbo].[fnGetCustWinLossStaffRID](cteWL.RowID)  AS wFollowStaffRID, -- 跟單員工
			--[dbo].[fnGetCustWinLossStaff](cteWL.RowID)  AS wFollowStaff,  -- 跟單員工
			cwts.wFollowBy AS wTableFollowStaffRID,
			fm.wCName AS wTableFollowStaff,--台號跟單員工
			cteWL.wCardCode,    --  賭場卡
			cteWL.wBCName, --客人生日 0212
			cteWL.wPotentialSMS, --是否為潛質客戶（'Y'是）
			cteWL.wCheckInCapitalAmt, ----金額連加彩
			t.wUsagedStatus,	-- 枱 status
			t.wUsagedStatusCName,	-- 枱 status中文
			t.wUsagedStatusColorRed,	-- 枱顏色 (紅)
			t.wUsagedStatusColorGreen,	-- 枱顏色 (綠)
			t.wUsagedStatusColorBlue,	-- 枱顏色 (藍)
			cteWL.wSMSRemark,
			cteWL.wShowSMSRemark,
			cteWL.wSeatType, --ipad需要的座位類型
			cteR.wTableAmt_NN,  --枱面數 - 泥碼 
			cteR.wTableAmt_Cash, --枱面數 - 現金碼
			cteRCA.wReadingCapitalAmt, --數紙本金
			CONVERT(BIT,0) AS wIsShowNoIn, --是否為未進場客人
			CONVERT(BIT,0) AS IsCustInLobby, --是否為場面客人（大堂）
			CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_SEAT' THEN ISNULL(fp.wLeft,0) ELSE 0 END AS wSeatLeft, --枱面上相對於座位的左距
			CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_SEAT' THEN ISNULL(fp.wTop,0) ELSE 0 END AS wSeatTop, --枱面上相對於座位的上距
			fp.wObjectId,
			ISNULL(cteWL.wShareAmt,0) AS wShareAmt, --ipad需要用來判斷是否為股東身份 
			ISNULL(cteA.wMarketLevelType, 'EMPTY') AS wMarketLevelType, --ipad需要用來判斷市場星級
			cteWL.wAgentTranType,
			cwdf.wWinLoss AS wIpadWinLoss,
			ISNULL(cwdf.wStatus,'O') AS wIpadStatus,
			cwdf.wRemark AS wIpadRemark,
			cwdf.wEndTime AS wIpadEndTime,
			cteA.wMemberCardNo,
			CASE WHEN cwts.wFollowBy = ISNULL(@pFollowStaffRid, 0) THEN 0 ELSE 1 END AS wSortSeq,
			emn.wOnSiteContactBy,
			( CASE WHEN ISNULL(emn.wFollowBy, 0) <> 0
                                       THEN emn.wFollowBy
                                       ELSE NULL
                                  END ) AS wFollowBy
		FROM #sTable t
		LEFT JOIN RollsMary.dbo.mFloorPlan fp
			ON t.wTableCodeIn = fp.wRefRID
		LEFT JOIN cteTableTran tt
			ON tt.wTableCodeIn = t.wTableCodeIn
		LEFT JOIN cteWinLoss cteWL
			ON (t.wTableCodeIn = cteWL.wTableCodeIn AND cteWL.wSeatID = fp.wObjectId)
		LEFT JOIN RollsMary.dbo.mCompany c WITH (NOLOCK)
			ON c.wCompNo = t.wCompNo
		LEFT JOIN RollsMary.dbo.mCage cg WITH (NOLOCK)
			ON cg.wCageCodeIn = t.wCageCodeIn			
		LEFT JOIN RollsMary.dbo.mUsr p WITH (NOLOCK)
			ON p.RowId = t.wUpdBy
		LEFT JOIN #sAgentLst cteA
			ON cteWL.wAgentCodeIn = cteA.wAgentCodeIn
		LEFT JOIN cteReading cteR
			ON cteWL.RowID = cteR.wCustWinLossTranRID AND t.wTableCodeIn = cteR.wTableCodeIn
		LEFT JOIN cteReadingCapitalAmt cteRCA
			ON cteWL.RowID = cteRCA.wCustWinLossTranRID
		LEFT JOIN cteWinTblStaff AS cwts 
			ON cwts.wTableRID = t.RowID AND cwts.wStatus = 'O'
		LEFT JOIN RollsMary.dbo.mUsr AS fm 
			ON fm.RowID = cwts.wFollowBy
		LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS cwdf 
			ON cwdf.wCustWinLossTranRID = cteWL.RowID
		LEFT OUTER JOIN RollsMary.dbo.eMDContactNotes emn ON cteWL.wRollTranNo = emn.wRollTranNo
		WHERE
			(@pType = '' OR fp.wType = @pType) 
			AND (
				@pIsShowPlaceSeat = 1 
				OR (@pIsShowPlaceSeat = 0 
				AND ((ISNULL(cteWL.wSeatID,0) > 0) OR ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE')))
	END 


	IF (ISNULL(@pIsShowCustNoIn,0) = 1) BEGIN    
		;WITH cteRollTran AS (
			SELECT 
				rt.wCompNo, 
				rt.RowID, 
				rt.wAgentCodeIn, 
				rt.wTranNo, 
				rt.wCurrCode, 
				ISNULL(ct.wCapitalAmt, 0) AS wShareAmt,
				rt.wCardCode,
				rt.wStatus_SMS,
				--(SELECT TOP 1 wSetType FROM dbo.eRollTranDtl WHERE wTranNo = rt.wTranNo ORDER BY wSeqNo DESC) AS 'wSetType',
				--客人List果到, 要改做:做過1次以上既Rolling, 而最後果次Rolling係加彩先會有黃色highlight 20171101
				CASE WHEN (SELECT COUNT(*) FROM RollsMary.dbo.eRollTranDtl WHERE wTranNo = rt.wTranNo) > 1 THEN (SELECT TOP 1 wSetType FROM RollsMary.dbo.eRollTranDtl WHERE wTranNo = rt.wTranNo ORDER BY wSeqNo DESC) ELSE 'NORM' END AS 'wSetType',			
				(CASE WHEN ISNULL(rt.wRefNoOperate,'') <> '' THEN 'Y' WHEN ISNULL(rt.wRefNoBPlay,'') <> '' THEN 'B' WHEN ISNULL(rt.wCurrCode,'') = 'CNY' THEN 'R' END ) AS wAgentTranType
			FROM RollsMary.dbo.eRollTran rt
			LEFT JOIN #sAgentShareAmt ct
				ON rt.wAgentCodeIn = ct.wAgentCodeIn
			WHERE (
					rt.wCompNo = @pCompNo
					OR @pCompNo = 0
					)
					AND rt.wStatus = 'O'
					--AND rt.wCageCodeIn = @pIPADOrgCageCodeIn
					AND (@pCageCodeIn = '' OR rt.wCageCodeIn = @pCageCodeIn)
					AND (ISNULL(rt.wStatus_SMS, '') = '')
		),
		cteRollTranDtl AS (
			SELECT 
				ertd.wTranNo,
				SUM(ertd.wRolling) / 10000 AS wRolling
			FROM RollsMary.dbo.eRollTranDtl ertd
			INNER JOIN cteRollTran rt
				ON rt.wTranNo = ertd.wTranNo
			WHERE 
				ertd.wSetType = 'KEY'
			GROUP BY
				ertd.wTranNo
		),	ctePitTranCapitalAmt AS (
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
			WHERE pt.RecStatus <>'D'
		)
		--顯示未入場客人
	
		INSERT INTO @sData
			(wCompNo,wTableCodeIn,wWinLossRowID,wCustName,wCurrCode,RowID,wRollTranRID,
			wLeft,wTop,wRotation,wWidth,wHeight,wBookingCount,wCustCount,
			wCompCName,wCompEName,wCompSeq,wAgentCodeIn,wAgentCode,wCName,wNickName,
			wAccountType,wAgentType,wLevelType,wCreateDate,wStoreLock,
			wStoreCashChip,wCapitalAmt,wMthInterestAmt,wFollowStaffRID,wFollowStaff,wCardCode,
			wBCName,wPotentialSMS,wCheckInCapitalAmt ,wIsShowNoIn,IsCustInLobby,
			wSeatLeft,wSeatTop,wObjectId,wShareAmt,wMarketLevelType,wCustCapital,
			wPlayType,wCustRemark,wLikeRemark,wWLRemark,wAgentTranType,wSetType,wMemberCardNo, wSortSeq, wOnSiteContactBy, wFollowBy
			)
		SELECT rt.wCompNo,'' AS wTableCodeIn,0 AS wWinLossRowID,cteA.wCName AS wCustName,
			rt.wCurrCode AS wCurrCode,rt.RowID,rt.RowID,0 AS wLeft,0 AS wTop,0 AS wRotation,
			0 AS wWidth,0 AS wHeight,0 AS wBookingCount,1 AS wCustCount,NULL AS wCompCName,
			NULL AS wCompEName,NULL AS wCompSeq,rt.wAgentCodeIn,cteA.wAgentCode_Display AS wAgentCode,
			cteA.wCName,cteA.wNickName,cteA.wAccountType,pt.AgentCodeIn AS wAgentType,cteA.wLevelType,cteA.wCreateDate,
			cteA.wStoreLock,cteA.wStoreCashChip, cteA.wCapitalAmt,cteA.wMthInterestAmt,
			(SELECT RowId FROM RollsMary.[dbo].[fnGetCustWinLossFollowStaff] (pt.RowID)) AS wFollowStaffRID, -- 跟單員工
			(SELECT wFollowBy FROM RollsMary.[dbo].[fnGetCustWinLossFollowStaff] (pt.RowID)) AS wFollowStaff,			
			--[dbo].[fnGetCustWinLossStaffRID](cwlt.RowID) AS wFollowStaffRID,
			--[dbo].[fnGetCustWinLossStaff](cwlt.RowID) AS wFollowStaff,
			rt.wCardCode  AS wCardCode,NULL AS wBCName,NULL AS wPotentialSMS,
			ISNULL(rtd.wRolling, 0) AS wCheckInCapitalAmt,CONVERT(BIT,1) AS wIsShowNoIn,CONVERT(BIT,0) AS IsCustInLobby,
			0 AS wSeatLeft,0 AS wSeatTop, NULL AS wObjectId, 
			ISNULL(rt.wShareAmt,0) AS wShareAmt, --ipad需要用來判斷是否為股東身份 
			ISNULL(cteA.wMarketLevelType, 'EMPTY') AS wMarketLevelType, --ipad需要用來判斷市場星級
			ptsy.CapitalAmt AS wCustCapital,
			pt.PlayType AS wPlayType,		
			c.CustRemark AS wCustRemark,'' AS wLikeRemark,pt.Remark AS wRemark,rt.wAgentTranType,
			rt.wSetType,		--客人List果到, 新加黃色的定義, 如果果位客人的轉碼卡最後果次係加彩, 就全行show黃色 20170622
			cteA.wMemberCardNo, 99 AS wSortSeq,
			emn.wOnSiteContactBy,
			( CASE WHEN ISNULL(emn.wFollowBy, 0) <> 0
					THEN emn.wFollowBy
					ELSE NULL
				END ) AS wFollowBy
		FROM cteRollTran rt (NOLOCK)
		LEFT JOIN cteRollTranDtl rtd 
			ON rtd.wTranNo = rt.wTranNo
		LEFT JOIN dbo.PitTran pt WITH (NOLOCK)
			ON rt.wTranNo = pt.RollTranNo
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
		LEFT JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID
		LEFT JOIN dbo.Customer c ON c.RowID=ptc.ReferRID AND ptc.CustType = 'CUST'
		LEFT JOIN #sAgentLst cteA WITH (NOLOCK) 
			ON rt.wAgentCodeIn = cteA.wAgentCodeIn
		LEFT OUTER JOIN RollsMary.dbo.eMDContactNotes emn ON pt.RollTranNo = emn.wRollTranNo
		WHERE  
			pt.RowID IS NULL
			AND (ISNULL(rt.wStatus_SMS, '') = '')
			--參考sp:GetRollTranInForPlaceByCage
			AND cteA.wType = 'AGENT'
			AND (
				cteA.wLineGrp = @pLineGrp
				OR cteA.wViewGrp = @pLineGrp  --R#30577 LineGrp處理 加上wViewGrp
				OR @pLineGrp = ''
				)
			AND (CHARINDEX(cteA.wLineGrp, @pPlaceExcludeLineGrp) <= 0)
			AND ISNULL(cteA.wAgentCodeIn,'') <> ''
			AND pt.RecStatus <>'D'
	END	


	IF (ISNULL(@pIsShowCustInLobby,0) = 1) BEGIN
		--顯示場面客人（大堂）
		INSERT INTO @sData
			(wCompNo,wCageCodeIn,wCageCName,wCageEName,wTableCodeIn,wWinLossRowID,wCustName,wCurrCode,RowID,wRollTranRID,
			wLeft,wTop,wRotation,wWidth,wHeight,wBookingCount,wCustCount,
			wCompCName,wCompEName,wCompSeq,wAgentCodeIn,wAgentCode,wCName,wNickName,
			wAccountType,wAgentType,wLevelType,wCreateDate,wStoreLock,
			wStoreCashChip,wCapitalAmt,wMthInterestAmt,wFollowStaffRID,wFollowStaff,wCardCode,
			wBCName,wPotentialSMS,wCheckInCapitalAmt ,wIsShowNoIn,IsCustInLobby,
			wSeatLeft,wSeatTop,wObjectId,wShareAmt,wMarketLevelType ,wCustCapital,
			wPlayType,wCustRemark,wLikeRemark,wWLRemark,wAgentTranType,wSetType,wIpadWinLoss,wIpadStatus,wIpadEndTime,wIpadRemark,wMemberCardNo,wSortSeq,wOnSiteContactBy,wFollowBy
			)
		SELECT cteWL.wCompNo,cteWL.wCageCodeIn,cg.wCName,cg.wEName,cteWL.wTableCodeIn,cteWL.RowID AS wWinLossRowID,cteWL.wCustName,
			cteWL.wCurrCode,0 AS RowID,
			cteWL.wRollTranRID,	--另外增加,用以顯示eRollTran 的RowID 20170622
			0 AS wLeft,0 AS wTop,0 AS wRotation,0 AS wWidth,
			0 AS wHeight,0 AS wBookingCount,0 AS wCustCount,c.wCName AS wCompCName,
			c.wEName AS wCompEName,c.wSortSeq AS wCompSeq,cteA.wAgentCodeIn,
			cteA.wAgentCode_Display AS wAgentCode,cteA.wCName,cteA.wNickName,cteA.wAccountType,
			cteWL.wAgentType,cteA.wLevelType,cteA.wCreateDate,cteA.wStoreLock,
			cteA.wStoreCashChip,cteA.wCapitalAmt,cteA.wMthInterestAmt,
			(SELECT RowId FROM RollsMary.[dbo].[fnGetCustWinLossFollowStaff] (cteWL.RowID)) AS wFollowStaffRID, -- 跟單員工
			(SELECT wFollowBy FROM RollsMary.[dbo].[fnGetCustWinLossFollowStaff] (cteWL.RowID)) AS wFollowStaff,			
			--[dbo].[fnGetCustWinLossStaffRID](cteWL.RowID) AS wFollowStaffRID,  -- 跟單員工
			--[dbo].[fnGetCustWinLossStaff](cteWL.RowID) AS wFollowStaff,  -- 跟單員工
			cteWL.wCardCode,    --  賭場卡
			cteWL.wBCName, --客人生日 0212
			cteWL.wPotentialSMS, --是否為潛質客戶（'Y'是）
			cteWL.wCheckInCapitalAmt, ----金額連加彩
			CONVERT(BIT,0) AS wIsShowNoIn, --是否為未進場客人
			CONVERT(BIT,1) AS IsCustInLobby, --是否為場面客人（大堂）
			0 AS wSeatLeft,
			0 AS wSeatTop,
			NULL AS wObjectId,
			ISNULL(cteWL.wShareAmt,0) AS wShareAmt, --ipad需要用來判斷是否為股東身份 
			ISNULL(cteA.wMarketLevelType, 'EMPTY') AS wMarketLevelType, --ipad需要用來判斷市場星級
			cteWL.wCustCapital,cteWL.wPlayType,cteWL.wCustRemark,cteWL.wLikeRemark,cteWL.wWLRemark,cteWL.wAgentTranType,
			cteWL.wSetType, --客人List果到, 新加黃色的定義, 如果果位客人的轉碼卡最後果次係加彩, 就全行show黃色 20170622
			cwdf.wWinLoss AS wIpadWinLoss,ISNULL(cwdf.wStatus,'O') AS wIpadStatus,cwdf.wEndTime AS wIpadEndTime,cwdf.wRemark AS wIpadRemark,
			cteA.wMemberCardNo,
			98 AS wSortSeq,
			emn.wOnSiteContactBy,
			( CASE WHEN ISNULL(emn.wFollowBy, 0) <> 0
                THEN emn.wFollowBy
                ELSE NULL
				END ) AS wFollowBy
		FROM #sWinLoss cteWL
		LEFT JOIN RollsMary.dbo.mCompany c WITH (NOLOCK)
			ON c.wCompNo = cteWL.wCompNo
		LEFT JOIN RollsMary.dbo.mCage cg WITH (NOLOCK)
			ON cg.wCageCodeIn = cteWL.wCageCodeIn 
		LEFT JOIN #sAgentLst cteA
			ON cteWL.wAgentCodeIn = cteA.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS cwdf 
			ON cwdf.wCustWinLossTranRID = cteWL.RowID
		LEFT OUTER JOIN RollsMary.dbo.eMDContactNotes emn ON cteWL.wRollTranNo = emn.wRollTranNo
		WHERE 
			cteWL.wTableCodeIn IS NULL  --wTableCodeIn IS NULL 表示在大堂
			AND ISNULL(cteA.wAgentCodeIn,'') <> ''
	END   

	;WITH cteCnt
	AS (
		SELECT COUNT(cd.RowID) AS wCnt
		FROM @sData cd
		)
	SELECT *
	FROM @sData cd,
		cteCnt cc
	ORDER BY 
		cd.wSortSeq,
		wIsShowNoIn,
		IsCustInLobby,
	    cd.wTableCodeIn,
		wType,
		wTop,
		wLeft DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#sTable') IS NOT NULL 
		DROP TABLE #sTable

	IF OBJECT_ID('tempdb..#sAgentShareAmt') IS NOT NULL 
		DROP TABLE #sAgentShareAmt

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
		DROP TABLE #sAgentLst

	IF OBJECT_ID('tempdb..#sWinLossCheckIn') IS NOT NULL 
		DROP TABLE #sWinLossCheckIn

	IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL 
		DROP TABLE #sWinLoss

	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL 
		DROP TABLE #sExcludeLineGrp

	IF OBJECT_ID('tempdb..#sAgentRollLst') IS NOT NULL 
		DROP TABLE #sAgentRollLst
	
	
END









GO
