CREATE   PROCEDURE [spq].[GetRptSMSType]
	/*
		版面: 戶口SMS類型表

		exec [spq].[GetRptSMSType] '90901234;92311222;91520125'
		exec [spq].[GetRptSMSType] '','q'
	*/
	@TEL NVARCHAR(200),
	@pLineGrp NVARCHAR(10) 
AS

BEGIN
SET NOCOUNT ON 
DECLARE @tmpTEL NVARCHAR(200)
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

CREATE TABLE #tmpListSMS
(
	wAgentCode NVARCHAR(20),
	wAgentCode_Display NVARCHAR(30),
	wTel NVARCHAR(200),
	wTelSMS_Roll NVARCHAR(40),
	wTelSMS_IOU NVARCHAR(40),
	wTelSMS NVARCHAR(40),
	wTelSMS_Exp NVARCHAR(40),
	wTelSMS_OpIntroducer NVARCHAR(40)
);

DECLARE LoopTEL cursor FORWARD_ONLY for	
		(SELECT item as tmpTel FROM dbo.fnSplit(@TEL,';')  )

	OPEN LoopTEL
	FETCH NEXT FROM LoopTEL INTO @tmpTEL 
	WHILE (@@FETCH_STATUS = 0)
	BEGIN	
		
		INSERT  INTO #tmpListSMS(wAgentCode,wAgentCode_Display,wTel,wTelSMS_Roll,wTelSMS_IOU,wTelSMS,wTelSMS_Exp,wTelSMS_OpIntroducer)
		SELECT 
			wAgentCode, 
			wAgentCode_Display,
			@tmpTEL AS wTel, 
			(CASE WHEN wTelSMS_Roll LIKE '%' + @tmpTEL + '%' THEN N'此戶口及其下線' ELSE '' END) AS wTelSMS_Roll,
			(CASE WHEN wTelSMS_IOU LIKE '%' + @tmpTEL + '%' THEN N'此戶口及其下線' ELSE '' END) AS wTelSMS_IOU,
			(CASE WHEN wTelSMS LIKE '%' + @tmpTEL +'%' THEN N'此戶口' ELSE '' END) AS wTelSMS,
			(CASE WHEN wTelSMS_Exp LIKE '%' + @tmpTEL + '%' THEN N'此戶口' ELSE '' END) AS wTelSMS_Exp,
			(CASE WHEN wTelSMS_OpIntroducer LIKE '%' + @tmpTEL + '%' THEN N'此戶口' ELSE '' END) AS wTelSMS_OpIntroducer
			
		FROM 
			mAgent 
		WHERE 
			(wTelSMS 
				LIKE 
				'%' + @tmpTEL + '%' 
				OR
			wTelSMS_Roll 
				LIKE 
				'%' + @tmpTEL + '%' 
				OR
			wTelSMS_IOU 
				LIKE 
				'%' + @tmpTEL + '%' 
				OR
			wTelSMS_Exp 
				LIKE 
				'%' + @tmpTEL + '%'
				OR
			wTelSMS_OpIntroducer 
				LIKE 
				'%' + @tmpTEL + '%')
			AND (
			 @pLineGrp = '' OR wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp
			) --20170504  R#30577 加上wLineGrp處理 
		ORDER BY 
			wSort1, 
			wSort2, 
			wSort3

		FETCH NEXT FROM LoopTEL INTO @tmpTEL 
	END	
	CLOSE LoopTEL
	DEALLOCATE LoopTEL;	
	-----
	SELECT * FROM #TmpListSMS
	
		
	IF OBJECT_ID('tempdb..#tmpListSMS') IS NOT NULL
		DROP TABLE #tmpListSMS

END



GO


