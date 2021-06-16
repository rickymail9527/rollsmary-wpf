SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTripSMSMsgFromTrace]
(
	/*
		版面：根據eTripSMSTrace獲取完整的SMS
	*/
	@pTripRid			 BIGINT
)
AS
BEGIN
	DECLARE @sSendTripSMSTimeSpan INT = 600,  --默認10分鐘 即 600 秒
			@sCteIndex INT = 1,
			@sCteCount INT = 0,
			@sCurTripRid BIGINT,
			@sCurAgentCodeIn VARCHAR(14),
			@sCurTelSMS VARCHAR(200),
			@sCurSMSMsg NVARCHAR(MAX),
			@sCurIsBookingTripInfoNext_Priority INT = 0

	DECLARE @sTripSMSTraceData TABLE(
		wRowNum INT,
		wTripRid BIGINT
	)

	DECLARE @sTripInfoTypeMinPriority TABLE(
		wTripRid BIGINT,
		wInfoType VARCHAR(50),
		wMinPriority INT
	)

	DECLARE @sTripIsShowInfoType TABLE(
		wInfoType VARCHAR(50)
	)
	
	DECLARE @sRtnData TABLE(
		wTripRid BIGINT,
		wAgentCodeIn VARCHAR(14),
		wTelSMS VARCHAR(200),
		wSMSMsg NVARCHAR(MAX)
	)

	SELECT @sSendTripSMSTimeSpan = ISNULL(CAST(st.wValue AS INT),600) --默認10分鐘 即 600 秒
	FROM dbo.mSysTable st
	WHERE st.wItemCode = 'MD_TRIP_SMS_TIMESPAN'

	INSERT INTO @sTripSMSTraceData(wRowNum,wTripRid)
	SELECT ROW_NUMBER() OVER(ORDER BY tst.wTripRid),tst.wTripRid 
	FROM dbo.eTripSMSTrace tst
	--LEFT JOIN RollsMary_Sync.dbo.eAPILog lg ON lg.wQueueType = 'CRM_SMS' AND lg.wReferRID = tst.wTripRid AND lg.wStatus = 'O' AND lg.wFailCnt < 10
	WHERE tst.wIsNew = 'Y' AND
			(tst.wTripRid = @pTripRid OR ISNULL(@pTripRid,0) = 0) --AND
			--lg.RowID IS NULL
	GROUP BY tst.wTripRid
	HAVING DATEDIFF(SECOND,MAX(tst.wUpdDt),GETDATE()) > @sSendTripSMSTimeSpan

	SELECT @sCteCount = COUNT(1) FROM @sTripSMSTraceData
	WHILE @sCteIndex <= @sCteCount
	BEGIN
		SELECT @sCurTripRid = wTripRid,@sCurAgentCodeIn = t.wAgentCodeIn,@sCurTelSMS = ma.wTelSMS
		FROM @sTripSMSTraceData tstd
		LEFT JOIN dbo.eTrip t ON t.RowID = tstd.wTripRid
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = t.wAgentCodeIn
		WHERE wRowNum = @sCteIndex

		--因為行程類型、戶口信息、跟進人,在添加行程后就沒有觸發,因為考慮到這些信息改的地方太多,就不用Process去call,在get的時候發現不同就update
		IF EXISTS(SELECT 1
				  FROM dbo.eTripSMSTrace tst
				  WHERE tst.wTripRid = @sCurTripRid AND
						tst.wInfoType = 'HeaderEnd' AND
						tst.wMsg <> dbo.fnGetTripSMSMsg(@sCurAgentCodeIn,@sCurTripRid,'','HeaderEnd',NULL,NULL))
		BEGIN
			UPDATE tst
			SET tst.wMsg = dbo.fnGetTripSMSMsg(@sCurAgentCodeIn,@sCurTripRid,'','HeaderEnd',NULL,NULL)
			FROM dbo.eTripSMSTrace tst
			WHERE tst.wTripRid = @sCurTripRid AND
				  tst.wInfoType = 'HeaderEnd'
		END

		IF EXISTS(SELECT 1
				  FROM dbo.eTripSMSTrace tst
				  WHERE tst.wTripRid = @sCurTripRid AND
						tst.wInfoType = 'AgentInfo' AND
						tst.wMsg <> dbo.fnGetTripSMSMsg(@sCurAgentCodeIn,@sCurTripRid,'','AgentInfo',NULL,NULL))
		BEGIN
			UPDATE tst
			SET tst.wMsg = dbo.fnGetTripSMSMsg(@sCurAgentCodeIn,@sCurTripRid,'','AgentInfo',NULL,NULL)
			FROM dbo.eTripSMSTrace tst
			WHERE tst.wTripRid = @sCurTripRid AND
				  tst.wInfoType = 'AgentInfo'
		END

		IF EXISTS(SELECT 1
				  FROM dbo.eTripSMSTrace tst
				  WHERE tst.wTripRid = @sCurTripRid AND
						tst.wInfoType = 'PreTripMsg' AND
						tst.wMsg <> dbo.fnGetTripSMSMsg(@sCurAgentCodeIn,@sCurTripRid,'','PreTripMsg',NULL,NULL))
		BEGIN
			UPDATE tst
			SET tst.wMsg = dbo.fnGetTripSMSMsg(@sCurAgentCodeIn,@sCurTripRid,'','PreTripMsg',NULL,NULL)
			FROM dbo.eTripSMSTrace tst
			WHERE tst.wTripRid = @sCurTripRid AND
				  tst.wInfoType = 'PreTripMsg'
		END

		IF EXISTS(SELECT 1
				  FROM dbo.eTripSMSTrace tst
				  WHERE tst.wTripRid = @sCurTripRid AND
						tst.wInfoType = 'Footer' AND
						tst.wMsg <> dbo.fnGetTripSMSMsg(@sCurAgentCodeIn,@sCurTripRid,'','Footer',NULL,NULL))
		BEGIN
			UPDATE tst
			SET tst.wMsg = dbo.fnGetTripSMSMsg(@sCurAgentCodeIn,@sCurTripRid,'','Footer',NULL,NULL)
			FROM dbo.eTripSMSTrace tst
			WHERE tst.wTripRid = @sCurTripRid AND
				  tst.wInfoType = 'Footer'
		END

		
		--場面訊息結尾的總數部分,預約行程部分要特殊處理，沒有場面信息的時候不顯示結尾部分，沒有預約信息的時候，不需要顯示[住]、[行]、[樂]、[食]
		DELETE FROM @sTripIsShowInfoType
		INSERT INTO @sTripIsShowInfoType(wInfoType)
		SELECT IIF(tst.wInfoType = 'PlaceInfo','PlaceInfoEnd',tst.wInfoType)
		FROM dbo.eTripSMSTrace tst
		WHERE tst.wTripRid = @sCurTripRid AND
			  tst.wInfoType IN ('PlaceInfo','BookingTripInfo','BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping') AND 
			  ISNULL(tst.wTripDtlRid,0) > 0
		GROUP BY IIF(tst.wInfoType = 'PlaceInfo','PlaceInfoEnd',tst.wInfoType)

		DELETE FROM @sTripInfoTypeMinPriority --清空臨時表
		INSERT INTO @sTripInfoTypeMinPriority(wTripRid,wInfoType,wMinPriority)
		SELECT tst.wTripRid,tst.wInfoType,MIN(tst.wPriority)
		FROM dbo.eTripSMSTrace tst
		WHERE tst.wTripRid = @sCurTripRid AND
				tst.wInfoType IN ('PlaceInfo','BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping','CurTripMsg','CompInfo') AND
				ISNULL(tst.wTripDtlRid,0) > 0 
		GROUP BY tst.wTripRid,tst.wInfoType

		SET @sCurIsBookingTripInfoNext_Priority = 0
		SELECT @sCurIsBookingTripInfoNext_Priority = MIN(tst.wPriority)
		FROM dbo.eTripSMSTrace tst
		LEFT JOIN @sTripInfoTypeMinPriority titmp ON titmp.wInfoType = tst.wInfoType
		WHERE tst.wTripRid = @sCurTripRid AND
				tst.wInfoType IN ('BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping') AND
				ISNULL(tst.wTripDtlRid,0) = 0 AND
				titmp.wInfoType IS NOT NULL

		SET @sCurSMSMsg = NULL
		;WITH cteHeaderData AS(
			SELECT ROW_NUMBER() OVER(ORDER BY tst.wPriority) AS wRowNum,tst.wMsg
			FROM dbo.eTripSMSTrace tst
			WHERE tst.wTripRid = @sCurTripRid AND
				  ((tst.wInfoType = 'Header' AND tst.wIsNew = 'Y') OR (tst.wInfoType = 'HeaderEnd')) AND
				  ISNULL(tst.wMsg,'') <> ''
		)
		SELECT @sCurSMSMsg = ISNULL(@sCurSMSMsg,'') + ' ' + hd.wMsg
		FROM cteHeaderData hd
		ORDER BY hd.wRowNum

		;WITH cteData AS(
			SELECT ROW_NUMBER() OVER(ORDER BY tst.wPriority) AS wRowNum, --sql的在直接拼接字符串的時候,用Order by是有問題的,所以先用ROW_NUMBER
				   CONCAT(IIF(tst.wInfoType = 'DateInfo' OR tst.wPriority = @sCurIsBookingTripInfoNext_Priority OR tst.wPriority = mp.wMinPriority,CONCAT(CHAR(13),CHAR(10)),CONCAT(CHAR(13),CHAR(10),CHAR(13),CHAR(10))) , 
						  REPLACE(tst.wMsg,'[*]',IIF(tst.wInfoType IN ('PlaceInfo','BookingTripInfo','BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping','CurTripMsg','CompInfo') AND tst.wIsNew = 'Y' AND tst.wMsg NOT LIKE N'%--暫未有--%','*',''))) AS wMsg
			FROM dbo.eTripSMSTrace tst
			LEFT JOIN @sTripInfoTypeMinPriority mp ON mp.wTripRid = tst.wTripRid AND mp.wInfoType = tst.wInfoType
			LEFT JOIN @sTripIsShowInfoType tisit ON tisit.wInfoType = tst.wInfoType
			WHERE tst.wTripRid = @sCurTripRid AND
				  tst.wInfoType NOT IN ('Header','HeaderEnd') AND
				  (tst.wInfoType NOT IN ('PlaceInfoEnd','BookingTripInfo_Stay','BookingTripInfo_Travel','BookingTripInfo_Entertainment','BookingTripInfo_Dine','BookingTripInfo_Shopping') OR tisit.wInfoType IS NOT NULL)
		)
		SELECT @sCurSMSMsg = CONCAT(@sCurSMSMsg,cd.wMsg)
		FROM cteData cd
		ORDER BY cd.wRowNum

		SET @sCurSMSMsg = STUFF(@sCurSMSMsg,1,1,'')

		INSERT INTO @sRtnData(wTripRid,wAgentCodeIn,wTelSMS,wSMSMsg)
		VALUES  (@sCurTripRid,@sCurAgentCodeIn,@sCurTelSMS,@sCurSMSMsg)

		SET @sCteIndex = @sCteIndex + 1
	END

	SELECT wTripRid,wAgentCodeIn,wTelSMS,wSMSMsg
	FROM @sRtnData
END
GO
