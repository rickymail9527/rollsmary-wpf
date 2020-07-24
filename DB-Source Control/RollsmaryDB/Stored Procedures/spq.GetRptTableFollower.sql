SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	枱號跟單人報表
*/
CREATE PROCEDURE [spq].[GetRptTableFollower]
(
		/*  版面：	枱號跟單人報表
			Remark: 	參考  [spq].[GetCustWinLossTableStaff_ShifCut], [spq].[GetFloorPlan]  ISNULL(@pIsShowCustInTable,0) = 1 獲取台號客人
			
		*/
		@pLocation VARCHAR(50) ='macau',
		@pLocationGrp VARCHAR(15) ='mac01' ,
		@pCompNo INT  ,
		@pFromDate DATETIME ,
		@pToDate DATETIME ,
		@pAgentCodeIn VARCHAR(14),
		@pUsrID VARCHAR(15),
		@pUsrCName NVARCHAR(30),
		--@pReject VARCHAR(1)='N',  不批準 不需要了 20170906 Task #35630 日誌log 
		@pStatus	CHAR(1) ,  -- 	加多1個Filter ----> 'A':所有, O在場,C:已離場 20170906 Task #35630 日誌log 
		@pCageCodeIn VARCHAR(14),
		@pLineGrp		NVARCHAR(10)		--20170516 R#30577 加上wLineGrp處理

)
AS
BEGIN
			SET NOCOUNT ON;

			--DECLARE @sUseArch VARCHAR(1)
			--SELECT @sUseArch = dbo.fnGetUseArch(@pFromDate)

			DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFromDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
			
			DECLARE		@sIndex			INT = 1,
						@sCount			INT ,
						@sTableRID		BIGINT,
						@sFollowBy		BIGINT

			CREATE TABLE #sAgentRollLst(
				wAgentCodeIn VARCHAR(14),
				wTranNo VARCHAR(14),
				wCardCode NVARCHAR(5),
				wShowType VARCHAR(3),
				wAgentStaffName NVARCHAR(50),
				wRefNoBPlay VARCHAR(200)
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
				wMarketLevelType VARCHAR(20)
			)
			CREATE CLUSTERED INDEX idx_sAgentLst ON #sAgentLst(wAgentCodeIn)
			/*for demo		
			--為了提高效率,採用臨時表的方式
			DECLARE @sData TABLE(
				wCompNo INT NOT NULL,
				wCageCodeIn VARCHAR(14),
				wCageCName	NVARCHAR(60),
				wCageEName	NVARCHAR(80),
				wOperationType VARCHAR(400),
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
				wAgentStaffName nvarchar(50),
				wBPlayRatio NUMERIC(18,4),
				wCurrCode VARCHAR (3),
				wPlayType VARCHAR (10),
				wStartTime DATETIME2 (7),
				wRealStartTime DATETIME2,
				wRealEndTime DATETIME2,
				wEndTime DATETIME2 (7),
				wRefNoBPlay VARCHAR(200),--B數編號
				wRollTranNo varchar(14),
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
				wNickName NVARCHAR(80),
				 wAccountType VARCHAR (10),
				-- wAgentType VARCHAR (15),
				-- wLevelType VARCHAR (50),
				wCreateDate DATETIME2 (7),
				-- wStoreLock CHAR (1),
				wStoreCashChip NUMERIC (18, 6),
				wCapitalAmt NUMERIC (18, 6),
				wMthInterestAmt NUMERIC (18, 6),
				wCapitalRemark NVARCHAR(1000),--本金備註
				wLeaveRemark  NVARCHAR(200), --離枱備註
				wIsGambleTableUp CHAR (1),
				wGambleTableUpAmt NUMERIC (18, 4),
				wIsShareGame CHAR (1),
				wCustRemark NVARCHAR (200),
				wLikeRemark NVARCHAR (200),
				wRemark  NVARCHAR(200),  --備註
				wFollowStaffRID BIGINT,
				wFollowStaff NVARCHAR(200),
				wTableFollowStaffRID BIGINT,
				wTableFollowUsrId VARCHAR(15),
				wTableFollowStaff NVARCHAR(200),
				wTableFollowStatus NVARCHAR(60),
				wTableFollowStartDt DATETIME2,
				wTableFollowEndDt DATETIME2,
				wTableFollowRemark NVARCHAR(1000),
				wTableFollowAuthByUsrId VARCHAR(15),
				wTableFollowAuthBy NVARCHAR(200),
				wTableFollowUpdDt DATETIME2,
				wUpdBy	BIGINT,
				wUpdByUsrId	VARCHAR(15),
				wUpdByCName	NVARCHAR(30),
				wUpdDt	DATETIME2,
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
				wMarketLevelType VARCHAR(20) NOT NULL,
				wWinLoss_IPad numeric(18,4),
				wStatus_IPad nchar(1),
				wEndTime_IPad datetime2 ,
				wRemark_IPad nvarchar(400),
				wCapitalRemark_IPad nvarchar(1000),
				wLeaveRemark_IPad nvarchar(200)
			)

			
			SELECT * ,CAST(NULL AS INT ) AS wCnt FROM @sData;
			RETURN;
			*/	
		
			DECLARE @sTableStaff AS TABLE(
				wRowNum INT IDENTITY(1,1),
				RowID	bigint,
				wTableRID	bigint,
				wFollowBy	bigint,
				wStartDt	datetime2,
				wEndDt	datetime2,
				wStatus	char,
				wUpdDt	datetime2,
				wAuthBy	bigint,
				wRemark	nvarchar	(1000)	
			)
			
			;WITH cteAllCustWinLossDtl AS (
				SELECT RowID, wCustWinLossTranRID FROM dbo.eCustWinLossDtl AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wCustWinLossTranRID FROM arch.vwCustWinLossDtl AS vct WITH (nolock)
			), cteAllCustWinLossTableStaff AS (
				SELECT RowID, wTableRID, wFollowBy FROM dbo.eCustWinLossTableStaff AS ecwlts WITH (nolock)
				UNION ALL
				SELECT RowID, wTableRID, wFollowBy FROM arch.vwCustWinLossTableStaff AS vcwlts WITH (nolock)
			), cteAllCustWinLossTran AS (
				SELECT RowID, wTableCodeIn, wCompNo, wStatus, wCageCodeIn FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
				UNION ALL
				SELECT RowID, wTableCodeIn, wCompNo, wStatus, wCageCodeIn FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
			), cteWinLoss AS (
					SELECT cteWL.RowID ,cteWL.wTableCodeIn
					FROM cteAllCustWinLossTran cteWL WITH (NOLOCK)
					LEFT JOIN cteAllCustWinLossDtl cwld WITH (NOLOCK)
						ON (cteWL.RowID = cwld.wCustWinLossTranRID  )
					LEFT JOIN dbo.mCompany cwlmc 
						ON cwlmc.wCompNo = cteWL.wCompNo
					LEFT JOIN dbo.mCompany omc 
						ON omc.wCompNo = cteWL.wCompNo
					WHERE  ISNULL(cteWL.RowID,'') <> '' AND 
						cteWL.wStatus = 'O'
						AND(@pCompNo = 0 OR cteWL.wCompNo = @pCompNo )   
						AND (@pCageCodeIn = '' OR cteWL.wCageCodeIn = @pCageCodeIn) 
						AND (@pLocation='' OR cwlmc.wLocation = @pLocation OR omc.wLocation = @pLocation)
						AND (@pLocationGrp='' OR cwlmc.wLocationGrp = @pLocationGrp OR omc.wLocationGrp = @pLocationGrp)	
	
			)
			INSERT INTO @sTableStaff
			(
			    wTableRID ,
			    wFollowBy 
			)
			SELECT tbs.wTableRID,tbs.wFollowBy
				FROM  cteAllCustWinLossTableStaff AS tbs
				INNER JOIN cteWinLoss AS cwl ON CAST( tbs.wTableRID AS VARCHAR(14)) =cwl.wTableCodeIn 
			GROUP BY tbs.wTableRID,tbs.wFollowBy

			SELECT @sCount =  COUNT(0) FROM @sTableStaff
			WHILE @sIndex <= @sCount BEGIN
				
				SELECT @sTableRID = wTableRID ,@sFollowBy = wFollowBy FROM @sTableStaff WHERE wRowNum = @sIndex			

				;WITH cteAllCustWinLossTableStaff AS (
					SELECT RowID, wTableRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark 
					FROM dbo.eCustWinLossTableStaff AS ecwlts WITH (nolock)
					UNION ALL
					SELECT RowID, wTableRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark 
					FROM arch.vwCustWinLossTableStaff AS vcwlts WITH (nolock)
				), cteData AS (
					SELECT TOP 1 RowID, wTableRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark
						FROM cteAllCustWinLossTableStaff
					WHERE wTableRID = @sTableRID AND wFollowBy = @sFollowBy
					ORDER BY RowID DESC
				)
				 UPDATE data SET 
					data.RowID = cte.RowID,
					data.wStartDt = cte.wStartDt,
					data.wEndDt = cte.wEndDt,
					data.wStatus = cte.wStatus,
					data.wUpdDt = cte.wUpdDt,
					data.wAuthBy = cte.wAuthBy,
					data.wRemark = cte.wRemark
				 from @sTableStaff AS data
				 INNER JOIN cteData AS cte ON data.wTableRID = cte.wTableRID  AND data.wFollowBy = cte.wFollowBy
                 
				SET @sIndex = @sIndex + 1;
			END

			;With cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wTranNo, wCardCode, wShowType, wAgentStaffName, wRefNoBPlay, wStatus_SMS, wStatus_Place,
				wCompNo, wCageCodeIn
				from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo, wCardCode, wShowType, wAgentStaffName, wRefNoBPlay, wStatus_SMS, wStatus_Place,
				wCompNo, wCageCodeIn 
				from dbo.eRollTran WITH (nolock)
			)
			INSERT INTO #sAgentRollLst
				( wAgentCodeIn ,
					wTranNo ,
					wCardCode ,
					wShowType,
					wAgentStaffName,
					wRefNoBPlay
				)
			SELECT 
				ert.wAgentCodeIn,
				ert.wTranNo,
				ert.wCardCode,
				ISNULL(ert.wShowType, '') AS wShowType,
				ert.wAgentStaffName,
				ert.wRefNoBPlay
			FROM cteAllRollTran ert
			WHERE 
				--(ISNULL(ert.wStatus_SMS, '') = ''
				--OR ISNULL(ert.wStatus_Place, '') = '') AND
				 (@pCompNo = '' OR ert.wCompNo = @pCompNo)
				AND (@pCageCodeIn = '' OR ert.wCageCodeIn = @pCageCodeIn)

			INSERT INTO #sAgentLst
			( 
				wAgentCodeIn ,
				wAgentCode_Display ,
				wCName ,
				wNickName,
				wAccountType ,
				wAgentType ,
				wLevelType ,
				wCreateDate ,
				wStoreLock ,
				wLineGrp ,
				wType ,
				wStoreCashChip ,
				wCapitalAmt ,
				wMthInterestAmt ,
				wMarketLevelType
			)	
			SELECT 
				a.wAgentCodeIn,
				a.wAgentCode_Display,
				a.wCName,
				a.wNickName,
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
				(CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END)  AS wMarketLevelType --ipad需要用來判斷市場星級	
			FROM #sAgentRollLst sarl
			INNER join dbo.mAgent a WITH (NOLOCK)
				ON a.wAgentCodeIn = sarl.wAgentCodeIn
			LEFT JOIN dbo.mAgentBal ab WITH (NOLOCK)
				ON a.wAgentCodeIn = ab.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae WITH (NOLOCK)
				ON a.wAgentCodeIn = mae.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi WITH (NOLOCK)
				ON a.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
			WHERE @pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp		--20170516 R#30577 加上wLineGrp處理
			GROUP BY 
				a.wAgentCodeIn,
				a.wAgentCode_Display,
				a.wCName,
				a.wNickName,
				a.wAccountType,
				a.wAgentType,
				a.wLevelType,
				a.wCreateDate,
				a.wStoreLock,
				a.wLineGrp,
				a.wType,
				(CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END)
			
			
			--參考[spq].[GetCustWinLossTranByComp]
			;WITH cteAllCreditTran AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus 
				FROM dbo.eCreditTran AS ect WITH (nolock)
				-- UNION ALL
				-- SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus 
				-- FROM arch.vwCreditTran AS vct WITH (nolock)
			)
			SELECT 
				ect.wAgentCodeIn,
				SUM(CASE WHEN ect.wCurrCode = 'HKD' THEN ect.wCapitalAmt ELSE 0 END) + SUM(CASE WHEN ect.wCurrCode <> 'HKD' THEN 
								ect.wForeignCapitalAmt * ect.wFxRate ELSE 0 END) AS wCapitalAmt
			INTO #sAgentShareAmt
			FROM cteAllCreditTran ect WITH (NOLOCK)
			INNER JOIN #sAgentRollLst sarl
				ON sarl.wAgentCodeIn = ect.wAgentCodeIn
			WHERE 
				ect.wStatus = 'O'
			GROUP BY 
				ect.wAgentCodeIn
				
			;WITH cteAllCustWinLossRemark AS (
				SELECT RowID, wCustWinLossTranRID, wAmt, wInputType, wRemarkType, wIsAddCapital FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wCustWinLossTranRID, wAmt, wInputType, wRemarkType, wIsAddCapital FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
			), cteAllCustWinLossTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wStatus FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wStatus FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
			)
			SELECT 	cwlt.RowID,
				SUM(ISNULL(cr.wAmt, 0)) AS wCheckInCapitalAmt --金額連加彩
			INTO #sWinLossCheckIn
			FROM cteAllCustWinLossTran cwlt WITH (NOLOCK)
			LEFT JOIN cteAllCustWinLossRemark cr WITH (NOLOCK)
				ON cr.wCustWinLossTranRID = cwlt.RowID
				AND cr.wInputType = ''
			WHERE cwlt.wStatus = 'O'
				AND (
					cwlt.wCompNo = @pCompNo
					OR @pCompNo = 0
					)
				AND (@pCageCodeIn = '' OR cwlt.wCageCodeIn = @pCageCodeIn)
				--AND (ISNULL(cwlt.wSeatType, 'SIT') = @pSeatType OR
				--	@pSeatType = '')
				AND cr.wRemarkType = 'CAPITAL' 
				AND cr.wIsAddCapital = 'Y'
			GROUP BY cwlt.RowID

				
				;WITH  cteAllCustWinLossDtl AS (
					SELECT RowID, wCustWinLossTranRID, wSeatID FROM dbo.eCustWinLossDtl AS ect WITH (nolock)
					UNION ALL
					SELECT RowID, wCustWinLossTranRID, wSeatID FROM arch.vwCustWinLossDtl AS vct WITH (nolock)
				),  cteAllCustWinLossTran AS (
					SELECT RowID, wCompNo, wCageCodeIn, wStatus, wTableCodeIn, wRollTranNo, wCapitalAmt, wWinLoss, wRollingAmt,
					wCustName, wCurrCode, wPlayType, wStartTime, wEndTime, wCapitalRemark, wIsGambleTableUp, wGambleTableUpAmt,
					wIsShareGame, wCustRemark, wLikeRemark, wLeaveRemark, wRemark, wPotentialSMS, wSMSRemark, wShowSMSRemark, wOperateType,
					wSeatType, wRealStartTime, wRealEndTime, wUpdDt
					FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
					UNION ALL
					SELECT RowID, wCompNo, wCageCodeIn, wStatus, wTableCodeIn, wRollTranNo, wCapitalAmt, wWinLoss, wRollingAmt,
					wCustName, wCurrCode, wPlayType, wStartTime, wEndTime, wCapitalRemark, wIsGambleTableUp, wGambleTableUpAmt,
					wIsShareGame, wCustRemark, wLikeRemark, wLeaveRemark, wRemark, wPotentialSMS, wSMSRemark, wShowSMSRemark, wOperateType,
					wSeatType, wRealStartTime, wRealEndTime, wUpdDt 
					FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
				), cteAllCustWinLossTranLog AS (
					SELECT RowID, wCustWinLossTranRID, wStep, wOperationType, wCustomerRid, wAgentStaffName, wTableCodeIn, wSeatType,
					wSeatID, wOccupiedTable, wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wTableFollowBy,
					wUpdBy, wUpdDt, wPlayType,wWinLoss_IPad,wStatus_IPad,wEndTime_IPad,wRemark_IPad,wCapitalRemark_IPad,wLeaveRemark_IPad
					FROM dbo.eCustWinLossTranLog AS ecwltl WITH (nolock)
					UNION ALL
					SELECT RowID, wCustWinLossTranRID, wStep, wOperationType, wCustomerRid, wAgentStaffName, wTableCodeIn, wSeatType,
					wSeatID, wOccupiedTable, wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wTableFollowBy,
					wUpdBy, wUpdDt, wPlayType,wWinLoss_IPad,wStatus_IPad,wEndTime_IPad,wRemark_IPad,wCapitalRemark_IPad,wLeaveRemark_IPad
					FROM arch.vwCustWinLossTranLog AS vcwltl WITH (nolock)
				), cteWinLoss AS (
				SELECT cteWL.RowID ,cteWL.wTableCodeIn,cteWL.wRollTranNo,cwld.wSeatID,
					cteWL.wCapitalAmt,cteWL.wWinLoss,cteWL.wRollingAmt,
					cteWL.wCustName,
					cteWL.wCurrCode,
					cteWL.wPlayType,
					cteWL.wStartTime,
					cteWL.wEndTime,
					cteWL.wCapitalRemark,
					cteWL.wIsGambleTableUp,--升紅
					cteWL.wGambleTableUpAmt,--升紅數值
					cteWL.wIsShareGame,  --股東自賭
					cteWL.wCustRemark,--客人特徵
					cteWL.wLikeRemark,  --客人喜好				
					cteWL.wLeaveRemark,--離枱備註
					cteWL.wRemark,	--內部備註
					cteWL.wPotentialSMS, --是否為潛質客戶（'Y'是）				
					cteWL.wSMSRemark,
					cteWL.wShowSMSRemark,
					cteWL.wOperateType,
					cteWL.wStatus,
					cteWL.wCompNo,
					cteWL.wCageCodeIn,
					cteWL.wSeatType, --ipad需要的座位類型
					cteWL.wRealStartTime,
					cteWL.wRealEndTime,
					cteWL.wUpdDt
				FROM cteAllCustWinLossTran cteWL WITH (NOLOCK)
				LEFT JOIN cteAllCustWinLossDtl cwld WITH (NOLOCK)
					ON (cteWL.RowID = cwld.wCustWinLossTranRID  )
				LEFT JOIN dbo.mCompany cwlmc 
					ON cwlmc.wCompNo = cteWL.wCompNo
				LEFT JOIN dbo.mCompany omc 
					ON omc.wCompNo = cteWL.wCompNo
				WHERE  ISNULL(cteWL.RowID,'') <> '' 	AND 
					(@pStatus = 'A' OR  cteWL.wStatus = @pStatus) AND   --Task #35630 日誌log 20170906
					(@pCompNo = 0 OR cteWL.wCompNo = @pCompNo )   
					AND (@pCageCodeIn = '' OR cteWL.wCageCodeIn = @pCageCodeIn) 
					AND (@pLocation='' OR cwlmc.wLocation = @pLocation OR omc.wLocation = @pLocation)
					AND (@pLocationGrp='' OR cwlmc.wLocationGrp = @pLocationGrp OR omc.wLocationGrp = @pLocationGrp)	
	
			)
			, cteWinLossLog AS (
					SELECT 
						lg.RowID,
						lg.wCustWinLossTranRID,
						lg.wStep,
						lg.wOperationType,
						lg.wCustomerRid,
						c.wCustCName,
						lg.wAgentStaffName,
						lg.wTableCodeIn,
						tb.wTableCName,
						lg.wSeatType,
						lg.wSeatID,
						lg.wOccupiedTable,
						lg.wCapitalRemark,
						lg.wLeaveRemark,
						lg.wCustRemark,
						lg.wLikeRemark,
						lg.wOperateType,
						lg.wPlayType,
						--lg.wFollowBy,
						--lg.wPendingFollowBy,
						lg.wTableFollowBy,
						lg.wWinLoss_IPad,
						lg.wStatus_IPad,
						lg.wEndTime_IPad,
						lg.wRemark_IPad,
						lg.wCapitalRemark_IPad,
						lg.wLeaveRemark_IPad,
						tbsfu.wUsrId  AS wTableFollowUsrId,--跟單人號碼
						tbsfu.wCName AS wTableFollowByCName,
						tbsf.wAuthBy AS wTableFollowAuthBy,
						auth.wCName AS wTableFollowAuthByCName,
						auth.wUsrId AS wTableFollowAuthByUsrId,
						tbsf.wStartDt AS wTableFollowStartDt,
						tbsf.wStatus  AS wTableFollowStatus,
						tbsf.wEndDt AS wTableFollowEndDt,
						tbsf.wRemark AS wTableFollowRemark,
						tbsf.wUpdDt AS wTableFollowUpdDt,						
						lg.wUpdBy,
						mupd.wUsrId AS wUpdByUsrId,
						mupd.wCName AS wUpdByCName,
						lg.wUpdDt
					FROM cteAllCustWinLossTranLog AS lg 
					INNER JOIN cteWinLoss AS  cwl ON lg.wCustWinLossTranRID = cwl.RowID		
					LEFT JOIN dbo.mCustomer AS c ON lg.wCustomerRid = c.RowID	
					LEFT JOIN dbo.mTable AS tb ON lg.wTableCodeIn = tb.wTableCodeIn
					LEFT JOIN @sTableStaff AS tbsf ON tbsf.wFollowBy = lg.wTableFollowBy AND lg.wTableCodeIn = CAST(tbsf.wTableRID AS VARCHAR(14))
					LEFT JOIN dbo.mUsr AS tbsfu ON tbsf.wFollowBy = tbsfu.RowID
					LEFT JOIN dbo.mUsr AS auth ON auth.RowID = tbsf.wAuthBy
					LEFT JOIN dbo.mUsr AS mupd ON mupd.RowID = lg.wUpdBy

			),
			cteAllBPlayTran AS
			 (
				SELECT wRefNo, RowID, wAgentCodeIn FROM dbo.eBPlayTran AS ebpt
				UNION ALL
				SELECT wRefNo, RowID, wAgentCodeIn FROM arch.vwBPlayTran AS vbpt
			 ),
			 cteAllBPlayTranAgent AS
			 (
				SELECT wAgentCodeIn, wBPlayTranRID, wRatio FROM dbo.eBPlayTranAgent AS ebpta
				UNION ALL
				SELECT wAgentCodeIn, wBPlayTranRID, wRatio FROM arch.vwBPlayTranAgent AS vbpta				    
			 )
			SELECT DISTINCT 		
				--t.wCompNo,
				t.wCageCodeIn,
				cg.wCName AS wCageCName,
				cg.wEName AS wCageEName,
				cwlog.wTableCodeIn,
				--t.wRemark,
				--t.wStatus,
				--t.wRoomEName,
				--t.wRoomCName,
				--t.wTableEName,
				cwlog.wTableCName,
				cteWL.RowID AS wWinLossRowID,
				cwlog.wStep,
				cwlog.wSeatID,
				--cteWL.wShowType,
				cwlog.wOperateType,
				cwlog.wOperationType,
				ISNULL(cteWL.wCapitalAmt, 0) AS wCustCapital,
				ISNULL(cteWL.wWinLoss, 0) AS wCustWinLoss, 
				ISNULL(cteWL.wRollingAmt, 0) AS wCustRolling,
				cwlog.wCustCName AS wCustName ,
				cteWL.wCurrCode,
				cwlog.wPlayType,
				cteWL.wStartTime,
				cteWL.wEndTime,
				cwlog.wAgentStaffName,---交易人名稱
				bpa.wRatio AS wBPlayRatio,--佔成
				cteAR.wRefNoBPlay ,--B數編號
				cteWL.wRollTranNo ,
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
				cwlog.wCapitalRemark,--本金備註
				cwlog.wLeaveRemark, --離枱備註
				cteWL.wIsGambleTableUp,--升紅
				cteWL.wGambleTableUpAmt,--升紅數值
				cteWL.wIsShareGame,  --股東自賭
				cwlog.wCustRemark,--客人特徵
				cwlog.wLikeRemark,  --客人喜好
				cteWL.wRemark,  --備註
				cteWL.wRealStartTime,
				cteWL.wRealEndTime,
				(SELECT RowId FROM dbo.fnGetCustWinLossFollowStaff (cteWL.RowID)) AS wFollowStaffRID, -- 跟單員工
				(SELECT wFollowBy FROM dbo.fnGetCustWinLossFollowStaff (cteWL.RowID)) AS wFollowStaff,		
						
				--[dbo].[fnGetCustWinLossStaff](cteWL.RowID)  AS wFollowStaff,  -- 跟單員工
							cwlog.wTableFollowBy  AS wTableFollowStaffRID, 
				cwlog.wTableFollowUsrId AS wTableFollowUsrId, --跟單人號碼
				cwlog.wTableFollowByCName AS wTableFollowStaff, --台號跟單員工
				cwlog.wTableFollowStatus  AS wTableFollowStatus,
				cwlog.wTableFollowStartDt AS wTableFollowStartDt,
				cwlog.wTableFollowEndDt AS wTableFollowEndDt,
				cwlog.wTableFollowRemark AS wTableFollowRemark,
				cwlog.wTableFollowUpdDt AS wTableFollowUpdDt,
				cwlog.wTableFollowAuthByUsrId AS wTableFollowAuthByUsrId, 
				cwlog.wTableFollowAuthByCName AS wTableFollowAuthBy, 
				cwlog.wUpdBy ,
				cwlog.wUpdByUsrId,
				cwlog.wUpdByCName,
				cwlog.wUpdDt,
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
				cteWL.wShowSMSRemark,
				cwlog.wSeatType, --ipad需要的座位類型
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
				cwlog.wWinLoss_IPad,
				cwlog.wStatus_IPad,
				cwlog.wEndTime_IPad,
				cwlog.wRemark_IPad,
				cwlog.wCapitalRemark_IPad,
				cwlog.wLeaveRemark_IPad	
			FROM cteWinLossLog AS cwlog  
			LEFT JOIN cteWinLoss AS cteWL 
				ON cwlog.wCustWinLossTranRID = cteWL.RowID		
			--LEFT JOIN cteTableTran tt
			--	ON tt.wTableCodeIn = t.wTableCodeIn
			--LEFT JOIN eCustWinLossTran cteWL WITH (NOLOCK)
			--	ON (t.wTableCodeIn = cteWL.wTableCodeIn)
			--LEFT JOIN dbo.eCustWinLossDtl cwld WITH (NOLOCK)
			--	ON (cteWL.RowID = cwld.wCustWinLossTranRID  )
			LEFT JOIN  dbo.mTable t 
				ON  (t.wTableCodeIn = cteWL.wTableCodeIn )			
			LEFT JOIN dbo.mFloorPlan fp
				ON	(t.wTableCodeIn = fp.wRefRID AND cteWL.wSeatID = fp.wObjectId)
			LEFT JOIN dbo.mCompany c WITH (NOLOCK)
				ON c.wCompNo = t.wCompNo
			LEFT JOIN dbo.mCage cg WITH (NOLOCK)
				ON cg.wCageCodeIn = t.wCageCodeIn			
			LEFT JOIN dbo.mUsr p WITH (NOLOCK)
				ON p.RowID = t.wUpdBy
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
			--LEFT JOIN eCustWinLossTableStaff AS cwts		
			--	 ON t.RowID = cwts.wTableRID
			--LEFT JOIN dbo.mUsr AS fm 
			--	ON fm.RowID = cwts.wFollowBy

			--LEFT JOIN dbo.mCompany cwlmc 
			--	ON cwlmc.wCompNo = cteWL.wCompNo
			--LEFT JOIN dbo.mCompany omc 
			--	ON omc.wCompNo = cteWL.wCompNo
			LEFT OUTER JOIN cteAllBPlayTran AS bp 
				ON bp.wRefNo = cteAR.wRefNoBPlay
			LEFT OUTER JOIN cteAllBPlayTranAgent AS bpa 
				ON bpa.wBPlayTranRID = bp.RowID AND bpa.wAgentCodeIn = bp.wAgentCodeIn		
			--LEFT JOIN dbo.mUsr AS au 
			--	ON au.RowID = cwts.wAuthBy	
		WHERE							
				( ISNULL(@pCageCodeIn,'') = '' OR t.wCageCodeIn = @pCageCodeIn )
				AND (@pCompNo = 0 OR  t.wCompNo = @pCompNo)
				AND t.wStatus = 'O'		
				AND ((cwlog.wUpdDt BETWEEN @pFromDate AND @pToDate) OR (cteWL.wUpdDt BETWEEN @pFromDate AND @pToDate) OR (cwlog.wTableFollowStartDt BETWEEN @pFromDate AND @pToDate) OR (cwlog.wTableFollowEndDt BETWEEN @pFromDate AND @pToDate))				
				AND (@pAgentCodeIn = '' OR @pAgentCodeIn = cteAR.wAgentCodeIn)
				AND (@pUsrID = '' OR cwlog.wUpdByUsrId = @pUsrID )
				AND (@pUsrCName = '' OR cwlog.wUpdByCName LIKE '%'+@pUsrCName+'%')
				--AND (@pReject = 'Y' OR cwlog.wTableFollowStatus <> 'R')  --不批准不需要filter了 20170906 Task #35630 日誌log 加多新入場/離場
			ORDER BY cteWL.RowID DESC,  cwlog.wUpdDt ,cwlog.wStep




		IF OBJECT_ID('tempdb..#sAgentRollLst') IS NOT NULL 
			DROP TABLE #sAgentRollLst

		IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
			DROP TABLE #sAgentLst
		
		IF OBJECT_ID('tempdb..#sAgentShareAmt') IS NOT NULL 
			DROP TABLE #sAgentShareAmt
			
		IF OBJECT_ID('tempdb..#sWinLossCheckIn') IS NOT NULL 
			DROP TABLE #sWinLossCheckIn

		IF OBJECT_ID('tempdb..#sAgentRollLst') IS NOT NULL 
			DROP TABLE #sAgentRollLst
END























GO
