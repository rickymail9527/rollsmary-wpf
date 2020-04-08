SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE function [dbo].[fnGetLocationRollingByType](@StartDate date, @EndDate date, @CompNo int, @Type char(1))
returns @m_tReturn table
(
RollingAmountC numeric(22,4),
RollingAmountS numeric(22,4),
RollingAmountI numeric(22,4),
RollingAmountCI numeric(22,4)
)
as
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@StartDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @StartDate;
		SELECT  @sUseArchRollTran = dbo.fnGetUseArchTable(@sTable, @sDateTime, @sUseArchRollTran)

	;With cteAllRollTran AS
	(
		Select wTranNo, wDate, wCompNo, wRefNoBPlay, wTelbSessionID, wRefNoOperate from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select wTranNo, wDate, wCompNo, wRefNoBPlay, wTelbSessionID, wRefNoOperate from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select wFxRateChip, wFxRate, wTranNo, RowID from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select wFxRateChip, wFxRate, wTranNo, RowID from dbo.eRollTranDtl WITH (nolock)
	)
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
	from cteAllRollTran er WITH (INDEX(PI_eRollTran01)) 
	inner join cteAllRollTranDtl erd WITH (INDEX( PI_eRollTranDtl05)) ON er.wTranNo = erd.wTranNo
	inner join Rollsmary.dbo.eRollTranDtlRatio err WITH (INDEX( eRollTranDtlRatio_idx)) ON erd.RowID = err.wReferRID
	where er.wDate between @StartDate and @EndDate
	and er.wCompNo = @CompNo
	and ((isnull(er.wRefNoBPlay,'') = '' and @Type = 'A')
	or (isnull(er.wRefNoBPlay,'') <> '' and @Type = 'B')
	or (isnull(er.wTelbSessionID,'') <> '' and @Type = 'T')
	or (isnull(er.wRefNoOperate,'') <> '' and @Type = 'O'));

	return
end
GO
