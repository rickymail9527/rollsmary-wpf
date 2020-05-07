SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[Sync_TripRelated_Data_To_AgentActivies]
(
	/*
		這個sp是用於sync LIMO,CRM,RollsMary跟市場客戶追蹤相關的數據到eAgentActivies

		EXEC  [util].[Sync_TripRelated_Data_To_AgentActivies] '2017-08-31',NULL,'CRM'
	*/
	@pFromDateTime DATETIME2(7),
	@pToDateTime DATETIME2(7),
	@pFromType VARCHAR(10) --CRM,LIMO,MARY
)
AS
BEGIN
	DECLARE @sCntAgentActivities INT,
			@sBeginTranCount INT = 0,
			@sActivitiesXMLStr  NVARCHAR(MAX),
			@sErrCode INT,
			@sErrMsg NVARCHAR(MAX)

	CREATE TABLE #sTempAgentActivies(
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wFromType VARCHAR(10),
		wTableName VARCHAR(30),
		wTableRid BIGINT,
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7),
		wStatus CHAR(1),
		wCreateDateTime DATETIME2(7),
		wCreateBy BIGINT,
		wCreateSrc NVARCHAR(100),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wExpCategory NVARCHAR(20),
		wWholeDay CHAR(1),
		wReminder CHAR(1),
		wReminderDt DATETIME2(7)
	)

	--CREATE TABLE #sTempMDAgentLst(
	--	wAgentCodeIn VARCHAR(14)
	--)

	SET @sBeginTranCount = @@trancount;

	BEGIN TRY
		PRINT 'START'
		PRINT (SYSDATETIME())
		--IF @sBeginTranCount = 0 BEGIN
	 --       BEGIN TRAN
	 --   END

		SET @pFromDateTime = ISNULL(@pFromDateTime,'2017-08-31') --如果開始時間傳NULL,默認從 2017-08-31開始

		SELECT @sCntAgentActivities = COUNT(*) FROM RollsMary.[dbo].[eAgentActivities] WITH (NOLOCK) 

		SELECT 'Before Sync',@sCntAgentActivities AS eAgentActivities
		PRINT 'Get Start COUNT'

		--begin disable trigger
		--EXEC sp_msforeachtable 'ALTER TABLE ? DISABLE TRIGGER all'
		
		ALTER TABLE [dbo].[eAgentActivities] DISABLE TRIGGER ALL


		--begin sync data
		print('--[RollsMary].[dbo].[eAgentActivities] doing--')
		print(sysDateTime());

		--INSERT INTO #sTempMDAgentLst(wAgentCodeIn)
		--SELECT wAgentCodeIn
		--FROM dbo.mAgent AS ma
		--WHERE ma.wType = 'AGENT' --OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 
		--FROM dbo.fnGetMDAgentLst()

		--1. CRM
		IF (ISNULL(@pFromType,'') = '' OR @pFromType = 'CRM')
		BEGIN
			PRINT('Start insert to temp table from CRM')
			
			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,COALESCE(MAX(region.wTitle), 'mac01'),'CRM','eBooking',b.RowID,MIN(br.wStartDate),MAX(br.wEndtDate),MAX(IIF(br.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'STAY',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingRoom br WITH(NOLOCK) ON br.wBookingRid = b.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			LEFT JOIN CRM.dbo.eBookingHotel bh WITH(NOLOCK) ON bh.RowID = br.wHotelBookingRid
			LEFT JOIN RollsMary.dbo.mLookUp region WITH(NOLOCK) ON region.wCode = bh.wRegion AND region.wType = 'CRM_REGION_MAP' --酒店預定分地區  
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  b.wBookingType = 'ROOM' AND
				  (br.wStartDate >= @pFromDateTime OR @pFromDateTime IS NULL) AND 
				  (br.wEndtDate <= @pToDateTime OR @pToDateTime IS NULL OR br.wEndtDate IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(rout.wTakeOffDt),MAX(rout.wArrivalDt),MAX(IIF(bat.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingAirTicket bat WITH(NOLOCK) ON bat.wBookingRid = b.RowID
			LEFT JOIN (SELECT * FROM CRM.dbo.eAirTicketRouteDtl WITH(NOLOCK) WHERE wType = 'AIRTICKET' AND wStatus = 'A') AS rout ON rout.wTypeRid = bat.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  b.wBookingType = 'AIRTICKET' AND
				  (rout.wTakeOffDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND 
				  (rout.wArrivalDt <= @pToDateTime OR @pToDateTime IS NULL OR rout.wArrivalDt IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(bcis.wArrivalTimeToG15nG16),NULL,MAX(IIF(bcis.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingCheckInService bcis WITH(NOLOCK) ON bcis.wBookingRid = b.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  b.wBookingType = 'CHK_IN_SVC' AND
				  (bcis.wArrivalTimeToG15nG16 >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (bcis.wArrivalTimeToG15nG16 <= @pToDateTime OR @pToDateTime IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(ps.wApplyDt),NULL,MAX(IIF(ps.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			LEFT JOIN CRM.dbo.eBookingPickUpService ps WITH(NOLOCK) ON ps.wBookingRid = b.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND 
				  b.wBookingType = 'PICKUP_SERVICE' AND
				  (ps.wApplyDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (ps.wApplyDt <= @pToDateTime OR @pToDateTime IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(bs.wShowDt),NULL,MAX(IIF(bs.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingShow bs WITH(NOLOCK) ON bs.wBookingRid = b.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND 
				  b.wBookingType = 'SHOWTICKET' AND
				  (bs.wShowDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (bs.wShowDt <= @pToDateTime OR @pToDateTime IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(bf.wDepartDt),NULL,MAX(IIF(bf.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingFerry bf WITH(NOLOCK) ON bf.wBookingRid = b.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND 
				  b.wBookingType = 'FERRY' AND
				  (bf.wDepartDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (bf.wDepartDt <= @pToDateTime OR @pToDateTime IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(bh.wDepartDt),NULL,MAX(IIF(bh.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingHeli bh WITH(NOLOCK) ON bh.wBookingRid = b.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND 
				  b.wBookingType = 'HELI' AND
				  (bh.wDepartDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (bh.wDepartDt <= @pToDateTime OR @pToDateTime IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(br.wBookingDt),NULL,MAX(IIF(br.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'DINE',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingRestaurant br WITH(NOLOCK) ON br.wBookingRid = b.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND 
				  b.wBookingType = 'RESTAURANT' AND
				  (br.wBookingDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (br.wBookingDt <= @pToDateTime OR @pToDateTime IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(rout.wTakeOffDt),MAX(rout.wArrivalDt),MAX(IIF(pp.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingPrivatePlane pp WITH(NOLOCK) ON pp.wBookingRid = b.RowID
			LEFT JOIN CRM.dbo.ePrivatePlaneRouteDtl rout WITH(NOLOCK) ON rout.wBookingPrivatePlaneRid = pp.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND 
				  b.wBookingType = 'PP' AND
				  (rout.wTakeOffDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (rout.wArrivalDt <= @pToDateTime OR @pToDateTime IS NULL OR rout.wArrivalDt IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT b.wReqAgentCodeIn,'mac01','CRM','eBooking',b.RowID,MIN(bl.wStartDt),NULL,MAX(IIF(bl.wBookingStatus IN ('CL','DL','RF','T'),'T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType),b.wUpdBy,b.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM CRM.dbo.eBooking b WITH(NOLOCK)
			INNER JOIN CRM.dbo.eBookingLeading bl WITH(NOLOCK) ON bl.wBookingRid = b.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eBooking' AND aa.wTableRid = b.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = b.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND 
				  b.wBookingType = 'LEADING_SERVICE' AND
				  (bl.wStartDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (bl.wStartDt <= @pToDateTime OR @pToDateTime IS NULL)
			GROUP BY b.wReqAgentCodeIn, b.RowID, CONCAT('SetApiLogProcessCRMAgentActivities_',b.wBookingType), b.wUpdBy, b.wUpdDt

			--eGift
			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT gf.wReqAgentCodeIn,c.wLocationGrp,'CRM','eGift',gf.RowID,gf.wDate,NULL,gf.wStatus,NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_','eGift'),gf.wUpdBy,gf.wUpdDt,'',NULL,NULL,NULL
			FROM CRM.dbo.eGift gf WITH(NOLOCK)
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eGift' AND aa.wTableRid = gf.RowID
			LEFT JOIN RollsMary.dbo.mCompany c WITH(NOLOCK) ON c.wCompNo = gf.wCompNo
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = gf.wReqAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  (gf.wDate >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (gf.wDate <= @pToDateTime OR @pToDateTime IS NULL)
			
			--eContactTranParticipant (OP#16291)
			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT ctp.wAgentCodeIn,'mac01','CRM','eContactTranParticipant',ctp.RowID,MIN(DATEADD(DAY, b.number, ct.wDateFrom)),NULL,MAX(IIF(ct.wContactStatus = 'CANCELLED','T','A')),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_','eContactTranParticipant'),ctp.wUpdBy,ctp.wUpdDt,'',NULL,NULL,NULL
			FROM CRM.dbo.eContactTran AS ct WITH(NOLOCK)
			INNER JOIN (SELECT number FROM master.dbo.spt_values WITH(NOLOCK) WHERE type = 'P' AND number >= 0) AS b ON CAST(DATEADD(DAY, b.number, ct.wDateFrom) AS DATE) <= ct.wDateTo
			INNER JOIN CRM.dbo.eContactTranParticipant AS ctp WITH(NOLOCK) ON ctp.wContactTranRid = ct.RowID
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eContactTranParticipant' AND aa.wTableRid = ctp.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = ctp.wAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  (DATEADD(DAY, b.number, ct.wDateFrom)  >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (DATEADD(DAY, b.number, ct.wDateFrom)  <= @pToDateTime OR @pToDateTime IS NULL)
			GROUP BY ctp.wAgentCodeIn, ctp.RowID, ctp.wUpdBy, ctp.wUpdDt

			--eComplaint (OP#16291)
			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT ec.wAgentCodeIn,c.wLocationGrp,'CRM','eComplaint',ec.RowID,ec.wTranDt,NULL,IIF(ec.wComplaintStatus = 'CANCEL','T','A'),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_','eComplaint'),ec.wUpdBy,ec.wUpdDt,'',NULL,NULL,NULL
			FROM CRM.dbo.eComplaint AS ec WITH(NOLOCK)
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eComplaint' AND aa.wTableRid = ec.RowID
			LEFT JOIN RollsMary.dbo.mCompany c WITH(NOLOCK) ON c.wCompNo = ec.wComplainCompNo
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = ec.wAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  (ec.wTranDt >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (ec.wTranDt <= @pToDateTime OR @pToDateTime IS NULL)

			--eAdvice (OP#16291)
			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT ea.wAgentCodeIn,'mac01','CRM','eAdvice',ea.RowID,ea.wDate,NULL,IIF(ea.wAdviceStatus IN ('CANCEL', 'REJECT'),'T','A'),NULL,NULL,CONCAT('SetApiLogProcessCRMAgentActivities_','eAdvice'),ea.wUpdBy,ea.wUpdDt,'',NULL,NULL,NULL
			FROM CRM.dbo.eAdvice AS ea WITH(NOLOCK)
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eAdvice' AND aa.wTableRid = ea.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = ea.wAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  (ea.wDate >= @pFromDateTime OR @pFromDateTime IS NULL) AND
				  (ea.wDate <= @pToDateTime OR @pToDateTime IS NULL)

			PRINT('End insert to temp table from CRM')
		END

		--2. RollsMary
		IF (ISNULL(@pFromType,'') = '' OR @pFromType = 'MARY')
		BEGIN
			PRINT('Start insert to temp table from RollsMary')

			--eCustWinLossTran
			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT rt.wAgentCodeIn,c.wLocationGrp,'MARY','eCustWinLossTran',cwt.RowID,cwt.wStartTime,cwt.wEndTime,'A',NULL,NULL,'spa.SetWinLoss_PLACE',cwt.wUpdBy,cwt.wUpdDt,NULL,NULL,NULL,NULL
			FROM RollsMary.dbo.eCustWinLossTran cwt WITH(NOLOCK)
			LEFT JOIN RollsMary.dbo.eRollTran rt WITH(NOLOCK) ON rt.wTranNo = cwt.wRollTranNo
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eCustWinLossTran' AND aa.wTableRid = cwt.RowID
			LEFT JOIN RollsMary.dbo.mCompany c WITH(NOLOCK) ON c.wCompNo = cwt.wCompNo
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = rt.wAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  (rt.wInDateTime >= @pFromDateTime OR @pFromDateTime IS NULL) AND 
				  (rt.wOutDateTime <= @pToDateTime OR @pToDateTime IS NULL OR rt.wOutDateTime IS NULL)
		
			--eMDContactNotes
			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT rt.wAgentCodeIn,c.wLocationGrp,'MARY','eMDContactNotes',mdcn.RowID,rt.wInDateTime,rt.wOutDateTime,'A',NULL,NULL,'spa.SetProcessMDContactNotes',mdcn.wUpdBy,mdcn.wUpdDt,'TRAVEL',NULL,NULL,NULL
			FROM RollsMary.dbo.eMDContactNotes mdcn WITH(NOLOCK)
			LEFT JOIN RollsMary.dbo.eRollTran rt WITH(NOLOCK) ON rt.wTranNo = mdcn.wRollTranNo
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eMDContactNotes' AND aa.wTableRid = mdcn.RowID
			LEFT JOIN RollsMary.dbo.mCompany c WITH(NOLOCK) ON c.wCompNo = rt.wCompNo
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = rt.wAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  (rt.wInDateTime >= @pFromDateTime OR @pFromDateTime IS NULL) AND 
				  (rt.wOutDateTime <= @pToDateTime OR @pToDateTime IS NULL OR rt.wOutDateTime IS NULL)

			--eAgentContact (OP#16291)
			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT eac.wAgentCodeIn,'mac01','MARY','eAgentContact',eac.RowID,eac.wContactDateTime,NULL,eac.wStatus,NULL,NULL,'spa.SetAgentContact',eac.wUpdBy,eac.wUpdDt,'',NULL,NULL,NULL
			FROM RollsMary.dbo.eAgentContact eac WITH(NOLOCK)
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eAgentContact' AND aa.wTableRid = eac.RowID
			WHERE aa.RowID IS NULL AND
				  (eac.wContactDateTime >= @pFromDateTime OR @pFromDateTime IS NULL) AND 
				  (eac.wContactDateTime <= @pToDateTime OR @pToDateTime IS NULL)

			PRINT('End insert to temp table from RollsMary')
		END

		--3. LIMO
		IF (ISNULL(@pFromType,'') = '' OR @pFromType = 'LIMO')
		BEGIN
			PRINT('Start insert to temp table from LIMO')

			INSERT INTO #sTempAgentActivies(wAgentCodeIn,wLocationGrp,wFromType,wTableName,wTableRid,wStartDateTime,wEndDateTime,wStatus,wCreateDateTime,wCreateBy,wCreateSrc,wUpdBy,wUpdDt,wExpCategory,wWholeDay,wReminder,wReminderDt)
			SELECT lo.wAgentCodeIn,'mac01','LIMO','eLimoOrder',lo.RowID,lo.wServiceTime,lo.wServiceTime,IIF(lo.wStatus IN ('CANCELLEN','FAILED'),'T','A'),lo.wCreateDateTime,NULL,'apiSet.LIMO_SetLimoOrder',NULL,lo.wUpdDt,'TRAVEL',NULL,NULL,NULL --LIMO的經手人和RollsMary不同，所以不傳
			FROM RollsMary.dbo.eLimoOrder lo WITH(NOLOCK)
			LEFT JOIN RollsMary.dbo.eAgentActivities aa WITH(NOLOCK) ON aa.wTableName = 'eLimoOrder' AND aa.wTableRid = lo.RowID
			--INNER JOIN #sTempMDAgentLst ma ON ma.wAgentCodeIn = lo.wAgentCodeIn
			WHERE aa.RowID IS NULL AND
				  (lo.wServiceTime >= @pFromDateTime OR @pFromDateTime IS NULL) AND 
				  (lo.wServiceTime <= @pToDateTime OR @pToDateTime IS NULL)

			PRINT('End insert to temp table from LIMO')
		END


		IF NOT EXISTS(SELECT 1
					  FROM #sTempAgentActivies taa
					  INNER JOIN RollsMary.dbo.eAgentActivities aa ON aa.wFromType = taa.wFromType AND aa.wTableName = taa.wTableName AND aa.wTableRid = taa.wTableRid )
		BEGIN
			PRINT('Start insert to eAgentActivies')
			DECLARE @pFlowGuid  AS uniqueidentifier = NEWID();
			SELECT @sActivitiesXMLStr =
								(SELECT 0 AS RowID,wAgentCodeIn,wFromType, IIF(ISNULL(wLocationGrp,'') = '','mac01',wLocationGrp) AS wLocationGrp, wTableName,wTableRid, wStartDateTime,wEndDateTime,wStatus,ISNULL(wCreateDateTime,wUpdDt) AS wCreateDateTime, 
								   ISNULL(wCreateBy,wUpdBy) AS wCreateBy,wUpdBy, ISNULL(wExpCategory,'') AS wExpCategory, ISNULL(wWholeDay,'N') AS wWholeDay, ISNULL(wReminder,'N') AS wReminder, wReminderDt,wCreateSrc, wUpdDt,'I' AS RecordState
									FROM #sTempAgentActivies
									FOR XML RAW('Record'),ROOT('DataSet'));

			EXEC RollsMary.[spa].[SetAgentActivities] @sActivitiesXMLStr,0,@pFlowGuid,0,'','N',@sErrCode OUTPUT,@sErrMsg OUTPUT
			IF ISNULL(@sErrMsg,'') <> ''
			BEGIN
				RAISERROR(@sErrMsg,16,1);
			END

			PRINT('End insert to eAgentActivies')
		END

		ALTER TABLE [dbo].[eAgentActivities] ENABLE TRIGGER ALL

		SELECT @sCntAgentActivities = COUNT(*) FROM RollsMary.[dbo].[eAgentActivities] WITH (NOLOCK)


		SELECT 'After Sync',@sCntAgentActivities AS eAgentActivities
		PRINT 'Get End COUNT'

		PRINT('END')
		PRINT(SYSDATETIME());
		--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	 --       COMMIT
	 --   END
	END TRY
	BEGIN CATCH
	DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)		


  --      IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
  --          ROLLBACK;
		--END
		PRINT('CATCH')
		PRINT(ERROR_MESSAGE());
		SELECT N'運行有Error' AS wTitle, ERROR_MESSAGE() AS wError

	END CATCH

	IF OBJECT_ID('tempdb..#sTempAgentActivies') IS NOT NULL 
			DROP TABLE #sTempAgentActivies

	--IF OBJECT_ID('tempdb..#sTempMDAgentLst') IS NOT NULL 
	--		DROP TABLE #sTempMDAgentLst
END
GO
