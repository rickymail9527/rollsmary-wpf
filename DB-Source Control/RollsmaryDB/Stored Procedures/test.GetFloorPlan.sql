SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetFloorPlan] (
	/*
	版面：場面平面圖， Ipad場面平面圖

	EXEC [spq].[GetFloorPlan] 0, '','',1,1,1,'','','','','',20,1
	*/

	@pCompNo INT,
	@pType VARCHAR(50) = 'PLACE_TABLE', --默認是獲取枱
	@pSeatType VARCHAR(5) = '', -- SIT / STAND
	@pIsShowCustNoIn BIT = 0, --是否顯示未進場客人,ipad需要顯示
	@pIsShowCustInLobby BIT = 0, --是否顯示場面客人（大堂）,ipad需要顯示
	@pIsShowPlaceSeat BIT = 0, --是否顯示沒客人座位的文本內容,ipad是不需要顯示的
	@pTableCodeIn VARCHAR(14) = '', --枱號,ipad在登錄時有可能選取枱號
	@pRoomCName NVARCHAR(50) = '',--枱號,ipad在登錄時有可能選取房間號
	@pCageCodeIn VARCHAR(14),  --ipad未入場客人需要Filter
	@pLineGrp NVARCHAR(10), --ipad未入場客人需要Filter
	@pPlaceExcludeLineGrp NVARCHAR(10), --ipad未入場客人需要Filter
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	--為了提高效率,採用臨時表的方式
	DECLARE @sData TABLE(
		wCompNo INT NOT NULL,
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
		wStartTime DATETIME2 (7),
		wEndTime DATETIME2 (7),
		wRollTypeCode VARCHAR (5),
		RowID BIGINT NOT NULL,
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
		wCName NVARCHAR (30),
		wAccountType VARCHAR (10),
		wAgentType VARCHAR (15),
		wLevelType VARCHAR (50),
		wCreateDate DATETIME2 (7),
		wStoreLock CHAR (1),
		wStoreCashChip NUMERIC (18, 6),
		wCapitalAmt NUMERIC (18, 6),
		wMthInterestAmt NUMERIC (18, 6),
		wCapitalRemark NVARCHAR (200),
		wIsGambleTableUp CHAR (1),
		wGambleTableUpAmt NUMERIC (18, 4),
		wIsShareGame CHAR (1),
		wCustRemark NVARCHAR (200),
		wLikeRemark NVARCHAR (200),
		wWLRemark NVARCHAR (200),
		wFollowStaff NVARCHAR(200),
		wCardCode NVARCHAR (5),
		wBCName VARCHAR(4),
		wPotentialSMS CHAR (1),
		wCheckInCapitalAmt NUMERIC (18, 4),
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
		wMarketLevelType VARCHAR(20) NOT NULL
	)


	SELECT t.RowID,
		t.wCompNo,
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
	INTO #sTable
	FROM dbo.mTable t WITH (NOLOCK)
	LEFT JOIN
		(SELECT	wTableCodeIn, COUNT(*) AS wBookingCount
			FROM eTableTran 
			WHERE	wStatus = 'O'
			GROUP BY wTableCodeIn
		) AS tt ON tt.wTableCodeIn = t.wTableCodeIn
	LEFT JOIN
		(SELECT	
			wTableCodeIn, 
			COUNT(*) AS wCustomerCount,
			SUM(CASE WHEN wOccupiedTable = 'Y' THEN 1 ELSE 0 END) AS wOccupiedCount
		FROM eCustWinLossTran WITH (NOLOCK)
		WHERE wStatus = 'O'
		GROUP BY wTableCodeIn
		) AS cwt ON t.wTableCodeIn = cwt.wTableCodeIn
	WHERE (
			t.wCompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND t.wStatus = 'O'
		AND (ISNULL(@pTableCodeIn,'') = '' OR t.wTableCodeIn = @pTableCodeIn)
		AND (ISNULL(@pRoomCName,'') = '' OR t.wRoomCName = @pRoomCName)
		
	;With cteRollTranDtl
	AS (
		SELECT DISTINCT ertd.wTranNo, ertdr.wRollTypeCode
		FROM dbo.eRollTranDtl ertd
		LEFT JOIN dbo.eRollTranDtlRatio ertdr
			ON ertd.RowID = ertdr.wReferRID
				AND ertdr.wRollTypeCode = 'C'
		),
	cteTableTran
	AS (
		SELECT tt.wTableCodeIn,
			COUNT(*) AS wBookingCount
		FROM eTableTran tt
		WHERE tt.wStatus = 'O'
			AND (
				tt.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
		GROUP BY tt.wTableCodeIn
		),
	cteWinLossCheckIn
	AS (
		SELECT cwlt.RowID,SUM(ISNULL(cr.wAmt, 0)) AS wCheckInCapitalAmt --金額連加彩
		FROM dbo.eCustWinLossTran cwlt WITH (NOLOCK)
		LEFT JOIN eCustWinLossRemark cr WITH (NOLOCK)
			ON cr.wCustWinLossTranRID = cwlt.RowID
		WHERE cwlt.wStatus = 'O'
			AND (
				cwlt.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (ISNULL(cwlt.wSeatType, 'SIT') = @pSeatType OR
				@pSeatType = '')
			AND cr.wRemarkType = 'CAPITAL' 
			AND cr.wIsAddCapital = 'Y'
		GROUP BY cwlt.RowID
	),
	cteShareAmt --參考[spq].[GetCustWinLossTranByComp]
	AS (
		SELECT wAgentCodeIn,
					SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN 
									wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
				FROM eCreditTran WITH (NOLOCK)
				WHERE wStatus = 'O'
				GROUP BY wAgentCodeIn
		),
	cteWinLoss
	AS (
		SELECT cwlt.RowID,
			cwlt.wTableCodeIn,
			rt.wAgentCodeIn,
			cteRoll.wRollTypeCode,
			cwld.wSeatID,
			1 AS wCustCount,
			ISNULL(c.wCustCName,cwlt.wCustName) AS wCustName,
			substring(convert(varchar(10), c.wBirthDate, 112),5,4) AS wBCName,--客人生日 0212
			ISNULL(rt.wShowType, '') AS wShowType,
			ISNULL(cwlt.wPlayType, '') AS wPlayType,
			ISNULL(cwlt.wOperateType, '') AS wOperateType,
			ISNULL(cwlt.wCapitalAmt, 0) AS wCustCapital, -- will change to sum of details
			ISNULL(cwlt.wWinLoss, 0) AS wCustWinLoss, -- will change to sum of details
			ISNULL(cwlt.wRollingAmt, 0) AS wCustRolling, -- will change to sum of details
			cwlt.wCurrCode,
			cwlt.wCapitalRemark,
			cwlt.wStartTime,
			cwlt.wEndTime,
			cwlt.wIsGambleTableUp,--升紅
			cwlt.wGambleTableUpAmt,--升紅數值
			cwlt.wIsShareGame,  --股東自賭
			cwlt.wCustRemark,--客人特徵
			cwlt.wLikeRemark,  --客人喜好
			cwlt.wRemark AS wWLRemark,  --備註
		    rt.wCardCode,    --  賭場卡
			cwlt.wPotentialSMS, --是否為潛質客戶（'Y'是）
			cwlc.wCheckInCapitalAmt, --金額連加彩
			cwlt.wSMSRemark,
			cwlt.wShowSMSRemark,
			cwlt.wCompNo,
			ISNULL(cwlt.wSeatType, 'SIT') AS wSeatType, --ipad需要的座位類型
			ISNULL(ct.wCapitalAmt, 0) AS wShareAmt --ipad需要用來判斷是否為股東身份
		FROM dbo.eCustWinLossTran cwlt WITH (NOLOCK)
		LEFT JOIN dbo.eCustWinLossDtl cwld WITH (NOLOCK)
			ON cwlt.RowID = cwld.wCustWinLossTranRID
		LEFT JOIN dbo.eRollTran rt
			ON cwlt.wRollTranNo = rt.wTranNo
		LEFT JOIN cteRollTranDtl cteRoll
			ON cteRoll.wTranNo = rt.wTranNo		
		LEFT JOIN dbo.mCustomer c
			ON c.RowID = cwlt.wCustomerRid		
		LEFT JOIN cteWinLossCheckIn cwlc
		    ON cwlc.RowID = cwlt.RowID
		LEFT JOIN cteShareAmt ct
				ON rt.wAgentCodeIn = ct.wAgentCodeIn
		WHERE cwlt.wStatus = 'O'
			AND (
				cwlt.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (ISNULL(wSeatType, 'SIT') = @pSeatType OR
				@pSeatType = '')
			--GROUP BY cwlt.wTableCodeIn
		),
	cteReadingCapitalAmt
	AS (
		SELECT cwlr.wCustWinLossTranRID,SUM(ISNULL(cwlr.wRolling_NN,0)) AS wReadingCapitalAmt
		FROM dbo.eCustWinLossReading cwlr
		WHERE wStatus = 'A' AND wIsCapital = 'Y'
		GROUP BY cwlr.wCustWinLossTranRID
		),
	cteReading
	AS (
		SELECT cwlr.wCustWinLossTranRID, 
			cwlr.wTableCodeIn,
			cwlr.wTableAmt_NN, --枱面數 - 泥碼 
			cwlr.wTableAmt_Cash --枱面數 - 現金碼
		FROM dbo.eCustWinLossReading cwlr
		INNER JOIN (
				SELECT cwlr.wCustWinLossTranRID,
					cwlr.wTableCodeIn,
					MAX(cwlr.wSeqNo) AS wSeqNo
				FROM dbo.eCustWinLossReading cwlr
				GROUP BY cwlr.wCustWinLossTranRID,cwlr.wTableCodeIn
			) cteMR 
			ON cteMR.wCustWinLossTranRID = cwlr.wCustWinLossTranRID AND cteMR.wTableCodeIn = cwlr.wTableCodeIn AND cteMR.wSeqNo = cwlr.wSeqNo
		),
	cteAgent
	AS (
		SELECT a.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName,
			a.wAccountType,
			a.wAgentType,
			a.wLevelType,
			a.wCreateDate,
			a.wStoreLock,
			a.wLineGrp,
			a.wType,
			sum(ISNULL(ab.wStoreCashChip, 0)) AS wStoreCashChip,
			sum(ISNULL(ab.wCapitalAmt, 0)) AS wCapitalAmt,
			sum(ISNULL(ab.wMthInterestAmt, 0)) AS wMthInterestAmt,
			ISNULL(mae.wMarketLevelType, 'EMPTY') AS wMarketLevelType --ipad需要用來判斷市場星級
		FROM mAgent a WITH (NOLOCK)
		LEFT JOIN mAgentBal ab WITH (NOLOCK)
			ON a.wAgentCodeIn = ab.wAgentCodeIn
		LEFT JOIN mAgentExt mae WITH (NOLOCK)
			ON a.wAgentCodeIn = mae.wAgentCodeIn
		GROUP BY a.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName,
			a.wAccountType,
			a.wAgentType,
			a.wLevelType,
			a.wCreateDate,
			a.wStoreLock,
			a.wLineGrp,
			a.wType,
			mae.wMarketLevelType
		)

    
    INSERT INTO @sData
            ( wCompNo ,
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
              wStartTime ,
              wEndTime ,
              wRollTypeCode ,
              RowID ,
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
			  wFollowStaff,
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
			  wMarketLevelType
            )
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
			cteWL.wOperateType,
			cteWL.wCustCapital,
			cteWL.wCustWinLoss,
			cteWL.wCustRolling,
			cteWL.wCustName,
			cteWL.wCurrCode,
			cteWL.wPlayType,
			cteWL.wStartTime,
			cteWL.wEndTime,
			cteWL.wRollTypeCode,
			ISNULL(fp.RowID, 0) AS RowID,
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
			cteA.wAccountType,
			cteA.wAgentType,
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
			[dbo].[fnGetCustWinLossStaff](cteWL.RowID)  AS wFollowStaff,  -- 跟單員工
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
			ISNULL(cteA.wMarketLevelType, 'EMPTY') AS wMarketLevelType --ipad需要用來判斷市場星級
		FROM #sTable t
		LEFT JOIN dbo.mFloorPlan fp
			ON (
					fp.wType = @pType
					OR @pType = ''
					)
				AND t.wTableCodeIn = fp.wRefRID
		LEFT JOIN cteTableTran tt
			ON tt.wTableCodeIn = t.wTableCodeIn
		LEFT JOIN cteWinLoss cteWL
			ON (t.wTableCodeIn = cteWL.wTableCodeIn AND cteWL.wSeatID = fp.wObjectId)
		LEFT JOIN mCompany c WITH (NOLOCK)
			ON c.wCompNo = t.wCompNo
		LEFT JOIN mUsr p WITH (NOLOCK)
			ON p.RowId = t.wUpdBy
		LEFT JOIN cteAgent cteA
			ON cteWL.wAgentCodeIn = cteA.wAgentCodeIn
		LEFT JOIN cteReading cteR
		    ON cteWL.RowID = cteR.wCustWinLossTranRID AND t.wTableCodeIn = cteR.wTableCodeIn
		LEFT JOIN cteReadingCapitalAmt cteRCA
			ON cteWL.RowID = cteRCA.wCustWinLossTranRID
		--LEFT JOIN dbo.mFloorPlan sfp
		--	ON sfp.wType = 'PLACE_SEAT' AND fp.wType = 'PLACE_TABLE' AND sfp.wRefRID = fp.wRefRID AND sfp.wObjectId = cteWL.wSeatID
		WHERE (@pIsShowPlaceSeat = 1 OR (@pIsShowPlaceSeat = 0 AND ((ISNULL(cteWL.wSeatID,0) > 0) OR ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE')))

	;WITH cteShareAmt --參考[spq].[GetCustWinLossTranByComp]
		AS (
			SELECT wAgentCodeIn,
					SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN 
									wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
				FROM eCreditTran WITH (NOLOCK)
				WHERE wStatus = 'O'
				GROUP BY wAgentCodeIn
		),cteRollTran
		AS (
			SELECT rt.wCompNo, rt.RowID, rt.wAgentCodeIn, rt.wTranNo, rt.wCurrCode, ISNULL(ct.wCapitalAmt, 0) AS wShareAmt
			FROM dbo.eRollTran rt
			LEFT JOIN cteShareAmt ct
				ON rt.wAgentCodeIn = ct.wAgentCodeIn
			WHERE (
					rt.wCompNo = @pCompNo
					OR @pCompNo = 0
				  )
				  AND rt.wStatus = 'O'
				  AND rt.wCageCodeIn = @pCageCodeIn
				  AND (ISNULL(rt.wStatus_SMS, '') = '')
		),cteAgent
		AS (
			SELECT a.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName,
			a.wAccountType,
			a.wAgentType,
			a.wLevelType,
			a.wCreateDate,
			a.wStoreLock,
			a.wLineGrp,
			a.wType,
			sum(ISNULL(ab.wStoreCashChip, 0)) AS wStoreCashChip,
			sum(ISNULL(ab.wCapitalAmt, 0)) AS wCapitalAmt,
			sum(ISNULL(ab.wMthInterestAmt, 0)) AS wMthInterestAmt,
			ISNULL(mae.wMarketLevelType, 'EMPTY') AS wMarketLevelType --ipad需要用來判斷市場星級
			FROM mAgent a WITH (NOLOCK)
			LEFT JOIN mAgentBal ab WITH (NOLOCK)
				ON a.wAgentCodeIn = ab.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae WITH (NOLOCK)
				ON a.wAgentCodeIn = mae.wAgentCodeIn
			GROUP BY a.wAgentCodeIn,
				a.wAgentCode_Display,
				a.wCName,
				a.wAccountType,
				a.wAgentType,
				a.wLevelType,
				a.wCreateDate,
				a.wStoreLock,
				a.wLineGrp,
				a.wType,
				mae.wMarketLevelType
		)

	--顯示未入場客人
	INSERT INTO @sData
		(wCompNo,wTableCodeIn,wWinLossRowID,wCustName,wCurrCode,RowID,
		wLeft,wTop,wRotation,wWidth,wHeight,wBookingCount,wCustCount,
		wCompCName,wCompEName,wCompSeq,wAgentCodeIn,wAgentCode,wCName,
		wAccountType,wAgentType,wLevelType,wCreateDate,wStoreLock,
		wStoreCashChip,wCapitalAmt,wMthInterestAmt,wFollowStaff,wCardCode,
		wBCName,wPotentialSMS,wCheckInCapitalAmt ,wIsShowNoIn,IsCustInLobby,
		wSeatLeft,wSeatTop,wObjectId,wShareAmt,wMarketLevelType 
		)
	SELECT rt.wCompNo,'' AS wTableCodeIn,0 AS wWinLossRowID,cteA.wCName AS wCustName,
		rt.wCurrCode AS wCurrCode,rt.RowID,0 AS wLeft,0 AS wTop,0 AS wRotation,
		0 AS wWidth,0 AS wHeight,0 AS wBookingCount,1 AS wCustCount,NULL AS wCompCName,
		NULL AS wCompEName,NULL AS wCompSeq,rt.wAgentCodeIn,cteA.wAgentCode_Display AS wAgentCode,
		cteA.wCName,cteA.wAccountType,cteA.wAgentType,cteA.wLevelType,cteA.wCreateDate,
		cteA.wStoreLock,cteA.wStoreCashChip,cteA.wCapitalAmt,cteA.wMthInterestAmt,
		NULL AS wFollowStaff,NULL AS wCardCode,NULL AS wBCName,NULL AS wPotentialSMS,
		NULL AS wCheckInCapitalAmt,CONVERT(BIT,1) AS wIsShowNoIn,CONVERT(BIT,0) AS IsCustInLobby,
		0 AS wSeatLeft,0 AS wSeatTop, NULL AS wObjectId, 
		ISNULL(rt.wShareAmt,0) AS wShareAmt, --ipad需要用來判斷是否為股東身份 
		ISNULL(cteA.wMarketLevelType, 'EMPTY') AS wMarketLevelType --ipad需要用來判斷市場星級
	FROM cteRollTran rt (NOLOCK)
	LEFT JOIN eCustWinLossTran cwlt WITH (NOLOCK)
		ON rt.wTranNo = cwlt.wRollTranNo
	LEFT JOIN cteAgent cteA WITH (NOLOCK) 
		ON rt.wAgentCodeIn = cteA.wAgentCodeIn
	WHERE cwlt.RowID IS NULL
			--參考sp:GetRollTranInForPlaceByCage
			AND cteA.wType = 'AGENT'
			AND (
				cteA.wLineGrp = @pLineGrp
				OR @pLineGrp = ''
				)
			AND (CHARINDEX(cteA.wLineGrp, @pPlaceExcludeLineGrp) <= 0)
			AND ISNULL(cteA.wAgentCodeIn,'') <> ''
			AND ISNULL(@pIsShowCustNoIn,0) = 1

	;WITH cteAgent
	AS (
		SELECT a.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName,
			a.wAccountType,
			a.wAgentType,
			a.wLevelType,
			a.wCreateDate,
			a.wStoreLock,
			a.wLineGrp,
			a.wType,
			sum(ISNULL(ab.wStoreCashChip, 0)) AS wStoreCashChip,
			sum(ISNULL(ab.wCapitalAmt, 0)) AS wCapitalAmt,
			sum(ISNULL(ab.wMthInterestAmt, 0)) AS wMthInterestAmt,
			ISNULL(mae.wMarketLevelType, 'EMPTY') AS wMarketLevelType --ipad需要用來判斷市場星級
		FROM mAgent a WITH (NOLOCK)
		LEFT JOIN mAgentBal ab WITH (NOLOCK)
			ON a.wAgentCodeIn = ab.wAgentCodeIn
		LEFT JOIN mAgentExt mae WITH (NOLOCK)
			ON a.wAgentCodeIn = mae.wAgentCodeIn
		GROUP BY a.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName,
			a.wAccountType,
			a.wAgentType,
			a.wLevelType,
			a.wCreateDate,
			a.wStoreLock,
			a.wLineGrp,
			a.wType,
			mae.wMarketLevelType
		),
	cteWinLossCheckIn
	AS (
		SELECT cwlt.RowID,SUM(ISNULL(cr.wAmt, 0)) AS wCheckInCapitalAmt --金額連加彩
		FROM dbo.eCustWinLossTran cwlt WITH (NOLOCK)
		LEFT JOIN eCustWinLossRemark cr WITH (NOLOCK)
			ON cr.wCustWinLossTranRID = cwlt.RowID
		WHERE cwlt.wStatus = 'O'
			AND (
				cwlt.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (ISNULL(cwlt.wSeatType, 'SIT') = @pSeatType OR
				@pSeatType = '')
			AND cr.wRemarkType = 'CAPITAL' 
			AND cr.wIsAddCapital = 'Y'
		GROUP BY cwlt.RowID
	),
	cteShareAmt --參考[spq].[GetCustWinLossTranByComp]
	AS (
		SELECT wAgentCodeIn,
					SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN 
									wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
				FROM eCreditTran WITH (NOLOCK)
				WHERE wStatus = 'O'
				GROUP BY wAgentCodeIn
	),
	cteWinLoss
	AS (
		SELECT cwlt.RowID,
			cwlt.wTableCodeIn,
			rt.wAgentCodeIn,
			ISNULL(c.wCustCName,cwlt.wCustName) AS wCustName,
			substring(convert(varchar(10), c.wBirthDate, 112),5,4) AS wBCName,--客人生日 0212
			cwlt.wCurrCode,
		    rt.wCardCode,    --  賭場卡
			cwlt.wPotentialSMS, --是否為潛質客戶（'Y'是）
			cwlc.wCheckInCapitalAmt, --金額連加彩
			cwlt.wCompNo,
			ISNULL(cwlt.wSeatType, 'SIT') AS wSeatType, --ipad需要的座位類型
			ISNULL(ct.wCapitalAmt, 0) AS wShareAmt --ipad需要用來判斷是否為股東身份
		FROM dbo.eCustWinLossTran cwlt WITH (NOLOCK)
		LEFT JOIN dbo.eRollTran rt
			ON cwlt.wRollTranNo = rt.wTranNo
		LEFT JOIN dbo.mCustomer c
			ON c.RowID = cwlt.wCustomerRid		
		LEFT JOIN cteWinLossCheckIn cwlc
		    ON cwlc.RowID = cwlt.RowID
		LEFT JOIN cteShareAmt ct
				ON rt.wAgentCodeIn = ct.wAgentCodeIn
		WHERE cwlt.wStatus = 'O'
			AND (
				cwlt.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (ISNULL(wSeatType, 'SIT') = @pSeatType OR
				@pSeatType = '')
		)

	--顯示場面客人（大堂）
	INSERT INTO @sData
		(wCompNo,wTableCodeIn,wWinLossRowID,wCustName,wCurrCode,RowID,
		wLeft,wTop,wRotation,wWidth,wHeight,wBookingCount,wCustCount,
		wCompCName,wCompEName,wCompSeq,wAgentCodeIn,wAgentCode,wCName,
		wAccountType,wAgentType,wLevelType,wCreateDate,wStoreLock,
		wStoreCashChip,wCapitalAmt,wMthInterestAmt,wFollowStaff,wCardCode,
		wBCName,wPotentialSMS,wCheckInCapitalAmt ,wIsShowNoIn,IsCustInLobby,
		wSeatLeft,wSeatTop,wObjectId,wShareAmt,wMarketLevelType 
		)
	SELECT cteWL.wCompNo,cteWL.wTableCodeIn,cteWL.RowID AS wWinLossRowID,cteWL.wCustName,
		cteWL.wCurrCode,0 AS RowID,0 AS wLeft,0 AS wTop,0 AS wRotation,0 AS wWidth,
		0 AS wHeight,0 AS wBookingCount,0 AS wCustCount,c.wCName AS wCompCName,
		c.wEName AS wCompEName,c.wSortSeq AS wCompSeq,cteA.wAgentCodeIn,
		cteA.wAgentCode_Display AS wAgentCode,cteA.wCName,cteA.wAccountType,
		cteA.wAgentType,cteA.wLevelType,cteA.wCreateDate,cteA.wStoreLock,
		cteA.wStoreCashChip,cteA.wCapitalAmt,cteA.wMthInterestAmt,
		[dbo].[fnGetCustWinLossStaff](cteWL.RowID)  AS wFollowStaff,  -- 跟單員工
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
		ISNULL(cteA.wMarketLevelType, 'EMPTY') AS wMarketLevelType --ipad需要用來判斷市場星級
	FROM cteWinLoss cteWL
	LEFT JOIN mCompany c WITH (NOLOCK)
		ON c.wCompNo = cteWL.wCompNo
	LEFT JOIN cteAgent cteA
		ON cteWL.wAgentCodeIn = cteA.wAgentCodeIn
	WHERE cteWL.wTableCodeIn IS NULL  --wTableCodeIn IS NULL 表示在大堂
		    AND ISNULL(cteA.wAgentCodeIn,'') <> ''
		    AND ISNULL(@pIsShowCustInLobby,0) = 1

	;WITH cteCnt
	AS (
		SELECT count(cd.RowID) AS wCnt
		FROM @sData cd
		)
	SELECT *
	FROM @sData cd,
		cteCnt cc
	ORDER BY wIsShowNoIn,
		IsCustInLobby,
	    cd.wTableCodeIn,
		wType,
		wTop,
		wLeft DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY


	IF OBJECT_ID('tempdb..#sTable') IS NOT NULL 
		DROP TABLE #sTable
END
GO
