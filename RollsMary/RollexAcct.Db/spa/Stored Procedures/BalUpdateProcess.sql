
------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Clifford
-- Procedure Name: [spa].BalUpdateProcess
------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [spa].[BalUpdateProcess]
	@pUpdCurMonth int,  -- 0: no , 1:yes
	@pCurYearMth varchar(6),
	@pEndYearMonth int,
	@pCompNo int,
	@pDeptCode varchar(25),
	@pAcctCode varchar(25),
	@pVouAmt decimal(18,10),
	@pCurrCode varchar(5),
	@pVouAmtMain decimal(18,10),
	@pUpdSign decimal(18,10),
	@pUpdBy bigint,
	@pLocationGrp AS varchar(15),
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
		
BEGIN TRY
	declare @vProc nvarchar(50) = '[spa].BalUpateProcess', @vNow datetime = getdate()
	declare @vMainCurr varchar(5), @vCurYear int, @vCurMonth int
	declare @vShare int = 0

	set @vMainCurr = 'MAIN'
	set @vCurYear = cast(left(@pCurYearMth, 4) as int)
	set @vCurMonth = cast(right(@pCurYearMth, 2) as int)

	 --update those account belong to balance sheet item or voucher date is current year 
	if @pUpdCurMonth = 1 begin
		-- update current month amount
		;with CurrList as (
				select distinct wCurrCode from (
					select @vMainCurr as wCurrCode 
					union all
					select @pCurrCode ) as m
			)
		update GlBalance 
			set wCurAmt += (case when b.wCurrCode = @vMainCurr then @pVouAmtMain else @pVouAmt end) * @pUpdSign,
				wUpdBy = @pUpdBy, wUpdDt = @vNow 
			from GlBalance b inner join CurrList c on b.wCurrCode = c.wCurrCode 
			where b.wYearMth = @pCurYearMth 
				and wCompNo=@pCompNo 
				and wDeptCode=@pDeptCode 
				and wAcctCode=@pAcctCode 
				and wLocationGrp=@pLocationGrp
	end
	
	 --update ytd amount
	;with 
		PeriodNum as (
			select @vCurMonth as wMonth, @vCurYear as wYear
			union all
			select 
				wMonth = case when wMonth < 12 then wMonth + 1 else 1 end,
				wYear = case when wMonth = 12 then wYear + 1 else wYear end
			from PeriodNum 
			where wYear * 100 + wMonth < @pEndYearMonth  
		),
		CurrList as (
			select distinct wCurrCode from (
				select @vMainCurr as wCurrCode 
				union all
				select @pCurrCode ) as m
		)
	update GlBalance 
		set wPerAmt += (case when b.wCurrCode = @vMainCurr then @pVouAmtMain else @pVouAmt end) * @pUpdSign,
				wUpdBy = @pUpdBy, wUpdDt = @vNow 
		from GlBalance b inner join PeriodNum p on b.wYear = p.wYear and b.wMonth = p.wMonth 
			inner join CurrList c on b.wCurrCode = c.wCurrCode 
		where wCompNo=@pCompNo 
			and wDeptCode=@pDeptCode 
			and wAcctCode=@pAcctCode 
			and wLocationGrp=@pLocationGrp
   
    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    
    RETURN 0
        
end try
begin catch	
    declare @vLogInfo nvarchar(max)
    set @vLogInfo =
		 '<pYearMonth: ' + fns.ToString(@pCurYearMth) + '>'
		+ '<pEndYearMonth: ' + fns.ToString(@pEndYearMonth) + '>'
		+ '<pCompNo: ' + fns.ToString(@pCompNo) + '>'
		+ '<pDeptCode: ' + fns.ToString(@pDeptCode) + '>'
		+ '<pAcctCode: ' + fns.ToString(@pAcctCode) + '>'
		+ '<pVouAmt: ' + fns.ToString(@pVouAmt) + '>'
		+ '<pCurrCode: ' + fns.ToString(@pCurrCode) + '>'
		+ '<pVouAmtMain: ' + fns.ToString(@pVouAmtMain) + '>'
		+ '<pUpdBy: ' + fns.ToString(@pUpdBy) + '>'
 
    set @pRtnCode = -1
    exec spa.WriteErrorLog @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output

	DECLARE @ErrorMessage NVARCHAR(4000);
	DECLARE @ErrorSeverity INT;
	DECLARE @ErrorState INT;

	SELECT 
		@ErrorMessage = ERROR_MESSAGE(),
		@ErrorSeverity = ERROR_SEVERITY(),
		@ErrorState = ERROR_STATE();

   
	RAISERROR (@ErrorMessage, -- Message text.
			@ErrorSeverity, -- Severity.
			@ErrorState -- State.
			);

    RETURN -1

END CATCH
--ENDREGION