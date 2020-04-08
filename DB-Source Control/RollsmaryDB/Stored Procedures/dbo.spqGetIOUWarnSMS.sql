SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸到期/過期SMS
*/
CREATE PROCEDURE [dbo].[spqGetIOUWarnSMS]
(
	/*
	-- AgentLevel =0
		-- exec spqGetIOUWarnSMS '','N','N', '01/28/2014', '', -5, '', '', ''
		-- exec spqGetIOUWarnSMS '','N','N', '01/28/2014', '','', 0, '', ''
		-- exec spqGetIOUWarnSMS '3000011155','N','Y', '01/28/2014', '', '', null, '', ''
	-- AgentLevel >0 
		-- exec spqGetIOUWarnSMS '','Y','N', '02/03/2013', '', 0, '', '', ''
		-- exec spqGetIOUWarnSMS '','Y','Y', '01/28/2014', '', null, '', '', ''
		-- exec spqGetIOUWarnSMS '','Y','N', '01/28/2014', 'A','', null, '', ''
	*/
	@pAgentCodeIn	    as			varchar(14) = null,	
	@pShowSubLevel      AS			varchar(1) = null,  -- N = 單一 / Y = 包括下線 / '' = All
	@pShowOverDue	    AS			varchar(1),		 -- Y = 只顯示過期M / N= 只顯示未過期M / '' = All	
	@pDate				AS			DATE = NULL,
	@pShowLineGrp		AS			nvarchar(10),		 -- 只顯示 one line Group (A-Z)	
	@pShowShareGrp		AS			nvarchar(10),		 -- 只顯示 ShareGroup (AA,BB,AAX)	
	@pOverDueDays		AS			int,				 -- (-5) 5 日後到期
	@pLineGrp			AS			NVARCHAR(10),
	@pMType				As			VARCHAR(10)		-- IOU = noraml IOU, F = 海外, Y =營運, default SET to IOU until Special IOU part is done.
)
AS
BEGIN
	SET NOCOUNT ON	
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(2)
    );
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;    
    ---------------------------------------------------------------------
    Declare @sReportType varchar(20), @sInclude smallint, @sYearMth varchar(6)
	-- Report Type (到期M/過期M + 單一/包括下線 + 所有/過期日數)
	SET @sReportType = (CASE WHEN @pShowOverDue ='N' THEN 'NORM' ELSE 'OVER' END) + 
						+ '_' + (CASE WHEN @pShowSubLevel ='Y' THEN 'SHARE' ELSE 'AGENT' END) + 
						+ '_' + (CASE WHEN @pOverDueDays is null THEN 'ALL' ELSE CAST(@pOverDueDays as varchar(10)) END)
	-------------------------------------------------------------------------------	
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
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
	Select w.RowID, w.wReportType, w.wAgentCodeIn, ag.wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, w.wShowOverDue, w.wShowSubLevel, 
		   w.wOverDueDays, w.wMessage, w.wNeedNotSend, 0 as wIsSelect, (CASE WHEN w.wStatus = 'C' THEN 'Y' ELSE 'N' END) as wSend,
		   w.wStatus, w.wSendDateTime, u.wCName as wUserName, ag.wAgentCode_Display
	From eIOUWarn w
		inner join mAgent ag on ag.wAgentCodeIn = w.wAgentCodeIn
		inner join mUsr u on u.RowID = w.wUpdBy
		Left Join @sLineGrpLst g on g.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
	Where w.wStatus In ('O','C')
		And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		And w.wDate = @pDate
		And (@pAgentCodeIn = '' Or w.wAgentCodeIn = @pAgentCodeIn)
		And (@pShowSubLevel = '' Or wShowSubLevel = @pShowSubLevel)
		And (@pShowOverDue = '' Or wShowOverDue = @pShowOverDue)
		And (@pOverDueDays is null Or wOverDueDays = @pOverDueDays)
		And (@pShowLineGrp='' or ag.wLineGrp=@pShowLineGrp)
		And (@pShowShareGrp='' or ag.wShareGrp=@pShowShareGrp)
		And (@pMType = '' OR w.wMType = @pMType)

END    







GO
