SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoBFExpense]
(
	--account_A16
	-- exec spqGetBFExpense 0, '201206', '1000000158', 'BFEXP'
	@pCompNo int,
    @pYearMth varchar(6),
    @pAgentCodeIn varchar(14),
    @pItemGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;	
    DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

    exec dbo.spqGetBFExpense 0, @pYearMth, @pAgentCodeIn, @pItemGrp
    
    /*
   	Declare @sYear varchar(4), @sMonth varchar(2)
	Set @sYear = LEFT(@pYearMth,4);
	Set @sMonth = SUBSTRING(@pYearMth, 5,2);    
	--------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Remark: Need to show the record if the 'C' at @pYearMth (e.wLastSettleDate >= spg.wEndDate)
	select e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCurrCode,
		e.wInAmt as wAmount, e.wRemark, e.wPeriodCodeIn, e.wActionType, e.wItemGrp,
		e.wUpdBy, e.wUpdDt, e.wCurDateTime as wFmDate, e.wCurDateTime as wToDate, e.wTotSetAmt, e.wExpirePeriod,
		isnull(s.wSettleAmt,0) as wSettleAmt, (e.wInAmt - wOutAmt - isnull(s.wSettleAmt,0)) as wOutstandAmt, 
		c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
		p.wCName as wUpdCName, p.wName as wUpdEName,
		a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wLineGrp,
		(sp.wYear + sp.wMonth) as wYearMth, spg.wEndDate
	From eBFTran e
	Left Join mCompany c on c.wCompNo = e.wCompNo
	Left Join mSettlePeriod sp on sp.wPeriodCodeIn = e.wPeriodCodeIn
	Left Join mSettlePeriod sp1 on sp1.wPeriodCodeIn = e.wPeriodCodeIn_Process
	Left Join mSettlePeriod spg on spg.wCompNo = e.wCompNo And spg.wYear = @sYear And spg.wMonth = @sMonth
	Left Join mUsr p on p.RowId = e.wUpdBy 
	Left Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn And upper(wType)='AGENT'
	Left Join	
		(Select ts.wBFRID, Sum(ts.wAmount) as wSettleAmt
			From mSettlePeriod s 
			Left Join eBFTran t on t.wCompNo = s.wCompNo And t.wPeriodCodeIn_Process=s.wPeriodCodeIn
			Left Join eBFTranSettle ts on ts.wSettleRId =t.RowID 
		  Where (s.wYear < @sYear Or (s.wYear = @sYear And s.wMonth <=@sMonth))
				And t.wAgentCodeIn = @pAgentCodeIn 
				--And (@pCompNo = '' Or t.wCompNo = @pCompNo)
		  Group by ts.wBFRID) as s on s.wBFRID = e.RowID
	Where (e.wItemGrp = @pItemGrp ) And e.wActionType=''
		And (sp1.wYear < @sYear Or (sp1.wYear = @sYear And sp1.wMonth <=@sMonth))
		And e.wAgentCodeIn =@pAgentCodeIn And (@pCompNo = '' Or e.wCompNo = @pCompNo)
		And (e.wStatus = 'O' Or (e.wStatus = 'C' And e.wLastSettleDate >= spg.wEndDate))
		And (e.wExpirePeriod ='' or e.wExpirePeriod >= @pYearMth)
		And (c.wstatus = 'A' And c.wNotForRolling = 0 )

*/
END




GO
