-- Generate on: November-07-12, 5:20:32 PM

------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    kelvin
-- Procedure Name: [spa].[GlVouDM]
-- Date November-07-12
------------------------------------------------------------------------------------------------------------------------
--REGION Data Manipulation
CREATE PROCEDURE [test].[GlVouCUD]
    @pVou xml,
	@pVouDtl xml,
	@pVouImage varbinary(max),
	@pSessionInfo nvarchar(255),
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  


--declare @vVou as xml
--set @vVou = '<DataSet><Record RowId="10" VouId="20"></Record><Record RowId="11" VoudId="20"></Record></DataSet>'
		
BEGIN TRY
    declare @vDocHandle int, @vDocHandle2 int
	declare @vProc nvarchar(50) = '[spa].[GlVouDM]'
    declare @vKey bigint, @vCheck int, @vNow datetime = getdate()
    declare @vAllowCreate int, @vAllowRead int, @vAllowUpdate int, @vAllowDelete int, @wRecordState int
	declare @vToken varchar(50), @vServerId varchar(50), @vSessionUserId int, @vSessionTime datetime, @vSessionCulture varchar(10)	
    declare @key int, @vCount int, @vVouItem varchar(50)
    declare @keyList table (wKeyCol bigint)
    declare @RowID bigint,
			@wVouIdHdr int,
			@wVouPrefix varchar(10),
			@wVouYearMth varchar(6),
			@wVouNo varchar(4),
			@wVouDate datetime,
			@wRemark nvarchar(max),
			@wUpdBy bigint,
			@wUpdDt datetime

	declare @wVouIdDtl int,
			@wCompNo int,
			@wDeptCode varchar(25),
			@wAcctCode varchar(25),
			@wShare tinyint,
			@wRefNo nvarchar(25),
			@wVouDesc nvarchar(50),
			@wBalType char(1),
			@wVouAmt decimal(18,10),
			@wCurrCode varchar(5),
			@wCurrRate decimal(18,10),
			@wVouAmtMain decimal(18,10)

	declare @wOldVouYearMth varchar(6), 
			@wOldVouIdDtl int,
			@wOldCompNo int,
			@wOldDeptCode varchar(25),
			@wOldAcctCode varchar(25),
			@wOldShare tinyint,
			@wOldRefNo nvarchar(25),
			@wOldVouDesc nvarchar(50),
			@wOldBalType char(1),
			@wOldVouAmt decimal(18,10),
			@wOldCurrCode varchar(5),
			@wOldCurrRate decimal(18,10),
			@wOldVouAmtMain decimal(18,10)
   
    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pVou
	EXEC sp_xml_preparedocument @vDocHandle2 OUTPUT, @pVouDtl
   	declare vRecCursor CURSOR LOCAL FAST_FORWARD for 
        select RowID, wVouId, wVouPrefix, wVouYearMth, wVouNo, wVouDate, wRemark, wUpdBy, wUpdDt, wRecordState  
			from OPENXML (@vDocHandle, 'DataSet/Record', 1)
                with (
                RowID bigint '@RowID', wVouId int '@VouId', wVouPrefix varchar(10) '@VouPrefix', wVouYearMth varchar(6) '@VouYearMth', 
                wVouNo varchar(4) '@VouNo', wVouDate datetime '@VouDate', wRemark nvarchar(max) '@Remark', wUpdBy bigint '@UpdBy',
                wUpdDt datetime '@UpdDt', wRecordState int '@RecordState'
                )

	declare vRecCursorDtl CURSOR LOCAL FAST_FORWARD for 
        select RowID, wVouId, wCompNo, wDeptCode, wAcctCode, wShare, wRefNo, wVouDesc, wBalType, wVouAmt, wCurrCode, wCurrRate, wVouAmtMain, wUpdBy, wUpdDt, wRecordState 
			from OPENXML (@vDocHandle2, 'DataSet/Record', 1)
                with (
                RowID bigint '@RowID', wVouId int '@VouId', wCompNo int '@CompNo', wDeptCode varchar(25) '@DeptCode', wAcctCode varchar(25) '@AcctCode',
                wShare tinyint '@Share', wRefNo nvarchar(25) '@RefNo', wVouDesc nvarchar(50) '@VouDesc', wBalType char(1) '@BalType', wVouAmt decimal(18,6) '@VouAmt',
                wCurrCode varchar(5) '@CurrCode', wCurrRate decimal(18,6) '@CurrRate', wVouAmtMain decimal(18,6) '@VouAmtMain', wUpdBy bigint '@UpdBy', wUpdDt datetime '@UpdDt',
                wRecordState int '@RecordState'
                ) 
				     
    /* Validation section
    set @pRtnCode=0
    open vRecCursor
    fetch next from vRecCursor into @RowID,@wVouId,@wVouPrefix,@wVouYear,@wVouMonth,@wVouNo,@wVouDate,@wRemark,@wVouImage,@wUpdBy,@wUpdDt,@wRecordState
    while @@fetch_status = 0 begin
        -- INSERT
        if @wRecordState=0 and @vAllowCreate=1 begin
        end
        -- UPDATE
        if @wRecordState=1 and @vAllowUpdate=1 begin
        end
        --  DELETE
        if @wRecordState=2 and @vAllowDelete=1 begin            
        end
        fetch next from vRecCursor into @RowID,@wVouId,@wVouPrefix,@wVouYear,@wVouMonth,@wVouNo,@wVouDate,@wRemark,@wVouImage,@wUpdBy,@wUpdDt,@wRecordState
    end     
    close vRecCursor
    if @pRtnCode <> 0 return -1
    */
    set @vAllowRead=1;set @vAllowCreate = 1; set @vAllowDelete=1; set @vAllowUpdate=1; 

    begin transaction
    
	-- process Voucher Header

	open vRecCursor
    fetch next from vRecCursor 
		into @RowID, @wVouIdHdr, @wVouPrefix, @wVouYearMth, @wVouNo, @wVouDate, @wRemark, @wUpdBy, @wUpdDt, @wRecordState
	close vRecCursor
	deallocate vRecCursor

	select @RowID, @wVouIdHdr, @wVouPrefix, @wVouYearMth, @wVouNo, @wVouDate, @wRemark, @wUpdBy, @wUpdDt, @wRecordState

	-- Insert 
	if @wRecordState = 0 and @vAllowCreate = 1 begin
		
		set @vVouItem = 'vou'+@wVouYearMth
		exec spa.GetSeqNo @vVouItem, 1, @wVouNo output
		exec spa.GetSeqNo 'VouId', 1, @wVouIdHdr output

        insert into [dbo].[GlVou] 
            (wVouId, wVouPrefix, wVouYearMth, wVouNo, wVouDate, wRemark, wVouImage, wUpdBy, wUpdDt)
        values 
            (@wVouIdHdr,@wVouPrefix,@wVouYearMth,@wVouNo,@wVouDate,@wRemark,@pVouImage,@wUpdBy, @vNow)
	end
    -- UPDATE
    if @wRecordState=1 and @vAllowUpdate=1 begin
		select @wOldVouYearMth = wVouYearMth 
			from dbo.GlVou 

        update [dbo].[GlVou] SET
			[wVouPrefix] = @wVouPrefix,
			[wVouDate] = @wVouDate,
			[wRemark] = @wRemark,
			[wVouImage] = @pVouImage,
			[wUpdBy] = @wUpdBy,
			[wUpdDt] = @vNow 
        WHERE wVouId =  @wVouIdHdr 
    end
            
    --  DELETE
    if @wRecordState=2 and @vAllowDelete=1 begin            
        delete from [dbo].[GlVou] where wVouId = @wVouIdHdr 
    end

	-- process Voucher Detail (GlCoa amount)

	open vRecCursorDtl
	fetch next from vRecCursorDtl into @RowID, @wVouIdDtl, @wCompNo, @wDeptCode, @wAcctCode, @wShare, @wRefNo, @wVouDesc, @wBalType, @wVouAmt, 
		@wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, @wUpdDt, @wRecordState
    while @@fetch_status = 0 begin
        
        -- INSERT
        if @wRecordState=0 and @vAllowCreate=1 begin
            insert into GlVouDtl (
				wVouId, wCompNo, wDeptCode, wAcctCode, wShare, wRefNo, wVouDesc, 
				wBalType, wVouAmt, wCurrCode, wCurrRate, wVouAmtMain, wUpdBy, wUpdDt)
			values (
				@wVouIdHdr, @wCompNo, @wDeptCode, @wAcctCode, @wShare, @wRefNo, @wVouDesc, 
				@wBalType, @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, @vNow)

			-- update coa balance
			exec spa.BalUpdate 'add', @wVouYearMth, @wCompNo, @wDeptCode, @wAcctCode, @wVouIdHdr,
					@wBalType, @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, 
					@pRtnCode output, @pErrMessage output
			if @pRtnCode <> 0 raiserror (@pErrMessage, 11, 1)

        end
            
        -- UPDATE
        if @wRecordState=1 and @vAllowUpdate=1 begin


			-- update coa balance
			select @wOldVouIdDtl = wVouId, @wOldCompNo = wCompNo, @wOldDeptCode = wDeptCode, @wOldAcctCode = wAcctCode, 
				@wOldShare = wShare, @wOldRefNo = wRefNo, @wOldVouDesc = wVouDesc, @wOldBalType = wBalType, @wOldVouAmt = wVouAmt, 
				@wOldCurrCode = wCurrCode, @wOldCurrRate = wCurrRate, @wOldVouAmtMain = wVouAmtMain
			from dbo.GlVouDtl where RowID=@RowID 
			-- 
			exec spa.BalUpdate 'delete', @wOldVouYearMth, @wOldCompNo, @wOldDeptCode, @wOldAcctCode, @wVouIdHdr,
					@wOldBalType, @wOldVouAmt, @wOldCurrCode, @wOldCurrRate, @wOldVouAmtMain, @wUpdBy, 
					@pRtnCode output, @pErrMessage output
			if @pRtnCode <> 0 raiserror (@pErrMessage, 11, 1)

			exec spa.BalUpdate 'add', @wVouYearMth, @wCompNo, @wDeptCode, @wAcctCode, @wVouIdHdr,
					@wBalType, @wVouAmt, @wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, 
					@pRtnCode output, @pErrMessage output
			if @pRtnCode <> 0 raiserror (@pErrMessage, 11, 1)

			-- update Voucher Detail
            update [dbo].[GlVouDtl] SET
				wCompNo = @wCompNo, wDeptCode=@wDeptCode, wAcctCode=@wAcctCode, 
				wShare = @wShare, wRefNo = @wRefNo, wVouDesc = @wVouDesc, 
				wBalType = @wBalType, wVouAmt = @wVouAmt, 
				wCurrCode = @wCurrCode, wCurrRate = @wCurrRate, wVouAmtMain = @wVouAmtMain,
				wUpdBy = @wUpdBy, wUpdDt = @vNow 
            WHERE RowID = @RowID 			

        end
            
        --  DELETE
        if @wRecordState=2 and @vAllowDelete=1 begin            
			-- update coa balance
			select @wOldVouIdDtl = wVouId, @wOldCompNo = wCompNo, @wOldDeptCode = wDeptCode, @wOldAcctCode = wAcctCode, 
				@wOldShare = wShare, @wOldRefNo = wRefNo, @wOldVouDesc = wVouDesc, @wOldBalType = wBalType, @wOldVouAmt = wVouAmt, 
				@wOldCurrCode = wCurrCode, @wOldCurrRate = wCurrRate, @wOldVouAmtMain = wVouAmtMain
			from dbo.GlVouDtl where RowID=@RowID 
			-- 
			exec spa.BalUpdate 'delete', @wVouYearMth, @wOldCompNo, @wOldDeptCode, @wOldAcctCode, @wVouIdHdr,
					@wOldBalType, @wOldVouAmt, @wOldCurrCode, @wOldCurrRate, @wOldVouAmtMain, @wUpdBy, 
					@pRtnCode output, @pErrMessage output
			if @pRtnCode <> 0 raiserror (@pErrMessage, 11, 1)

			-- delete Voucher Detail
            delete from [dbo].[GlVouDtl] where RowId=@RowId -- RowID = @RowID

        end

		fetch next from vRecCursorDtl into @RowID, @wVouIdDtl, @wCompNo, @wDeptCode, @wAcctCode, @wShare, @wRefNo, @wVouDesc, @wBalType, @wVouAmt, 
			@wCurrCode, @wCurrRate, @wVouAmtMain, @wUpdBy, @wUpdDt, @wRecordState
    end     


    close vRecCursorDtl
    deallocate vRecCursorDtl

    commit
    
    /* RESULT */
	select @wVouIdHdr as wVouId
    
    EXEC sp_xml_removedocument @vDocHandle
    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    
    RETURN 0
        
end try
begin catch

    If @@trancount <> 0 rollback tran
    declare @vLogInfo nvarchar(max)
    set @vLogInfo =
        '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
        + '<RowID:' + fns.ToString(@RowID) + '>'
		+ '<wVouId:' + fns.ToString(@wVouIdHdr) + '>'
		+ '<wVouPrefix:' + fns.ToString(@wVouPrefix) + '>'
		+ '<wVouYearMth:' + fns.ToString(@wVouYearMth) + '>'
		+ '<wVouNo:' + fns.ToString(@wVouNo) + '>'
		+ '<wVouDate:' + fns.ToString(@wVouDate) + '>'
		+ '<wRemark:' + Isnull(@wRemark,'null') + '>'
		+ '<wUpdBy:' + fns.ToString(@wUpdBy) + '>'
		+ '<wUpdDt:' + fns.ToString(@wUpdDt) + '>'
 
    set @pRtnCode = -1
    -- exec sps.WriteLog 'SE', @vProc, 'SYSTEM', @vLogInfo, 'SYSTEM', @pRtnCode OUTPUT, @pErrMessage OUTPUT

    RETURN -1

END CATCH
--ENDREGION