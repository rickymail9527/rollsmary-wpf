CREATE function [dbo].[fnGetLocationRollingByType](@StartDate date, @EndDate date, @CompNo int, @Type char(1))
returns @m_tReturn table
(
RollingAmountC numeric(22,4),
RollingAmountS numeric(22,4),
RollingAmountI numeric(22,4),
RollingAmountCI numeric(22,4)
)
as
begin
	insert into @m_tReturn
	        ( RollingAmountC ,
	          RollingAmountS ,
	          RollingAmountI ,
	          RollingAmountCI
	        )
	select 
	CAST(sum(case when err.wRollTypeCode = 'C' then err.wRollRatio * erd.wFxRateChip * erd.wFxRate else 0 end) AS numeric(22,4)),
	CAST(sum(case when err.wRollTypeCode = 'S' then err.wRollRatio * erd.wFxRateChip * erd.wFxRate else 0 end) AS numeric(22,4)),
	CAST(sum(case when err.wRollTypeCode = 'I' then err.wRollRatio * erd.wFxRateChip * erd.wFxRate else 0 end) AS numeric(22,4)),
	CAST(sum(case when err.wRollTypeCode = 'CI' then err.wRollRatio * erd.wFxRateChip * erd.wFxRate else 0 end) AS numeric(22,4))
	from Rollsmary.dbo.eRollTran er WITH (INDEX(PI_eRollTran01))
	inner join Rollsmary.dbo.eRollTranDtl erd WITH (INDEX( PI_eRollTranDtl05)) ON er.wTranNo = erd.wTranNo
	inner join Rollsmary.dbo.eRollTranDtlRatio err WITH (INDEX( eRollTranDtlRatio_idx)) ON erd.RowID = err.wReferRID
	where er.wDate between @StartDate and @EndDate
	and er.wCompNo = @CompNo
	and ((isnull(er.wRefNoBPlay,'') = '' and @Type = 'A')
	or (isnull(er.wRefNoBPlay,'') <> '' and @Type = 'B')
	or (isnull(er.wTelbSessionID,'') <> '' and @Type = 'T')
	or (isnull(er.wRefNoOperate,'') <> '' and @Type = 'O'));

	return
end