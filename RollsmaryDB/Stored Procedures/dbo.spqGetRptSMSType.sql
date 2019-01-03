SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetRptSMSType]
	/*
		exec spqGetRptSMSType '90901234;92311222;91520125'
		exec spqGetRptSMSType '93142598'
	*/
	@TEL nvarchar(200)
AS

BEGIN
SET NOCOUNT ON 
DECLARE @tmpTEL nvarchar(200)
/* use for edmx (wcf)
Declare @sTmpListSMS TAble
	(
	wAgentCode nvarchar(20),
	wAgentCode_Display nvarchar(30),
	wTel nvarchar(200),
	wTelSMS_Roll nvarchar(40),
	wTelSMS_IOU nvarchar(40),
	wTelSMS nvarchar(40),
	wTelSMS_Exp nvarchar(40),
	wTelSMS_OpIntroducer nvarchar(40)
);
select * From @sTmpListSMS
Return
*/

CREATE Table #tmpListSMS
(
	wAgentCode nvarchar(20),
	wAgentCode_Display nvarchar(30),
	wTel nvarchar(200),
	wTelSMS_Roll nvarchar(40),
	wTelSMS_IOU nvarchar(40),
	wTelSMS nvarchar(40),
	wTelSMS_Exp nvarchar(40),
	wTelSMS_OpIntroducer nvarchar(40)
);

DECLARE LoopTEL cursor FORWARD_ONLY for	
		(SELECT item as tmpTel FROM dbo.fnSplit(@TEL,';')  )

	OPEN LoopTEL
	FETCH NEXT FROM LoopTEL INTO @tmpTEL 
	WHILE (@@FETCH_STATUS = 0)
	BEGIN	
		
		Insert  INTO #tmpListSMS(wAgentCode,wAgentCode_Display,wTel,wTelSMS_Roll,wTelSMS_IOU,wTelSMS,wTelSMS_Exp,wTelSMS_OpIntroducer)
		Select 
			wAgentCode, 
			wAgentCode_Display,
			@tmpTEL as wTel, 
			(CASE WHEN wTelSMS_Roll like '%' + @tmpTEL + '%' THEN N'此戶口及其下線' ELSE '' END) as wTelSMS_Roll,
			(CASE WHEN wTelSMS_IOU like '%' + @tmpTEL + '%' THEN N'此戶口及其下線' ELSE '' END) as wTelSMS_IOU,
			(CASE WHEN wTelSMS like '%' + @tmpTEL +'%' THEN N'此戶口' ELSE '' END) as wTelSMS,
			(CASE WHEN wTelSMS_Exp like '%' + @tmpTEL + '%' THEN N'此戶口' ELSE '' END) as wTelSMS_Exp,
			(CASE WHEN wTelSMS_OpIntroducer like '%' + @tmpTEL + '%' THEN N'此戶口' ELSE '' END) as wTelSMS_OpIntroducer
			
		From 
			mAgent 
		Where 
			wTelSMS 
				like 
				'%' + @tmpTEL + '%' 
				or
			wTelSMS_Roll 
				like 
				'%' + @tmpTEL + '%' 
				or
			wTelSMS_IOU 
				like 
				'%' + @tmpTEL + '%' 
				or
			wTelSMS_Exp 
				like 
				'%' + @tmpTEL + '%'
				or
			wTelSMS_OpIntroducer 
				like 
				'%' + @tmpTEL + '%'
		Order by 
			wSort1, 
			wSort2, 
			wSort3

		FETCH NEXT FROM LoopTEL INTO @tmpTEL 
	END	
	CLOSE LoopTEL
	DEALLOCATE LoopTEL;	
	-----
	select * from #TmpListSMS
	
		
	IF OBJECT_ID('tempdb..#tmpListSMS') IS NOT NULL
		DROP TABLE #tmpListSMS

END




GO
