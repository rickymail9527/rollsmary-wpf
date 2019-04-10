-- Generate on: November-07-12, 5:20:32 PM

------------------------------------------------------------------------------------------------------------------------
-- Status:         Alpha
-- Prepared By:    kelvin
-- Procedure Name: [spa].[GlVouDM]
-- Date November-07-12
------------------------------------------------------------------------------------------------------------------------
--REGION Data Manipulation
CREATE PROCEDURE [spa].[GlCoaCUD]
	@pGlCoa xml,
	@pSessionInfo nvarchar(255),
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  

--declare @vVou as xml
--set @vVou = '<DataSet><Record RowId="10" VouId="20"></Record><Record RowId="11" VoudId="20"></Record></DataSet>'
		
BEGIN TRY
    DECLARE @vDocHandle int, @vDocHandle2 int
  	declare @vProc nvarchar(50) = '[spa].[GlCoa]'
    declare @vKey bigint, @vCheck int, @vNow datetime = getdate()
    declare @vAllowCreate int, @vAllowRead int, @vAllowUpdate int, @vAllowDelete int, @wRecordState int
  	declare @vToken varchar(50), @vServerId varchar(50), @vSessionUserId int, @vSessionTime datetime, @vSessionCulture varchar(10)	
    declare @key int, @vCount int
    declare @keyList table (wKeyCol bigint)
    declare 
        @RowID bigint,
        @wAcctCode varchar(25),
        @wAcctGrp varchar(10),
        @wAcctName nvarchar(50),
        @wAcctNo varchar(25),
        @wAcctType varchar(10),
        @wBankAcct int,
        @wCurrCode varchar(5),
        @wExtraLine int,
        @wHidden int,
        @wLevel int,
        @wNormBal char(1),
        @wParentAcctCode varchar(25),
        @wRepType varchar(10),
        @wSplAcct int,
        @wSysFlag varchar(1),
        @wTotalLvl int,
        @wUpdBy bigint,
        @wUpdDt DATETIME,
		@wAcctEName nvarchar(50)
     
    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pGlCoa
   	declare vRecCursor CURSOR LOCAL FAST_FORWARD for 
        select * from OPENXML (@vDocHandle, 'DataSet/Record', 1)
                with (
                RowID bigint '@RowID', wAcctCode varchar(25) '@wAcctCode', wParentAcctCode varchar(25) '@wParentAcctCode', wLevel int '@wLevel', 
                wAcctGrp varchar(10) '@wAcctGrp', wBankAcct int '@wBankAcct', wAcctNo varchar(25) '@wAcctNo', wAcctName nvarchar(50) '@wAcctName', 
                wHidden int '@wHidden', wAcctType varchar(10) '@wAcctType', wRepType varchar(10) '@wRepType', wNormBal char(1) '@wNormBal', wTotalLvl int '@wTotalLvl', 
                wExtraLine int '@wExtraLine', wSplAcct int '@wSplAcct', wSysFlag varchar(1) '@wSysFlag', wCurrCode varchar(5) '@wCurrCode', 
                wUpdBy bigint '@wUpdBy', wUpdDt datetime '@wUpdDt', wRecordState int '@wRecordState',wAcctEName nvarchar(50) '@wAcctEName'
                )
  			     
    set @vAllowRead=1;set @vAllowCreate = 1; set @vAllowDelete=1; set @vAllowUpdate=1; 
    
    begin transaction
    
    open vRecCursor
    fetch next from vRecCursor into @RowID, @wAcctCode, @wParentAcctCode, @wLevel, @wAcctGrp, @wBankAcct, @wAcctNo, 
        @wAcctName, @wHidden, @wAcctType, @wRepType, @wNormBal, @wTotalLvl, @wExtraLine, @wSplAcct, @wSysFlag, @wCurrCode, 
        @wUpdBy, @wUpdDt, @wRecordState,@wAcctEName
  	close vRecCursor
  	deallocate vRecCursor

    select @RowID, @wAcctCode, @wParentAcctCode, @wLevel, @wAcctGrp, @wBankAcct, @wAcctNo, 
        @wAcctName, @wHidden, @wAcctType, @wRepType, @wNormBal, @wTotalLvl, @wExtraLine, @wSplAcct, @wSysFlag, @wCurrCode, 
        @wUpdBy, @wUpdDt, @wRecordState,@wAcctEName
        
    -- INSERT
    if @wRecordState=0 and @vAllowCreate=1 begin
        insert into dbo.GlCoa (
            wAcctCode, wParentAcctCode, wLevel, wAcctGrp, wBankAcct, wAcctNo, wAcctName, 
            wHidden, wAcctType, wRepType, wNormBal, wTotalLvl, wExtraLine, wSplAcct, wSysFlag, 
            wCurrCode, wUpdBy, wUpdDt,wAcctEName)
        values (
            @wAcctCode, @wParentAcctCode, @wLevel, @wAcctGrp, @wBankAcct, @wAcctNo, @wAcctName, 
            @wHidden, @wAcctType, @wRepType, @wNormBal, @wTotalLvl, @wExtraLine, @wSplAcct, @wSysFlag, 
            @wCurrCode, @wUpdBy, @wUpdDt,@wAcctEName)
    end
    
    -- UPDATE
    if @wRecordState=1 and @vAllowUpdate=1 begin
        update [dbo].[GlCoa] SET
            wLevel = @wLevel, wAcctGrp = @wAcctGrp, wBankAcct = @wBankAcct, 
            wAcctNo = @wAcctNo, wAcctName = @wAcctName, wHidden = @wHidden, 
            wAcctType = @wAcctType, wRepType = @wRepType, wNormBal = @wNormBal, 
            wTotalLvl = @wTotalLvl, wExtraLine = @wExtraLine, wSplAcct = @wSplAcct, 
            wSysFlag = @wSysFlag, wCurrCode = @wCurrCode, wUpdBy = @wUpdBy, wUpdDt = @vNow,
	    wAcctEName = @wAcctEName        
        WHERE wAcctCode = @wAcctCode 
    end
        
    --  DELETE
    if @wRecordState=2 and @vAllowDelete=1 begin            
        delete from [dbo].[GlCoa] where wAcctCode = @wAcctCode
        -- <Add Accessibility Filter>
    end

    commit
    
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
      + '<RowID: ' + fns.ToString(@RowID) + '>'
      + '<wAcctCode: ' + fns.ToString(@wAcctCode) + '>'
      + '<wParentAcctCode: ' + fns.ToString(@wParentAcctCode) + '>'
      + '<wLevel: ' + fns.ToString(@wLevel) + '>'
      + '<wAcctGrp: ' + fns.ToString(@wAcctGrp) + '>'
      + '<wBankAcct: ' + fns.ToString(@wBankAcct) + '>'
      + '<wAcctNo: ' + fns.ToString(@wAcctNo) + '>'
      + '<wAcctName: ' + fns.ToString(@wAcctName) + '>'
      + '<wHidden: ' + fns.ToString(@wHidden) + '>'
      + '<wAcctType: ' + fns.ToString(@wAcctType) + '>'
      + '<wRepType: ' + fns.ToString(@wRepType) + '>'
      + '<wNormBal: ' + fns.ToString(@wNormBal) + '>'
      + '<wTotalLvl: ' + fns.ToString(@wTotalLvl) + '>'
      + '<wExtraLine: ' + fns.ToString(@wExtraLine) + '>'
      + '<wSplAcct: ' + fns.ToString(@wSplAcct) + '>'
      + '<wSysFlag: ' + fns.ToString(@wSysFlag) + '>'
      + '<wCurrCode: ' + fns.ToString(@wCurrCode) + '>'
      + '<wUpdBy: ' + fns.ToString(@wUpdBy) + '>'
      + '<wUpdDt: ' + fns.ToString(@wUpdDt) + '>'
      +'<wAcctEName: ' + fns.ToString(@wAcctEName) + '>'
 
    set @pRtnCode = -1
    exec spa.WriteErrorLog @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output

    RETURN -1

END CATCH
--ENDREGION