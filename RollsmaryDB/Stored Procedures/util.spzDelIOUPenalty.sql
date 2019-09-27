SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzDelIOUPenalty]
(
	/*
		1. Delete eIOUPenaltyDtl Transaction which is generate after the CutOffDate
		2. Update the value of eIOUPenalty
	*/
	/*
		exec util.spzDelIOUPenalty '201308', 'IOU', '07/30/2013', '', 'N'
		exec util.spzDelIOUPenalty '201308', 'F', '07/30/2013', '', 'N'
		exec util.spzDelIOUPenalty '201308', 'Y', '07/30/2013', '', 'N'
	*/
	@pYearMth varchar(6),
	@pMType	varchar(10),			-- IOU=IOU F=海外, Y=營運
	@pCutOffDate datetime,
	@pLineGrp nvarchar(10), 		
	@pProcessDel varchar(1)		-- Y/N	
)
AS
BEGIN
	SET NOCOUNT ON 
    Create table #sPenDtlList 
    (		
		wPenaltyRid bigint,
		wTotPenalty NUMERIC(18,4),
		wRtnAmt NUMERIC(18,4),
		wBFRemain NUMERIC(18,4),
		wRemainAmt NUMERIC(18,4),
		wTotPenaltyHKD NUMERIC(18,4),
		wRtnAmtHKD NUMERIC(18,4),
		wBFRemainHKD NUMERIC(18,4),
		wRemainAmtHKD NUMERIC(18,4),
		wPenaltyDays int		
    );  	
	Create table #sLineGrpLst
    (
        wLineGrp nvarchar(10),
    );
	Create table #sIOUList 
    (		
		wAgentCodeIn varchar(14),
		wIOURid bigint
    );  	
	--------------------------------------------------------------------------------------------	
	Declare @sLastDate datetime, @sUpdBy bigint, @sUpdDt datetime
	Declare @sInclude smallint
	SET @sUpdBy = 1000000000;
	SET @sUpdDt = CONVERT(date, GETDATE()); 
    --------------------------------------------------------------------------------------------
	-- Get Line Group Info
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO #sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '') WHERE (wLineGrp != '' AND wLineGrp NOT IN ('Q','R'));
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @pLineGrp
	END
	--------------------------------------------------------------------------------------------	
	-- Get AgentCodeIn from IOU if the no IOUPenalty Header Existed
	if (@pMType = 'IOU') begin
		Insert into #sIOUList
			Select max((CASE WHEN isnull(iou.wAgentCodeInRoll,'') <>'' THEN iou.wAgentCodeIn ELSE iou.wAgentCodeInRoll END)), iou.RowID
				from eIOUPenaltyDtl d 
				Left join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
				inner join eiouTran iou on iou.RowID=d.wIOURid
				inner Join mAgent m on m.wAgentCodeIn=(CASE WHEN isnull(iou.wAgentCodeInRoll,'') <>'' THEN iou.wAgentCodeIn ELSE iou.wAgentCodeInRoll END)
				Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.RowID is null And d.wMType = @pMType
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			Group by iou.RowID 
	end
    else if (@pMType = 'F') begin
		Insert into #sIOUList
			Select max((CASE WHEN isnull(iou.wAgentCodeInRoll,'') <>'' THEN iou.wAgentCodeIn ELSE iou.wAgentCodeInRoll END)), iou.RowID
				from eIOUPenaltyDtl d 
				Left join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
				inner join eSpecialIOUTran iou on iou.RowID=d.wIOURid And iou.wType='F'
				inner Join mAgent m on m.wAgentCodeIn=(CASE WHEN isnull(iou.wAgentCodeInRoll,'') <>'' THEN iou.wAgentCodeIn ELSE iou.wAgentCodeInRoll END)
				Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.RowID is null And d.wMType = @pMType
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			Group by iou.RowID
	end
	else if (@pMType = 'Y') begin
		Insert into #sIOUList
			Select max((CASE WHEN isnull(iou.wAgentCodeInRoll,'') <>'' THEN iou.wAgentCodeIn ELSE iou.wAgentCodeInRoll END)), iou.RowID
				from eIOUPenaltyDtl d 
				Left join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
				inner join eSpecialIOUTran iou on iou.RowID=d.wIOURid And iou.wType='Y'
				inner Join mAgent m on m.wAgentCodeIn=(CASE WHEN isnull(iou.wAgentCodeInRoll,'') <>'' THEN iou.wAgentCodeIn ELSE iou.wAgentCodeInRoll END)
				Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.RowID is null And d.wMType = @pMType
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			Group by iou.RowID
	end
	--------------------------------------------------------------------------------------------	
	IF (@pProcessDel = 'N')
	BEGIN
		--- IOU Penalty Detail Tran (with header)
		Select @pLineGrp as wLineGrp, 'eIOUPenaltyDtl' as wType, d.wDate, COUNT(*) from eIOUPenaltyDtl d
				inner join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
				inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.wSystem = 'Y' 
				And i.wMType = @pMType
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			Group by d.wDate
		union all	
		--- IOU Penalty Detail Tran (without header)
		Select @pLineGrp as wLineGrp, 'eIOUPenaltyDtl-w/o-header', d.wDate, COUNT(*) from eIOUPenaltyDtl d
				Left join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
				inner join #sIOUList iou on iou.wIOURid = d.wIOURid
			Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.RowID is null 
				And d.wMType = @pMType
			Group by d.wDate
		union all	
		--- IOU Penalty Tran
		Select @pLineGrp as wLineGrp, 'eIOUPenalty', null, COUNT(*) from eIOUPenalty i
				inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where i.wYearMth = @pYearMth and i.wSystem = 'Y' 
				And i.wMType = @pMType
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		Order by wDate, wType
	END
	ELSE IF (@pProcessDel = 'Y')
	BEGIN
		---- skip trigger Log
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipTableLog' as varbinary(128))
		set Context_info @sContext_info	
		BEGIN TRY
			BEGIN TRAN			
			----------------------------------------------------------------------------------------
			Select @sLastDate = isnull(MAX(d.wDate), @pCutOffDate) From eIOUPenaltyDtl d
					inner join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
					inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where d.wYearMth = @pYearMth And d.wDate <= @pCutOffDate And i.wSystem = 'Y' And i.wMType = @pMType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			--/*
			--- Update IOU Penalty Detail
			Delete from d
				from eIOUPenaltyDtl d 
					inner join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
					inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.wSystem = 'Y' And i.wMType = @pMType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			--
			Delete from d
				from eIOUPenaltyDtl d 
					Left join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
					inner join #sIOUList iou on iou.wIOURid = d.wIOURid
				Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.RowID is null And d.wMType = @pMType

			--- Update IOU Penalty
			Insert into #sPenDtlList
				Select d.wPenaltyRID, 
					sum(d.wCurPenalty) as wTotPenalty, sum(d.wRtnAmt) as wRtnAmt, 
					max(d.wBFRemain) as wBFRemain, MIN(d.wRemainAmt) as wRemainAmt,
					sum(d.wCurPenaltyHKD) as wTotPenaltyHKD, sum(d.wRtnAmtHKD) as wRtnAmtHKD, 
					max(d.wBFRemainHKD) as wBFRemainHKD, MIN(d.wRemainAmtHKD) as wRemainAmtHKD,
					SUM(d.wPenaltyDays) as wPenaltyDays
				From eIOUPenaltyDtl d
					inner join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D' And i.wMType = @pMType
					inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where d.wYearMth = @pYearMth And d.wDate <= @sLastDate
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				Group by d.wPenaltyRID
			--
			Update i Set wInAmt = d.wTotPenalty, wRtnAmt = d.wRtnAmt, wRtnDate = null, wPenaltyDays = d.wPenaltyDays,
						 wCurPenalty = d.wTotPenalty, wBFRemain = d.wBFRemain, wRemainAmt = d.wRemainAmt, 
						 wInAmtHKD = d.wTotPenaltyHKD, wRtnAmtHKD = d.wRtnAmtHKD,
						 wCurPenaltyHKD = d.wTotPenaltyHKD, wBFRemainHKD = d.wBFRemainHKD, wRemainAmtHKD = d.wRemainAmtHKD,
						 wLastGenDate = @pCutOffDate,
						 wStatus = (CASE WHEN d.wTotPenalty != i.wTotSettleAmt THEN 'O' ELSE 'C' END),
						 wUpdBy = @sUpdBy, wUpdDt = @sUpdDt
				From eIOUPenalty i
					inner Join #sPenDtlList d on d.wPenaltyRid = i.RowID
				Where i.wYearMth = @pYearMth And i.wSystem ='Y' And i.wMType = @pMType
			--
			Update i Set wInAmt = 0, wRtnAmt = 0, wRtnDate = null, wPenaltyDays = 0,
						 wCurPenalty = 0, wBFRemain = d.wBFRemain, wRemainAmt = d.wRemainAmt, 
						 wInAmtHKD = d.wTotPenaltyHKD, wRtnAmtHKD = d.wRtnAmtHKD,
						 wCurPenaltyHKD = d.wTotPenaltyHKD, wBFRemainHKD = d.wBFRemainHKD, wRemainAmtHKD = d.wRemainAmtHKD,
						 wLastGenDate = @pCutOffDate,
						 wStatus = (CASE WHEN d.wTotPenalty != i.wTotSettleAmt THEN 'O' ELSE 'C' END),
						 wUpdBy = @sUpdBy, wUpdDt = @sUpdDt
				From eIOUPenalty i
					Left Join #sPenDtlList d on d.wPenaltyRid = i.RowID
					inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where i.wYearMth = @pYearMth And i.wSystem ='Y' And d.wPenaltyRid is null And i.wMType = @pMType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			--*/

			/*
			--- Update IOU Penalty Detail
			Select *
				from eIOUPenaltyDtl d 
					inner join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
					inner Join mAgent m on m.wAgentCodeIn=i.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.wSystem = 'Y' And i.wMType = @pMType
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			--
			Select *
				from eIOUPenaltyDtl d 
					Left join eIOUPenalty i on i.RowID = d.wPenaltyRID And d.wType = 'D'
					inner join #sIOUList iou on iou.wIOURid = d.wIOURid
				Where d.wYearMth = @pYearMth And d.wDate > @pCutOffDate And i.RowID is null And d.wMType = @pMType
			*/
			---------------------------------------------------------------------------------------			
			-- Add Log when update
			declare @sContentNew NVARCHAR(1000),
					@sLogRtnCode NVARCHAR(1000),
					@sLogErrMsg NVARCHAR(1000)
			SET @sContentNew = 'pYearMth:' + fns.ToString(@pYearMth) + ','  + 
									'pMType:' + fns.ToString(@pMType) + ','  + 
									'pCutOffDate:' + fns.ToString(@pCutOffDate)  + ',' +
									'pLineGrp:' + fns.ToString(@pLineGrp) + ','  + 
									'pProcessDel: ' + fns.ToString(@pProcessDel)
			SET @sUpdDt = GETDATE()
			--
			exec spa.WriteTableLog 10, N'1000000001', '', null, N'spzDelIOUPenalty', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
											@sLogRtnCode output, @sLogErrMsg output
			---------------------------------------------------------------------------------------
			COMMIT;
		END TRY
		BEGIN CATCH
			if @@TRANCOUNT <> 0 ROLLBACK;
		END CATCH		
	END
	----------------------------------------------------------------------------------------------

	IF OBJECT_ID('tempdb..#sPenDtlList') IS NOT NULL
		DROP TABLE #sPenDtlList

END






GO
