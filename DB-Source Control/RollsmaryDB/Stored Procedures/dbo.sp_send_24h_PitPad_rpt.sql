SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE procedure [dbo].[sp_send_24h_PitPad_rpt] 
as
set nocount on;

declare @m_sSqlCommand nvarchar(max);
declare @m_sImportance nvarchar(100) = 'LOW';
--declare @m_sRecipients nvarchar(400) = 'luis.loi@suncity-group.com;celestino.ali@suncity-group.com;brian.pun@suncity-group.com;jessica.o@suncity-group.com;chongkeng.iek@suncity-group.com;waicheng.cheong@suncity-group.com;mee.ng@suncity-group.com;MKT-VIP-Services@suncity-group.com;Operation.Department@suncity-group.com;';
/*CC收寄人*/
--declare @m_sCopy_recipients nvarchar(1000) = 'Operation.Department@suncity-group.com;infan.tang@suncity-group.com;iaoi.ng@suncity-group.com;avis.vong@suncity-group.com;waisi.kuok@suncity-group.com;mankun.hao@suncity-group.com;lei.kit@suncity-group.com;perry.chiang@suncity-group.com;coco.li@suncity-group.com;chaopeng.sun@suncity-group.com;kennykk.cheong@suncity-group.com;iokkam.lo@suncity-group.com;iatkuan.chan@suncity-group.com;ngousut.lam@suncity-group.com;alan.wong@suncity-group.com;chanfai.lau@suncity-group.com;lawrence.yip@suncity-group.com;chimeng.ng@suncity-group.com;pingellute.cheung@suncity-group.com;paul.tsai@suncity-manila.com;siolon.wong@suncity-manila.com;jianbo.sun@suncity-group.com;meilan.sit@suncity-group.com;edge.cheng@suncity-manila.com;kenny.tan@suncity-danang.com;ho.choi@suncity-group.com;mina.seo@suncity-group.com;kwon.sujin@suncity-group.com;jaehwan.oh@suncity-group.com;';


--declare @m_sRecipients nvarchar(400) = 'luis.loi@suncity-group.com;celestino.ali@suncity-group.com;brian.pun@suncity-group.com;jessica.o@suncity-group.com;chongkeng.iek@suncity-group.com;waicheng.cheong@suncity-group.com;mee.ng@suncity-group.com;';

declare @m_sRecipients nvarchar(400) = 'brian.pun@suncity-group.com;';
declare @m_sCopy_recipients nvarchar(1000) = '';



declare @prevDate date = DATEADD(DAY, -1, GETUTCDATE());

begin

	if OBJECT_ID('tempdb..#Temp')is not NULL
	drop table #Temp;

	--PitPad data
	 WITH ctePitTotalCount AS (
	  SELECT pt.CompNo, pt.CageCodeIn, pts.PitTranRID, pt.AdmissionID FROM SUNERP.dbo.PitTran pt
	  INNER JOIN SUNERP.dbo.PitTranSMS pts
	   ON pts.PitTranRID = pt.RowID
	  WHERE 
	   pt.PitDate = @prevDate   
	   AND pt.RecStatus <> 'D'
	  GROUP BY pt.CompNo,
					 pt.CageCodeIn,
		 pts.PitTranRID,
		 pt.AdmissionID
	 ),
	 ctePitPadTotal AS (
	  SELECT pt.CompNo, pt.CageCodeIn, pts.PitTranRID FROM SUNERP.dbo.PitTran pt
	  INNER JOIN SUNERP.dbo.PitTranSMS pts
	   ON pts.PitTranRID = pt.RowID
	  WHERE 
	   pt.PitDate = @prevDate
	   AND pts.InputType = 'PITPAD'
	   AND pt.RecStatus <> 'D'
	  GROUP BY pt.CompNo,
					 pt.CageCodeIn,
		 pts.PitTranRID
	 ),
	 cteTotalPitPadCnt AS (
	  SELECT ct.CompNo,
				   ct.CageCodeIn,
				   COUNT(ct.PitTranRID) AS TotalCnt
	  FROM ctePitPadTotal ct
	  GROUP BY ct.CompNo,
					 ct.CageCodeIn
	 ),
	 cteTotalPitCnt AS (
	  SELECT ct.CompNo,
				   ct.CageCodeIn,
				   COUNT(ct.PitTranRID) AS TotalCnt,
		  SUM(CASE WHEN ct.AdmissionID = 0 THEN 1 ELSE 0 END) AS LiveCnt,
		  SUM(CASE WHEN ct.AdmissionID = 0 THEN 0 ELSE 1 END) AS TebCnt
	  FROM ctePitTotalCount ct
	  GROUP BY ct.CompNo,
					 ct.CageCodeIn
	 )
	 SELECT 
	 mc.wCName AS [venue],
	 cpc.LiveCnt as [NoOfLive],
	 cpc.TebCnt as [NoOfDianTou],
	 cpc.TotalCnt as TotalCnt,
	 ISNULL(ctc.TotalCnt, 0) AS [NoOfPitTranRID],
	 (CAST(ROUND((CAST(ISNULL(ctc.TotalCnt, 0) AS float) / 
	 CAST(cpc.TotalCnt AS float) * 100),2) AS varchar) + '%') as [percentWhole],
	 (case when ISNULL(ctc.TotalCnt, 0) = 0 then '0%' 
	 else CAST(ROUND((CAST(ISNULL(ctc.TotalCnt, 0) AS float) / 
	 CAST(ISNULL(cpc.LiveCnt, 0) AS float) * 100), 2) AS varchar) + '%' end) as [percentLive] into #Temp
	 FROM cteTotalPitCnt cpc
	 LEFT JOIN cteTotalPitPadCnt ctc
	  ON ctc.CompNo = cpc.CompNo
	  AND ctc.CageCodeIn = cpc.CageCodeIn
	 INNER JOIN Rollsmary.dbo.mCage mc
	  ON mc.wCompNo = cpc.CompNo
	  AND mc.wCageCodeIn = cpc.CageCodeIn
	  WHERE mc.wCompNo NOT IN (18,30)
	

    DECLARE @tableHTML  NVARCHAR(MAX) ;  
  
	SET @tableHTML =  
		N'<H1>['+cast(@prevDate as varchar)+N'] PitPad跟進記錄統計</H1>' +  
		N'<table border="1">' +  
		N'<tr><th>場館</th><th>場面總數</th><th>PitPad跟進總數</th>' +  
		N'<th>PitPad使用比例</th></tr>'+
		CAST ( ( select 
				td = venue,'',
				td = cast(TotalCnt as varchar),'',
				td = cast(NoOfPitTranRID as varchar),'',
				td = percentLive
				from #Temp 
				FOR XML PATH('tr'), TYPE   
		) AS NVARCHAR(MAX) ) +  
		N'</table>' ;  
  
	-- print(@tableHTML)
	declare @EmailSubject nvarchar(300) = (N'['+cast(@prevDate as varchar)+N'] PitPad跟進記錄統計');

	EXEC msdb.dbo.sp_send_dbmail 
	@profile_name = 'PitPad_notification_profile',
	@importance = @m_sImportance,
	@recipients= @m_sRecipients,  
	@copy_recipients= @m_sCopy_recipients,
	@subject = @EmailSubject,  
	@body = @tableHTML,  
	@body_format = 'HTML' ;  

end

--exec [dbo].[sp_send_24h_PitPad_rpt]
GO
