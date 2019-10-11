SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMMonthlyRollingWinLoss]
(
	/*		
		exec spqCRN_MonthWinLoss '1000010180', '2013', '02'
		
	*/
	@pAgentCodeIn	AS VARCHAR(14),
	@pYear			AS VARCHAR(4),
	@pMonth			AS VARCHAR(2)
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYear, @pMonth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	;With cteAllRollTran AS
	(
		Select wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select wTranNo, wRolling, wPeriodCodeIn from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select wTranNo, wRolling, wPeriodCodeIn from dbo.eRollTranDtl WITH (nolock)
	)
	Select 
		@sRollingAmount= SUM(rd.wRolling)
    From 
		mSettlePeriod s 
	inner Join 
		cteAllRollTranDtl rd on rd.wPeriodCodeIn=s.wPeriodCodeIn
	inner Join 
		cteAllRollTran t on t.wTranNo=rd.wTranNo				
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


GO
