SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzGetSMSCountList]
(
	/*
		exec util.spzGetSMSCountList '201512', 'Y'
	*/
		
	@pYearMth varchar(6),
	@pIsSendMail varchar(1)			-- Y/N
)
AS
BEGIN
	SET NOCOUNT ON;

	Create table #sSMSCountList
	(
		wRowId bigint identity(1,1) primary key,
		wDate varchar(12),
		wRoomId int,
		wCompName nvarchar(20),
		wSMSType varchar(50),
		wSMSCount bigint,
		wType varchar(10)
	);

	Declare @sStart_PeriodTime datetime2, @sEnd_PeriodTime datetime2
	Declare @sStart_DateCount datetime2, @sEnd_DateCount datetime2
	Declare @sStart_LastMthSameDateCount datetime2, @sEnd_LastMthSameDateCount datetime2
	-- Current Period Time
	SET @sStart_PeriodTime = dateadd(second, 1, convert(datetime2, (Select wvalue From mSysTable Where wItemCode='SMSCNT_CUTOFFTIME')))	
	SET @sEnd_PeriodTime = GETDATE()
	-- Last 2 Date
	SET @sStart_DateCount = Convert(Date, DATEADD(day, -1, @sEnd_PeriodTime))
	SET @sEnd_DateCount = @sEnd_PeriodTime
	-- Last Month Same Date
	SET @sStart_LastMthSameDateCount = Convert(Date, DATEADD(month, -1, @sStart_DateCount))
	SET @sEnd_LastMthSameDateCount = Convert(Date, DATEADD(month, -1, @sStart_DateCount))
	/*
		Delete from mSysTable Where wItemCode = 'SMSCNT_CUTOFFTIME'
		select * from mSysTable Where wItemCode = 'SMSCNT_CUTOFFTIME'
		Insert into mSysTable select 'SMSCNT_CUTOFFTIME', 'SMS Count CutOffTime', 
			(select convert(varchar(20),  Dateadd(minute, -15, getdate()), 120)), 'SYS', 0, 0, ''	
		Update s Set wValue=(select convert(varchar(20), (select convert(varchar(20),  Dateadd(minute, -15, getdate()), 120)), 120)) 
			From mSysTable s Where s.wItemCode = 'SMSCNT_CUTOFFTIME'	
	*/

	--------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sStart_PeriodTime)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1),
				@sUseArchSMS VARCHAR(1);

		SET @sTable = 'eSMS';
		SET @sDateTime = @sStart_PeriodTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)

	-- Each 15 min
	;With cteAllSMS AS
	(
		Select RowID, wSendDateTime, wRoomId from dbo.eSMS s WITH (nolock)
		UNION ALL
		Select RowID, wSendDateTime, wRoomId from arch.vwSMS ars WITH (nolock) WHERE @sUseArchSMS = 'Y'
	), cteAllSMSDtl AS
	(
		Select RowID, wStatus, wTranID, wTel, wRefRowID from dbo.eSMSDtl sd WITH (nolock)
		UNION ALL
		Select RowID, wStatus, wTranID, wTel, wRefRowID from arch.vwSMSDtl asd WITH (nolock) WHERE @sUseArchSMS = 'Y'
	)
	Insert into #sSMSCountList
		select '' as wDate, s.wRoomId, isnull(c.wCName,'') as wCompName,  '' as wSMSType,
				-- s.wType, --sd.wTel, sd.wStatus, 
				count(*) as wSMSCount, '' as wType
		from cteAllSMS s WITH (nolock)
			Left join cteAllSMSDtl sd WITH (nolock) on sd.wRefRowID=s.RowID
			Left Join dbo.mCompany c WITH (nolock) on c.wRoomId=s.wRoomId
		where --s.wSendGrp like N'%1000010180%'
		--		--and 
				sd.wStatus='C1' and sd.wTranID!='' and sd.wTel like '%96963300%'			
		--		--and substring(CONVERT(varchar(20), s.wSendDateTime, 112),1,6) In (@pYearMth)			
				and s.wSendDateTime between @sStart_PeriodTime And @sEnd_PeriodTime
		--		--and substring(CONVERT(varchar(20), s.wSendDateTime, 112),7,2) between '01' and '08'
		--		--and s.wCompNo In (10,40,21)
		--		--and s.wType In ('SMS_ROLLING_CASH','SMS_ROLLING_CASH_RTN','SMS_TABLEROLL','SMS_IOU','SMS_IOURTN')
		--		--and sd.wStatus is null 
		--		--and s.wCurDateTime between '2015/10/01 00:00' and '2015/10/31 15:59'
		Group by s.wRoomId, c.wCName --, s.wType --, sd.wTel, sd.wStatus
		Order by s.wRoomId, c.wCName --, s.wType --, sd.wTel

	--SELECT @sUseArch = dbo.fnGetUseArch(@sStart_DateCount)
	SET @sDateTime = @sStart_DateCount;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)

	---- Daily Summary
	;With cteAllSMS AS
	(
		Select RowID, wSendDateTime, wRoomId from dbo.eSMS s WITH (nolock)
		UNION ALL
		Select RowID, wSendDateTime, wRoomId from arch.vwSMS ars WITH (nolock) WHERE @sUseArchSMS = 'Y'
	), cteAllSMSDtl AS
	(
		Select RowID, wStatus, wTranID, wTel, wRefRowID from dbo.eSMSDtl sd WITH (nolock)
		UNION ALL
		Select RowID, wStatus, wTranID, wTel, wRefRowID from arch.vwSMSDtl asd WITH (nolock) WHERE @sUseArchSMS = 'Y'
	)
	Insert into #sSMSCountList
		select substring((convert(varchar(20), s.wSendDateTime, 112)),1,8) as wYearMth, s.wRoomId, isnull(c.wCName,'') as wCompName, '' as wSMSType, 
				-- s.wType, --sd.wTel, sd.wStatus, 
				count(*) as wSMSCount, 'DC' as wType
		from cteAllSMS s WITH (nolock)
			Left join cteAllSMSDtl sd WITH (nolock) on sd.wRefRowID=s.RowID
			Left Join dbo.mCompany c WITH (nolock) on c.wRoomId=s.wRoomId
		where sd.wStatus='C1' and sd.wTranID!='' and sd.wTel like '%96963300%'		
				and s.wSendDateTime between @sStart_DateCount And @sEnd_DateCount
		Group by substring((convert(varchar(20), s.wSendDateTime, 112)),1,8), s.wRoomId, c.wCName --, s.wType --, sd.wTel, sd.wStatus
		Order by substring((convert(varchar(20), s.wSendDateTime, 112)),1,8), s.wRoomId, c.wCName --, s.wType --, sd.wTel

--Select * from #sSMSCountList Order by wRowId;return;
	--------------------------------------------------------------
	/*
	DECLARE @cuRoomId int, @cuCompName nvarchar(20), @cuSMSCount bigint	
	----	
	DECLARE vw_cursor CURSOR FOR
		 c.wRoomId, c.wCompName, c.wSMSCount
		From #sSMSCountList c
		Order by RoomId
	OPEN vw_cursor
	FETCH NEXT FROM vw_cursor INTO @cuRoomId, @cuCompName, @cuSMSCount
	WHILE (@@FETCH_STATUS <> -1) BEGIN
		SET @sMailContext = @sMailContext  + CHAR(13) + CHAR(10) + N'RoomId: ' + convert(varchar(10), @cuRoomId) + N'   , ' + @cuCompName 
																 + N'   , ' + convert(varchar(10), @cuSMSCount)
		-----
		FETCH NEXT FROM vw_cursor INTO @cuRoomId, @cuCompName, @cuSMSCount
	END

	CLOSE vw_cursor; 
	DEALLOCATE vw_cursor;	
	*/

	DECLARE @stitle nvarchar(200), @stitle2 nvarchar(200)
	DECLARE @stableHTML nvarchar(MAX)
	SET @sTableHTML = N'<style type="text/css">h2, body {font-family: Arial, verdana;} table{font-size:12px; border-collapse:collapse;}
					 td{background-color:#F1F1F1; border:1px solid black; padding:4px;} th{background-color:#99CCFF; padding:4px;}
					 h4{font-family: "Courier New", Courier, monospace; font-size: 11px;} </style>'

	SET @stitle = N'SMS Count List - Time (' + convert(varchar(20), @sStart_PeriodTime) +' - '+ convert(varchar(20), @sEnd_PeriodTime)	
					+ N') , Tel: 96963300'
	SET @stitle2 = N'SMS Count List - Daily, Tel: 96963300'
	SET @sTableHTML = @sTableHTML +
		N'<H1>' + @stitle + '</H1>' +
		N'<table border="1">' +
		N'<tr style="color:green;background-color:purple;">' +
		  N'<th>RoomID</th>' +
		  N'<th>場地</th>' +
		  N'<th>Count</th>' +
		 CAST(
				(SELECT
					  td = wRoomId ,'',
					  td = wCompName,'',
					  td = wSMSCount,''
				From #sSMSCountList c
				Where wType=''
				Order by wRoomId
				FOR XML PATH('tr'), TYPE)
		   AS NVARCHAR(MAX) )
		   + N'</table>' +
		
		N'<H1>' + @stitle2 + '</H1>' +
		N'<table border="1">' +
		N'<tr style="color:green;background-color:purple;">' +
		  N'<th>Date</th>' +
		  N'<th>RoomID</th>' +
		  N'<th>場地</th>' +
		  N'<th>Count</th>' +
		 CAST(
				(SELECT
					  td = wDate ,'',	
					  td = wRoomId ,'',
					  td = wCompName,'',
					  td = wSMSCount,''
				From #sSMSCountList c
				Where wType='DC'
				Order by wDate, wRoomId
				FOR XML PATH('tr'), TYPE)
		   AS NVARCHAR(MAX) )
		   + N'</table>';

	--------------------------------------------------------------
	-- Send Mail
	DECLARE @sRecipients VARCHAR(MAX) = ''
	DECLARE @sSubject NVARCHAR(100)
	DECLARE @sMailContext NVARCHAR(MAX)
	SET @sMailContext ='';	
	Set @sSubject = N'各RoomId SMS Count List'
	Set @sMailContext = N'週期: ' +@pYearMth + CHAR(13) + CHAR(10) + @sMailContext;
	---
	IF (@pIsSendMail = 'Y') BEGIN	
		IF @sTableHTML is not null BEGIN
			SET @sRecipients = 'celestino.ali@suncity-group.com;luis.loi@suncity-group.com'
			--SET @sRecipients = 'marco@alliance.com.hk'
			IF @sRecipients != '' BEGIN			
				EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
						@subject = @sSubject,
						--@body = @sMailContext,
						--@body_format = 'TEXT';
						@body = @sTableHTML ,
						@body_format = 'HTML' ;			
			END
		END
	END
	ELSE BEGIN
		Select @sRecipients, @sSubject, @sTableHTML
	END

	-- Update System Table
	Update s Set wValue=(select convert(varchar(20), @sEnd_PeriodTime, 120)) 
			From dbo.mSysTable s Where s.wItemCode = 'SMSCNT_CUTOFFTIME'
	--------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sSMSCountList') IS NOT NULL
		DROP TABLE #sSMSCountList
	RETURN

	/*
		---- Group SMS Type Count
			select substring((convert(varchar(20), s.wSendDateTime, 112)),1,8) as wYearMth, 		
			(CASE WHEN s.wType = 'SMS_IOU' THEN N'出M'	
				  WHEN s.wType = 'SMS_IOURTN' THEN N'回M'	 
				  WHEN s.wType = 'SMS_ROLLING_CASH' THEN N'現金轉碼'	
				  WHEN s.wType = 'SMS_ROLLING_CASH_RTN' THEN N'現金退碼'	
				  WHEN s.wType = 'SMS_STORE' THEN N'存卡'	
				  WHEN s.wType = 'SMS_TABLEROLL' THEN N'離場'	
				  WHEN s.wType = 'SMS_STORE' THEN N'存卡'	
				  ELSE '' END
			) as wSMSType, 
			s.wType,
			count(*) as wSMSCount--, 'LMDC' as wType
		from eSMS s
			Left join eSMSDtl sd on sd.wRefRowID=s.RowID
			Left Join mCompany c on c.wRoomId=s.wRoomId
		where sd.wStatus='C1' and sd.wTranID!='' and sd.wTel like '%96963300%'		
				and s.wType In ('SMS_ROLLING_CASH','SMS_ROLLING_CASH_RTN','SMS_TABLEROLL','SMS_IOU','SMS_IOURTN','SMS_STORE')
				and (sd.wSendDateTime between '2015-11-12 00:00:00.0000000' And '2015-11-12 23:59:59.0000000'
				or sd.wSendDateTime between '2015-12-12 00:00:00.0000000' And '2015-12-12 23:59:59.0000000')
		Group by substring((convert(varchar(20), s.wSendDateTime, 112)),1,8), s.wType
		Order by substring((convert(varchar(20), s.wSendDateTime, 112)),1,8), s.wType
	
		---- Check Missing SMS (IOU)
		SELECT TOP 10000 
			ei.RowID, ei.wCurDateTime, ei.wDate, ei.wShift, 
			ei.wAgentCodeIn, a.wAgentCode_Display, mal.wLvlAgentCodeIn, a1.wAgentCode_Display,
			eus.wTel,
			es2.wSendDateTime, es2.wTel,
			es2.wRefRowID, es2.wStatus,
			es.RowID,es.wReferRid,es.wType 
			FROM dbo.eIOUTran ei 
			INNER JOIN dbo.mAgentLevel mal ON ei.wAgentCodeIn = mal.wAgentCodeIn
			INNER JOIN dbo.eUsrSMSTel eus ON mal.wLvlAgentCodeIn = eus.wAgentCodeIn 
			   AND eus.wTel = '96963300' AND eus.wSMSGrp = 'SMS_GRP_IOU'
			LEFT JOIN dbo.eSMS es ON es.wReferRid = ei.RowID AND (es.wType = 'SMS_IOURTN' OR es.wType = 'SMS_IOU')
			LEFT JOIN dbo.eSMSDtl es2 ON es.RowID = es2.wRefRowID and es2.wTel like '%96963300%'		
				And (es2.wSendDateTime between '2015-12-12 00:00:00.0000000' And '2015-12-12 23:59:59.0000000')
			Left Join magent a on a.wAgentCodeIn=ei.wAgentCodeIn
			Left Join magent a1 on a1.wAgentCodeIn=eus.wAgentCodeIn
			WHERE ((ei.wDate ='2015-12-15' and ei.wShift='3') Or (ei.wDate='2015-12-16' And ei.wShift In ('1','2')))
			--And es2.wStatus='C1' and es2.wTranID!='' 
			AND mal.wIsShareGrp <> 'Y'
			--AND mal.wAgentLevel > 1
			--And es.wReferRID= '10000000010735'
			--And es2.RowID is not null
			Group by ei.RowID, ei.wCurDateTime, ei.wDate, ei.wShift, es2.wSendDateTime, es2.wTel,
			es2.wRefRowID, es2.wStatus,
			es.RowID,es.wReferRid,es.wType, 
			ei.wAgentCodeIn, a.wAgentCode_Display, mal.wLvlAgentCodeIn, a1.wAgentCode_Display,
			eus.wTel
			Order by ei.RowID
	*/
END





GO
