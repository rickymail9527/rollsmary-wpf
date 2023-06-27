SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetIOUWarnSMS]
(
	@pAgentCodeIn	    as			varchar(14) = null,	
	@pShowSubLevel      AS			varchar(1) = null,  -- N = 單一 / Y = 包括下線 / '' = All
	@pShowOverDue	    AS			varchar(1),		 -- Y = 只顯示過期M / N= 只顯示未過期M / '' = All	
	@pDate				AS			DATETIME = NULL,
	@pShowLineGrp		AS			nvarchar(10),		 -- 只顯示 one line Group (A-Z)	
	@pShowShareGrp		AS			nvarchar(10),		 -- 只顯示 ShareGroup (AA,BB,AAX)	
	@pOverDueDays		AS			int,				 -- (-5) 5 日後到期
	@pLineGrp			AS			NVARCHAR(10),
	@pMType				As			VARCHAR(10),		-- IOU = noraml IOU, F = 海外, Y =營運, default SET to IOU until Special IOU part is done.
	@pPageNum		AS int,
	@pPageSize		AS int,
	@pMsg			AS VARCHAR(100) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON	
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;    
    ---------------------------------------------------------------------
    DECLARE @sReportType nvarchar(20), @sInclude smallint, @sYearMth varchar(6)
    SELECT @sYearMth = dbo.fnGetNowPeriodYearMonth(dbo.fnGetMainCompNo(-1, ''))  
    
	-- Report Type (到期M/過期M/只有利息 + 單一/包括下線/直接授信(包括下線) + 所有/過期日數)
	SET @sReportType = (CASE WHEN @pShowOverDue ='N' THEN 'NORM' ELSE CASE WHEN @pShowOverDue ='I' THEN 'INT' ELSE 'OVER' END END) + 
						+ '_' + (CASE WHEN @pShowSubLevel ='Y' THEN 'SHARE' ELSE CASE WHEN @pShowSubLevel ='D' THEN 'DIRECT' ELSE 'AGENT' END END) + 
						+ '_' + (CASE WHEN @pOverDueDays is null THEN 'ALL' ELSE CAST(@pOverDueDays as varchar(10)) END)
	-------------------------------------------------------------------------------	
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '') WHERE wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
 --select * from @sLineGrpLst	
/********************/
	-------------------------------------------------------------------------------
	--- Status (S [Send], CS [Can Send], NS [Not Send])
	SET @pMsg = 'OK';

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = @pDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	;WITH cteAllIOUWarn AS (
	   SELECT RowID, wReportType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wStatus, 
	   wSendDateTime, wUpdBy, wDate, wMType FROM dbo.eIOUWarn AS eiw
	   UNION ALL
	   SELECT RowID, wReportType, wAgentCodeIn, wShowOverDue, wShowSubLevel, wOverDueDays, wMessage, wNeedNotSend, wStatus, 
	   wSendDateTime, wUpdBy, wDate, wMType FROM arch.vwIOUWarn AS viw WHERE @sUseArcheIOUTran = 'Y'
	),
	cteSMSTel AS (
	   SELECT
		  eust2.wAgentCodeIn,
		  STUFF((   SELECT DISTINCT ',' + '+' + eust.wDialCode + '-' + wTel
				  FROM dbo.eUsrSMSTel AS eust
				  INNER JOIN dbo.mUsrSMSGroup AS musg ON musg.wSMSGrp = eust.wSMSGrp
				  WHERE eust.wAgentCodeIn = eust2.wAgentCodeIn AND musg.wSMSType = 'SMS_IOUWARN' AND eust.wStatus <>'T'
				  FOR XML PATH('')
			   ), 1, 1, ''
			  ) AS wTelSMS
	   FROM dbo.eUsrSMSTel AS eust2
	   INNER JOIN dbo.mUsrSMSGroup AS musg2 ON musg2.wSMSGrp = eust2.wSMSGrp
	   WHERE musg2.wSMSType = 'SMS_IOUWARN' AND eust2.wStatus <> 'T'
	   GROUP BY eust2.wAgentCodeIn
	),
	tResult AS (
		Select w.RowID, w.wReportType, w.wAgentCodeIn, ag.wAgentCode, ag.wCName as wAgentCName, sms.wTelSMS, w.wShowOverDue, w.wShowSubLevel, 
			   w.wOverDueDays, w.wMessage, w.wNeedNotSend, 0 as wIsSelect, (CASE WHEN w.wStatus = 'C' THEN 'Y' ELSE 'N' END) as wSend,
			   w.wStatus, w.wSendDateTime, u.wCName as wUserName, ag.wAgentCode_Display
		From cteAllIOUWarn w
			INNER JOIN mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
			LEFT JOIN cteSMSTel AS sms ON sms.wAgentCodeIn = ag.wAgentCodeIn
			LEFT JOIN mUsr u on u.RowID = w.wUpdBy
			LEFT JOIN @sLineGrpLst g on g.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
		Where w.wStatus In ('O','C','I')
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And w.wDate = @pDate
			And (@pAgentCodeIn = '' Or w.wAgentCodeIn = @pAgentCodeIn)
			And (@pShowSubLevel = '' Or wShowSubLevel = @pShowSubLevel)
			And (@pShowOverDue = '' Or wShowOverDue = @pShowOverDue)
			And (@pOverDueDays is null Or wOverDueDays = @pOverDueDays)
			And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)
			And (@pShowShareGrp='' or ag.wShareGrp=@pShowShareGrp)
			And (@pMType = '' OR w.wMType = @pMType)
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wAgentCode
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END
GO
