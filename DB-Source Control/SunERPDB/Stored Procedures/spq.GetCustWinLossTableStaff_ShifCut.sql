SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE   PROCEDURE [spq].[GetCustWinLossTableStaff_ShifCut] (
/*  版面：	ipad場面平面圖->交接
	Remark: 	參考 [spq].[GetFloorPlan]  ISNULL(@pIsShowCustInTable,0) = 1 獲取台號客人
			Exec   [spq].[GetCustWinLossTableStaff_ShifCut]  10000000019685,10,'1000000002'
*/
		@pFollowBy BIGINT ,
		@pCompNo INT ,
		@pCageCodeIn VARCHAR(14) 

)
AS
BEGIN
			SET NOCOUNT ON;
			
			--For dbml
			--DECLARE @rtn TABLE (
			--	wCageCodeIn VARCHAR (14),
			--	wCageCName NVARCHAR (30),
			--	wCageEName NVARCHAR (40),
			--	wTableCodeIn VARCHAR (14),
			--	wTableCName NVARCHAR (30),
			--	wWinLossRowID BIGINT,
			--	wSeatID INT,
			--	wOperateType VARCHAR (5),
			--	wCustCapital NUMERIC (18,4),
			--	wCustWinLoss NUMERIC (18,4), 
			--	wCustRolling NUMERIC (18,4),
			--	wCustName NVARCHAR (50),
			--	wCurrCode VARCHAR (3),
			--	wPlayType VARCHAR (10),
			--	wStartTime DATETIME2 (7),
			--	wEndTime DATETIME2 (7),
			--	wCompCName NVARCHAR (30),
			--	wCompEName NVARCHAR (40),
			--	wCompSeq INT,
			--	wUpdCName NVARCHAR (30),
			--	wUpdEName NVARCHAR (40),
			--	wAgentCodeIn VARCHAR(14),
			--	wAgentCode NVARCHAR(30),
			--	wCName NVARCHAR(50),
			--	wNickName NVARCHAR(80),
			--	wAccountType VARCHAR(10),
			--	wCreateDate DATETIME2,
			--	wStoreCashChip NUMERIC(22, 4),
			--	wCapitalAmt NUMERIC(22, 4),
			--	wMthInterestAmt NUMERIC(22, 4),
			--	wCapitalRemark NVARCHAR (40),
			--	wIsGambleTableUp CHAR (1),
			--	wGambleTableUpAmt NUMERIC (18,4),
			--	wIsShareGame CHAR (1),
			--	wCustRemark NVARCHAR (200),
			--	wLikeRemark NVARCHAR (200),
			--	wFollowStaffRID BIGINT,
			--	wFollowStaff NVARCHAR (200),				
			--	wTableFollowStaffRID BIGINT,
			--	wTableFollowStaff NVARCHAR(30),
			--	wPotentialSMS CHAR (1),
			--	wCheckInCapitalAmt NUMERIC (18,4),
			--	wSMSRemark NVARCHAR (200),
			--	wWLRemark NVARCHAR (200),
			--	wShowSMSRemark CHAR (1),
			--	wSeatType VARCHAR (5),
			--	wIsShowNoIn BIT,
			--	IsCustInLobby BIT,
			--	wShareAmt NUMERIC (18,4),
			--	wMarketLevelType VARCHAR(20) NOT NULL,
			--	wTableAmt_IPad	NUMERIC(18,4),
      --  wIpadStatus CHAR(1) NOT NULL,
      --  wMemberCardNo VARCHAR(50)
			--)
			--SELECT * FROM @rtn;
			--RETURN;

			CREATE TABLE #sAgentRollLst(
				wAgentCodeIn VARCHAR(14),
				wTranNo VARCHAR(14),
				wCardCode NVARCHAR(5),
				wShowType VARCHAR(3)
			)
			CREATE CLUSTERED INDEX idx_sAgentRollLst ON #sAgentRollLst(wAgentCodeIn)
	
			CREATE TABLE #sAgentLst (
				wAgentCodeIn VARCHAR(14),
				wAgentCode_Display NVARCHAR(30),
				wCName NVARCHAR(50),
				wNickName NVARCHAR(80),
				wAccountType VARCHAR(10),
				wAgentType VARCHAR(15),
				wLevelType VARCHAR(50),
				wCreateDate DATETIME2,
				wStoreLock CHAR(1),
				wLineGrp NVARCHAR(10),
				wType VARCHAR(50),
				wStoreCashChip NUMERIC(22, 4),
				wCapitalAmt NUMERIC(22, 4),
				wMthInterestAmt NUMERIC(22, 4),
				wMarketLevelType VARCHAR(20),
        wMemberCardNo VARCHAR(50)
			)
			CREATE CLUSTERED INDEX idx_sAgentLst ON #sAgentLst(wAgentCodeIn)
			/*for demo
			--為了提高效率,採用臨時表的方式
			DECLARE @sData TABLE(
				wCompNo INT NOT NULL,
				wCageCodeIn VARCHAR(14),
				wCageCName	NVARCHAR(60),
				wCageEName	NVARCHAR(80),
				wTableCodeIn VARCHAR (14),
				-- wRemark NVARCHAR (200),
				-- wStatus CHAR (1),
				-- wRoomEName NVARCHAR (50),
				-- wRoomCName NVARCHAR (50),
				-- wTableEName NVARCHAR (40),
				wTableCName NVARCHAR (30),
				wWinLossRowID BIGINT,
				wSeatID INT,
				-- wShowType VARCHAR (3),
				wOperateType VARCHAR (5),
				wCustCapital NUMERIC(18,4),
				wCustWinLoss NUMERIC(18,4),
				wCustRolling NUMERIC(18,4),
				wCustName NVARCHAR (30),
				wCurrCode VARCHAR (3),
				wPlayType VARCHAR (10),
				wStartTime DATETIME2 (7),
				wEndTime DATETIME2 (7),
				-- wRollTypeCode VARCHAR (5),
				-- RowID BIGINT NOT NULL,
				-- wType VARCHAR (50),
				-- wName VARCHAR (50),
				-- wLeft INT NOT NULL,
				-- wTop INT NOT NULL,
				-- wRotation INT NOT NULL,
				-- wWidth INT NOT NULL,
				-- wHeight INT NOT NULL,
				-- wUpdBy BIGINT,
				-- wUpdDt DATETIME2 (7),
				-- wBookingCount INT NOT NULL,
				-- wCustCount INT NOT NULL,
				wCompCName NVARCHAR (30),
				wCompEName NVARCHAR (40),
				wCompSeq INT,
				wUpdCName NVARCHAR (30),
				wUpdEName NVARCHAR (40),
				wAgentCodeIn VARCHAR (14),
				wAgentCode NVARCHAR (30),
				wCName NVARCHAR (50),
				 wAccountType VARCHAR (10),
				-- wAgentType VARCHAR (15),
				-- wLevelType VARCHAR (50),
				wCreateDate DATETIME2 (7),
				-- wStoreLock CHAR (1),
				wStoreCashChip NUMERIC (18, 6),
				wCapitalAmt NUMERIC (18, 6),
				wMthInterestAmt NUMERIC (18, 6),
				wCapitalRemark NVARCHAR (2000),
				wIsGambleTableUp CHAR (1),
				wGambleTableUpAmt NUMERIC (18, 4),
				wIsShareGame CHAR (1),
				wCustRemark NVARCHAR (200),
				wLikeRemark NVARCHAR (200),
				-- wWLRemark NVARCHAR (200),
				wFollowStaffRID BIGINT,
				wFollowStaff NVARCHAR(200),
				wTableFollowStaffRID BIGINT,
				wTableFollowStaff NVARCHAR(200),
				-- wCardCode NVARCHAR (5),
				-- wBCName VARCHAR(4),
				wPotentialSMS CHAR (1),
				wCheckInCapitalAmt NUMERIC (18, 4),
				-- wUsagedStatus VARCHAR(9),
				-- wUsagedStatusCName NVARCHAR(3),
				-- wUsagedStatusColorRed INT,
				-- wUsagedStatusColorGreen INT,
				-- wUsagedStatusColorBlue INT,
				-- wSMSRemark NVARCHAR(200),
				wShowSMSRemark CHAR(1),
				wSeatType VARCHAR(5),
				-- wTableAmt_NN NUMERIC (18, 4),
				-- wTableAmt_Cash NUMERIC (18, 4),
				-- wReadingCapitalAmt NUMERIC (18, 4),
				wIsShowNoIn BIT,
				IsCustInLobby BIT,
				-- wSeatLeft INT NOT NULL,
				-- wSeatTop INT NOT NULL,
				-- wObjectId BIGINT,
				wShareAmt NUMERIC(38,4),
				wMarketLevelType VARCHAR(20) NOT NULL
			)

			
			SELECT * ,CAST(NULL AS INT ) AS wCnt FROM @sData;
			RETURN;
			*/
	    ;With cteAllRollTran AS
			(
				Select wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wCardCode, wShowType, wStatus_SMS, wStatus_Place from RollsMary.arch.vwRollTran WITH (nolock)
				UNION ALL
				Select wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wCardCode, wShowType, wStatus_SMS, wStatus_Place from RollsMary.dbo.eRollTran WITH (nolock)
			)
			INSERT INTO #sAgentRollLst
				( wAgentCodeIn ,
					wTranNo ,
					wCardCode ,
					wShowType
				)
			SELECT 
				ert.wAgentCodeIn,
				ert.wTranNo,
				ert.wCardCode,
				ISNULL(ert.wShowType, '') AS wShowType
			FROM cteAllRollTran ert WITH (nolock)
			WHERE 
				(ISNULL(ert.wStatus_SMS, '') = ''
				OR ISNULL(ert.wStatus_Place, '') = '')
				AND ert.wCompNo = @pCompNo
				AND (@pCageCodeIn = '' OR ert.wCageCodeIn = @pCageCodeIn)

			INSERT INTO #sAgentLst
			( 
				wAgentCodeIn ,
				wAgentCode_Display ,
				wCName ,
				wAccountType ,
				wAgentType ,
				wLevelType ,
				wCreateDate ,
				wStoreLock ,
				wLineGrp ,
				wType ,
				wNickName ,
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
				a.wAccountType,
				a.wAgentType,
				a.wLevelType,
				a.wCreateDate,
				a.wStoreLock,
				a.wLineGrp,
				a.wType,
				a.wNickName, --ipad新增資料格,需要顯示
				sum(ISNULL(ab.wStoreCashChip, 0)) AS wStoreCashChip,
				sum(ISNULL(ab.wCapitalAmt, 0)) AS wCapitalAmt,
				sum(ISNULL(ab.wMthInterestAmt, 0)) AS wMthInterestAmt,
				CASE WHEN ISNULL(mi.wValue,'N') = 'Y' then 'STAR' else 'EMPTY' end  AS wMarketLevelType, --ipad需要用來判斷市場星級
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
				a.wAccountType,
				a.wAgentType,
				a.wLevelType,
				a.wCreateDate,
				a.wStoreLock,
				a.wLineGrp,
				a.wType,
				CASE WHEN ISNULL(mi.wValue,'N') = 'Y' then 'STAR' else 'EMPTY' end,
				a.wNickName,
        a.wMemberCardNo

		

			
		 --參考[spq].[GetCustWinLossTranByComp]
		   ;WITH cteAllCreditTran AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus 
				FROM RollsMary.dbo.eCreditTran AS ect WITH (nolock)
				-- UNION ALL
				-- SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus 
				-- FROM arch.vwCreditTran AS vct WITH (nolock)
		   )
		   SELECT 
			ect.wAgentCodeIn,
			SUM(CASE WHEN ect.wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN ect.wCurrCode <> 'HKD' THEN 
				wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
		   INTO #sAgentShareAmt
		   FROM cteAllCreditTran ect WITH (NOLOCK)
		   INNER JOIN #sAgentRollLst sarl
			ON sarl.wAgentCodeIn = ect.wAgentCodeIn
		   WHERE 
				wStatus = 'O'
		   GROUP BY 
				ect.wAgentCodeIn
    
  
		   SELECT  pt.RowID,
			SUM(ISNULL(cr.wAmt, 0)) AS wCheckInCapitalAmt --金額連加彩
		   INTO #sWinLossCheckIn
		   FROM dbo.PitTran pt WITH (NOLOCK)
		   LEFT JOIN RollsMary.dbo.eCustWinLossRemark cr WITH (NOLOCK)
				ON cr.wCustWinLossTranRID = pt.RowID
				AND cr.wInputType = ''
			WHERE pt.RecStatus = 'O'
				AND (
					pt.CompNo = @pCompNo
					OR @pCompNo = 0
					)
				AND (@pCageCodeIn = '' OR pt.CageCodeIn = @pCageCodeIn)
				--AND (ISNULL(cwlt.wSeatType, 'SIT') = @pSeatType OR
				--	@pSeatType = '')
				AND cr.wRemarkType = 'CAPITAL' 
				AND cr.wIsAddCapital = 'Y'
			GROUP BY pt.RowID

				
		   ;WITH ctePitTranCapitalAmt AS (
		        SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		        FROM  dbo.PitTranCapital  ptc 
		        WHERE ptc.RecType='Capital'
				AND ptc.RecStatus = 'A'
		        GROUP BY ptc.PitTranRID
	       ),
			 ctePitTranSummary AS (
		        SELECT pt.RowID, ptr.WinLoss, ptr.Rolling, ptc.CapitalAmt
		        FROM dbo.PitTran pt WITH (NOLOCK)
		        LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		        LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
				WHERE pt.RecStatus <>'D'
	        ),	
				cteWinLoss AS (
				SELECT pt.RowID ,
				    pts.TableRID AS wTableCodeIn,
					pt.RollTranNo AS wRollTranNo,
					pts.SeatID AS wSeatID,
					ptsy.CapitalAmt AS wCapitalAmt,
					ptsy.WinLoss AS wWinLoss,
					ptsy.Rolling AS wRollingAmt,
					ptc.CustName AS wCustName,
					pt.CurrCode AS wCurrCode,
					pt.PlayType AS wPlayType,
					pt.CheckInDT AS wStartTime,
					pt.CheckOutDT AS wEndTime,
					'' AS wCapitalRemark,
					pts.IsTableUp AS wIsGambleTableUp,--升紅
					pts.TableUpAmt AS wGambleTableUpAmt,--升紅數值
					'' AS wIsShareGame,  --股東自賭
					ISNULL(c.CustRemark, '') AS wCustRemark,--客人特徵
					'' AS wLikeRemark,  --客人喜好		
					pt.Remark AS wWLRemark,  --備註,ipad新增資料格,需要顯示		
					ptsms.PotentialSMS AS wPotentialSMS, --是否為潛質客戶（'Y'是）				
					pt.SMSRemark As wSMSRemark,
					'' AS wShowSMSRemark,
					pt.OperateType AS wOperateType,
					pt.RecStatus AS wStatus,
					pt.CompNo AS wCompNo,
					pt.CageCodeIn AS wCageCodeIn,
					pts.SeatType AS wSeatType, --ipad需要的座位類型
					0 AS wTableAmt_IPad,
       --   ISNULL(cwdf.wStatus,'O')
				   'O' AS wIpadStatus
				FROM dbo.PitTran pt WITH (NOLOCK)
				INNER JOIN dbo.PitTranCust ptc ON ptc.PitTranRID= pt.RowID AND ptc.IsCust = 'Y'				
				INNER JOIN PitTranSeat pts ON pts.PitTranRID = pt.RowID
				INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID
				INNER JOIN PitTranSMS ptsms ON ptsms.PitTranRID = pt.RowID
				LEFT JOIN dbo.Customer c ON c .RowID =ptc.ReferRID AND ptc.CustType = 'CUST'
			--	LEFT JOIN RollsMary.dbo.eCustWinLossDtl cwld WITH (NOLOCK)
			--		ON (pt.RowID = cwld.wCustWinLossTranRID  )
		--	LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS cwdf ON cwdf.wCustWinLossTranRID = pt.RowID
				WHERE ISNULL(pt.RowID,'') <> ''
					AND pt.RecStatus = 'O'
					AND(@pCompNo = 0 OR pt.CompNo = @pCompNo )   
					AND (@pCageCodeIn = '' OR pt.CageCodeIn = @pCageCodeIn) 	
					AND pts.RecStatus = 'A'
					AND ptsms.RecStatus = 'A'
					AND pt.RecStatus <>'D'
			) 

			SELECT DISTINCT 		
				--t.wCompNo,
				t.wCageCodeIn,
				cg.wCName AS wCageCName,
				cg.wEName AS wCageEName,
				t.wTableCodeIn,
				--t.wRemark,
				--t.wStatus,
				--t.wRoomEName,
				--t.wRoomCName,
				--t.wTableEName,
				t.wTableCName,
				cteWL.RowID AS wWinLossRowID,
				cteWL.wSeatID,
				--cteWL.wShowType,
				cteWL.wOperateType,
				ISNULL(cteWL.wCapitalAmt, 0) AS wCustCapital,
				ISNULL(cteWL.wWinLoss, 0) AS wCustWinLoss, 
				ISNULL(cteWL.wRollingAmt, 0) AS wCustRolling,
				cteWL.wCustName,
				cteWL.wCurrCode,
				cteWL.wPlayType,
				cteWL.wStartTime,
				cteWL.wEndTime,
				--cteWL.wRollTypeCode,
				--ISNULL(fp.RowID, 0) AS RowID,
				--CASE WHEN ISNULL(fp.wType, '') = '' THEN 'PLACE_TABLE' ELSE fp.wType END AS wType,
				--CASE WHEN ISNULL(fp.wName, '') = '' THEN 'PLACE_TABLE' ELSE fp.wName END AS wName,
				--CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE' THEN ISNULL(fp.wLeft,0) ELSE 0 END AS wLeft,
				--CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE' THEN ISNULL(fp.wTop,0) ELSE 0 END AS wTop,
				--ISNULL(fp.wRotation, 0) AS wRotation,
				--ISNULL(fp.wWidth, 0) AS wWidth,
				--ISNULL(fp.wHeight, 0) AS wHeight,
				--fp.wUpdBy,
				--fp.wUpdDt,
				--ISNULL(tt.wBookingCount, 0) AS wBookingCount,
				--ISNULL(cteWL.wCustCount, 0) AS wCustCount,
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
				--cteA.wAgentType,
				--cteA.wLevelType,
				cteA.wCreateDate,
				--cteA.wStoreLock,
				cteA.wStoreCashChip,
				cteA.wCapitalAmt,
				cteA.wMthInterestAmt,
				cteWL.wCapitalRemark,
				cteWL.wIsGambleTableUp,--升紅
				cteWL.wGambleTableUpAmt,--升紅數值
				cteWL.wIsShareGame,  --股東自賭
				cteWL.wCustRemark,--客人特徵
				cteWL.wLikeRemark,  --客人喜好
				--cteWL.wWLRemark,  --備註
				(SELECT RowId FROM RollsMary.[dbo].[fnGetCustWinLossFollowStaff] (cteWL.RowID)) AS wFollowStaffRID, -- 跟單員工
				(SELECT wFollowBy FROM RollsMary.[dbo].[fnGetCustWinLossFollowStaff] (cteWL.RowID)) AS wFollowStaff,				
				--[dbo].[fnGetCustWinLossStaff](cteWL.RowID)  AS wFollowStaff,  -- 跟單員工
				cwts.wFollowBy AS wTableFollowStaffRID,
				fm.wCName AS wTableFollowStaff,--台號跟單員工
				--cteWL.wCardCode,    --  賭場卡
				--cteWL.wBCName, --客人生日 0212
				cteWL.wPotentialSMS, --是否為潛質客戶（'Y'是）
				cwlc.wCheckInCapitalAmt, ----金額連加彩
				--t.wUsagedStatus,	-- 枱 status
				--t.wUsagedStatusCName,	-- 枱 status中文
				--t.wUsagedStatusColorRed,	-- 枱顏色 (紅)
				--t.wUsagedStatusColorGreen,	-- 枱顏色 (綠)
				--t.wUsagedStatusColorBlue,	-- 枱顏色 (藍)
				cteWL.wSMSRemark,
				cteWL.wWLRemark,
				cteWL.wShowSMSRemark,
				cteWL.wSeatType, --ipad需要的座位類型
				--cteR.wTableAmt_NN,  --枱面數 - 泥碼 
				--cteR.wTableAmt_Cash, --枱面數 - 現金碼
				--cteRCA.wReadingCapitalAmt, --數紙本金
				CONVERT(BIT,0) AS wIsShowNoIn, --是否為未進場客人
				CONVERT(BIT,0) AS IsCustInLobby,--是否為場面客人（大堂）
				--CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_SEAT' THEN ISNULL(fp.wLeft,0) ELSE 0 END AS wSeatLeft, --枱面上相對於座位的左距
				--CASE WHEN ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_SEAT' THEN ISNULL(fp.wTop,0) ELSE 0 END AS wSeatTop, --枱面上相對於座位的上距
				--fp.wObjectId,
				ISNULL(ct.wCapitalAmt,0) AS wShareAmt, --ipad需要用來判斷是否為股東身份 
				ISNULL(cteA.wMarketLevelType, 'EMPTY') AS wMarketLevelType, --ipad需要用來判斷市場星級
				cteWL.wTableAmt_IPad,
        cteWL.wIpadStatus,
        cteA.wMemberCardNo
			FROM RollsMary.dbo.mTable t
			LEFT JOIN RollsMary.dbo.mFloorPlan fp
				ON t.wTableCodeIn = fp.wRefRID
			--LEFT JOIN cteTableTran tt
			--	ON tt.wTableCodeIn = t.wTableCodeIn
			--LEFT JOIN eCustWinLossTran cteWL WITH (NOLOCK)
			--	ON (t.wTableCodeIn = cteWL.wTableCodeIn)
			--LEFT JOIN dbo.eCustWinLossDtl cwld WITH (NOLOCK)
			--	ON (cteWL.RowID = cwld.wCustWinLossTranRID  )
			LEFT JOIN cteWinLoss AS cteWL 
				ON  (t.wTableCodeIn = cteWL.wTableCodeIn AND cteWL.wSeatID = fp.wObjectId)
			LEFT JOIN RollsMary.dbo.mCompany c WITH (NOLOCK)
				ON c.wCompNo = t.wCompNo
			LEFT JOIN RollsMary.dbo.mCage cg WITH (NOLOCK)
				ON cg.wCageCodeIn = t.wCageCodeIn			
			LEFT JOIN RollsMary.dbo.mUsr p WITH (NOLOCK)
				ON p.RowId = t.wUpdBy
			LEFT JOIN #sAgentRollLst AS cteAR 
				ON cteAR.wTranNo = cteWL.wRollTranNo
			LEFT JOIN #sAgentLst cteA 
				ON cteA.wAgentCodeIn = cteAR.wAgentCodeIn	
			LEFT JOIN #sAgentShareAmt ct
				ON cteAR.wAgentCodeIn = ct.wAgentCodeIn
			LEFT JOIN #sWinLossCheckIn cwlc
				ON cwlc.RowID = cteWL.RowID
			--LEFT JOIN cteReading cteR
			--	ON cteWL.RowID = cteR.wCustWinLossTranRID AND t.wTableCodeIn = cteR.wTableCodeIn
			--LEFT JOIN cteReadingCapitalAmt cteRCA
			----	ON cteWL.RowID = cteRCA.wCustWinLossTranRID
			LEFT JOIN RollsMary.dbo.eCustWinLossTableStaff AS cwts		
				 ON t.RowID = cwts.wTableRID AND cwts.wStatus = 'O'
			LEFT JOIN RollsMary.dbo.mUsr AS fm ON fm.RowID = cwts.wFollowBy
			WHERE							
				((ISNULL(cteWL.wSeatID,0) > 0 OR ISNULL(fp.wType, 'PLACE_TABLE') = 'PLACE_TABLE'))			
				AND ISNULL(cteWL.RowID,'') <> ''
				AND cteWL.wStatus = 'O'
				AND(@pCompNo = 0 OR cteWL.wCompNo = @pCompNo )   
				AND (@pCageCodeIn = '' OR cteWL.wCageCodeIn = @pCageCodeIn) 	
									  					  
				AND ( ISNULL(@pCageCodeIn,'') = '' OR t.wCageCodeIn = @pCageCodeIn )
				AND (@pCompNo = 0 OR  t.wCompNo = @pCompNo)
				AND t.wStatus = 'O'		
							
                AND ISNULL(cteWL.wEndTime,'') ='' 
				AND (  ISNULL(@pFollowBy,0) = 0 OR cwts.wFollowBy = @pFollowBy)
			ORDER BY t.wTableCodeIn,cteWL.wSeatID



		IF OBJECT_ID('tempdb..#sAgentRollLst') IS NOT NULL 
			DROP TABLE #sAgentRollLst

		IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
			DROP TABLE #sAgentLst
		
		IF OBJECT_ID('tempdb..#sAgentShareAmt') IS NOT NULL 
			DROP TABLE #sAgentShareAmt
			
		IF OBJECT_ID('tempdb..#sWinLossCheckIn') IS NOT NULL 
			DROP TABLE #sWinLossCheckIn


END


GO
