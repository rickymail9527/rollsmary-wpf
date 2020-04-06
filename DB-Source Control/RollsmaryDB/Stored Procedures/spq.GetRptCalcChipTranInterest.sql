SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCalcChipTranInterest]
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pYear varchar(4) = null,
	@pMonth varchar(2) = null,
	@pUpdBy bigint,
	@pUpdDt datetime

AS 

SET NOCOUNT ON 
SET XACT_ABORT ON  
	
BEGIN TRY
	declare @vProc nvarchar(50) = 'dbo.spqCalcChipTranInterest'

	declare @wAgentCodeIn varchar(14), @wAmtBF NUMERIC(18,4)
	declare @wDate datetime, @wShift varchar(1), @wAmt NUMERIC(18,4)
	declare @sIntAmt NUMERIC(18,4), @sIntRatePerShift NUMERIC(18,4), @sShiftNum int
	declare @sBeginDate datetime, @sEndDate datetime, @sDaysNum int
	declare @sLastAmt NUMERIC(18,4), @sLastDate datetime, @sLastShift int

	declare @taAgent table (
		wAgentCodeIn varchar(14),
		wAmtBF NUMERIC(18,4) );

	declare @taInterest table (
		wAgentCodeIn varchar(14),
		wInterest NUMERIC(18,4) );
		
	set @sBeginDate = cast(@pYear + '/' + @pMonth + '/01' as datetime)
	set @sEndDate = dateadd(dd, -1, dateadd(m , 1, @sBeginDate))
	set @sDaysNum = datediff(dd, @sBeginDate, @sEndDate) + 1

	set @sIntRatePerShift = isnull((select wInterestRate from mInterestRate where wYear=@pYear and wMonth=@pMonth),0)  / 365 /3
	if @sIntRatePerShift = 0 begin
		set @pRtnCode = -1
		set @pErrMessage = 'No Interest Rate found for this period, ' + @pYear + @pMonth
		return -1
	end;

	;WITH cteAllChipTran AS (
		SELECT RowID, wType, wDate, wAgentCodeIn, wTranType, wCashChip, wShift FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wDate, wAgentCodeIn, wTranType, wCashChip, wShift FROM arch.vwChipTran AS vct WITH (nolock)
	)
	SELECT * INTO #sAllChipTran
	FROM cteAllChipTran WITH (nolock)
	where wType = 'B' and left(convert(varchar, wDate, 112),6) < @pYear+@pMonth 

	;with ChipSum as (
		select wAgentCodeIn, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt  
			from #sAllChipTran 
			where wType = 'B' and left(convert(varchar, wDate, 112),6) < @pYear+@pMonth 
			group by wAgentCodeIn )
	insert into @taAgent (wAgentCodeIn, wAmtBF)
	select cs.wAgentCodeIn, wAmt 
		from ChipSum cs inner join mAgent a on cs.wAgentCodeIn = a.wAgentCodeIn
		where a.wType ='agent' and cs.wAmt <> 0;

	with ChipTran as (
		select distinct wAgentCodeIn 
		from #sAllChipTran 
		where wType = 'B' and left(convert(varchar, wDate, 112),6) = @pYear+@pMonth )
	insert into @taAgent (wAgentCodeIn, wAmtBF)
	select ct.wAgentCodeIn, 0
		from ChipTran ct inner join mAgent a on ct.wAgentCodeIn = a.wAgentCodeIn
		where a.wType='agent'
		and ct.wAgentCodeIn not in (select wAgentCodeIn from @taAgent)

	--select d.wAgentCode, m.wAgentCodeIn, wAmtBF/10000 from @taAgent m inner join mAgent d on m.wAgentCodeIn=d.wAgentCodeIn
	--	order by d.wAgentCode   ;

	declare cuAgent cursor FORWARD_ONLY for		
		select wAgentCodeIn, wAmtBF from @taAgent order by wAgentCodeIn 

	open cuAgent
	fetch next from cuAgent into @wAgentCodeIn, @wAmtBF
	while (@@FETCH_STATUS = 0) begin

		-- if no trans in the month, just calc the interest based on the last month balance
		if not exists (select RowId from #sAllChipTran where wType = 'B' and left(convert(varchar, wDate, 112),6) = @pYear+@pMonth 
				and wAgentCodeIn = @wAgentCodeIn ) 
		begin
			set @sIntAmt = @wAmtBF * @sIntRatePerShift * @sDaysNum * 3 
			--print @wAgentCodeIn
		end
		else begin
			set @sLastAmt = @wAmtBF;
			set @sIntAmt = 0;

			-- set the last date & shift to end of last month
			set @sLastDate = DATEADD(dd, -1, @sBeginDate)
			set @sLastShift = 3

			declare cuChipTran cursor FORWARD_ONLY for
				select wDate, wShift, sum((case when wTranType = 'CS' then 1 else -1 end) * wCashChip) as wAmt 
					from #sAllChipTran 
					where wType = 'B' and left(convert(varchar, wDate, 112),6) = @pYear+@pMonth 
					and wAgentCodeIn = @wAgentCodeIn 
					group by wDate, wShift 

			open cuChipTran
			fetch next from cuChipTran into @wDate, @wShift, @wAmt
			while (@@FETCH_STATUS = 0) begin
			
				set @sShiftNum = DATEDIFF(dd, @sLastDate, @wDate) * 3 + ( cast(@wShift as int) - @sLastShift)

				if @sLastAmt < @wAmt begin
					set @sIntAmt += @sLastAmt * @sShiftNum * @sIntRatePerShift 
				end 
				else begin
					if @sShiftNum > 1 begin
						set @sIntAmt += @sLastAmt * (@sShiftNum - 1) * @sIntRatePerShift
					end
					set @sIntAmt += @wAmt * @sIntRatePerShift 
				end

				set @sLastDate = @wDate 
				set @sLastShift = @wShift 
				set @sLastAmt = @wAmt

				fetch next from cuChipTran into @wDate, @wShift, @wAmt
			end
			close cuChipTran
			deallocate cuChipTran

			set @sShiftNum = DATEDIFF(dd, @sLastDate, @sEndDate) * 3 + (3 - @sLastShift)
			if @sShiftNum > 0 begin
				set @sIntAmt += @sLastAmt * @sShiftNum * @sIntRatePerShift
			end
		end

		if round(@sIntAmt,0) > 0 begin
			Insert into @taInterest (wAgentCodeIn, wInterest)
				values (@wAgentCodeIn, round(@sIntAmt,0))
		end

		fetch next from cuAgent into @wAgentCodeIn, @wAmtBF
	end

	select a.wAgentCode, m.wAgentCodeIn, m.wInterest 
		from @taInterest m inner join mAgent a on m.wAgentCodeIn = a.wAgentCodeIn 
		order by a.wAgentCode

	close cuAgent
	deallocate cuAgent

    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    
    RETURN 0
        
end try
begin catch
--    If @@trancount <> 0 rollback tran
    declare @vLogInfo nvarchar(max), @vErrRowNo bigint
    set @vLogInfo = 
        '<Year>: ' + fns.ToString(@pYear) + '>'
        + '<Month:' + fns.ToString(@pMonth) + '>'
		+ '<wUpdBy:' + fns.ToString(@pUpdBy) + '>'
		+ '<wUpdDt:' + fns.ToString(@pUpdDt) + '>'
 
    set @pRtnCode = -1
	exec spa.WriteErrorLog 10, 10, @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output

    RETURN -1

END CATCH

	IF OBJECT_ID('tempdb..#sAllChipTran') IS NOT NULL
		DROP TABLE #sAllChipTran;

GO
