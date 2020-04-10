SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetTripSMSMsg]
(
	/*
		版面：用于update eTripSMSTrace表的wMsg
	*/
	@pAgentCodeIn		 VARCHAR(14),
	@pTripRid			 BIGINT,
	@pSMSType			 VARCHAR(20), --進場(PlaceIn)，離場(PlaceOut)，開始行程(StartTrip)，更新行程(UpdateTrip)，結束行程(EndTrip)   當InfoType為Header的時候需要傳
	@pInfoType			 VARCHAR(50), --'Header','DateInfo','UpdateInfo','AgentInfo','PlaceInfo','BookingTripInfo','PreTripMsg','CurTripMsg','CompInfo','Footer'
	@pTableName          VARCHAR(30),
	@pTableRid           BIGINT  --用於識別wMsg對應表的主鍵
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
	DECLARE @sMsg NVARCHAR(MAX),
			@sStartDateTime DATETIME2(7),
			@sEndDateTime DATETIME2(7),
			@sMthInterestAmt NUMERIC(18,6), --用於判斷是否為股息
			@sCapitalAmt NUMERIC(18,4), --用於判斷是否為股東
			@sStoreCashChip NUMERIC(18,6), --用於判斷是否為大額
			@sMarketLevelType VARCHAR(20), --用於判斷戶口級別
			@sMarketLevelTypeTitle NVARCHAR(50), --戶口級別
			@sCountry NVARCHAR(100),
			@sAgentOptionStr NVARCHAR(4000), --喜好
			@sAgentCommentStr NVARCHAR(500), --意見/投訴
			@sPlaceTotalWinLossHKD DECIMAL(22,4), --場面總上下數
			@sPlaceTotalRollingHKD DECIMAL(22,4), --場面總轉碼數
			@sLastInDateTime DATETIME2(7), --最後開工日
			@sCurInDateTime DATETIME2(7), --當前轉碼卡入場時間
			@sCurWinLossHKD DECIMAL(22,4), --當前轉碼卡輸贏數
			@sCurRollingHKD DECIMAL(22,4), --當前轉碼卡轉碼數
			@sHisMaxCapitalHKD DECIMAL(22,4), --歷史最高本金
			@sHisTotalWinLossHKD DECIMAL(22,4), --歷史總輸贏數
			@sHisTotalRollingHKD DECIMAL(22,4), --歷史總轉碼數
			@sHisWinLossRatio DECIMAL(22,4), --累計殺數率
			@sIsNew CHAR(1) = 'N',
			@sBookingType VARCHAR(30), --Booking的類型
			@sCteIndex INT = 1,
			@sCteCount INT = 0

	DECLARE @sUpdateData TABLE(
		wInfoType VARCHAR(50),
		wMinPriority INT,
		wInfoTitle NVARCHAR(10)
	)

	DECLARE @sUpdateAirTicket TABLE(
		RowID INT IDENTITY(1,1),
		wAirlineName NVARCHAR(50), --航空公司
		wFlightNo VARCHAR(20), --航班
		wDepartureAirportName NVARCHAR(50), --出發機場
		wDepartureTerminal NVARCHAR(50), --出發航站樓
		wArrivalAirportName NVARCHAR(50), --到達機場
		wArrivalTerminal NVARCHAR(50), --到達航站樓
		wStartDateTime DATETIME2(7), --出發時間
		wEndDateTime DATETIME2(7), --到達時間
		wCustomerName NVARCHAR(200) --客人
	)

	DECLARE @sUpdateCustWinLossTran TABLE(
		RowID INT IDENTITY(1,1),
		wCName NVARCHAR(30), --場館名稱
		wStartTime DATETIME2(7), --入場時間發
		wEndTime DATETIME2(7), --離場時間
		wCapitalRemark NVARCHAR(MAX), --本金
		wWinLoss NUMERIC(18,4), --輸贏數
		wCurrCode VARCHAR(3), --貨幣
		wCustName NVARCHAR(50) --客人名稱
	)

	--一次性Get所有eGift用到的
	--DECLARE @sUpdateGift TABLE(
	--	RowID INT IDENTITY(1,1),
	--	wTypeCName NVARCHAR(100),
	--	wRemark NVARCHAR(500),
	--	wStaffCName NVARCHAR(30)
	--)

	SELECT @sStartDateTime = wStartDateTime, @sEndDateTime = wEndDateTime
	FROM dbo.eTrip
	WHERE RowID = @pTripRid

	IF @pInfoType = 'Header'
	BEGIN
		IF @pSMSType IN ('PlaceIn','PlaceOut','StartTrip','UpdateTrip','EndTrip')
		BEGIN
			SET @sMsg =  CASE @pSMSType WHEN 'PlaceIn' THEN N'[入場]'
										WHEN 'PlaceOut' THEN N'[離場]'
										WHEN 'StartTrip' THEN N'[開始行程]'
										WHEN 'UpdateTrip' THEN N'[更新行程]'
										WHEN 'EndTrip' THEN N'[結束行程]' END
		END

		--SET @sMsg = CONCAT(@sMsg,'[WALKIN]')
	END
	IF @pInfoType = 'HeaderEnd'
	BEGIN
		SELECT @sMsg = IIF(t.wType = 'WALKIN','[WALKIN]',N'[預約]')
		FROM dbo.eTrip t
		WHERE t.RowID = @pTripRid
	END
	IF @pInfoType = 'DateInfo'
	BEGIN
		SET @sMsg = CONCAT(FORMAT(@sStartDateTime,'yyyy-MM-dd'),N' 至 ',FORMAT(@sEndDateTime,'yyyy-MM-dd'))
	END
	ELSE IF @pInfoType = 'UpdateInfo'
	BEGIN 
		INSERT INTO @sUpdateData(wInfoType, wMinPriority, wInfoTitle)
		SELECT wInfoType, MIN(wPriority), ''
		FROM dbo.eTripSMSTrace
		WHERE wTripRid = @pTripRid AND 
			  wIsNew = 'Y' AND
			  wInfoType IN ('DateInfo','PlaceInfo','BookingTripInfo','CurTripMsg','CompInfo') AND
			  wMsg NOT LIKE N'%--暫未有--%'
		GROUP BY wInfoType

		UPDATE @sUpdateData
		SET wInfoTitle = CASE wInfoType WHEN 'DateInfo' THEN N'[日期]'
							  WHEN 'PlaceInfo' THEN N'[場]'
							  WHEN 'BookingTripInfo' THEN N'[行]'
							  WHEN 'CurTripMsg' THEN N'[簡]'
							  WHEN 'CompInfo' THEN N'[禮]' END

		SET @sMsg = N'更新:'

		IF (SELECT COUNT(1) FROM @sUpdateData) > 0
		BEGIN
			SET @sMsg = CONCAT(@sMsg,STUFF((SELECT ' | ' + wInfoTitle FROM @sUpdateData ORDER BY wMinPriority FOR XML PATH('')),1,2,''))
		END
	END
	ELSE IF @pInfoType = 'AgentInfo' --獲取戶口信息
	BEGIN
		SELECT @sMthInterestAmt = SUM(mab.wMthInterestAmt), @sStoreCashChip = SUM(mab.wStoreCashChip) --用於判斷是否為股息
		FROM dbo.mAgentBal mab WITH(NOLOCK)
		WHERE mab.wAgentCodeIn = @pAgentCodeIn

		SELECT @sCapitalAmt = SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN wForeignCapitalAmt * wFxRate ELSE 0 END) --用於判斷是否為股東
		FROM dbo.eCreditTran WITH(NOLOCK)
		WHERE wStatus = 'O' AND
			  wAgentCodeIn = @pAgentCodeIn

		SELECT @sMarketLevelType = CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END ,@sMarketLevelTypeTitle = lu.wTitle --用於判斷戶口級別
		FROM dbo.mAgentExt mae WITH(NOLOCK)
		LEFT JOIN mAgentIdentity mi ON mae.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
		LEFT JOIN dbo.mLookUp lu ON lu.wCode =CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END AND lu.wType = 'MarketLevelType'
		WHERE mae.wAgentCodeIn = @pAgentCodeIn

		;WITH cteAgentOptions AS
		(
			SELECT 
				po.wPreferenceCd, 
				CASE WHEN ap.wValue = 'Y' THEN po.wCName
					 WHEN ap.wValue <> '' THEN ap.wValue
					 ELSE ''
                END AS wValue 
			FROM dbo.mAgentPreference ap
			INNER JOIN dbo.mPreferenceOptions po ON ap.wPreferenceCd = po.wPreferenceCd
			WHERE ap.wRefRid = @pAgentCodeIn AND 
				  ap.wRefTable = 'mAgent' AND
				  ap.wStatus = 'A' AND
				  po.wStatus = 'A' AND
				  ap.wValue <> ''
		)

		SELECT @sAgentOptionStr = ISNULL(STUFF((SELECT ',' + wValue FROM cteAgentOptions FOR XML PATH('')),1,1,''),N'無')

		SELECT @sAgentCommentStr = ISNULL(STUFF((
												SELECT ',' + c.wComplainantTitle 
												FROM CRM.dbo.eComplaint c 
												WHERE c.wAgentCodeIn = @pAgentCodeIn AND 
													  c.wStatus = 'A' AND (c.wTranDt > = @sStartDateTime OR @sStartDateTime IS NULL) AND 
													  (c.wTranDt <= @sEndDateTime OR @sEndDateTime IS NULL) 
												FOR XML PATH('')),1,1,''),N'無') 

		SELECT @sMsg = CONCAT(
							  N'戶口: ','[', wAgentCode_Display, ' ', ma.wCName,']', '(rollsmary://', ma.wAgentCodeIn, ')', CHAR(13), CHAR(10), 
							  N'身份級別: ', CASE ma.wAccountType WHEN '1' THEN N'太陽客戶' 
															   WHEN '2' THEN N'金太陽' 
															   WHEN '3' THEN N'卓越' 
															   WHEN '4' THEN N'非凡' 
															   WHEN '5' THEN N'奇蹟' 
															   WHEN '6' THEN N'傳奇' 
															   WHEN '7' THEN N'至尊' 
															   ELSE '' END,
											 CASE WHEN @sMthInterestAmt > 0 THEN N' | 股息' ELSE '' END,
											 CASE WHEN @sCapitalAmt > 0 THEN N' | 股東' ELSE '' END,
											 CASE WHEN DATEDIFF(DAY,ma.wCreateDate,GETDATE()) < 14 THEN N' | 新開戶' ELSE '' END,
											 CASE WHEN @sStoreCashChip > 5000000 THEN N' | 大額' ELSE '' END,
											 CASE WHEN @sMarketLevelType <> 'EMPTY' THEN (' | ' + @sMarketLevelTypeTitle) ELSE '' END, CHAR(13), CHAR(10),
							  N'主城市: ',c.wCName, IIF(ma.wNationality = 'CHN', CONCAT(' ', pc.wCName, pc.wCSuffix, ' ', cc.wCName, cc.wCSuffix), ''), CHAR(13),CHAR(10),CHAR(13),CHAR(10),
							  N'生日: ',FORMAT(ma.wBirthDate,N'MM月dd日'),CHAR(13),CHAR(10),
							  N'年齡: ',CONVERT(INT,DATEDIFF(d, ma.wBirthDate, GETDATE())/365.25),CHAR(13),CHAR(10),  --除以365.25是因為有閏年和平年之分, 每4年一次闰年，闰年多一天，所以平均下来就是365+1/4=365.25 參考sp:GetRptMDWinLossInfo
							  N'特徵: ',IIF(ISNULL(mc.wFeatureRemark,'') = '',N'無',ma.wRemark),CHAR(13),CHAR(10),--特徵,找回戶主的特徵
							  N'喜好: ',@sAgentOptionStr,CHAR(13),CHAR(10),
							  N'意見/投訴: ',@sAgentCommentStr
							  ) 

		FROM dbo.mAgent ma
		LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mCountry c ON c.wCountryCode = ma.wNationality                    
		LEFT JOIN dbo.mCountryDtl AS pc ON pc.RowID = mae.wProvinceCode
		LEFT JOIN dbo.mCountryDtl AS cc ON cc.RowID = mae.wCityCode
		LEFT JOIN dbo.mCustomer mc ON mc.wCustCName = ma.wCName AND mc.wAgentCodeIn = ma.wAgentCodeIn AND mc.wStatus = 'A'
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
	END
	ELSE IF @pInfoType = 'PlaceInfo'--場面資訊
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM dbo.eTripDtl WHERE wTripRid = @pTripRid AND wStatus = 'A' AND wTableName = 'eCustWinLossTran' AND ISNULL(wTableRid,0) <> 0)
		BEGIN
			SET @sMsg = CONCAT(N'<場面資訊>[*]',CHAR(13),CHAR(10),N'--暫未有--')
		END
		ELSE
		BEGIN
			IF(ISNULL(@pTableName,'') = '' OR ISNULL(@pTableRid,0) = 0)
			BEGIN
				SET @sMsg = N'<場面資訊>[*]'
			END
			ELSE
			BEGIN
				IF @pTableName = 'eCustWinLossTran'
				BEGIN
					INSERT INTO @sUpdateCustWinLossTran(wCName,wStartTime,wEndTime,wCapitalRemark,wWinLoss,wCurrCode,wCustName)
					SELECT c.wCName,IIF(cwtrl.RowID IS NULL,ISNULL(cwt.wRealStartTime,cwt.wStartTime),ISNULL(cwtrl.wRealStartTime,cwtrl.wStartTime)),
						   IIF(cwtrl.RowID IS NULL,ISNULL(cwt.wRealEndTime,cwt.wEndTime),ISNULL(cwtrl.wRealEndTime,cwtrl.wEndTime)),
						   STUFF((SELECT  '+' + FORMAT(r.wAmt,'#,##0.####') + ISNULL(l.wTitle, '')
								  FROM dbo.eCustWinLossRemark r
								  LEFT JOIN dbo.mLookUp l ON r.wAmtType = l.wCode AND l.wType = 'STAGE_CAP_TYPE'
								  WHERE   r.wRemarkType = 'CAPITAL' AND
										  r.wCustWinLossTranRID = IIF(cwtrl.RowID IS NULL,cwt.RowID,cwtrl.RowID) AND
										  r.wIsAddCapital = 'Y' AND
										  r.wInputType = ''
								  ORDER BY r.wSeqNo
								  FOR XML PATH('')), 1, 1, ''),
						   IIF(cwtrl.RowID IS NULL,cwt.wWinLoss,cwtrl.wWinLoss),
						   IIF(cwtrl.RowID IS NULL,cwt.wCurrCode,cwtrl.wCurrCode),IIF(cwtrl.RowID IS NULL,cwt.wCustName,cwtrl.wCustName)
					FROM dbo.eTripDtl td
					INNER JOIN dbo.eCustWinLossTran cwt ON cwt.RowID = td.wTableRid
					LEFT JOIN dbo.eRollTran rt ON rt.wTranNo = cwt.wRollTranNo
					LEFT JOIN dbo.mCompany c ON c.wCompNo = cwt.wCompNo
					LEFT JOIN dbo.eCustWinLossTran cwtrl ON cwtrl.wRelateCustWLTranRID = cwt.RowID
					WHERE td.wTableName = @pTableName AND
						  td.wTableRid = @pTableRid AND
						  td.wStatus = 'A' 

					SET @sCteIndex = 1
					SET @sCteCount = 0

					SELECT @sCteCount = COUNT(1)
					FROM @sUpdateCustWinLossTran uat

					WHILE @sCteIndex <= @sCteCount
					BEGIN
						SELECT @sMsg = CONCAT(@sMsg,IIF(ISNULL(@sMsg,'') = '','',CONCAT(CHAR(13),CHAR(10),CHAR(13),CHAR(10))),
											N'場館: ',ucwlt.wCName,'[*]',CHAR(13),CHAR(10),
											N'開場: ',FORMAT(ucwlt.wStartTime,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
											N'離場: ',FORMAT(ucwlt.wEndTime,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
											N'本金: ',ucwlt.wCapitalRemark, ' ', ucwlt.wCurrCode,CHAR(13),CHAR(10),
											N'上下數: ', IIF(ucwlt.wWinLoss >= 0,IIF(ucwlt.wWinLoss = 0,'', N'上'), N'下'), CONVERT(VARCHAR(30),CAST([dbo].[FormatNumber] (ISNULL(ABS(ucwlt.wWinLoss),0)/10000,4,0) AS MONEY),1), N'萬 ', ucwlt.wCurrCode,CHAR(13),CHAR(10),
											N'客人: ',ucwlt.wCustName) 
						FROM @sUpdateCustWinLossTran ucwlt
						WHERE ucwlt.RowID = @sCteIndex

						SET @sCteIndex = @sCteIndex +1
					END
				END
				ELSE
				BEGIN
					SET @sMsg = ''
				END
			END
		END

	END
	ELSE IF @pInfoType = 'PlaceInfoEnd' BEGIN
		SELECT @sPlaceTotalWinLossHKD = SUM(IIF(cwtrl.RowID IS NULL,cwt.wWinLoss,cwtrl.wWinLoss) * ISNULL(c.wFxRate,cwt.wFxRate)),
			   @sPlaceTotalRollingHKD = SUM(IIF(cwtrl.RowID IS NULL,cwt.wRollingAmt,cwtrl.wRollingAmt) * ISNULL(c.wFxRate,cwt.wFxRate))
		FROM dbo.eTripDtl td
		INNER JOIN dbo.eCustWinLossTran cwt ON cwt.RowID = td.wTableRid
		LEFT JOIN dbo.eRollTran rt ON rt.wTranNo = cwt.wRollTranNo
		LEFT JOIN dbo.fnGetCurrList_All('','HKD','','') c ON c.wCurrCode = rt.wCurrCode 
		LEFT JOIN dbo.eCustWinLossTran cwtrl ON cwtrl.wRelateCustWLTranRID = cwt.RowID
		WHERE td.wTripRid = @pTripRid AND
		      td.wTableName = 'eCustWinLossTran' AND
			  td.wStatus = 'A'

		SET @sMsg = CONCAT(N'總上下數: ',IIF(@sPlaceTotalWinLossHKD >= 0, IIF(@sPlaceTotalWinLossHKD = 0,'',N'上'), N'下'),CONVERT(VARCHAR(30),CAST([dbo].[FormatNumber] (ABS(@sPlaceTotalWinLossHKD)/10000,4,0) AS MONEY),1),N'萬 ','HKD',CHAR(13),CHAR(10),
						   N'總轉碼: ',CONVERT(VARCHAR(30),CAST([dbo].[FormatNumber] (@sPlaceTotalRollingHKD/10000,4,0) AS MONEY),1),N'萬 ','HKD')
	END
	ELSE IF @pInfoType = 'BookingTripInfo' --預約行程
	BEGIN
		IF(SELECT COUNT(1) FROM dbo.eTripSMSTrace WHERE wTripRid = @pTripRid AND wInfoType IN ('BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine') AND ISNULL(wTripDtlRid,0) <> 0) = 0
		BEGIN
			SET @sMsg = CONCAT(N'<預約行程>[*]',CHAR(13),CHAR(10),N'--暫未有--')
		END
		ELSE
		BEGIN
			SET @sMsg = N'<預約行程>[*]'
		END
	END
	ELSE IF @pInfoType = 'BookingTripInfo_Stay' --預約行程的 [住]
	BEGIN
		IF NOT EXISTS (SELECT * FROM dbo.eTripDtl WHERE wTripRid = @pTripRid AND wTableName = @pTableName AND wTableRid = @pTableRid AND wStatus = 'A')
		BEGIN
			SET @sMsg = N'[住]'
		END
		ELSE
		BEGIN
			IF @pTableName = 'eBooking'
			BEGIN
				SELECT @sBookingType = b.wBookingType
				FROM CRM.dbo.eBooking b
				WHERE b.RowID = @pTableRid

				IF @sBookingType = 'ROOM'
				BEGIN
					--[住]
					--星際酒店 (禮遇)
					--房號 : 1234 (豪華客房 - 雙床)
					--入住 : 2017-07-12
					--退房 : 2017-07-16
					--客人 : 陳大文, 黃小文
					SELECT @sMsg = CONCAT(hotel.wName,IIF(eg.wRefTableRid IS NULL,'',N' (禮遇)'),'[*]',CHAR(13),CHAR(10),
										N'房號: ',room.wRoomNo,IIF(ISNULL(hr.wName,'') = '','',CONCAT(' (',hr.wName,')')),CHAR(13),CHAR(10),
										N'入住: ',FORMAT(room.wStartDate,'yyyy-MM-dd'),CHAR(13),CHAR(10),
										N'退房: ',FORMAT(room.wEndtDate,'yyyy-MM-dd'),CHAR(13),CHAR(10),
										N'客人: ', p.wCustomer)
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN  CRM.dbo.eBookingRoom AS room ON @sBookingType = 'ROOM' AND room.wBookingRid = eb.RowID
					LEFT JOIN  CRM.dbo.mHotel AS hotel ON hotel.RowID = room.wHotelRid
					LEFT JOIN  CRM.dbo.mHotelRoom AS hr ON hr.RowID = room.wHotelRoomRid
					LEFT JOIN (
						SELECT
							a.wRoomBookingRid,
							wCustomer = STUFF(
								(SELECT '， ' + p.wCName
								From CRM.dbo.ePassengerDetails pd
								INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
								WHERE pd.wRoomBookingRid = a.wRoomBookingRid
								FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
						FROM CRM.dbo.ePassengerDetails AS a
						WHERE a.wRoomBookingRid > 0
						GROUP BY a.wRoomBookingRid
					) AS p ON p.wRoomBookingRid = room.RowID
					LEFT JOIN (
						SELECT g.wRefTableRid
						FROM CRM.dbo.eGift AS g
						WHERE g.wRefTableName = 'eBooking'
                        GROUP BY g.wRefTableRid
					) AS eg ON eg.wRefTableRid = eb.RowID
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
				END
				ELSE IF @pTableName = 'eTripCustomActivity' --eTripCustomActivity這個表 [住]、[行]、[樂]、[食]、[購] 都可能有
				BEGIN
					SELECT @sMsg = CONCAT(N'内容: ',tca.wActivityTitle, CHAR(13),CHAR(10),
										  N'時間: ',FORMAT(aa.wStartDateTime,'yyyy-MM-dd HH:mm'),' - ',FORMAT(aa.wEndDateTime ,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
										  N'詳情: ',tca.wRemark)
					FROM dbo.eTripDtl td
					INNER JOIN dbo.eAgentActivities aa ON aa.RowID = td.wAgentActivitiesRid
					INNER JOIN dbo.eTripCustomActivity tca ON tca.RowID = td.wTableRid
					WHERE td.wTripRid = @pTripRid AND
						  td.wTableName = @pTableName AND 
						  td.wTableRid = @pTableRid AND
						  td.wStatus = 'A'
				END
			END
		END
	END
	ELSE IF @pInfoType = 'BookingTripInfo_Travel' --預約行程的 [行]
	BEGIN
		IF NOT EXISTS (SELECT * FROM dbo.eTripDtl WHERE wTripRid = @pTripRid AND wTableName = @pTableName AND wTableRid = @pTableRid AND wStatus = 'A')
		BEGIN
			SET @sMsg = N'[行]'
		END
		ELSE
		BEGIN
			IF @pTableName = 'eLimoOrder'
			BEGIN
				SELECT @sMsg = CONCAT(N'車號: ',lo.wPlateNo, CHAR(13),CHAR(10),
					                  N'地點: ',REPLACE(STUFF((SELECT ',' + lod.wCheckpointTitle  FROM dbo.eLimoOrderDtl lod WHERE lod.wLimoOrderRid = @pTableRid FOR XML PATH('')),1,1,''),',',' > '),CHAR(13),CHAR(10),
							          N'時間: ',FORMAT(lo.wServiceTime,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
									  N'客人: ',lo.wPassengerLst, ' (',ISNULL(lo.wNumPassengers,0),N'人',')')
				FROM dbo.eLimoOrder lo
				WHERE lo.RowID = @pTableRid
			END
			ELSE IF @pTableName = 'eTripCustomActivity'
			BEGIN
				SELECT @sMsg = CONCAT(N'内容: ',tca.wActivityTitle, CHAR(13),CHAR(10),
							          N'時間: ',FORMAT(aa.wStartDateTime,'yyyy-MM-dd HH:mm'),' - ',FORMAT(aa.wEndDateTime ,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
									  N'詳情: ',tca.wRemark)
				FROM dbo.eTripDtl td
				INNER JOIN dbo.eAgentActivities aa ON aa.RowID = td.wAgentActivitiesRid
				INNER JOIN dbo.eTripCustomActivity tca ON tca.RowID = td.wTableRid
				WHERE td.wTripRid = @pTripRid AND
					  td.wTableName = @pTableName AND 
					  td.wTableRid = @pTableRid AND
					  td.wStatus = 'A'
			END
			ELSE IF @pTableName = 'eBooking'
			BEGIN
				SELECT @sBookingType = b.wBookingType
				FROM CRM.dbo.eBooking b
				WHERE b.RowID = @pTableRid
				
				IF @sBookingType = 'AIRTICKET'
				BEGIN
					--飛機票（因為有多條航線，所以全部都打*）
					--[行]
					--飛機航班 : 澳門航空 - NX1234
					--地點 : 澳門國際機場 - T1 > 馬尼拉國際機場 - T1
					--航班時間 : 2017-10-10 12:00 - 2017-10-10 15:00
					--客人 : 陳大文, 黃小文
					INSERT INTO @sUpdateAirTicket(wAirlineName,wFlightNo,wDepartureAirportName,wDepartureTerminal,wArrivalAirportName,wArrivalTerminal,wStartDateTime,wEndDateTime,wCustomerName)
					SELECT
						  lu.wTitle,     -- 航空公司
						  rout.wDepartFlightNo,   -- 航班
						  ap1.wName,   -- 出發機場
						  rout.wDepartureTerminal, --出發航站樓
						  ap2.wName,   -- 到達機場
						  rout.wArrivalTerminal, --到達航站樓
						  rout.wTakeOffDt,   -- 出發時間
						  rout.wArrivalDt,    -- 到過時間
						  p.wCustomer    -- 客人
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN CRM.dbo.eBookingAirTicket AS air ON air.wBookingRid = eb.RowID
					LEFT JOIN (SELECT * FROM CRM.dbo.eAirTicketRouteDtl WHERE wType = 'AIRTICKET' AND wStatus = 'A') AS rout ON rout.wTypeRid = air.RowID
					LEFT JOIN CRM.dbo.mLookUp AS lu ON lu.wType = 'AIRLINES' AND lu.wLangCd = 'zh-TW' AND rout.wAirline = lu.wCode
					LEFT JOIN (SELECT RowID, wCName AS wName FROM CRM.dbo.mAirport) AS ap1 ON ap1.RowID = rout.wDepartureAirportRid
					LEFT JOIN (SELECT RowID, wCName AS wName FROM CRM.dbo.mAirport) AS ap2 ON ap2.RowID = rout.wArrivalAirportRid
					LEFT JOIN(
					SELECT
						a.wBookingRid,
						wCustomer = STUFF(
						(SELECT '， ' + p.wCName
						From CRM.dbo.ePassengerDetails pd
						INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
						WHERE pd.wBookingRid = a.wBookingRid
						FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
						FROM CRM.dbo.ePassengerDetails AS a
						GROUP BY a.wBookingRid
					) AS p ON p.wBookingRid = eb.RowID   
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
					ORDER BY eb.RowID, rout.wLine;

					SET @sCteIndex = 1
					SET @sCteCount = 0

					SELECT @sCteCount = COUNT(1)
					FROM @sUpdateAirTicket uat

					WHILE @sCteIndex <= @sCteCount
					BEGIN
						SELECT @sMsg = CONCAT(@sMsg,IIF(ISNULL(@sMsg,'') = '','',CONCAT(CHAR(13),CHAR(10),CHAR(13),CHAR(10))),
										   N'飛機航班: ',uat.wAirlineName,' - ',uat.wFlightNo,'[*]',CHAR(13),CHAR(10),
										   N'地點: ',uat.wDepartureAirportName,' - ',uat.wDepartureTerminal,' > ',uat.wArrivalAirportName,' - ',uat.wArrivalTerminal,CHAR(13),CHAR(10),
										   N'航班時間: ',FORMAT(uat.wStartDateTime,'yyyy-MM-dd HH:mm'),' - ',FORMAT(uat.wEndDateTime,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
										   N'客人: ',uat.wCustomerName)
						FROM @sUpdateAirTicket uat
						WHERE uat.RowID = @sCteIndex

						SET @sCteIndex = @sCteIndex +1
					END
				END
				ELSE IF @sBookingType = 'CHK_IN_SVC'
				BEGIN
					--流動登機服務
					--[行]
					--服務 : 流動登機
					--到達G15/G16時間 : 2017-10-10 12:00
					--客人 : 陳大文, 黃小文
					SELECT @sMsg = CONCAT(N'服務: 流動登機','[*]',CHAR(13),CHAR(10),
											N'到達G15/G16時間: ',FORMAT(cis.wArrivalTimeToG15nG16,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
											N'客人: ', p.wCustomer)
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN CRM.dbo.eBookingCheckInService AS cis ON cis.wBookingRid = eb.RowID
					LEFT JOIN(
						SELECT
						a.wBookingRid,
						wCustomer = STUFF(
							(SELECT '， ' + p.wCName
							From CRM.dbo.ePassengerDetails pd
							INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
							WHERE pd.wBookingRid = a.wBookingRid
							FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
						FROM CRM.dbo.ePassengerDetails AS a
						GROUP BY a.wBookingRid
					) AS p ON p.wBookingRid = eb.RowID
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
				END
				ELSE IF @sBookingType = 'PICKUP_SERVICE'
				BEGIN
					--機場貴賓服務
					--[行]
					--地點 : 澳門國際機場 > 馬尼拉國際機場
					--服務 : 接機
					--時間 : 2017-10-10 15:00
					--客人 : 陳大文, 黃小文
					SELECT @sMsg = CONCAT(N'地點: ',da.wName, ' > ',aa.wName,'[*]',CHAR(13),CHAR(10), --這裡應該是有問題，地點(if 服務 = 接機 then 地點 = 目的地 else 地點 = 出發地）
											N'服務: ',CASE ps.wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' Then N'送機' WHEN 'EC' THEN N'快速通關' ELSE '' END,CHAR(13),CHAR(10),
											N'時間: ',FORMAT(ps.wApplyDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
											N'客人: ', p.wCustomer)
					FROM CRM.dbo.eBooking AS eb
					LEFT JOIN CRM.dbo.eBookingPickUpService AS ps ON ps.wBookingRid = eb.RowID
					LEFT JOIN ( SELECT RowID,  wCName AS wName FROM CRM.dbo.mAirport ) AS da ON da.RowID =ps.wDepartAirport
					LEFT JOIN ( SELECT RowID, wCName AS wName FROM CRM.dbo.mAirport ) AS aa ON aa.RowID = ps.wDestination
					LEFT JOIN(
						SELECT
							a.wBookingRid,
							wCustomer = STUFF(
								(SELECT '， ' + p.wCName
								From CRM.dbo.ePassengerDetails pd
								INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
								WHERE pd.wBookingRid = a.wBookingRid
								FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
						FROM CRM.dbo.ePassengerDetails AS a
						GROUP BY a.wBookingRid
					) AS p ON p.wBookingRid = eb.RowID
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
				END
				ELSE IF @sBookingType = 'FERRY'
				BEGIN
					--船票
					--[行]
					--渡船航班時間 : 2017-10-10 23:00
					--地點 : 澳門港澳碼頭 > 香港上環碼頭
					--客人 :  陳大文, 黃小文
					SELECT @sMsg = CONCAT(N'渡船航班時間: ',FORMAT(bf.wDepartDt,'yyyy-MM-dd HH:mm'),'[*]',CHAR(13),CHAR(10), --這裡應該是有問題，地點(if 服務 = 接機 then 地點 = 目的地 else 地點 = 出發地）
											N'地點: ',rout.wRouteTitle,CHAR(13),CHAR(10),
											N'客人: ', p.wCustomer)
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN CRM.dbo.eBookingFerry AS bf ON bf.wBookingRid = eb.RowID
					LEFT JOIN (
						SELECT   
							RowId = mr.RowID,
							wRouteTitle = CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + ' <> ' + lpTo.wTitle ELSE lpFrom.wTitle + ' > ' + lpTo.wTitle END
						FROM  CRM.dbo.mRoute mr
						INNER JOIN CRM.dbo.mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom AND lpFrom.wLangCd = 'zh-TW' AND mr.wVehicle = 'FERRY' AND lpFrom.wType = 'FERRY_ROUTE_LOCATION'
						INNER JOIN CRM.dbo.mLookUp lpTo ON lpTo.wCode = mr.wRouteTo AND lpTo.wLangCd = 'zh-TW' AND (mr.wVehicle = 'FERRY' AND lpTo.wType = 'FERRY_ROUTE_LOCATION')
						WHERE mr.wStatus = 'A'
					) rout ON rout.RowId = bf.wRouteRid
					LEFT JOIN(
						SELECT
							a.wBookingRid,
							wCustomer = STUFF(
								(SELECT '， ' + p.wCName
								From CRM.dbo.ePassengerDetails pd
								INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
								WHERE pd.wBookingRid = a.wBookingRid
								FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
						FROM CRM.dbo.ePassengerDetails AS a
						GROUP BY a.wBookingRid
					) AS p ON p.wBookingRid = eb.RowID	
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
				END
				ELSE IF @sBookingType = 'HELI'
				BEGIN
					--直升機
					--[行]
					--直昇機航班時間: 2017-10-11 08:00
					--地點 : 香港上環碼頭 > 蛇口碼頭
					--客人 : 陳大文, 黃小文
					SELECT @sMsg = CONCAT(N'直升機航班時間: ',FORMAT(heli.wDepartDt,'yyyy-MM-dd HH:mm'),'[*]',CHAR(13),CHAR(10), --這裡應該是有問題，地點(if 服務 = 接機 then 地點 = 目的地 else 地點 = 出發地）
											N'地點: ',rout.wRouteTitle,CHAR(13),CHAR(10),
											N'客人: ', p.wCustomer)
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN CRM.dbo.eBookingHeli AS heli ON heli.wBookingRid = eb.RowID
					LEFT JOIN (
						SELECT  
							RowId = mr.RowID ,
							wRouteTitle = CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + ' <> ' + lpTo.wTitle ELSE lpFrom.wTitle + ' > ' + lpTo.wTitle END
						FROM CRM.dbo.mRoute AS mr
						INNER JOIN CRM.dbo.mLookUp AS lpFrom ON lpFrom.wCode = mr.wRouteFrom AND lpFrom.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
						INNER JOIN CRM.dbo.mLookUp AS lpTo ON lpTo.wCode = mr.wRouteTo AND lpTo.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND lpTo.wType = 'HELICOPTER_ROUTE_LOCATION'
						WHERE mr.wStatus = 'A'
					) AS rout ON rout.RowId = heli.wRouteRid
					LEFT JOIN(
						SELECT
							a.wBookingRid,
							wCustomer = STUFF(
								(SELECT '， ' + p.wCName
								From CRM.dbo.ePassengerDetails pd
								INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
								WHERE pd.wBookingRid = a.wBookingRid
								FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
						FROM CRM.dbo.ePassengerDetails AS a
						GROUP BY a.wBookingRid
					) AS p ON p.wBookingRid = eb.RowID	
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
				END
				ELSE IF @sBookingType = 'PP'
				BEGIN
					--私人飛機
					--[行]
					--飛機航班 : 澳門航空 - NX1234
					--地點 : 澳門國際機場 - T1 > 馬尼拉國際機場 - T1
					--航班時間 : 2017-10-10 12:00 - 2017-10-10 15:00
					--客人 : 陳大文, 黃小文
					SELECT @sMsg = CONCAT(N'飛機航班: ',eb.wRefNo,'[*]',CHAR(13),CHAR(10),
											N'地點: ',ap1.wName,' > ', ap2.wName,CHAR(13),CHAR(10),
											N'航班時間: ',FORMAT(rout.wTakeOffDt,'yyyy-MM-dd HH:mm'),' - ',FORMAT(rout.wArrivalDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
											N'客人: ', p.wCustomer)
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN CRM.dbo.eBookingPrivatePlane AS pp ON pp.wBookingRid = eb.RowID 
					LEFT JOIN CRM.dbo.ePrivatePlaneRouteDtl AS rout ON rout.wBookingPrivatePlaneRid = pp.RowID
					LEFT JOIN (SELECT RowID, wCName AS wName FROM CRM.dbo.mAirport) AS ap1 ON ap1.RowID = rout.wDepartureAirportRid
					LEFT JOIN (SELECT RowID, wCName AS wName FROM CRM.dbo.mAirport) AS ap2 ON ap2.RowID = rout.wArrivalAirportRid
					LEFT JOIN(
						SELECT
						a.wBookingRid,
						wCustomer = STUFF(
							(SELECT '， ' + p.wCName
							From CRM.dbo.ePassengerDetails pd
							INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
							WHERE pd.wBookingRid = a.wBookingRid
							FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
						FROM CRM.dbo.ePassengerDetails AS a
						GROUP BY a.wBookingRid
					) AS p ON p.wBookingRid = eb.RowID
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
					ORDER BY eb.RowID, rout.wLine;
				END
				ELSE IF @sBookingType = 'TOUR'
				BEGIN
					--導遊服務
					--[行]
					--服務 : 導遊服務
					--地點 : 馬尼拉國際機場
					--時間: 2017-10-12 12:00
					--客人 : 陳大文, 黃小文
					SELECT @sMsg = CONCAT(N'服務: 導遊服務','[*]',CHAR(13),CHAR(10),
											N'地點: ',region.wTitle,CHAR(13),CHAR(10),
											N'時間: ',FORMAT(tour.wStartDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
											N'客人: ', p.wCustomer)
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN CRM.dbo.eBookingTourGuide AS tour ON tour.wBookingRid = eb.RowID
					LEFT JOIN CRM.dbo.mLookUp AS region ON  region.wCode = tour.wRegion AND wType = 'REGION' AND wLangCd = 'zh-TW'
					LEFT JOIN(
						SELECT
							a.wBookingRid,
							wCustomer = STUFF(
								(SELECT '， ' + p.wCName
								From CRM.dbo.ePassengerDetails pd
								INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
								WHERE pd.wBookingRid = a.wBookingRid
								FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
						FROM CRM.dbo.ePassengerDetails AS a
						GROUP BY a.wBookingRid
					) AS p ON p.wBookingRid = eb.RowID
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
				END
			END
		END
	END
	ELSE IF @pInfoType = 'BookingTripInfo_Entertainment'
	BEGIN
		IF NOT EXISTS (SELECT * FROM dbo.eTripDtl WHERE wTripRid = @pTripRid AND wTableName = @pTableName AND wTableRid = @pTableRid AND wStatus = 'A')
		BEGIN
			SET @sMsg = N'[樂]'
		END
		ELSE
		BEGIN
			IF @pTableName = 'eBooking'
			BEGIN
				SELECT @sBookingType = b.wBookingType
				FROM CRM.dbo.eBooking b
				WHERE b.RowID = @pTableRid

				IF @sBookingType = 'SHOWTICKET'
				BEGIN
					--門票
					--[樂]
					--門票內容 : 2017年澳門張學友演唱會
					--時間 : 2017-10-10 20:00
					SELECT @sMsg = CONCAT(N'門票內容: ',ms.wName,'[*]',CHAR(13),CHAR(10),
										N'時間: ',FORMAT(bs.wShowDt,'yyyy-MM-dd HH:mm'))
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN CRM.dbo.eBookingShow AS bs ON bs.wBookingRid = eb.RowID
					LEFT JOIN CRM.dbo.mShow AS ms ON ms.RowID = bs.wShowRid
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
				END
			END
			ELSE IF @pTableName = 'eTripCustomActivity' --eTripCustomActivity這個表 [住]、[行]、[樂]、[食]、[購] 都可能有
			BEGIN
				SELECT @sMsg = CONCAT(N'内容: ',tca.wActivityTitle, CHAR(13),CHAR(10),
										N'時間: ',FORMAT(aa.wStartDateTime,'yyyy-MM-dd HH:mm'),' - ',FORMAT(aa.wEndDateTime ,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
										N'詳情: ',tca.wRemark)
				FROM dbo.eTripDtl td
				INNER JOIN dbo.eAgentActivities aa ON aa.RowID = td.wAgentActivitiesRid
				INNER JOIN dbo.eTripCustomActivity tca ON tca.RowID = td.wTableRid
				WHERE td.wTripRid = @pTripRid AND
						td.wTableName = @pTableName AND 
						td.wTableRid = @pTableRid AND
						td.wStatus = 'A'
			END
		END
	END
	ELSE IF @pInfoType = 'BookingTripInfo_Dine'
	BEGIN
		IF NOT EXISTS (SELECT * FROM dbo.eTripDtl WHERE wTripRid = @pTripRid AND wTableName = @pTableName AND wTableRid = @pTableRid AND wStatus = 'A')
		BEGIN
			SET @sMsg = N'[食]'
		END
		ELSE
		BEGIN
			IF @pTableName = 'eBooking'
			BEGIN
				SELECT @sBookingType = b.wBookingType
				FROM CRM.dbo.eBooking b
				WHERE b.RowID = @pTableRid

				IF @sBookingType = 'RESTAURANT'
				BEGIN
					--門票
					--[食]
					--餐廳 : 爐邊燒中菜館
					--用餐時間 : 2017-10-11 12:00
					--客人數 : 2位
					SELECT @sMsg = CONCAT(N'餐廳: ',mr.wName,'[*]',CHAR(13),CHAR(10),
										N'用餐時間: ',FORMAT(br.wBookingDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
										N'客人數: ',br.wNoOfPpl,N'位')
					FROM CRM.dbo.eBooking AS eb
					INNER JOIN CRM.dbo.eBookingRestaurant AS br ON br.wBookingRid = eb.RowID
					LEFT JOIN CRM.dbo.mRestaurant AS mr ON mr.RowID = br.wRestaurantRid
					WHERE eb.wBookingType = @sBookingType AND eb.RowID = @pTableRid
				END
			END
			ELSE IF @pTableName = 'eTripCustomActivity' --eTripCustomActivity這個表 [住]、[行]、[樂]、[食]、[購] 都可能有
			BEGIN
				SELECT @sMsg = CONCAT(N'内容: ',tca.wActivityTitle, CHAR(13),CHAR(10),
										N'時間: ',FORMAT(aa.wStartDateTime,'yyyy-MM-dd HH:mm'),' - ',FORMAT(aa.wEndDateTime ,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
										N'詳情: ',tca.wRemark)
				FROM dbo.eTripDtl td
				INNER JOIN dbo.eAgentActivities aa ON aa.RowID = td.wAgentActivitiesRid
				INNER JOIN dbo.eTripCustomActivity tca ON tca.RowID = td.wTableRid
				WHERE td.wTripRid = @pTripRid AND
						td.wTableName = @pTableName AND 
						td.wTableRid = @pTableRid AND
						td.wStatus = 'A'
			END
		END
	END
	ELSE IF @pInfoType = 'BookingTripInfo_Shopping'
	BEGIN
		IF NOT EXISTS (SELECT * FROM dbo.eTripDtl WHERE wTripRid = @pTripRid AND wTableName = @pTableName AND wTableRid = @pTableRid AND wStatus = 'A')
		BEGIN
			SET @sMsg = N'[購]'
		END
		ELSE
		BEGIN
			IF @pTableName = 'eTripCustomActivity' --eTripCustomActivity這個表 [住]、[行]、[樂]、[食]、[購] 都可能有
			BEGIN
				SELECT @sMsg = CONCAT(N'内容: ',tca.wActivityTitle, CHAR(13),CHAR(10),
										N'時間: ',FORMAT(aa.wStartDateTime,'yyyy-MM-dd HH:mm'),' - ',FORMAT(aa.wEndDateTime ,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
										N'詳情: ',tca.wRemark)
				FROM dbo.eTripDtl td
				INNER JOIN dbo.eAgentActivities aa ON aa.RowID = td.wAgentActivitiesRid
				INNER JOIN dbo.eTripCustomActivity tca ON tca.RowID = td.wTableRid
				WHERE td.wTripRid = @pTripRid AND
						td.wTableName = @pTableName AND 
						td.wTableRid = @pTableRid AND
						td.wStatus = 'A'
			END
		END
	END
	ELSE IF @pInfoType = 'PreTripMsg' --前行程資訊
	BEGIN
		SET @sMsg = N'<前行程資訊>'

		;WITH cteCurTripRollTran AS
		(
			SELECT rt.RowID
			FROM dbo.eTripDtl td
			INNER JOIN dbo.eCustWinLossTran cwt ON cwt.RowID = td.wTableRid
			LEFT JOIN dbo.eRollTran rt ON rt.wTranNo = cwt.wRollTranNo
			WHERE td.wTripRid = @pTripRid AND
				  td.wTableName = 'eCustWinLossTran' AND
				  td.wStatus = 'A'

		),cteAllRollTran AS
		(
			SELECT ert.wTranNo,ert.wInDateTime,SUM(ertd.wRollingHKD) AS wTotalCapitalHKD
			FROM dbo.eRollTran ert
			INNER JOIN dbo.eRollTranDtl ertd ON ertd.wTranNo = ert.wTranNo
			LEFT JOIN cteCurTripRollTran ctrt ON ctrt.RowID = ert.RowID
			WHERE ert.wAgentCodeIn = @pAgentCodeIn AND ISNULL(ert.wShowType,'') IN ('','BX','E') AND ertd.wSetType = 'KEY' AND ctrt.RowID IS NULL
			GROUP BY ert.wTranNo,ert.wInDateTime
			UNION ALL
			SELECT vrt.wTranNo,vrt.wInDateTime,SUM(vrtd.wRollingHKD) AS wTotalCapitalHKD
			FROM arch.vwRollTran vrt 
			INNER JOIN arch.vwRollTranDtl vrtd ON vrtd.wTranNo = vrt.wTranNo
			LEFT JOIN cteCurTripRollTran ctrt ON ctrt.RowID = vrt.RowID
			WHERE vrt.wAgentCodeIn = @pAgentCodeIn AND ISNULL(vrt.wShowType,'') IN ('','BX','E') AND vrtd.wSetType = 'KEY' AND ctrt.RowID IS NULL
			GROUP BY vrt.wTranNo,vrt.wInDateTime
		)

		--begin 歷史最高本金 和 最後開工日
		SELECT @sHisMaxCapitalHKD = MAX(ar.wTotalCapitalHKD), @sLastInDateTime = MAX(ar.wInDateTime) 
		FROM cteAllRollTran ar

		--SELECT @sCurInDateTime = MAX(wInDateTime)
		--FROM dbo.eTripDtl td
		--INNER JOIN dbo.eRollTran rt ON rt.RowID = td.wTripRid
		--WHERE td.wTripRid = @pTripRid AND td.wStatus = 'A'
		SELECT @sCurInDateTime = GETDATE()
		--end 歷史最高本金 和 最後開工日

		--begin 計算歷史總輸贏數和歷史總上下數（需要減掉當前trip的轉碼卡的信息）
		SELECT @sHisTotalRollingHKD = SUM(wRollingAPlayHKD + wRollingBPlayHKD), @sHisTotalWinLossHKD = SUM(wWinLossAPlayHKD + wWinLossBPlayHKD) --歷史總轉碼和 歷史總輸贏
		FROM dbo.mAgentBalRollingDay 
		WHERE wAgentCodeIn = @pAgentCodeIn

		;WITH cteCurrTripRollTran AS(
			SELECT (rt.wRolling * c.wFxRate) AS wRollingHKD,(rt.wWinLoss * c.wFxRate) AS wWinLossHKD
			FROM dbo.eTripDtl td
			INNER JOIN dbo.eCustWinLossTran cwt ON cwt.RowID = td.wTableRid
			INNER JOIN dbo.eRollTran rt ON rt.wTranNo = cwt.wRollTranNo
			INNER JOIN dbo.fnGetCurrList_All('','HKD','','') c ON c.wCurrCode = rt.wCurrCode 
			WHERE td.wTripRid = @pTripRid AND
				  td.wTableName = 'eCustWinLossTran' AND
				  td.wStatus = 'A'
		)

		SELECT @sHisTotalRollingHKD = @sHisTotalRollingHKD - ISNULL(SUM(ctrt.wRollingHKD),0),
			   @sHisTotalWinLossHKD = @sHisTotalWinLossHKD - ISNULL(SUM(ctrt.wWinLossHKD),0)
		FROM cteCurrTripRollTran ctrt
		--end 計算歷史總輸贏數和歷史總上下數（需要減掉當前trip的轉碼卡的信息）

		SET @sHisMaxCapitalHKD = ISNULL(@sHisMaxCapitalHKD,0)
		SET @sHisTotalRollingHKD = ISNULL(@sHisTotalRollingHKD,0)
		SET @sHisTotalWinLossHKD = ISNULL(@sHisTotalWinLossHKD,0)

		--計算殺數率
		SELECT @sHisWinLossRatio = CASE WHEN @sHisTotalRollingHKD <> 0 THEN (@sHisTotalWinLossHKD / @sHisTotalRollingHKD) ELSE 0 END --殺數率，精確到小數點后兩位

		IF @sLastInDateTime IS NULL
		BEGIN
			SET @sMsg = CONCAT(@sMsg,CHAR(13),CHAR(10),N'--暫未有--') --2018-02-22 如果沒有前行程，就直接顯示前行程暫未有
		END
		ELSE
		BEGIN
			SET @sMsg = CONCAT(@sMsg,CHAR(13),CHAR(10),
							   N'最後開工日: ', FORMAT(@sLastInDateTime,'yyyy-MM-dd'),CHAR(13),CHAR(10),
							   N'距離最後入場: ',DATEDIFF(DAY,@sLastInDateTime,@sCurInDateTime),N'天',CHAR(13),CHAR(10),
							   N'歷史最高本金: ',[dbo].[FormatNumber](@sHisMaxCapitalHKD/10000,2,0),N'萬 HKD',CHAR(13),CHAR(10),
							   N'歷史總輸贏: ', (CASE WHEN (@sHisTotalWinLossHKD >= 0) THEN CONCAT(IIF(@sHisTotalWinLossHKD = 0,'',N'上'),[dbo].[FormatNumber](@sHisTotalWinLossHKD/10000,2,0)) ELSE CONCAT(N'下',[dbo].[FormatNumber](ABS(@sHisTotalWinLossHKD)/10000,2,0)) END), N'萬 HKD',CHAR(13),CHAR(10),
							   N'歷史總轉碼: ', [dbo].[FormatNumber](@sHisTotalRollingHKD/10000,2,0),N'萬 HKD',CHAR(13),CHAR(10),
							   N'累計殺數率: ', [dbo].[FormatNumber] (@sHisWinLossRatio*100*(-1),2,0), N'%' --2018-02-27 老闆想以公司的角度去看,所以要乘-1
							   )
		END
	END
	ELSE IF @pInfoType = 'CurTripMsg' --行程簡報
	BEGIN
		IF NOT EXISTS(SELECT 1 FROM dbo.eTripDtl WHERE wTripRid = @pTripRid AND wStatus = 'A' AND wTableName = 'eMDContactNotes' AND ISNULL(wTableRid,0) <> 0)
		BEGIN
			SET @sMsg = CONCAT(N'<行程簡報>[*]',CHAR(13),CHAR(10),N'--暫未有--')
		END
		ELSE BEGIN
			IF(ISNULL(@pTableName,'') = '' OR ISNULL(@pTableRid,0) = 0)
			BEGIN
				SET @sMsg = N'<行程簡報>[*]'
			END
			ELSE
			BEGIN
				SELECT @sMsg = CONCAT(wContactRemark,IIF(ISNULL(mdcn.wOnSiteRemark,'') = '' OR ISNULL(mdcn.wContactRemark,'') = '','',CONCAT(CHAR(13),CHAR(10))),mdcn.wOnSiteRemark)
				FROM dbo.eMDContactNotes mdcn
				WHERE @pTableName = 'eMDContactNotes' AND mdcn.RowID = @pTableRid
			END
		END

		--SELECT @sContactRemarkStr = CONCAT(@sContactRemarkStr,CASE WHEN ISNULL(mdcn.wContactRemark,'') <> '' THEN CONCAT(CHAR(13),CHAR(10),mdcn.wContactRemark) ELSE '' END)
		--FROM dbo.eTripDtl td
		--INNER JOIN dbo.eRollTran rt ON rt.RowID = td.wTableRid AND td.wTableName = 'eRollTran'
		--INNER JOIN dbo.ePlaceNotifyTran pnt ON pnt.wRollTranRID = rt.RowID
		--INNER JOIN dbo.eMDContactNotes mdcn ON mdcn.wPlaceNotifyTranRid = pnt.RowID
		--WHERE td.wTripRid = @pTripRid 
	END
	ELSE IF @pInfoType = 'CompInfo' --禮遇
	BEGIN
		IF NOT EXISTS(SELECT 1 FROM dbo.eTripDtl WHERE wTripRid = @pTripRid AND wStatus = 'A' AND wTableName = 'eGift' AND ISNULL(wTableRid,0) <> 0)
		BEGIN
			SET @sMsg = CONCAT(N'<禮遇記錄>[*]',CHAR(13),CHAR(10),N'--暫未有--')
		END
		ELSE
		BEGIN
			IF(ISNULL(@pTableName,'') = '' OR ISNULL(@pTableRid,0) = 0)
			BEGIN
				SET @sMsg =  CONCAT(N'<禮遇記錄>[*]',CHAR(13),CHAR(10), N'即時: ') 
			END
			ELSE
			BEGIN
				SELECT @sMsg = CONCAT(N'類型: ', CONCAT(lu.wTitle,' - ',lus.wTitle), '[*]',CHAR(13),CHAR(10),
									   N'內容: ',gf.wRemark,CHAR(13),CHAR(10),
									   N'負責人: ',mu.wCName)
				FROM CRM.dbo.eGift gf
				LEFT JOIN CRM.dbo.mLookUp lu ON lu.wType = 'GIFT_TYPE' AND lu.wLangCd = 'zh-tw' AND lu.wStatus = 'A' AND lu.wCode = gf.wType
				LEFT JOIN CRM.dbo.mLookUp lus ON lus.wType = 'GIFT_SUB_TYPE' AND lus.wLangCd = 'zh-tw' AND lu.wStatus = 'A' AND lus.wCode = gf.wSubType
				LEFT JOIN dbo.mUsr mu ON mu.RowID = gf.wReqStaffRid
				WHERE @pTableName = 'eGift' AND gf.RowID = @pTableRid
			END
			--下面這部分是一次性Get出
			--SET @sMsg = CONCAT(N'<禮遇記錄>[*]',CHAR(13),CHAR(10), N'即時: ') 

			--INSERT INTO @sUpdateGift(wTypeCName, wRemark, wStaffCName)
			--SELECT CONCAT(lu.wTitle,' - ',lus.wTitle),gf.wRemark,mu.wCName
			--FROM dbo.eTripDtl td
			--INNER JOIN CRM.dbo.eGift gf ON gf.RowID = td.wTableRid 
			--LEFT JOIN CRM.dbo.mLookUp lu ON lu.wType = 'GIFT_TYPE' AND lu.wLangCd = 'zh-tw' AND lu.wStatus = 'A' AND lu.wCode = gf.wType
			--LEFT JOIN CRM.dbo.mLookUp lus ON lus.wType = 'GIFT_SUB_TYPE' AND lus.wLangCd = 'zh-tw' AND lu.wStatus = 'A' AND lus.wCode = gf.wSubType
			--LEFT JOIN dbo.mUsr mu ON mu.RowID = gf.wReqStaffRid
			--ORDER BY gf.wUpdDt

			--SET @sCteIndex = 1
			--SET @sCteCount = 0

			--SELECT @sCteCount = COUNT(1)
			--FROM @sUpdateGift uat

			--WHILE @sCteIndex <= @sCteCount
			--BEGIN
			--	SELECT @sMsg = CONCAT(@sMsg,IIF(@sCteIndex = 1,CONCAT(CHAR(13),CHAR(10)),CONCAT(CHAR(13),CHAR(10),CHAR(13),CHAR(10))),
			--						N'類型: ',ug.wTypeCName,CHAR(13),CHAR(10),
			--						N'內容: ',ug.wRemark,CHAR(13),CHAR(10),
			--						N'負責人: ',ug.wStaffCName)
			--	FROM @sUpdateGift ug
			--	WHERE ug.RowID = @sCteIndex

			--	SET @sCteIndex = @sCteIndex +1
			--END
		END

	END IF @pInfoType = 'Footer' --底層信息 
	BEGIN
		SET @sMsg = N'MD跟進人: '

		IF (SELECT COUNT(1) FROM dbo.mAgentFollow mf
			INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID
			INNER JOIN dbo.mDepartment d ON d.RowID = mf.wDeptRid
			WHERE mf.wAgentCodeIn = @pAgentCodeIn AND
				  mf.wStatus = 'A' AND
				  mfd.wStatus = 'A' AND
				  mfd.wIsMainInCharge = 'Y' AND
				  mfd.wYearMth = '' AND
				  d.wCode = 'DEVELOP') > 0
		BEGIN
			SELECT TOP 1 @sMsg = CASE WHEN ISNULL(mu.RowID,0) <> 0 THEN CONCAT(@sMsg,mu.wName + ' ',mu.wCName,CHAR(13),CHAR(10),N'電話: ',mu.wPrivateTel) ELSE CONCAT(@sMsg,CHAR(13),CHAR(10),N'--暫未有--') END
			FROM dbo.mAgentFollow mf
			INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID
			INNER JOIN dbo.mDepartment d ON d.RowID = mf.wDeptRid
			LEFT JOIN dbo.mUsr mu ON mu.RowID = mfd.wUsrRid
			WHERE mf.wAgentCodeIn = @pAgentCodeIn AND
				  mf.wStatus = 'A' AND
				  mfd.wStatus = 'A' AND
				  mfd.wIsMainInCharge = 'Y' AND
				  mfd.wYearMth = '' AND
				  d.wCode = 'DEVELOP'
		END
		ELSE BEGIN
			SET @sMsg = CONCAT(@sMsg,CHAR(13),CHAR(10),N'--暫未有--')
		END
    END

	RETURN ISNULL(@sMsg,'')
END
GO
