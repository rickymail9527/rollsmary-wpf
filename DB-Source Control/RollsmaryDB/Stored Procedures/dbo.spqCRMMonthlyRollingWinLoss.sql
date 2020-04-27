SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

 CREATE PROCEDURE [dbo].[spqCRMMonthlyRollingWinLoss]
(
	/*		
		exec spqCRN_MonthWinLoss '1000010180', '2013', '02'
		
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pYear AS VARCHAR(4),
	@pMonth AS VARCHAR(2)
	
)
AS
BEGIN
	SET NOCOUNT ON
    
    DECLARE @sRtnLst TABLE
    (
        wRollingAmount		NUMERIC (22,4) DEFAULT 0,
		wWinloss			NUMERIC (18,4) DEFAULT 0
	);
    -- End ---------------------------------------


	DECLARE @sWinloss NUMERIC (18,4) ,@sRollingAmount NUMERIC (18,4) 
	SELECT @sWinloss = SUM(wWinLoss)  FROM vwCustWinLossTranDisplay WHERE YEAR(wDate)=@pYear and MONTH(wDate)=@pMonth and wAgentCodeIn=@pAgentCodeIn

	Select 
		@sRollingAmount= SUM(rd.wRolling)
    From 
		mSettlePeriod s 
	inner Join 
		eRollTranDtl rd on rd.wPeriodCodeIn=s.wPeriodCodeIn
	inner Join 
		eRollTran t on t.wTranNo=rd.wTranNo				
	Where 
		t.wAgentCodeIn = @pAgentCodeIn
	And 
		s.wYear=@pYear And s.wMonth=@pMonth 
	AND 
		ISNULL(t.wShowType,'') in ('','BX','E')
	Group by 
		t.wAgentCodeIn
	
    SELECT ISNULL(@sRollingAmount,0) as wRollingAmount,ISNULL(@sWinloss,0) as wWinloss
END

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spqGetAgentSummary_IOUStatus]    Script Date: 10/23/2012 23:05:59 ******/
SET ANSI_NULLS ON





GO
