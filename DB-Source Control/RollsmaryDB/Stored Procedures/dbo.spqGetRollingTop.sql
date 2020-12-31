SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRollingTop]
(
	/*
		exec spqGetRollingTop 'philip02', '', null, null, 10, 'MANILA_ROLL', 'N'
		exec spqGetRollingTop 'philip02', '', '2015/05/06 06:00:00', '2015/05/08 17:00:00', 10, '', 'Y'
		exec spqGetRollingTop 'philip02', '201505', null, null, 10, '', 'N'
	*/
	
	@pLocationGrp varchar(15),
	@pYearMth varchar(6),
	@pStartDate datetime,
	@pEndDate datetime,
	@pRowNo int,
	@pScheduleType varchar(30),		-- MANILA_ROLL
	@pIsSendMail varchar(1)			-- Y/N
)
AS
BEGIN
	SET NOCOUNT ON;	
	Create table #sCurrListTemp
	(	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wFxRateDaily NUMERIC(12,6) default 0,
		wFxRateDivideDaily numeric(12,6) default 0,
		wToCurr varchar(3)		
	);

	--------------------------------------------------------------
	Declare @sStartDate datetime, @sEndDate datetime
	--- Check
	IF (@pYearMth ='' And @pStartDate is null And @pScheduleType != 'MANILA_ROLL') BEGIN
		 RaisError('YearMth or StartDate must be input', 10, 1) with NoWait;  -- Write The Error Message in The Windows Application Event Log
		 RETURN -1;
	END
	----
	IF (@pYearMth = '') BEGIN
		SET @sStartDate = @pStartDate
		IF (@pEndDate is null And @pScheduleType = 'MANILA_ROLL') BEGIN
			-- eg. current date = 05/08, then 05/08 10:00:00
			SET @sStartDate = convert(datetime, '2015/05/06 06:00:00')
			SET @sEndDate = (CASE WHEN @pEndDate is null THEN dateadd(hh, 10, convert(datetime, convert(date, getdate()))) ELSE @pEndDate END)
		END
		ELSE BEGIN
			-- eg. current date = 05/08, then 05/08 23:59:59	
			SET @sEndDate = (CASE WHEN @pEndDate is null THEN dateadd(ss, -1, convert(datetime, convert(date, dateadd(d, 1, getdate())))) ELSE @pEndDate END)
		END
		SET @pYearMth = (Select top 1 s.wYear+s.wMonth from mSettlePeriod s
								inner join mCompany c on c.wCompNo=s.wCompNo
							Where convert(date, @sEndDate) between wStartDate and wEndDate And (@pLocationGrp='' Or c.wLocationGrp=@pLocationGrp))
	END
	--ELSE BEGIN
	--	Select @sStartDate=convert(date, wStartDate), @sEndDate=convert(date, wEndDate) from mSettlePeriod Where wYear+wMonth= @pYearMth
	--	SET @sStartDate = @sStartDate
	--	SET @sEndDate = dateadd(ss, -1, dateadd(d, 1, @sEndDate))
	--END
-- Select @sStartDate, @sEndDate, @pYearMth; return;

	--------------------------------------------------------------
	DECLARE @sRecipients VARCHAR(MAX) = ''
	DECLARE @sSubject NVARCHAR(100)
	DECLARE @sMailContext NVARCHAR(MAX), @sLocation varchar(50)
	DECLARE @cuAgentCode varchar(20), @cuRollingHKD numeric(18,4)
	SET @sLocation = (Select Top 1 wLocation From mCompany Where wLocationGrp=@pLocationGrp)
	SET @sMailContext ='';

	Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
		EXEC dbo.spqGetCurrList '', 'HKD', @pYearMth, '';
	----
	DECLARE vw_cursor CURSOR FOR	
		With cteManilaRoll as
			(Select rd.wAgentCodeIn, (CASE WHEN isnull(a.wAgentCode_Old,'')!='' THEN a.wAgentCode_Old ELSE a.wAgentCode END) as wAgentCode, 
					a.wCName as wAgentCName, rd.wCurrCode, rd.wFxRateChip, sum(rd.wRolling * rd.wFxRateChip) as wRolling from eRollTranDtl rd
				Left Join mAgent a on a.wAgentCodeIn=rd.wAgentCodeIn
				Where rd.wCompNo In (Select wCompNo From mCompany c Where @pLocationGrp='' Or c.wLocationGrp=@pLocationGrp)
					And rd.wAgentCodeIn Not In (Select wAgentCodeIn From mAgent Where wType ='Agent' and wAgentCode_Old In ('AA9999','JJ9999'))
					And (@sStartDate is not null And rd.wRollDateTime between @sStartDate and @sEndDate Or 
							(@sStartDate is null And rd.wYear+rd.wMonth=@pYearMth)) 
				Group by rd.wAgentCodeIn, (CASE WHEN isnull(a.wAgentCode_Old,'')!='' THEN a.wAgentCode_Old ELSE a.wAgentCode END), a.wCName, rd.wCurrCode, rd.wFxRateChip
			)
		,cteManilaRollHKD as
			(Select mr.*, c.wFxRate, (mr.wRolling * c.wFxRate) as wRollingHKD from cteManilaRoll mr
				Left Join #sCurrListTemp c on c.wCurr = mr.wCurrCode
			)
		--select * From cteManilaRollHKD Order by wAgentCode
		Select top (@pRowNo) wAgentCode, Sum(wRollingHKD)/10000 as wRollingHKD from cteManilaRollHKD
		Group by wAgentCodeIn, wAgentCode
		Having Sum(wRollingHKD)>0
		Order by wRollingHKD desc

	OPEN vw_cursor
	FETCH NEXT FROM vw_cursor INTO @cuAgentCode, @cuRollingHKD
	WHILE (@@FETCH_STATUS <> -1) BEGIN
		SET @sMailContext = @sMailContext  + CHAR(13) + CHAR(10) + N'戶口: ' + @cuAgentCode + N' , 轉碼: ' + Convert(varchar(20), @cuRollingHKD)
		-----
		FETCH NEXT FROM vw_cursor INTO @cuAgentCode, @cuRollingHKD
	END

	CLOSE vw_cursor; 
	DEALLOCATE vw_cursor;	

	--------------------------------------------------------------
	-- Send Mail
	Set @sSubject = (CASE WHEN @pLocationGrp='' THEN N'所有地區' ELSE 
							(Select top 1 wTitle from mLookup Where wType='country' and wCode=@sLocation) END) +N' 轉碼Top' +convert(varchar(10), @pRowNo)
	Set @sMailContext = N'時間: ' + convert(varchar(20), @sStartDate, 120) + N' 至 ' + convert(varchar(20), @sEndDate, 120) + CHAR(13) + CHAR(10) + 
						'Top'+convert(varchar(10), @pRowNo) + N' HKD轉碼(萬):' + CHAR(13) + CHAR(10) + 
						@sMailContext;
	---
	IF (@pIsSendMail = 'Y') BEGIN	
		SET @sRecipients = 'rosita.ip@suncity-group.com;rita.wong@suncity-group.com;marco@alliance.com.hk'
		--SET @sRecipients = 'marco@alliance.com.hk'
		IF @sRecipients != '' BEGIN			
			EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
					@subject = @sSubject,
					@body = @sMailContext,
					@body_format = 'TEXT';			
		END
	END
	ELSE BEGIN
		Select @sRecipients, @sSubject, @sMailContext
	END

	--------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	
	RETURN

END





GO
