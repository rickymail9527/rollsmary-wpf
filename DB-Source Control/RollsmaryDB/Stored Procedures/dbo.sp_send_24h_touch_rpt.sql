SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE procedure [dbo].[sp_send_24h_touch_rpt] 
as
set nocount on;

/*
	UPDATED on 21/09/2021 
	OP# 45147 場面接觸修改接觸條件(其他)
	-- EXEC RollsMary.[dbo].[sp_send_24h_touch_rpt] 
*/



declare @m_sSqlCommand nvarchar(max);
declare @m_sImportance nvarchar(100) = 'Normal';
/*收寄人*/
--declare @m_sRecipients nvarchar(500) = 'luis.loi@suncity-group.com;celestino.ali@suncity-group.com;brian.pun@suncity-group.com;jessica.o@suncity-group.com;chongkeng.iek@suncity-group.com;waicheng.cheong@suncity-group.com;mee.ng@suncity-group.com;MKT-VIP-Services@suncity-group.com;wing.lei@suncity-group.com;joe.auyeung@suncity-group.com;eunice.o@suncity-group.com;eunice.o@suncitygroup.com.mo';
/*CC收寄人*/
--declare @m_sCopy_recipients nvarchar(1000) = 'Operation.Department@suncity-group.com;infan.tang@suncity-group.com;iaoi.ng@suncity-group.com;avis.vong@suncity-group.com;waisi.kuok@suncity-group.com;mankun.hao@suncity-group.com;lei.kit@suncity-group.com;perry.chiang@suncity-group.com;coco.li@suncity-group.com;chaopeng.sun@suncity-group.com;kennykk.cheong@suncity-group.com;iokkam.lo@suncity-group.com;iatkuan.chan@suncity-group.com;ngousut.lam@suncity-group.com;alan.wong@suncity-group.com;chanfai.lau@suncity-group.com;lawrence.yip@suncity-group.com;chimeng.ng@suncity-group.com;pingellute.cheung@suncity-group.com;paul.tsai@suncity-manila.com;siolon.wong@suncity-manila.com;jianbo.sun@suncity-group.com;meilan.sit@suncity-group.com;edge.cheng@suncity-manila.com;kenny.tan@suncity-danang.com;ho.choi@suncity-group.com;mina.seo@suncity-group.com;kwon.sujin@suncity-group.com;jaehwan.oh@suncity-group.com;';

declare @m_sRecipients nvarchar(400) = 'brian.pun@suncity-group.com;joe.auyeung@suncity-group.com;';
declare @m_sCopy_recipients nvarchar(1000) = '';

--declare @m_sRecipients nvarchar(400) = 'kary.ng@suncity-group.com;';
--declare @m_sRecipients nvarchar(400) = 'kary.ng@suncity-group.com;brian.pun@suncity-group.com;';


IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
DROP TABLE #sPitTranList

IF OBJECT_ID('tempdb..#sCurPitTranList') IS NOT NULL 
DROP TABLE #sCurPitTranList

IF OBJECT_ID('tempdb..#sPitNeedContactList') IS NOT NULL 
DROP TABLE #sPitNeedContactList

IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL 
DROP TABLE #sCurrRate

IF OBJECT_ID('tempdb..#Temp') IS NOT NULL 
DROP TABLE #Temp

DECLARE 
@sDate			DATE = DATEADD(DAY, -1, GETUTCDATE()),
@sCurrYearMth	VARCHAR(6) = '',
@sCheckDate		DATE

begin

	SET @sCurrYearMth = CAST(YEAR(DATEADD(DAY, 1, @sDate)) AS VARCHAR(4)) + RIGHT('00' + CAST(MONTH(DATEADD(DAY, 1, @sDate)) AS VARCHAR(2)), 2)
	SET @sCheckDate = DATEADD(DAY, -14, @sDate)



/*
x 500萬本金開工
x 最近旅程有投訴之客人
x 新開戶
x 批額戶口首次本廳(不限本金金額)
x 現金客100萬或以上
x 30天或以上未進場
x 股東戶口/高度重視戶口
x 首次集團
*/

	CREATE TABLE #sPitTranList (
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		PitTranRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		PitYear				VARCHAR(4),
		PitMonth			VARCHAR(2),
		PitDate				DATE,
		CheckOutPitDate		DATE,
		RollTranNo			VARCHAR(14),
		CurrCode			VARCHAR(3),
		ContactType			VARCHAR(50),
		IsCurrDate			CHAR(1)
	)	

	INSERT INTO #sPitTranList
	(
	    CompNo,
	    CageCodeIn,
		PitTranRID,
	    AgentCodeIn,
	    PitYear,
	    PitMonth,
	    PitDate,
	    CheckOutPitDate,
		RollTranNo,
		CurrCode,
		ContactType,
		IsCurrDate
	)
	SELECT 
		pt.CompNo,
		pt.CageCodeIn,
		pt.RowID,
		pt.AgentCodeIn,
		pt.PitYear, 
		pt.PitMonth,
		pt.PitDate, 
		pt.CheckOutPitDate,
		pt.RollTranNo,
		pt.CurrCode,
		CASE WHEN pt.ContactType LIKE '%SHAREBLACKORPLAT%' THEN SUBSTRING(pt.ContactType,0, CHARINDEX('_', pt.ContactType)) ELSE pt.ContactType END,
		CASE WHEN @sDate BETWEEN pt.PitDate AND ISNULL(pt.CheckOutPitDate, @sDate) THEN 'Y' ELSE 'N' END
	FROM SUNERP.dbo.PitTran pt
	WHERE 
		pt.PitYear + pt.PitMonth = @sCurrYearMth
		AND pt.PitDate <= @sDate
		AND pt.RecStatus <> 'D'
		AND pt.ContactType != ''
		AND pt.RollTranNo <> ''


	;WITH cteTmpContactCount AS (
		SELECT 
			pt.CompNo,
			pt.AgentCodeIn,
			COUNT(pt.AgentCodeIn) AS ContactCount,
			SUM(CASE WHEN pt.IsCurrDate = 'Y' THEN 1 ELSE 0 END) AS CurrDateCount,
			SUM(CASE WHEN pt.IsCurrDate = 'Y' AND pc.RowID IS NOT NULL THEN 1 ELSE 0 END) AS CurrDateContactedCount,
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = 'COMPLAINCUSTOMER' THEN 1 ELSE 0 END) as 'ComplainCustomerCount',
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = 'SHAREBLACKORPLAT' THEN 1 ELSE 0 END) as 'ShareBlackOrPlatCount',
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = 'BIRTHDAY' THEN 1 ELSE 0 END) as 'BirthdayCount',
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = '60DAYSNOCHECKIN' THEN 1 ELSE 0 END) as '60DaysNoCheckInCount',
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = '500CAPITALCHECKIN' THEN 1 ELSE 0 END) as '500CapitalCheckinCount',
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = 'FIRSTCREDITCHECKIN' THEN 1 ELSE 0 END) as 'FirstCreditCheckInCount',
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = 'NEWAGENT' THEN 1 ELSE 0 END) as 'NewAgentCount',
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = 'FIRSTCHECKIN' THEN 1 ELSE 0 END) as 'FirstCheckInCount',
			SUM(CASE WHEN pt.IsCurrDate = 'Y' and pt.ContactType = 'OTHERS' THEN 1 ELSE 0 END) as 'OthersCount'
		FROM #sPitTranList pt
		LEFT JOIN SUNERP.dbo.PitContact pc
			ON pc.PitTranRID = pt.PitTranRID
			AND pc.RecStatus = 'A'			
		--WHERE pt.CompNo = 85
		GROUP BY 			
			pt.CompNo,
			pt.AgentCodeIn
	)
	SELECT
		ctcc.CompNo,
		mc.wCName AS company,
		SUM(CASE WHEN ctcc.CurrDateCount > 0 THEN 1 ELSE 0 END) AS 'CurrDateAgentCount', -- 本日戶口數
		SUM(CASE WHEN ctcc.CurrDateContactedCount > 0 THEN 1 ELSE 0 END) AS 'CurrDateAgentContactedCount',
        SUM(ctcc.CurrDateCount) AS 'CurrDateCount',	-- 本日總數
		SUM(ctcc.CurrDateContactedCount) AS 'CurrDateContactedCount',
		COUNT(ctcc.AgentCodeIn) AS 'CountAgentCodeIn', -- 本月戶口數
        SUM(ctcc.ContactCount) AS 'ContactCount',	-- 本月總數
        SUM(ctcc.ComplainCustomerCount) AS 'ComplainCustomerCount',
        SUM(ctcc.ShareBlackOrPlatCount) AS 'ShareBlackOrPlatCount',
        SUM(ctcc.BirthdayCount) AS 'BirthdayCount',
        SUM(ctcc.[60DaysNoCheckInCount]) AS '60DaysNoCheckInCount',
        SUM(ctcc.[500CapitalCheckinCount]) AS '500CapitalCheckinCount',
        SUM(ctcc.FirstCreditCheckInCount) AS 'FirstCreditCheckInCount',
        SUM(ctcc.NewAgentCount) AS 'NewAgentCount',
        SUM(ctcc.FirstCheckInCount) AS 'FirstCheckInCount',
		SUM(ctcc.OthersCount) AS 'OthersCount'
		INTO #Temp
	FROM cteTmpContactCount ctcc
	INNER JOIN Rollsmary.dbo.mCompany mc
		ON mc.wCompNo = ctcc.CompNo
	GROUP BY ctcc.CompNo, mc.wCName
	ORDER BY ctcc.CompNo



	IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
		DROP TABLE #sPitTranList

DECLARE @tableHTML  NVARCHAR(MAX) ;  
  
	SET @tableHTML =  
		N'<H1>['+cast(@sDate as varchar)+N'] 場面接觸記錄統計</H1>' +  
		N'<table border="1">' +  
		N'<tr><th>場館</th><th>本日應接觸戶口數</th><th>本日實際接觸戶口數</th><th>本日應接觸次數</th><th>本日實際接觸次數</th>'+
		N'<th>本月應接觸戶口總數</th><th>本月應接觸總數</th><th>最近旅程有投訴之客人</th>' + 
		N'<th>股東身份/黑卡身份/鉑金咭</th><th>當天生日</th>' +  
		N'<th>60天或以上未進場</th><th>500萬本金開工</th><th>批額戶口首次本廳</th><th>新開戶</th><th>首次集團</th><th>其他</th></tr>'+
		CAST ( (select 
				td = company,'',
				td = cast(CurrDateAgentCount as varchar),'',
				td = cast(CurrDateAgentContactedCount as varchar),'',
				td = cast(CurrDateCount as varchar),'',
				td = cast(CurrDateContactedCount as varchar),'',
				td = cast(CountAgentCodeIn as varchar),'',
				td = cast(ContactCount as varchar),'',
				td = cast(ComplainCustomerCount as varchar),'',
				td = cast(ShareBlackOrPlatCount as varchar),'',
				td = cast(BirthdayCount as varchar),'',
				td = cast([60DaysNoCheckInCount] as varchar),'',
				td = cast([500CapitalCheckinCount] as varchar),'',
				td = cast(FirstCreditCheckInCount as varchar),'',
				td = cast(NewAgentCount as varchar),'',
				td = cast(FirstCheckInCount as varchar),
				td = cast(OthersCount as varchar)
				from #Temp 
				order by CompNo 
				FOR XML PATH('tr'), TYPE   
		) AS NVARCHAR(MAX) ) +  
		N'</table>' ;  
  
	

	--print(@tableHTML)
	declare @EmailSubject nvarchar(300) = (N'['+cast(@sDate as varchar)+N'] 場面接觸記錄統計');

	EXEC msdb.dbo.sp_send_dbmail 
	@profile_name = 'PitPad_notification_profile',
	@importance = @m_sImportance,
	@recipients= @m_sRecipients,
	@copy_recipients= @m_sCopy_recipients,  
	@subject = @EmailSubject,  
	@body = @tableHTML,  
	@body_format = 'HTML' ;  

end

--exec dbo.[sp_send_24h_touch_rpt]
GO
