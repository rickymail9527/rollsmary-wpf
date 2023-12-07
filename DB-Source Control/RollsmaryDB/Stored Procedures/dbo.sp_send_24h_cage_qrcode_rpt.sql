SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE procedure [dbo].[sp_send_24h_cage_qrcode_rpt] 
as
set nocount on;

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




declare @prevDate date = CONVERT(DATE, DATEADD(DAY, -1, GETUTCDATE()), 102);


begin

	if OBJECT_ID('tempdb..#Temp')is not NULL
	drop table #Temp;

WITH pitTranRaw AS 
(
	--PITPAD帳房出碼
	Select c.wCageCodeIn, c.wCName, t.title from SUNERP.dbo.PitTranRequest ptr
	left join Rollsmary.dbo.mAgent a on ptr.AgentCodeIn = a.wAgentCodein
	left join Rollsmary.dbo.mCage c on ptr.CageCodeIn = c.wCageCodeIn
	left join (SELECT 
	  lui.*  
	 FROM SUNERP.dbo.LookUpItem lui
	 WHERE 
	  lui.RecType IN ('CAGE_REQ', 'CAGE_REQ_STATUS')
	  AND lui.RecStatus = 'A') t on ptr.TranType = t.RecCode
	  AND ptr.SourceType = 'QRCODE' 
	where  CONVERT(DATE, ptr.CrtTimestamp, 102) = @prevDate
	--and TranType = 'CHECKIN'
	and ptr.RecStatus = 'C'
	and ptr.AgentCodeIn != '1000031235'
)

Select wCName as venue,
		count(CASE WHEN Title = N'入場' THEN 1 END) as [NumOfIn],
		count(CASE WHEN Title = N'存款' THEN 1 END) as [NumOfDeposit],
		count(CASE WHEN Title = N'取款' THEN 1 END) as [NumOfWithdraw],
		count(CASE WHEN Title = N'出佣' THEN 1 END) as [NumOfCommission],
		count(CASE WHEN Title = N'轉賬' THEN 1 END) as [NumOfTransfer] into #Temp
		from pitTranRaw
group by wCName
order by [NumOfIn] desc

DECLARE @tableHTML  NVARCHAR(MAX) ;  
  
	SET @tableHTML =  
		N'<H1>['+cast(@prevDate as varchar)+N'] 查數易QRCODE使用記錄</H1>' +  
		N'<table border="1" width="100%">' +  
		N'<tr><th>場館</th><th>入場</th><th>存款</th><th>取款</th><th>出佣</th>' +  
		N'<th>轉帳</th></tr>'+
		CAST ( (select 
				td = venue,'',
				td = cast(NumOfIn as varchar),'',
				td = cast(NumOfDeposit as varchar),'',
				td = cast(NumOfWithdraw as varchar),'',
				td = cast(NumOfCommission as varchar),'',
				td = cast(NumOfTransfer as varchar)
				from #Temp 
				order by NumOfIn desc
				FOR XML PATH('tr'), TYPE   
		) AS NVARCHAR(MAX) ) +  
		N'</table>' ;  
  
	--print(@tableHTML)
	declare @EmailSubject nvarchar(300) = (N'['+cast(@prevDate as varchar)+N'] 查數易QRCODE使用記錄');

	EXEC msdb.dbo.sp_send_dbmail 
	@profile_name = 'PitPad_notification_profile',
	@importance = @m_sImportance,
	@recipients= @m_sRecipients,
	@copy_recipients= @m_sCopy_recipients,  
	@subject = @EmailSubject,  
	@body = @tableHTML,  
	@body_format = 'HTML' ;  

end

--exec dbo.[sp_send_24h_cage_qrcode_rpt]
GO
