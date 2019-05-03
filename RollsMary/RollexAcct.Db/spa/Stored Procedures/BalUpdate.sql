------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Clifford
-- Procedure Name: [spa].BalUpdate
------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [spa].[BalUpdate]
	@pAction varchar(10),  -- add: add amount to coa balance , delete: delete the value from coa balance
	@pVouYearMth varchar(6),
	@pCompNo int,
	@pDeptCode varchar(25),
	@pAcctCode varchar(25),
	@pVouId int,
	@pBalType char(1),
	@pVouAmt decimal(18,10),
	@pCurrCode varchar(5),
	@pCurrRate decimal(18,10),
	@pVouAmtMain decimal(18,10),
	@pUpdBy bigint,
	@pLocationGrp AS varchar(15),
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
		
BEGIN TRY
	declare @vProc nvarchar(50) = '[spa].BalUpate', @vNow datetime = getdate()
	declare @vVouYearNum int, @vVouMonthNum int, @vCurYearMth int, @vCurYearEnd int
	declare @vCurYear varchar(4), @vCurMonth varchar(2), @vMainCurr varchar(5)
	declare @vAcctGrp varchar(10), @vNormBal char(1), @vVouUpdSign decimal(18,6)
	declare @vRetProAcct varchar(25), @vCurYrProAcct varchar(25), @vCompDept varchar(25)
	declare @vUpdateYearMthStart int, @vUpdateYearMthEnd int, @vUpdSign decimal(18,6)

	declare @vShare int = 0

	set @vCompDept = fns.CompDept()

	set @vCurYear = fns.CurYear()
	set @vCurMonth = fns.CurMonth()
	set @vVouYearNum = cast(left(@pVouYearMth,4) as int)
	set @vVouMonthNum = cast(right(@pVouYearMth,2) as int)
	set @vCurYearMth = cast(@vCurYear as int)  * 100 + @vCurMonth 
	set @vCurYearEnd = cast(@vCurYear as int)  * 100 + 12
	set @vMainCurr = fns.MainCurrency()

	select @vAcctGrp = wAcctGrp, @vNormBal=wNormBal 
		from dbo.GlCoa where wAcctCode = @pAcctCode
	
	set @vVouUpdSign = 1
	if @pAction = 'delete' begin
		set @vVouUpdSign *= -1
	end
	if @pBalType <> @vNormBal begin
		set @vVouUpdSign *= -1
	end

	if @pAction = 'add' begin
		
		exec spa.BalCreateProcess @vVouYearNum, @pCompNo, @pDeptCode, @pAcctCode, @pCurrCode, @pUpdBy, @pLocationGrp, @pRtnCode output, @pErrMessage output

	end
	-- update those account belong to balance sheet item 
	if @vAcctGrp <= 4 begin

		exec spa.BalUpdateProcess 1, @pVouYearMth, @vCurYearMth, @pCompNo, @pDeptCode, @pAcctCode, @pVouAmt, @pCurrCode, 
					@pVouAmtMain, @vVouUpdSign, @pUpdBy, @pLocationGrp, @pRtnCode output, @pErrMessage output

	end
	-- update those account belong to profit & loss items
	else begin
		-- check if the current year profit a/c existed
		set @vCurYrProAcct = fns.coaCurYearProfit()
		exec spa.BalCreateProcess @vVouYearNum, @pCompNo, @vCompDept, @vCurYrProAcct, @pCurrCode, @pUpdBy, @pLocationGrp, @pRtnCode output, @pErrMessage output

		-- check if the retained profit a/c existed
		set @vRetProAcct = fns.coaRetainProfit()
		exec spa.BalCreateProcess @vVouYearNum, @pCompNo, @vCompDept, @vRetProAcct , @pCurrCode, @pUpdBy, @pLocationGrp, @pRtnCode output, @pErrMessage output

		if @vVouYearNum = @vCurYear begin
			set @vUpdateYearMthEnd = @vCurYearMth 
		end
		else begin
			set @vUpdateYearMthEnd = @vVouYearNum * 100 + 12
		end
		-- update voucher p/l account 
		exec spa.BalUpdateProcess 1, @pVouYearMth, @vUpdateYearMthEnd, @pCompNo, @pDeptCode, @pAcctCode, @pVouAmt, @pCurrCode, 
					@pVouAmtMain, @vVouUpdSign, @pUpdBy, @pLocationGrp, @pRtnCode output, @pErrMessage output

		set @vUpdSign = 1
		if @pBalType = 'D' begin -- expense items
			set @vUpdSign *= -1
		end
		if @pAction = 'delete' begin
			set @vUpdSign *= -1
		end
		-- update current year profit
		exec spa.BalUpdateProcess 1, @pVouYearMth, @vUpdateYearMthEnd, @pCompNo, @vCompDept, @vCurYrProAcct, @pVouAmt, @pCurrCode, 
							@pVouAmtMain, @vUpdSign, @pUpdBy, @pLocationGrp, @pRtnCode output, @pErrMessage output

		-- update Retained Profit if the voucher is not current year
		if @vVouYearNum < @vCurYear begin
			set @vUpdateYearMthStart = (@vVouYearNum + 1) * 100 + 1
			exec spa.BalUpdateProcess 0, @vUpdateYearMthStart, @vCurYearMth, @pCompNo, @vCompDept, @vRetProAcct, @pVouAmt, @pCurrCode, 
								@pVouAmtMain, @vUpdSign, @pUpdBy, @pLocationGrp, @pRtnCode output, @pErrMessage output

		end

	end
   
    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    
    RETURN 0
        
end try
begin catch

    --If @@trancount <> 0 rollback tran
    declare @vLogInfo nvarchar(max)
    set @vLogInfo =
		 '<pYearMonth: ' + fns.ToString(@pVouYearMth) + '>'
		+ '<pCompNo: ' + fns.ToString(@pCompNo) + '>'
		+ '<pDeptCode: ' + fns.ToString(@pDeptCode) + '>'
		+ '<pAcctCode: ' + fns.ToString(@pAcctCode) + '>'
		+ '<pVouId: ' + fns.ToString(@pVouId) + '>'
		+ '<pBalType: ' + fns.ToString(@pBalType) + '>'
		+ '<pVouAmt: ' + fns.ToString(@pVouAmt) + '>'
		+ '<pCurrCode: ' + fns.ToString(@pCurrCode) + '>'
		+ '<pCurrRate: ' + fns.ToString(@pCurrRate) + '>'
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