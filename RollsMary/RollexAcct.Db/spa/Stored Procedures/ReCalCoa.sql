--REGION Data Manipulation
CREATE PROCEDURE [spa].[ReCalCoa]
	@pAcctCode varchar(25),
	@pCompNo AS INT,
    @pRtnCode INT OUTPUT ,
    @pErrMessage NVARCHAR(2000) OUTPUT
AS 
    SET NOCOUNT ON 
    SET XACT_ABORT ON  

		
    BEGIN TRY

        DECLARE @vProc NVARCHAR(50) = '[spa].[ReCalCoa]'

        DECLARE @vKey BIGINT ,
            @vCheck INT ,
            @vNow DATETIME = GETDATE()

        DECLARE @RowID BIGINT ,
            @wVouIdHdr INT ,
            @wVouPrefix VARCHAR(10) ,
            @wVouYearMth VARCHAR(6) ,
            @wVouNo VARCHAR(4) ,
            @wVouDate DATETIME ,
            @wRemark NVARCHAR(MAX) ,
            @wUpdBy BIGINT ,
            @wUpdDt DATETIME,
			@wLocationGrp VARCHAR(10)

        DECLARE @wVouIdDtl INT ,
			@wVouDtlId INT , 
            @wCompNo INT ,
            @wDeptCode VARCHAR(25) ,
            @wAcctCode VARCHAR(25) ,
            @wShare TINYINT ,
            @wRefNo NVARCHAR(25) ,
            @wVouDesc NVARCHAR(50) ,
            @wBalType CHAR(1) ,
            @wVouAmt DECIMAL(18, 10) ,
            @wCurrCode VARCHAR(5) ,
            @wCurrRate DECIMAL(18, 10) ,
            @wVouAmtMain DECIMAL(18, 10) ,
            @wIsAutoGen CHAR(1)

 
        DECLARE vRecCursorDtl CURSOR LOCAL FAST_FORWARD
        FOR

			select wVouYearMth, wCompNo, wDeptCode, d.wAcctCode, m.wVouId, wBalType, wVouAmt, wCurrCode, wCurrRate, wVouAmtMain, d.wUpdBy, wLocationGrp
				from glvou m inner join GlVouDtl d on m.wVouId = d.wVouId 
				where @pAcctCode = '' or d.wAcctCode = @pAcctCode
					  and @pCompNo = 0 or d.wCompNo = @pCompNo
		
        BEGIN TRANSACTION
  
		update GlBalance 
			set wCurAmt = 0, wPerAmt = 0 
			where @pAcctCode = '' or wAcctCode = @pAcctCode
				  and @pCompNo = 0 or wCompNo = @pCompNo

	-- process Voucher Detail (GlCoa amount)
        OPEN vRecCursorDtl
        FETCH NEXT FROM vRecCursorDtl 
			INTO @wVouYearMth, @wCompNo, @wDeptCode, @wAcctcode, @wVouIdHdr, @wBalType, @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, @wLocationGrp

        WHILE @@fetch_status = 0 
        BEGIN
        
		-- update coa balance
			EXEC spa.BalUpdate 'add', @wVouYearMth, @wCompNo, @wDeptCode, @wAcctCode, @wVouIdHdr, @wBalType,
                @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, @wLocationGrp,
				@pRtnCode OUTPUT, @pErrMessage OUTPUT

            IF @pRtnCode <> 0 
                RAISERROR (@pErrMessage, 11, 1)

			FETCH NEXT FROM vRecCursorDtl 
				INTO @wVouYearMth, @wCompNo, @wDeptCode, @wAcctcode, @wVouIdHdr, @wBalType, @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, @wLocationGrp

        END     


        CLOSE vRecCursorDtl
        DEALLOCATE vRecCursorDtl


        COMMIT
    	
        SET @pRtnCode = 0
        SET @pErrMessage = 'OK'		
    
        RETURN 0
        
    END TRY
    BEGIN CATCH

        IF @@trancount <> 0 
            ROLLBACK TRAN
        DECLARE @vLogInfo NVARCHAR(MAX)
        SET @vLogInfo = '<Acct code: ' + fns.ToString(@pAcctCode) + '>' 
        SET @pRtnCode = -1
        EXEC spa.WriteErrorLog @vProc, @vLogInfo, @pRtnCode OUTPUT,
            @pErrMessage OUTPUT

        RETURN -1

    END CATCH
--ENDREGION