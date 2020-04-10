SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentMDWinLossMthDtl]
	-- exec apiGet.SUN_GetAgentMDWinLossMthDtl '1000010180', 'Y'
	@pAgentCodeIn	VARCHAR(14),
	@pShowSubLevel VARCHAR(1)
AS
BEGIN
	SET NOCOUNT ON;
	-- dtml
	
	DECLARE @Result Table(
		wShowType	varchar(1),
		wYearMth	varchar(6),		
		wRolling	decimal(18,4),
		wWinloss	decimal(18,4),
		wExpireDue	decimal(18,4),
		wReturnM	decimal(18,4),
		wPlaceCnt	decimal(18,4),
		wMaxCustCapital	decimal(18,4)
	)
	--SELECT * FROM @Result
	--return
	

	Create table #sTranList
	(
		wShowType varchar(1),
		wYearMth  varchar(6),
		wValue	DECIMAL(18,4),
		wAmountType nvarchar(30)		
	)

	
	INSERT INTO #sTranList (wShowType, wYearMth, wValue, wAmountType)
	EXEC [spq].[GetRptMDWinLossMthDtl] @pAgentCodeIn, @pShowSubLevel
	
	--Return
	select 
		wShowType, 
		wYearMth, 
		sum((case when wAmountType='Rolling' then wValue else 0 end)) as wRolling,
		sum((case when wAmountType='WinLoss' then wValue else 0 end)) as wWinLoss,
		sum((case when wAmountType='ExpireDue' then wValue else 0 end)) as wExpireDue,
		sum((case when wAmountType='ReturnM' then wValue else 0 end)) as wReturnM,
		sum((case when wAmountType='PlaceCnt' then wValue else 0 end)) AS wPlaceCnt,
		sum((case when wAmountType='MaxCustCapital' then wValue else 0 end)) AS wMaxCustCapital
	from 
		#sTranList
	group by
		wShowType , wYearMth
	order by 
		wShowType , wYearMth desc

	IF OBJECT_ID('tempdb..#sTranList') IS NOT NULL
			DROP TABLE #sTranList


END
GO
