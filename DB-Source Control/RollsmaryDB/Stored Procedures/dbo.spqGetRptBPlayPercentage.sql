SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[spqGetRptBPlayPercentage]
(
	/*
		exec dbo.spqGetRptBPlayPercentage 0, '', '01/04/2015', '04/30/2015', 0, 'Y'

	*/
	@pCompNo        AS		int,
	@pAgentCodeIn 	AS 		varchar(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pPercentage    AS      int,
	@pIsShowAll     AS		varchar(1)	
)
AS
BEGIN
	SET NOCOUNT ON		
	;with cteSettle as (
		select wRefNo, wDate as wSettleDate from eBPlayTranSettle bps
		where wDate between @pFDate and @pTDate
		Group by wrefno, wDate
	), 
	cteTotalRatio as (
		select wBPlayTranRID, sum(ISNULL(wRatio, 0) + ISNULL(wShareRatio, 0)) as wTotalRatio from eBPlayTranAgent
		group by wBPlayTranRID
	), 
	cteChip as (
		select distinct wChipCode, wCName from mChip
	), 
	cteBPlayTranDtl as (
		select wBPlayTranRID, wChipCode, wPlayType from ebplaytrandtl
		group by wBPlayTranRID, wChipCode, wPlayType
	)
	select 
		s.wSettleDate, b.wCurDateTime, b.wRefNo, a.wAgentCode, a.wShareGrp, a.wCName, b.wCustCName, b.wCurrCode, mc.wCName as wCurrDesc, 
		cbpd.wChipCode, isnull(cc.wCName, '') as wChipDesc, cbpd.wPlayType,
		b.wCapital, b.wWinLoss, b.wRolling, r.wTotalRatio
	from cteBPlayTranDtl cbpd
	inner join ebplaytran b on b.RowID = cbpd.wBPlayTranRID
	left join eBPlayTranAgent bpa on bpa.wBPlayTranRID = b.RowID And bpa.wAgentCodeIn = b.wAgentCodeIn
	left join cteTotalRatio r on r.wBPlayTranRID = b.RowID
	Left Join cteSettle s on s.wRefNo = b.wRefNo
	Left Join magent a on a.wAgentCodeIn = b.wAgentCodeIn
	left join mCurrency mc on mc.wCurrCode = b.wCurrCode
	left join cteChip cc on cc.wChipCode = cbpd.wChipCode
	Where 
		(b.wCompno = @pCompNo or @pCompNo = 0)
		And (b.wAgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
		And b.wRefNo In
		(Select bps.wRefNo From eBPlayTranSettle bps where wdate between @pFDate and @pTDate)
		And (isnull(bpa.wRatio,0) = @pPercentage or (isnull(bpa.wRatio,0) > 0 and @pIsShowAll = 'Y'))
	order by a.wAgentCode
END



GO
