
------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Clifford
-- Procedure Name: [spa].BalCreateProcess
------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [spa].[BalCreateProcess]
	@pStartYear int,
	@pCompNo int,
	@pDeptCode varchar(25),
	@pAcctCode varchar(25),
	@pCurrCode varchar(5),
	@pUpdBy bigint,
	@pLocationGrp AS varchar(15),
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
		
BEGIN TRY
	declare @vProc nvarchar(50) = '[spa].BalCreateProcess', @vNow datetime = getdate()
	declare @vMainCurr varchar(5), @vCurYear int, @vCurMonth int
	declare @vShare int = 0

	set @vMainCurr = 'MAIN'
	set @vCurYear = fns.CurYear()

	;with 
		PeriodNum as (
			select 1 as wMonth, @pStartYear as wYear
			union all
			select 
				wMonth = case when wMonth < 12 then wMonth + 1 else 1 end,
				wYear = case when wMonth = 12 then wYear + 1 else wYear end
			from PeriodNum 
			where wYear * 100 + wMonth < @vCurYear * 100 + 12 
		),
		CurrList as (
			select distinct wCurrCode from (
				select @vMainCurr as wCurrCode 
				union all
				select @pCurrCode ) as m
		)
	insert into GlBalance (wYearMth, wYear, wMonth, wCompNo, wDeptCode, wAcctCode, wShare, wCurrCode, wCurAmt, wPerAmt, wUpdBy, wUpdDt, wLocationGrp)
	select p.wYear * 100 + p.wMonth , p.wYear , p.wMonth, @pCompNo, @pDeptCode, @pAcctCode, @vShare, c.wCurrCode, 0, 0, @pUpdBy, @vNow, @pLocationGrp 
		from PeriodNum p cross join CurrList c
		where not exists (
			select RowID from GlBalance b 
				where wYear = p.wYear and wMonth = p.wMonth 
					and wCompNo=@pCompNo 
					and wDeptCode=@pDeptCode and wAcctCode=@pAcctCode 
					and wCurrCode=c.wCurrCode
					and wLocationGrp=@pLocationGrp
			)

   
    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    
    RETURN 0
        
end try
begin catch

    If @@trancount <> 0 rollback tran
    declare @vLogInfo nvarchar(max)
    set @vLogInfo =
		 '<pStartYear: ' + fns.ToString(@pStartYear) + '>'
		+ '<pCompNo: ' + fns.ToString(@pCompNo) + '>'
		+ '<pDeptCode: ' + fns.ToString(@pDeptCode) + '>'
		+ '<pAcctCode: ' + fns.ToString(@pAcctCode) + '>'
		+ '<pCurrCode: ' + fns.ToString(@pCurrCode) + '>'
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