SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	追數 細數
*/
CREATE PROCEDURE [dbo].[spqGetCreditControlDtl]
(
	/*
		exec dbo.spqGetCreditControlDtl '', '07/23/2013', ''
	*/
	@pAgentCodeIn	    as			varchar(14) = null,
	@pDate				AS			DATETIME = NULL,
	@pLineGrp NVARCHAR(10)
)
AS
BEGIN	
	SET NOCOUNT ON	
	--DECLARE @sCompList TABLE
 --   (
 --       wCompNo int primary key
 --   );
	
 

	Create table #sAfterSpecicalRtnList
    (
		wTranType varchar(5),
		wRefNo varchar(15),		
        wAgentCodeIn varchar(14),
        wAfterSettleAmt NUMERIC(18,4) default 0
    );
    
	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wLevel int,
	);
	
	Create table #MarkertLst(
		wAgentCodeIn  varchar(14), 
		wSiteName nvarchar(20) , 
		wOutstandingExpire  NUMERIC(18,4),
		wOutstandingNonExpire  NUMERIC(18,4)		
	);



--	Declare @MarkertLst TABLE
--(
--		wAgentCodeIn  varchar(18), 
--		wSiteName nvarchar(50) , 
--		wOutstandingExpire  NUMERIC(18,4),
--		wOutstandingNonExpire  NUMERIC(18,4)
--);
--Select * from @MarkertLst

    ---------------------------------------------------------------------
    Declare @sAgentCount int, @sEndDateTime as datetime
    Declare @sCurrentDate Datetime, @sCutOffDate Datetime, @sYearMth varchar(6)
    Declare @sDefaultMainCompNo int
	Set @sCurrentDate = (CASE WHEN @pDate > CONVERT(date, GETDATE()) THEN CONVERT(date, GETDATE()) ELSE @pDate END)
	SET @sCutOffDate = @pDate;
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	

    -- Get AgentLevel List
	Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo = @sDefaultMainCompNo And convert(date, GETDATE()) between wStartDate And wEndDate 
	----

    ---------------------------------------------------------------------
    
	
		--eSpecialIOUTran
	
	--	Insert #MarkertLst
			SELECT
				
				iou.wAgentCodeIn, 
				Ml.wTitle   AS wSiteName,	
				Case when(datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay)>0  Then (iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0)) Else 0 End as wOutstandingExpire
				,Case when(datediff(day, CONVERT(date, iou.wCheckOutDateTime), @sCutOffDate)+1-iou.wCreditDay)>0 Then 0 Else (iou.wAmountHKD - ISNULL(iou.wTotSetAmt, 0) ) End as wOutstandingNonExpire
			Into #TotalMarker
			FROM
				eSpecialIOUTran iou		
				inner join mAgent ag on ag.wAgentCodeIn = iou.wAgentCodeIn 
				LEFT Join mLookUp as ML on iou.wSite=ml.wCode and ML.wType='IOUSITE'
			WHERE
				iou.wType In ('F')
			And
				(@pAgentCodeIn = '' or iou.wAgentCodeIn = @pAgentCodeIn)
			And
				(iou.wTranType In ('IO','CIO','SO','TSO', 'CWO'))
			AND
				(Convert(date, isnull(iou.wCheckOutDateTime,@pDate)) <= @pDate )
			AND
				(iou.wStatus = 'O' or convert(date, iou.wLastSettleDate) > @pDate)
			AND
				((@pLineGrp = '' )
				or 
				ag.wLineGrp = @pLineGrp)
			And  
				iou.wSite!=''
		
	Insert #MarkertLst
	Select 
		wAgentCodeIn,
		wSiteName,
		sum(wOutstandingExpire) as wOutstandingExpire,
		sum(wOutstandingNonExpire) as wOutstandingNonExpire
	
	From 
		#TotalMarker

	Group By 
		wSiteName,
		wAgentCodeIn

	Insert #MarkertLst
	Select 
		@pAgentCodeIn as wAgentCodeIn,
		N'總計' as wSiteName,
		sum(wOutstandingExpire) as wOutstandingExpire,
		sum(wOutstandingNonExpire) as wOutstandingNonExpire
	From 
		#TotalMarker
	Select * From #MarkertLst


	IF OBJECT_ID('tempdb..#sAfterSpecicalRtnList') IS NOT NULL
		DROP TABLE #sAfterSpecicalRtnList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#MarkertLst') IS NOT NULL
		DROP TABLE #MarkertLst

END






GO
