SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCustWinLoss_Gamblers_Trip] (
	/*
		版面：場面 玩家行程追蹤（OP#15883）

		exec spq.GetSMSCustWinLoss_Gamblers_Trip '10000000021364'
	*/
	@pRowID AS BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTripRid BIGINT,
			@sTripTypeStr NVARCHAR(10) = N'WALKIN',
			@sTripDateTimeFrameStr NVARCHAR(30),
			@sTripUpdateStr NVARCHAR(10),
			@sAgentCommentStr NVARCHAR(500)= N'無', --意見/投訴
			@sBookingTripInfo NVARCHAR(MAX), --預約行程
			@sPreTripMSg NVARCHAR(MAX), --前行程資訊
			@sCurTripMsg NVARCHAR(MAX), --行程簡報
			@sMDAgentFollowStr NVARCHAR(100) --MD跟進人和電話

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sStartDateTime DATETIME2(7), --行程開始時間
			@sEndDateTime DATETIME2(7), --行程結束時間
			@sAgentCodeIn VARCHAR(14),--戶口編號
			@sLastInDateTime DATETIME2(7), --最後開工日
			@sCurInDateTime DATETIME2(7), --當前轉碼卡入場時間
			@sHisMaxCapitalHKD DECIMAL(22,4), --歷史最高本金
			@sHisTotalWinLossHKD DECIMAL(22,4), --歷史總輸贏數
			@sHisTotalRollingHKD DECIMAL(22,4), --歷史總轉碼數
			@sHisWinLossRatio DECIMAL(22,4), --累計殺數率
			@sHisLastCompCName NVARCHAR(30), --最後入場場館
			@sRollTranRID BIGINT, --轉碼卡RowID
		    @sCteIndex INT = 1,
			@sCteCount INT = 0;

	DECLARE @sCurrList TABLE (
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)
	INSERT INTO @sCurrList
	        ( wCurrCode ,
	          wCName ,
	          wEName ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRate_Mth ,
	          wFxRateDivide_Mth ,
	          wToCurrCode ,
	          wCurrCodeAvailable
	        )
	SELECT wCurrCode ,
	          wCName ,
	          wEName ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRate_Mth ,
	          wFxRateDivide_Mth ,
	          wToCurrCode ,
	          wCurrCodeAvailable 
	FROM dbo.fnGetCurrList_All('','HKD','','')

    DECLARE @sTempBookingTripInfo TABLE(
		RowID BIGINT IDENTITY(1,1),
		wType VARCHAR(20), --STAY(住), TRAVEL(行), ENTERTAINMENT(樂), DINE(食), SHOPPING(購)
		wTypeIndex INT, --類型索引,因為需要先排序類型再排序日期
		wDateTime DATETIME2(7), --預定的日期
		wMsg NVARCHAR(MAX) --信息
	)

	DECLARE @sTempCurTripMsg TABLE(
		wRowNum INT,
		wDateTime DATETIME2(7), --預定的日期
		wMsg NVARCHAR(MAX) --信息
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

	CREATE TABLE #TempRollTran(
		RowID BIGINT,
		wTranNo VARCHAR(14),
		wInDateTime DATETIME2(7),
		wTotalCapitalHKD NUMERIC(22,4),
		wCompNo INT
	)
	
	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wRealStartTime, wRealEndTime, wCompNo
		FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wRollTranNo, wRealStartTime, wRealEndTime, wCompNo
		FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
	),cteAllRollTran AS
	(
		SELECT RowID, wAgentCodeIn, wInDateTime, wRolling, wCompNo, wCageCodeIn, wFxRate, wTranNo, wPeriodCodeIn
		FROM arch.vwRollTran WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wInDateTime, wRolling, wCompNo, wCageCodeIn, wFxRate, wTranNo, wPeriodCodeIn
		FROM dbo.eRollTran WITH (NOLOCK)
	),cteAllTrip AS(
		SELECT RowID, wAgentCodeIn, wLocationGrp, wStartDateTime, wEndDateTime, wStatus, wType
		FROM arch.vwTrip WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wLocationGrp, wStartDateTime, wEndDateTime, wStatus, wType
		FROM dbo.eTrip WITH (NOLOCK)
	)

	SELECT @sTripRid = at.RowID,
		   @sRollTranRID = art.RowID,
		   @sAgentCodeIn = art.wAgentCodeIn,
		   @sStartDateTime = ISNULL(at.wStartDateTime,acwt.wRealStartTime),
		   @sEndDateTime = ISNULL(at.wEndDateTime,@sNow),
	       @sTripDateTimeFrameStr = CONCAT(FORMAT(at.wStartDateTime,'yyyy-MM-dd'),N' 至 ',FORMAT(at.wEndDateTime,'yyyy-MM-dd')), 
		   @sTripTypeStr = IIF(ISNULL(at.RowID,0) > 0,IIF(at.wType = 'BOOKING',N'預約','WALKIN'),N'WALKIN')
	FROM cteAllCustWinLossTran acwt
	LEFT JOIN cteAllRollTran art ON art.wTranNo = acwt.wRollTranNo
	LEFT JOIN dbo.mCompany mc ON mc.wCompNo = art.wCompNo
	LEFT JOIN cteAllTrip at ON at.wAgentCodeIn = art.wAgentCodeIn AND at.wLocationGrp = mc.wLocationGrp AND (acwt.wRealStartTime BETWEEN at.wStartDateTime AND at.wEndDateTime) AND at.wStatus <> 'T'
	WHERE acwt.RowID = @pRowID

	--投訴和意見
	SELECT @sAgentCommentStr = ISNULL(STUFF((
											SELECT ',' + c.wComplainantTitle 
											FROM CRM.dbo.eComplaint c 
											WHERE c.wAgentCodeIn = @sAgentCodeIn AND 
													c.wStatus = 'A' AND 
													(c.wTranDt >= @sStartDateTime) AND 
													(c.wTranDt <= @sEndDateTime) AND
                                                    c.wComplaintStatus != 'CANCEL'
											FOR XML PATH('')),1,1,''),N'無') 
	
	--預約行程
	--[住]
		--星際酒店 (禮遇)
		--房號 : 1234 (豪華客房 - 雙床)
		--入住 : 2017-07-12
		--退房 : 2017-07-16
		--客人 : 陳大文, 黃小文
		;WITH cteHotelRoom AS(
			SELECT hci.wBookingDate, CONCAT(hotel.wName,IIF(eg.wRefTableRid IS NULL,'',N' (禮遇)'),CHAR(13),CHAR(10),
											N'房號: ',room.wRoomNo,IIF(ISNULL(hr.wName,'') = '','',CONCAT(' (',hr.wName,')')),CHAR(13),CHAR(10),
											N'入住: ',FORMAT(room.wStartDate,'yyyy-MM-dd'),CHAR(13),CHAR(10),
											N'退房: ',FORMAT(room.wEndtDate,'yyyy-MM-dd'),CHAR(13),CHAR(10),
											N'客人: ', p.wCustomer) AS wMsg
			FROM CRM.dbo.eBooking AS eb
			INNER JOIN  CRM.dbo.eBookingRoom AS room ON room.wBookingRid = eb.RowID
			LEFT JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = room.RowID AND hci.wStatus = 'A'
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
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					hci.wBookingDate BETWEEN @sStartDateTime AND @sEndDateTime AND
					room.wStatus = 'A' 
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'STAY',1, hr.wBookingDate, wMsg
		FROM cteHotelRoom hr

	--行
		--車務
		--[行]
		--車號: {車名} {車牌號碼}
		--地點: {途經地點}
		--時間: {預訂時間}
		--客人 : {入住客人名稱} {上車人數}
		;WITH cteLimoOrder AS(
			SELECT lo.wServiceTime,
					CONCAT(N'車號: ',lo.wPlateNo, CHAR(13),CHAR(10),
							N'地點: ',REPLACE(STUFF((SELECT ',' + lod.wCheckpointTitle  FROM dbo.eLimoOrderDtl lod WHERE lod.wLimoOrderRid = lo.RowID FOR XML PATH('')),1,1,''),',',' > '),CHAR(13),CHAR(10),
							N'時間: ',FORMAT(lo.wServiceTime,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
							N'客人: ',lo.wPassengerLst, ' (',ISNULL(lo.wNumPassengers,0),N'人',')') AS wMsg
			FROM dbo.eLimoOrder lo
			WHERE lo.wAgentCodeIn = @sAgentCodeIn AND
					lo.wServiceTime BETWEEN @sStartDateTime AND @sEndDateTime AND
					lo.wStatus NOT IN ('CANCELLED','FAILED')
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL', 2, lo.wServiceTime, lo.wMsg
		FROM cteLimoOrder lo
			

		--飛機票（因為有多條航線，所以全部都打*）
		--[行]
		--飛機航班 : 澳門航空 - NX1234
		--地點 : 澳門國際機場 - T1 > 馬尼拉國際機場 - T1
		--航班時間 : 2017-10-10 12:00 - 2017-10-10 15:00
		--客人 : 陳大文, 黃小文
		;WITH cteAirTicket AS(
			SELECT
					lu.wTitle AS wAirlineName,     -- 航空公司
					rout.wDepartFlightNo AS wFlightNo,   -- 航班
					ap1.wName AS wDepartureAirportName,   -- 出發機場
					rout.wDepartureTerminal AS wDepartureTerminal, --出發航站樓
					ap2.wName AS wArrivalAirportName,   -- 到達機場
					rout.wArrivalTerminal AS wArrivalTerminal, --到達航站樓
					rout.wTakeOffDt AS wStartDateTime,   -- 出發時間
					rout.wArrivalDt AS wEndDateTime,    -- 到過時間
					p.wCustomer  AS wCustomerName  -- 客人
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
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					rout.wTakeOffDt BETWEEN @sStartDateTime AND @sEndDateTime AND
					air.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF') AND
					air.wStatus = 'A' 
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL', 2, ar.wStartDateTime, 
				CONCAT(N'飛機航班: ',ar.wAirlineName,' - ',ar.wFlightNo,CHAR(13),CHAR(10),
						N'地點: ',ar.wDepartureAirportName,' - ',ar.wDepartureTerminal,' > ',ar.wArrivalAirportName,' - ',ar.wArrivalTerminal,CHAR(13),CHAR(10),
						N'航班時間: ',FORMAT(ar.wStartDateTime,'yyyy-MM-dd HH:mm'),' - ',FORMAT(ar.wEndDateTime,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
						N'客人: ',ar.wCustomerName)
		FROM cteAirTicket ar

		--流動登機服務
		--[行]
		--服務 : 流動登機
		--到達G15/G16時間 : 2017-10-10 12:00
		--客人 : 陳大文, 黃小文
		;WITH cteBookingCheckInService AS(
			SELECT cis.wArrivalTimeToG15nG16,
					CONCAT(N'服務: 流動登機',CHAR(13),CHAR(10),
							N'到達G15/G16時間: ',FORMAT(cis.wArrivalTimeToG15nG16,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
							N'客人: ', p.wCustomer) AS wMsg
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
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					cis.wArrivalTimeToG15nG16 BETWEEN @sStartDateTime AND @sEndDateTime AND
					cis.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF')
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL', 2, bcis.wArrivalTimeToG15nG16, bcis.wMsg
		FROM cteBookingCheckInService bcis

		--機場貴賓服務
		--[行]
		--地點 : 澳門國際機場 > 馬尼拉國際機場
		--服務 : 接機
		--時間 : 2017-10-10 15:00
		--客人 : 陳大文, 黃小文
		;WITH cteBookingPickUpService AS(
			SELECT ps.wApplyDt,
					CONCAT(N'地點: ',da.wName, ' > ',aa.wName,CHAR(13),CHAR(10), --地點(if 服務 = 接機 then 地點 = 目的地 else 地點 = 出發地）
							N'服務: ',CASE ps.wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' Then N'送機' WHEN 'EC' THEN N'快速通關' ELSE '' END,CHAR(13),CHAR(10),
							N'時間: ',FORMAT(ps.wApplyDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
							N'客人: ', p.wCustomer) AS wMsg
			FROM CRM.dbo.eBooking AS eb
			LEFT JOIN CRM.dbo.eBookingPickUpService AS ps ON ps.wBookingRid = eb.RowID
			LEFT JOIN ( SELECT RowID,  wCName AS wName FROM CRM.dbo.mAirport ) AS da ON da.RowID =ps.wDepartAirport
			LEFT JOIN ( SELECT RowID, wCName AS wName FROM CRM.dbo.mAirport ) AS aa ON aa.RowID = ps.wDestination
			LEFT JOIN(
				SELECT
					a.wBookingRid,
					wCustomer = STUFF(
						(SELECT '， ' + p.wCName
						FROM CRM.dbo.ePassengerDetails pd
						INNER JOIN CRM.dbo.mPerson p ON pd.wPersonRid = p.RowID
						WHERE pd.wBookingRid = a.wBookingRid
						FOR XML PATH(''),TYPE).value('text()[1]','nvarchar(max)'),1,2,N'')
				FROM CRM.dbo.ePassengerDetails AS a
				GROUP BY a.wBookingRid
			) AS p ON p.wBookingRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					ps.wApplyDt BETWEEN @sStartDateTime AND @sEndDateTime AND
					ps.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF')
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL', 2, bpus.wApplyDt, bpus.wMsg
		FROM cteBookingPickUpService bpus

		--船票
		--[行]
		--渡船航班時間 : 2017-10-10 23:00
		--地點 : 澳門港澳碼頭 > 香港上環碼頭
		--客人 :  陳大文, 黃小文
		;WITH cteBookingFerry AS( 
			SELECT bf.wDepartDt,
					CONCAT(N'渡船航班時間: ',FORMAT(bf.wDepartDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
							N'地點: ',rout.wRouteTitle,CHAR(13),CHAR(10),
							N'客人: ', p.wCustomer) AS wMsg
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
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					bf.wDepartDt BETWEEN @sStartDateTime AND @sEndDateTime AND
					bf.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF')
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL', 2, bf.wDepartDt, bf.wMsg
		FROM cteBookingFerry bf

		--直升機
		--[行]
		--直昇機航班時間: 2017-10-11 08:00
		--地點 : 香港上環碼頭 > 蛇口碼頭
		--客人 : 陳大文, 黃小文
		;WITH cteBookingHeli AS(
			SELECT heli.wDepartDt,
					CONCAT(N'直升機航班時間: ',FORMAT(heli.wDepartDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10), 
							N'地點: ',rout.wRouteTitle,CHAR(13),CHAR(10),
							N'客人: ', p.wCustomer) AS wMsg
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
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					heli.wDepartDt BETWEEN @sStartDateTime AND @sEndDateTime AND
					heli.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF') 
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL', 2, bh.wDepartDt, bh.wMsg
		FROM cteBookingHeli bh

		--私人飛機
		--[行]
		--飛機航班 : 澳門航空 - NX1234
		--地點 : 澳門國際機場 - T1 > 馬尼拉國際機場 - T1
		--航班時間 : 2017-10-10 12:00 - 2017-10-10 15:00
		--客人 : 陳大文, 黃小文
		;WITH cteBookingPrivatePlane AS(
			SELECT rout.wTakeOffDt, 
					CONCAT(N'飛機航班: ',eb.wRefNo,CHAR(13),CHAR(10),
							N'地點: ',ap1.wName,' > ', ap2.wName,CHAR(13),CHAR(10),
							N'航班時間: ',FORMAT(rout.wTakeOffDt,'yyyy-MM-dd HH:mm'),' - ',FORMAT(rout.wArrivalDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
							N'客人: ', p.wCustomer) AS wMsg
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
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					rout.wTakeOffDt BETWEEN @sStartDateTime AND @sEndDateTime AND
					pp.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF')
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL', 2, bpp.wTakeOffDt, bpp.wMsg
		FROM cteBookingPrivatePlane bpp

		--導遊服務
		--[行]
		--服務 : 導遊服務
		--地點 : 馬尼拉國際機場
		--時間: 2017-10-12 12:00
		--客人 : 陳大文, 黃小文
		;WITH cteBookingTourGuide AS(
			SELECT tour.wStartDt,
					CONCAT(N'服務: 導遊服務',CHAR(13),CHAR(10),
							N'地點: ',region.wTitle,CHAR(13),CHAR(10),
							N'時間: ',FORMAT(tour.wStartDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
							N'客人: ', p.wCustomer) AS wMsg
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
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					tour.wStartDt BETWEEN @sStartDateTime AND @sEndDateTime AND
					tour.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF')
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL', 2, btg.wStartDt, btg.wMsg
		FROM cteBookingTourGuide btg

	--樂
		;WITH cteBookingShow AS(
			SELECT bs.wShowDt,
					CONCAT(N'門票內容: ',ms.wName,CHAR(13),CHAR(10),
							N'時間: ',FORMAT(bs.wShowDt,'yyyy-MM-dd HH:mm')) AS wMsg
			FROM CRM.dbo.eBooking AS eb
			INNER JOIN CRM.dbo.eBookingShow AS bs ON bs.wBookingRid = eb.RowID
			LEFT JOIN CRM.dbo.mShow AS ms ON ms.RowID = bs.wShowRid
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					bs.wShowDt BETWEEN @sStartDateTime AND @sEndDateTime AND
					bs.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF')
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'ENTERTAINMENT', 3, bs.wShowDt, bs.wMsg
		FROM cteBookingShow bs

	--食
		;WITH cteBookingRestaurant AS(
			SELECT br.wBookingDt,
					CONCAT(N'餐廳: ',mr.wName,CHAR(13),CHAR(10),
							N'用餐時間: ',FORMAT(br.wBookingDt,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
							N'客人數: ',br.wNoOfPpl,N'位') AS wMsg
			FROM CRM.dbo.eBooking AS eb
			INNER JOIN CRM.dbo.eBookingRestaurant AS br ON br.wBookingRid = eb.RowID
			LEFT JOIN CRM.dbo.mRestaurant AS mr ON mr.RowID = br.wRestaurantRid
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND
					br.wBookingDt BETWEEN @sStartDateTime AND @sEndDateTime AND
					br.wBookingStatus NOT IN ('CL', 'DL', 'UQ', 'RF')
		)
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'DINE', 4, br.wBookingDt, br.wMsg
		FROM cteBookingRestaurant br
	--購(在下面eTripCustomActivity)

	--住，行，樂，食，購  都有可能
	INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
	SELECT eaa.wExpCategory, CASE eaa.wExpCategory WHEN 'STAY' THEN 1
													WHEN 'TRAVEL' THEN 2
													WHEN 'ENTERTAINMENT' THEN 3
													WHEN 'DINE' THEN 4
													WHEN 'SHOPPING' THEN 5
													ELSE 6 END, eaa.wStartDateTime, 
			CONCAT(N'内容: ',etca.wActivityTitle, CHAR(13),CHAR(10),
										N'時間: ',FORMAT(eaa.wStartDateTime,'yyyy-MM-dd HH:mm'),' - ',FORMAT(eaa.wEndDateTime ,'yyyy-MM-dd HH:mm'),CHAR(13),CHAR(10),
										N'詳情: ',etca.wRemark)
			   
	FROM dbo.eTripCustomActivity etca
	INNER JOIN dbo.eAgentActivities eaa
		ON eaa.wTableName = 'eTripCustomActivity'
			AND eaa.wTableRid = etca.RowID
	WHERE eaa.wStartDateTime BETWEEN @sStartDateTime AND @sEndDateTime AND
			eaa.wAgentCodeIn = @sAgentCodeIn AND
			eaa.wStatus = 'A' 

	IF (SELECT COUNT(1) FROM @sTempBookingTripInfo WHERE wType = 'STAY') > 0
	BEGIN
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'STAY','1','9999-12-31 00:00:00.0000000',N'[住]'
	END

	IF (SELECT COUNT(1) FROM @sTempBookingTripInfo WHERE wType = 'TRAVEL') > 0
	BEGIN
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'TRAVEL','2','9999-12-31 00:00:00.0000000',N'[行]'
	END

	IF (SELECT COUNT(1) FROM @sTempBookingTripInfo WHERE wType = 'ENTERTAINMENT') > 0
	BEGIN
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'ENTERTAINMENT','3','9999-12-31 00:00:00.0000000',N'[樂]'
	END

	IF (SELECT COUNT(1) FROM @sTempBookingTripInfo WHERE wType = 'DINE') > 0
	BEGIN
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'DINE','4','9999-12-31 00:00:00.0000000',N'[食]'
	END

	IF (SELECT COUNT(1) FROM @sTempBookingTripInfo WHERE wType = 'SHOPPING') > 0
	BEGIN
		INSERT INTO @sTempBookingTripInfo(wType, wTypeIndex, wDateTime, wMsg)
		SELECT 'SHOPPING','5','9999-12-31 00:00:00.0000000',N'[購]'
	END

	IF (SELECT COUNT(1) FROM @sTempBookingTripInfo) > 0
	BEGIN
		SET @sBookingTripInfo = N'<預約行程>'

		;WITH cteData AS(
			SELECT ROW_NUMBER() OVER(ORDER BY tbti.wTypeIndex, tbti.wDateTime DESC) AS wRowNum, --sql的在直接拼接字符串的時候,用Order by是有問題的,所以先用ROW_NUMBER
					tbti.wType,
					tbti.wTypeIndex,
					tbti.wDateTime,
					tbti.wMsg
			FROM @sTempBookingTripInfo tbti
		),cteMaxDateTimeData AS(
			SELECT cd.wTypeIndex, MIN(cd.wRowNum) AS wMinRowNum
			FROM cteData cd
			WHERE cd.wDateTime <> '9999-12-31 00:00:00.0000000'
			GROUP BY cd.wTypeIndex
		),cteMsgData AS(
			SELECT cd.wRowNum, CONCAT(IIF(cd.wRowNum = mdtd.wMinRowNum OR cd.wRowNum = 1,CONCAT(CHAR(13),CHAR(10)),CONCAT(CHAR(13),CHAR(10),CHAR(13),CHAR(10))),cd.wMsg) AS wMsg
			FROM cteData cd
			INNER JOIN cteMaxDateTimeData mdtd ON mdtd.wTypeIndex = cd.wTypeIndex
		)
		SELECT @sBookingTripInfo = CONCAT(@sBookingTripInfo,cd.wMsg)
		FROM cteMsgData cd
		ORDER BY cd.wRowNum
	END
	ELSE
	BEGIN
		SET @sBookingTripInfo = CONCAT(N'<預約行程>',CHAR(13),CHAR(10),N'--暫未有--')
	END


	--前行程資訊
	;WITH cteCurTripRollTran AS
	(
		SELECT rt.RowID
		FROM dbo.eTripDtl td
		INNER JOIN dbo.eCustWinLossTran cwt ON cwt.RowID = td.wTableRid
		LEFT JOIN dbo.eRollTran rt ON rt.wTranNo = cwt.wRollTranNo
		WHERE td.wTripRid = @sTripRid AND
				td.wTableName = 'eCustWinLossTran' AND
				td.wStatus = 'A'
	),cteAllRollTran AS
	(
		SELECT ert.wTranNo,ert.wInDateTime,SUM(ertd.wRollingHKD) AS wTotalCapitalHKD, ert.RowID, ert.wCompNo
		FROM dbo.eRollTran ert
		INNER JOIN dbo.eRollTranDtl ertd ON ertd.wTranNo = ert.wTranNo
		LEFT JOIN cteCurTripRollTran ctrt ON ctrt.RowID = ert.RowID
		WHERE ert.wAgentCodeIn = @sAgentCodeIn AND ISNULL(ert.wShowType,'') IN ('','BX','E') AND ertd.wSetType = 'KEY' AND ctrt.RowID IS NULL AND ert.RowID <> @sRollTranRID
		GROUP BY ert.wTranNo,ert.wInDateTime,ert.RowID, ert.wCompNo
		UNION ALL
		SELECT vrt.wTranNo,vrt.wInDateTime,SUM(vrtd.wRollingHKD) AS wTotalCapitalHKD, vrt.RowID, vrt.wCompNo
		FROM arch.vwRollTran vrt 
		INNER JOIN arch.vwRollTranDtl vrtd ON vrtd.wTranNo = vrt.wTranNo
		LEFT JOIN cteCurTripRollTran ctrt ON ctrt.RowID = vrt.RowID
		WHERE vrt.wAgentCodeIn = @sAgentCodeIn AND ISNULL(vrt.wShowType,'') IN ('','BX','E') AND vrtd.wSetType = 'KEY' AND ctrt.RowID IS NULL AND vrt.RowID <> @sRollTranRID
		GROUP BY vrt.wTranNo,vrt.wInDateTime, vrt.RowID, vrt.wCompNo
	)
	INSERT INTO #tempRollTran (RowID, wTranNo, wInDateTime, wTotalCapitalHKD, wCompNo)
	SELECT ar.RowID, ar.wTranNo, ar.wInDateTime, ar.wTotalCapitalHKD, ar.wCompNo
	FROM cteAllRollTran ar

	--begin 歷史最高本金 和 最後開工日
	SELECT @sHisMaxCapitalHKD = MAX(r.wTotalCapitalHKD), @sLastInDateTime = MAX(r.wInDateTime) 
	FROM #tempRollTran r

	IF @sLastInDateTime IS NOT NULL
	BEGIN
		SELECT @sHisLastCompCName = mc.wCName
		FROM #tempRollTran r
		LEFT JOIN dbo.mCompany mc ON mc.wCompNo = r.wCompNo
		WHERE r.wInDateTime = @sLastInDateTime
	END

	--SELECT @sCurInDateTime = MAX(wInDateTime)
	--FROM dbo.eTripDtl td
	--INNER JOIN dbo.eRollTran rt ON rt.RowID = td.wTripRid
	--WHERE td.wTripRid = @pTripRid AND td.wStatus = 'A'
	SELECT @sCurInDateTime = GETDATE()
	--end 歷史最高本金 和 最後開工日

	--begin 計算歷史總輸贏數和歷史總上下數（需要減掉當前trip的轉碼卡的信息）
	SELECT @sHisTotalRollingHKD = SUM(wRollingAPlayHKD + wRollingBPlayHKD), @sHisTotalWinLossHKD = SUM(wWinLossAPlayHKD + wWinLossBPlayHKD) --歷史總轉碼和 歷史總輸贏
	FROM dbo.mAgentBalRollingDay 
	WHERE wAgentCodeIn = @sAgentCodeIn

	;WITH cteCurrTripRollTran AS(
		SELECT (rt.wRolling * c.wFxRate) AS wRollingHKD,(rt.wWinLoss * c.wFxRate) AS wWinLossHKD
		FROM dbo.eTripDtl td
		INNER JOIN dbo.eCustWinLossTran cwt ON cwt.RowID = td.wTableRid
		INNER JOIN dbo.eRollTran rt ON rt.wTranNo = cwt.wRollTranNo
		INNER JOIN @sCurrList c ON c.wCurrCode = rt.wCurrCode 
		WHERE td.wTripRid = @sTripRid AND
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
		SET @sPreTripMSg = CONCAT(N'<前行程資訊>',CHAR(13),CHAR(10),N'--暫未有--') --2018-02-22 如果沒有前行程，就直接顯示前行程暫未有
	END
	ELSE
	BEGIN
		SET @sPreTripMSg = CONCAT(N'<前行程資訊>',CHAR(13),CHAR(10),
						N'最後開工日: ', FORMAT(@sLastInDateTime,'yyyy-MM-dd'),CHAR(13),CHAR(10),
						N'距離最後入場: ',DATEDIFF(DAY,@sLastInDateTime,@sCurInDateTime),N'天',CHAR(13),CHAR(10),
						N'最後入場場館: ',@sHisLastCompCName,CHAR(13),CHAR(10), --2018-03-05 R#44867,OP#17022 Feature SunPeople新玩家行程訊息優化
						N'歷史最高本金: ',[dbo].[FormatNumber](@sHisMaxCapitalHKD/10000,2,0),N'萬 HKD',CHAR(13),CHAR(10),
						N'歷史總輸贏: ', (CASE WHEN (@sHisTotalWinLossHKD >= 0) THEN CONCAT(IIF(@sHisTotalWinLossHKD = 0,'',N'上'),[dbo].[FormatNumber](@sHisTotalWinLossHKD/10000,2,0)) ELSE CONCAT(N'下',[dbo].[FormatNumber](ABS(@sHisTotalWinLossHKD)/10000,2,0)) END), N'萬 HKD',CHAR(13),CHAR(10),
						N'歷史總轉碼: ', [dbo].[FormatNumber](@sHisTotalRollingHKD/10000,2,0),N'萬 HKD',CHAR(13),CHAR(10),
						N'累計殺數率: ', [dbo].[FormatNumber] (@sHisWinLossRatio*100*(-1),2,0), N'%' --2018-02-27 老闆想以公司的角度去看,所以要乘-1
						)
	END
	

	--行程簡報
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sStartDateTime)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sStartDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTran AS (
		SELECT RowID,wTranNo,wAgentCodeIn FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		SELECT RowID,wTranNo,wAgentCodeIn FROM dbo.eRollTran WITH (NOLOCK)
	)
	INSERT INTO @sTempCurTripMsg(wRowNum,wDateTime, wMsg)
	SELECT ROW_NUMBER() OVER(ORDER BY mdcn.wUpdDt DESC) AS wRowNum, mdcn.wUpdDt,
			CONCAT(wContactRemark,IIF(ISNULL(mdcn.wOnSiteRemark,'') = '' OR ISNULL(mdcn.wContactRemark,'') = '','',CONCAT(CHAR(13),CHAR(10))),mdcn.wOnSiteRemark) AS Msg
	FROM cteAllRollTran AS rt
	INNER JOIN dbo.eMDContactNotes mdcn ON mdcn.wRollTranNo = rt.wTranNo
	WHERE rt.wAgentCodeIn = @sAgentCodeIn AND
			mdcn.wUpdDt BETWEEN @sStartDateTime AND @sEndDateTime

	IF (SELECT COUNT(1) FROM @sTempCurTripMsg) > 0
	BEGIN
		SET @sCurTripMsg = N'<行程簡報>'
		SELECT @sCurTripMsg = CONCAT(@sCurTripMsg,CHAR(13),CHAR(10),cd.wMsg)
		FROM @sTempCurTripMsg cd
		ORDER BY cd.wRowNum
	END
	ELSE
	BEGIN
		SET @sCurTripMsg = CONCAT(N'<行程簡報>',CHAR(13),CHAR(10),N'--暫未有--')
	END		
	
	--MD跟進人和電話
	SET @sMDAgentFollowStr = N'MD跟進人: '
	IF (SELECT COUNT(1) FROM dbo.mAgentFollow mf
		INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID
		INNER JOIN dbo.mDepartment d ON d.RowID = mf.wDeptRid
		WHERE mf.wAgentCodeIn = @sAgentCodeIn AND
				mf.wStatus = 'A' AND
				mfd.wStatus = 'A' AND
				mfd.wIsMainInCharge = 'Y' AND
				mfd.wYearMth = '' AND
				d.wCode = 'DEVELOP') > 0
	BEGIN
		SELECT TOP 1 @sMDAgentFollowStr = CASE WHEN ISNULL(mu.RowID,0) <> 0 THEN CONCAT(@sMDAgentFollowStr,mu.wName + ' ',mu.wCName,'(user://',(mu.wUsrId),')',CHAR(13),CHAR(10),N'電話: ',mu.wPrivateTel) ELSE CONCAT(@sMDAgentFollowStr,CHAR(13),CHAR(10),N'--暫未有--') END
		FROM dbo.mAgentFollow mf
		INNER JOIN dbo.mAgentFollowDtl mfd ON mfd.wAgentFollowRid = mf.RowID
		INNER JOIN dbo.mDepartment d ON d.RowID = mf.wDeptRid
		LEFT JOIN dbo.mUsr mu ON mu.RowID = mfd.wUsrRid
		WHERE mf.wAgentCodeIn = @sAgentCodeIn AND
				mf.wStatus = 'A' AND
				mfd.wStatus = 'A' AND
				mfd.wIsMainInCharge = 'Y' AND
				mfd.wYearMth = '' AND
				d.wCode = 'DEVELOP'
	END
	ELSE BEGIN
		SET @sMDAgentFollowStr = CONCAT(@sMDAgentFollowStr,CHAR(13),CHAR(10),N'--暫未有--')
	END
	
	IF(SELECT COUNT(1) FROM @sTempBookingTripInfo) > 0
	BEGIN
		SET @sTripUpdateStr = N'[行]'
    END

	IF(SELECT COUNT(1) FROM @sTempCurTripMsg) > 0
	BEGIN
	    SET @sTripUpdateStr =CONCAT(@sTripUpdateStr,IIF(ISNULL(@sTripUpdateStr,'') = '',N'簡',N' | [簡]')) 
	END

	SELECT ISNULL(@sTripRid,0) AS wTripRid, @sTripTypeStr AS wTripTypeStr, 
		   @sTripDateTimeFrameStr AS wTripDateTimeFrameStr,
		   @sTripUpdateStr AS wTripUpdateStr, @sAgentCommentStr AS wAgentCommentStr, 
		   @sBookingTripInfo AS wBookingTripInfo, @sPreTripMsg AS wPreTripMsg,
		   @sCurTripMsg AS wCurTripMsg,@sMDAgentFollowStr AS wMDAgentFollowStr

	IF object_id('tempdb..#TempRollTran') IS NOT NULL
		DROP TABLE #TempRollTran	
END
GO
