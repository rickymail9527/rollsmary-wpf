SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[eRollTranRecordInsertXML_caga]
	@pSessionInfo			nvarchar(255),
    @pRtnCode				int =-1 output,
	@pErrMessage			nvarchar(2000) output,
    @pIsReturnUpdatedData	VARCHAR(1) = 'Y',
	@pRowCompNo				int,
	@pVwRollTranDtlXML		XML
AS 
SET XACT_ABORT, NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL Repeatable Read 
DECLARE @sBeginTranCount BIGINT
SET @sBeginTranCount=@@trancount	
BEGIN TRY
	declare @vProc nvarchar(50) = 'test.eRollTranRecordInsertXML_caga'
    declare @vKey bigint, @vCheck int, @vNow datetime = getdate()
    declare @vAllowCreate int, @vAllowRead int, @vAllowUpdate int, @vAllowDelete int
	declare @vToken varchar(50), @vServerId varchar(50), @vSessionUserId int, @vSessionTime datetime, @vSessionCulture varchar(10)	
    declare @key int, @vCount int
    declare @keyList table (wKeyCol bigint)
    declare @RowID bigint,
			@wCompNo int,
			@wCageCodeIn nvarchar(10),
			@wTranNo nvarchar(10),
			@wSeqNo int,
			@wDate datetime,
			@wShift nvarchar(1),
			@wRollDateTime datetime,
			@wCashType nvarchar(5),
			@wRolling NUMERIC(22,4),
			@wDailyBal NUMERIC(22,4),
			@wMthBal NUMERIC(22,4),
			@wCageDailyBal numeric(22,4),
			@wCageMthBal numeric(22,4),
			@wRemark nvarchar(100),
			@wSetType nvarchar(5),
			@wUpdBy bigint,
			@wUpdDt datetime,
			@wPrtPage int,
			@wPrtRow int,
			@wCardCode nvarchar(5),
			@wPeriodCodeIn nvarchar(20),
			@wYear VARCHAR(4),
            @wMonth VARCHAR(2),
			@wCurrCode nvarchar(5),
			@wFxRate	NUMERIC(18,4),
			@wCounter nvarchar(2),
			@wRollTranRolling NUMERIC(22,4),
			@wAgentCodeIn varchar(18),
			@wAgentCode nvarchar(20),
			@wCName nvarchar(30),
			@wCageCName nvarchar(30),
			@wCashAmt NUMERIC(18,4),
			@wCapitalAmt NUMERIC(18,4),
			@wIOUAmt NUMERIC(18,4),
			@wCIOUAmt NUMERIC(18,4),
			@wCashRatioAmt NUMERIC(18,4),
			@wCapitalRatioAmt NUMERIC(18,4),
			@wIOURatioAmt NUMERIC(18,4),
			@wCIOURatioAmt NUMERIC(18,4),
			@wCashRatio NUMERIC(18,4),
			@wCapitalRatio NUMERIC(18,4),
			@wIOURatio NUMERIC(18,4),
			@wCIOURatio NUMERIC(18,4),
			@wUpdCName nvarchar(30),
			@wIOURefNo nvarchar(15),
			@wAgentStaffName nvarchar(15),
            @wRefNoOperate VARCHAR(200),
			@wRefNoForeign VARCHAR(200),
            @wRefNoBPlay VARCHAR(200),
			@wSettleInstantTranNo nvarchar(20)
			

    declare @sRollTranRowNo bigint, @sRollTranRolling NUMERIC(22,4), @sRollTranDtlRowNo bigint, @sLastRollTranDtlRowNo bigint, @sRollTranDtlRatioRowNo bigint
	declare @sTotalCash NUMERIC(18,4), @sTotalCapital NUMERIC(18,4), @sTotalIOU NUMERIC(18,4), @sTotalCIOU NUMERIC(18,4), @sTotalAll NUMERIC(18,4)
	declare @sRollRatioCash NUMERIC(18,4), @sRollRatioCapital NUMERIC(18,4), @sRollRatioIOU NUMERIC(18,4), @sRollRatioCIOU NUMERIC(18,4), @sRowRollTotal NUMERIC(22,4)
	declare @sLastCashRatio NUMERIC(18,4), @sLastCapitalRatio NUMERIC(18,4), @sLastIOURatio NUMERIC(18,4), @sLastCIOURatio NUMERIC(18,4)
	declare @sRollingKey decimal(18,6), @sNewTran int, @sApiLogRowNo bigint, @sApiLogRowNoVLine bigint, @sLineGrp nvarchar(10)
	declare @sSeqNoRollTran bigint, @sSeqNoRollTranDtl bigint, @sSeqNoRollTranDtlRatio bigint, @sLastKeyDtlRowId bigint
	declare @sSettleInstantTranNo nvarchar(20)
    DECLARE @sIsGrpFirst VARCHAR(1) = 'Y', @sIsCageFirst VARCHAR(1) = 'Y';

	declare @sCompNo int, @sCardCode nvarchar(5), @sAgentCodeIn varchar(18), @sPeriodCodeIn nvarchar(20), @sDate datetime, @sShift nvarchar(1), @sSeqNo int
	DECLARE	@sInBackDayInsert AS BIT  = 0
    
    DECLARE @sIsOperateTran		VARCHAR(1) = 'N'

	set @pErrMessage = '(INCOMPLETE)'
    
    DECLARE 
    	@sDocHandleRollTranDtl			INT
        
    EXEC sp_xml_preparedocument @sDocHandleRollTranDtl OUTPUT, @pVwRollTranDtlXML
    
    set @pErrMessage = '(Prepare XML)'
    SELECT
    	*
    INTO
    	#sVwRollTranDtl
    FROM OPENXML (@sDocHandleRollTranDtl, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn NVARCHAR(10), wTranNo NVARCHAR(10), wSeqNo INT, wDate DATETIME, 
        wShift NVARCHAR(1), wRollDateTime DATETIME, wCashType NVARCHAR(5), wRolling NUMERIC(22,4), wDailyBal NUMERIC(22,4), 
        wMthBal NUMERIC(22,4), wRemark NVARCHAR(100), wSetType NVARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME, 
        wPrtPage INT, wPrtRow INT, wYear NVARCHAR(4), wMonth NVARCHAR(2), wIOURefNo NVARCHAR(50), 
        wCardCode NVARCHAR(5), wPeriodCodeIn NVARCHAR(20), wCurrCode NVARCHAR(5),wFxRate NUMERIC(18,4), wCounter NVARCHAR(2), 
        wAgentStaffName NVARCHAR(50), wRollTranRolling NUMERIC(22,4), wAgentCodeIn varchar(18), wAgentCode NVARCHAR(20), 
        wAgentCode_Old NVARCHAR(20), wAgentCode_Src NVARCHAR(20), wCName NVARCHAR(30), 
        wAgentCode_Display NVARCHAR(30), wLineGrp NVARCHAR(10), wSort1 NVARCHAR(20), wSort2 NVARCHAR(20), 
        wSort3 NVARCHAR(20), wCageCName NVARCHAR(30), wCashAmt NUMERIC(18,4), wCapitalAmt NUMERIC(18,4), wIOUAmt NUMERIC(18,4), 
        wCIOUAmt NUMERIC(18,4), wCashRatioAmt NUMERIC(18,4), wCapitalRatioAmt NUMERIC(18,4), wIOURatioAmt NUMERIC(18,4), wCIOURatioAmt NUMERIC(18,4), 
        wCashRatio NUMERIC(18,4), wCapitalRatio NUMERIC(18,4), wIOURatio NUMERIC(18,4), wCIOURatio NUMERIC(18,4), wUpdCName NVARCHAR(30), 
        wRefNoOperate VARCHAR(200), wRefNoForeign VARCHAR(200), wRefNoBPlay VARCHAR(200),
		wSettleInstantTranNo NVARCHAR(20)
    )
    set @pErrMessage = '(XML Done)'
	-- Assume only 1 record to be insert each
   	declare vRecCursor CURSOR LOCAL FAST_FORWARD for 
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, 
			wSetType, wYear, wMonth, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wCardCode, wPeriodCodeIn, wCurrCode, wCounter, wRollTranRolling, wAgentCodeIn, wAgentCode, wCName, wCageCName, 
			wCashAmt, wCapitalAmt, wIOUAmt, wCIOUAmt, wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt, wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio, wUpdCName, wIOURefNo,wAgentStaffName,
            wRefNoOperate, wRefNoForeign, wRefNoBPlay, wSettleInstantTranNo
		from #sVwRollTranDtl Order by wRollDateTime;
    
    open vRecCursor
    fetch next from vRecCursor into @RowID,@wCompNo,@wCageCodeIn,@wTranNo,@wSeqNo,@wDate,@wShift,@wRollDateTime,@wCashType,@wRolling,@wDailyBal,@wMthBal,@wRemark,
		@wSetType, @wYear, @wMonth,@wUpdBy,@wUpdDt,@wPrtPage,@wPrtRow,@wCardCode,@wPeriodCodeIn,@wCurrCode,@wCounter,@wRollTranRolling,@wAgentCodeIn,@wAgentCode,@wCName,@wCageCName,
		@wCashAmt,@wCapitalAmt,@wIOUAmt,@wCIOUAmt,@wCashRatioAmt,@wCapitalRatioAmt,@wIOURatioAmt,@wCIOURatioAmt,@wCashRatio,@wCapitalRatio,@wIOURatio,@wCIOURatio,@wUpdCName, @wIOURefNo,@wAgentStaffName,
        @wRefNoOperate,@wRefNoForeign, @wRefNoBPlay, @wSettleInstantTranNo
	close vRecCursor
	deallocate vRecCursor
	set @pErrMessage = '(SET VALUE)'

	-- Mainly for record wFxRate use    
	Declare @sYearMth AS VARCHAR(10)
	SELECT @sYearMth = dbo.fnGetNowPeriodYearMonth(@wCompNo);
	--PRINT CONCAT('@wCompNo: ', @wCompNo, ', @sYearMth: ', @sYearMth);
    
	-- Operate Checking ----------------------------------------------------------------------------------------
	IF ISNULL(@wRefNoOperate, '') != '' AND ISNULL(@wTranNo, '0') != '-1' BEGIN
    	DECLARE @sCntInvalidOperateRefNo INT = 0
        SELECT
        	@sCntInvalidOperateRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@wRefNoOperate, ',') refno
        LEFT JOIN
        	vwOperateTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
        WHERE
        	otd.RowID IS NULL

		IF @sCntInvalidOperateRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = 'Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算'
			raiserror (@pErrMessage, 11, 1)
		END

        
	END
    set @pErrMessage = '(OPERATE Check)'
	-- END Operate Checking ----------------------------------------------------------------------------------------
	-- Foreign Checking ----------------------------------------------------------------------------------------
	IF ISNULL(@wRefNoForeign, '') != '' AND ISNULL(@wTranNo, '0') != '-1' BEGIN
    	DECLARE @sCntInvalidForeignRefNo INT = 0
        SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@wRefNoForeign, ',') refno
        LEFT JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusForeign <= 5 OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1'))
        WHERE
        	otd.RowID IS NULL

		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = 'Invalid Foreign Ref#. 海外編號不存在/已取消/已離場/已結算'
			raiserror (@pErrMessage, 11, 1)
		END


		 SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@wRefNoForeign, ',') refno
        INNER JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item
        WHERE
			
			otd.wAgentCodeIn != @wAgentCodeIn

		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = 'Invalid Foreign Ref#. 該海外單不屬於此戶口'
			raiserror (@pErrMessage, 11, 1)
		END




		DECLARE @sSiteLocation NVARCHAR(15)
		SELECT @sSiteLocation = UPPER(wLocation) FROM mCompany WHERE wCompNo = @wCompNo 
        SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@wRefNoForeign, ',') refno
        INNER JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item
        WHERE
			otd.wLocation !=@sSiteLocation

		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = 'Invalid Foreign Ref#. 該海外單不屬於此地區'
			raiserror (@pErrMessage, 11, 1)
		END
	END
	-- END Foreign Checking ----------------------------------------------------------------------------------------
    set @pErrMessage = '(Foreign Check)'
	set @wUpdDt = getdate()
	set @wRollDateTime = @wUpdDt 

	set @wCashAmt = isnull(@wCashAmt,0)
	set @wCapitalAmt = isnull(@wCapitalAmt,0)
	set @wIOUAmt = isnull(@wIOUAmt,0)
	set @wCIOUAmt = isnull(@wCIOUAmt,0)

	if @wCompNo is null begin
		set @pRtnCode = 1
		set @pErrMessage = 'No Input Record'
		raiserror (@pErrMessage, 11, 1)
	end

	if @wSetType = 'KEY' begin
		if @wRolling = 0 or (@wCashAmt = 0 and @wCapitalAmt = 0 and @wIOUAmt = 0 and @wCIOUAmt = 0) begin
			set @pRtnCode = 1
			set @pErrMessage = 'Zero Rolling for Key record is not allowed'
			raiserror (@pErrMessage, 11, 1)
		end
	end
	else begin
		if @wRolling = 0 begin
			set @pRtnCode = 1
			set @pErrMessage = 'Zero Rolling for Norm record is not allowed'
			raiserror (@pErrMessage, 11, 1)
		end	
	end

	set @sRollTranRowNo = null;
	set @sCompNo = null;
	
    SELECT @sPeriodCodeIn = @wPeriodCodeIn, @sDate = @wDate, @sShift = @wShift, @sSeqNo = @wSeqNo
	-- if wTranNo is given, will try to use this rolltran record for rolling
	if @wTranNo is not null and @wTranNo <> '' and @wTranNo <> '0' begin
		select @sAgentCodeIn=wAgentCodeIn, @sCardCode = wCardCode, @sCompNo = wCompNo, @sRollTranRowNo = RowID 
			from eRollTran
			where wTranNo = @wTranNo 
        -- Jay Edit FOR wPeriodCodeIn, wDate, wShift -------------------------------
		-- use for 轉碼管理 (backward adjustment), so need TranNo and get the last Date
        SELECT 
        	TOP 1
        	@sPeriodCodeIn = wPeriodCodeIn, @sDate = wDate, @sShift = wShift, @sSeqNo = wSeqNo+1, 
            @wRollDateTime = DATEADD(SECOND, 1, wRollDateTime)
        FROM 
        	eRollTranDtl
        WHERE 
        	wTranNo = @wTranNo
        ORDER BY
        	wSeqNo DESC
            
		IF @wTranNo = '-1' BEGIN --Back day Rolling, user provided date, find out the periodCodeIn
        	SET @sInBackDayInsert = 1
            
			SELECT
				@sPeriodCodeIn = sp.wPeriodCodeIn, @wRollDateTime = DATEADD(SECOND, -1, cs.wEndDateTime), @sShift = cs.wShift
			FROM
				eCompShift cs 
			INNER JOIN
				mSettlePeriod sp ON cs.wCompNo = sp.wCompNo AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
			WHERE
				cs.wCompNo = @wCompNo
			AND
				cs.wDate = @wDate
			AND
				cs.wShift = @wShift
    	END
	end

	-- 判斷係咪用新既Rolling 卡
	if @sCompNo is null or @sCompNo <> @wCompNo or @sAgentCodeIn <> @wAgentCodeIn or @sCardCode <> @wCardCode begin
		set @sRollTranRowNo = null
		SELECT
        	@sRollTranRowNo = rt.RowId, @wTranNo = rt.wTranNo 
        FROM 
        	test.eRollTran_caga rt
        LEFT JOIN
        	eRollTranDtlForeign rtdf ON rt.wTranNo = rtdf.wReferRID
		WHERE 
        	wCompNo = @wCompNo and wAgentCodeIn = @wAgentCodeIn and wCardCode = @wCardCode and wStatus = 'O'
        AND
        	(ISNULL(@wSettleInstantTranNo, '') = '' OR rtdf.RowID IS NULL)
	end
--print 's001:' + convert(varchar, getdate(), 121)

	set @sNewTran = 0
	if @sRollTranRowNo is null begin	
		set @sNewTran = 1
		if @wSetType <> 'KEY' begin
			set @pRtnCode = 2
			set @pErrMessage = 'First Rolling for each agent & cardcode must be the case of SetType = KEY (加彩)'
			raiserror (@pErrMessage, 11, 1)
		end
		else if round(@wCashAmt + @wCapitalAmt + @wIOUAmt + @wCIOUAmt, 6) = 0 begin
			set @pRtnCode = 3
			set @pErrMessage = 'First Rolling Amount for each agent & cardcode must not be zero'
			raiserror (@pErrMessage, 11, 1)
		end
	end

	else if @wSetType <> 'KEY' begin
--print 's002:' + convert(varchar, getdate(), 121)
		set @sLastKeyDtlRowId = IsNull((select Max(RowId) from test.eRollTranDtl_caga where wTranNo = convert(nvarchar(10),@sRollTranRowNo) and wSetType = 'KEY'),0)
		if @sLastKeyDtlRowId = 0 or 
			isnull((select count(*) from test.eRollTranDtlRatio_caga rr where round(rr.wRatio, 6) <> 0 and rr.wReferRID = @sLastKeyDtlRowId 
				--and  rr.wReferRID = (select Max(RowId) from eRollTranDtl where wTranNo = @sRollTranRowNo and wSetType = 'KEY')
					),0) = 0 
		begin
			set @pRtnCode = 4
			set @pErrMessage = 'Last 加彩 Ratio must not be zero'
			raiserror (@pErrMessage, 11, 1)
		end
		set @wIOURefNo = (select wIOURefNo from test.eRollTranDtl_caga where RowID = @sLastKeyDtlRowId)
				--where RowID = (select Max(RowId) from eRollTranDtl where wTranNo = @sRollTranRowNo and wSetType = 'KEY'))
	end
--print 's005:' + convert(varchar, getdate(), 121)

	-- get the agent information
	select @wAgentCode = wAgentCode, @sLineGrp = wLineGrp 
		from mAgent where wAgentCodeIn = @wAgentCodeIn and wType='agent'

	-- get the rowid first for the records insert later
	if @sNewTran = 1 begin
		exec dbo.spaGetRowID @pRowCompNo, 'eRollTran', 1, @sSeqNoRollTran output
		set @sRollTranRowNo = @sSeqNoRollTran 
		set @wTranNo = @sRollTranRowNo
		exec spaGetRowID @pRowCompNo, 'eApiLog', 1, @sApiLogRowNo output
	end
	exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtl', 1, @sSeqNoRollTranDtl output
    exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 4, @sSeqNoRollTranDtlRatio output
	set @sSeqNoRollTranDtlRatio -= 3

	--if @sLineGrp = 'V' begin
	--	exec dbo.spaGetRowID @pRowCompNo, 'eApiLog', 1, @sApiLogRowNoVLine output
	--end
--print 's010:' + convert(varchar, getdate(), 121)

        if @sBeginTranCount = 0
            begin transaction
--        else
--            save transaction tranRolling;
		--WAITFOR DELAY '00:00:25'
		
		-- calc data for eRollTran
		if @sNewTran = 1 begin
			set @wRollTranRolling = @wRolling
			set @sRollingKey = @wRolling 
			set @sSeqNo = 1
							
		end
		else begin
			set @wRollTranRolling = isnull((select sum(rtd.wRolling) from test.eRollTranDtl_caga rtd LEFT JOIN test.eRollTran_caga rt ON rtd.wTranNo = rt.wTranNo where rtd.wTranNo = @wTranNo),0) + @wRolling 
			set @sRollingKey = isnull((select sum(wRolling) from test.eRollTranDtl_caga where wTranNo = @wTranNo and wSetType='KEY'),0) 
			if @wSetType = 'KEY' begin
				set @sRollingKey += @wRolling
			end
			set @sSeqNo = isnull((select max(wSeqNo) from test.eRollTranDtl_caga where wTranNo = @wTranNo),0) + 1

		end
		
		-- calc data for eRollTranDtl
		set @wDailyBal = IsNull((select sum(d.wRolling) from test.eRollTran_caga m inner join test.eRollTranDtl_caga d on m.wTranNo = d.wTranNo 
							where m.wAgentCodeIn = @wAgentCodeIn 
							and m.wCardCode = @wCardCode and d.wDate = @sDate),0) + @wRolling 

		set @wMthBal  = IsNull((select sum(d.wRolling) from test.eRollTran_caga m inner join test.eRollTranDtl_caga d on m.wTranNo = d.wTranNo 
							where m.wAgentCodeIn = @wAgentCodeIn 
							and m.wCardCode = @wCardCode and substring(d.wPeriodCodeIn,4,6) = substring(@sPeriodCodeIn,4,6)),0) + @wRolling 

		set @wCageDailyBal = IsNull((select sum(d.wRolling) from test.eRollTran_caga m inner join test.eRollTranDtl_caga d on m.wTranNo = d.wTranNo 
							where m.wAgentCodeIn = @wAgentCodeIn and m.wCompNo = @wCompNo 
							and m.wCardCode = @wCardCode and d.wDate = @sDate),0) + @wRolling 

		set @wCageMthBal  = IsNull((select sum(d.wRolling) from test.eRollTran_caga m inner join test.eRollTranDtl_caga d on m.wTranNo = d.wTranNo 
							where m.wAgentCodeIn = @wAgentCodeIn and m.wCompNo = @wCompNo 
							and m.wCardCode = @wCardCode and substring(d.wPeriodCodeIn,4,6) = substring(@sPeriodCodeIn,4,6) ),0) + @wRolling 

		--SELECT @wDailyBal, @wMthBal, @wCageDailyBal, @wCageMthBal, @wYear, @wMonth
		-- add record to eRollTranDtl

		-- get prepare for add records to eRollTranDtlRatio

		-- Handle case of 加彩
--print 's015:' + convert(varchar, getdate(), 121)

		if @wSetType = 'KEY' begin
			--New ratio rule, remove IOU/CIOU cases
			-- New $$ but only marker, assure the client lose everything and so pure 100% marker rate
			--if @wCashAmt = 0 and @wCapitalAmt = 0 and (@wIOUAmt + @wCIOUAmt) > 0 begin
			--	set @wCashRatio = 0
			--	set @wCapitalRatio = 0
			--	set @wIOURatio = round((@wIOUAmt / (@wIOUAmt + @wCIOUAmt)),2)
			--	set @wCIOURatio = 1 - @wIOURatio
			--end
			--else begin
				set @sTotalCash = 0; set @sTotalCapital = 0; set @sTotalIOU=0; set @sTotalCIOU=0;

				select @sTotalCash = isnull(sum(case when rr.wRollTypeCode='C' then rr.wRollInput else 0 end),0) ,
						@sTotalCapital = isnull(sum(case when rr.wRollTypeCode='S' then rr.wRollInput else 0 end),0) ,
						@sTotalIOU = isnull(sum(case when rr.wRollTypeCode='I' then rr.wRollInput else 0 end),0) ,
						@sTotalCIOU  = isnull(sum(case when rr.wRollTypeCode='CI' then rr.wRollInput else 0 end),0)
				from test.eRollTranDtl_caga rd inner join test.eRollTranDtlRatio_caga rr on rd.RowID=rr.wReferRID 
					where rd.wTranNo =@wTranNo and rd.wSetType='KEY' 

				--select @sTotalCash as sTotalCash, @sTotalCapital, @sTotalIOU, @sTotalCIOU, @wTranNo as wTranNo

				set @sTotalCash = isnull(@sTotalCash,0) + @wCashAmt 
				set @sTotalCapital = ISNULL(@sTotalCapital,0) + @wCapitalAmt 
				set @sTotalIOU = isnull(@sTotalIOU,0) + @wIOUAmt 
				set @sTotalCIOU = isnull(@sTotalCIOU,0) + @wCIOUAmt 
				set @sTotalAll = @sTotalCash + @sTotalCapital + @sTotalIOU + @sTotalCIOU 
				
				if round(@sTotalAll,6) = 0 begin
					set @sRowRollTotal = abs(@wCashAmt) + abs(@wCapitalAmt) + abs(@wIOUAmt) + abs(@wCIOUAmt)
					if round(@sRowRollTotal,6) = 0 begin
						set @wCashRatio = 0
						set @wCapitalRatio = 0
						set @wIOURatio = 0
						set @wCIOURatio = 0
					end
					else begin
						set @wCashRatio = abs(@wCashAmt) / @sRowRollTotal 
						set @wCapitalRatio = abs(@wCapitalAmt) / @sRowRollTotal 
						set @wIOURatio = abs(@wIOUAmt) / @sRowRollTotal 
						set @wCIOURatio = abs(@wCIOUAmt) / @sRowRollTotal 					
					end
				end
				else begin
					set @wCashRatio = round((@sTotalCash / @sTotalAll), 2)
					set @wCapitalRatio = round((@sTotalCapital / @sTotalAll), 2)
					set @wIOURatio = round((@sTotalIOU / @sTotalAll), 2)
					set @wCIOURatio = round((@sTotalCIOU / @sTotalAll), 2)
				end

				-- double check the sum of ratio is 100%
				-- if not balance, allocate more to IOU to pay less commission to agent
				if round(@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio, 2) > 1 begin
					if @wCashRatio > 0.1 begin
						set @wCashRatio = 1 - ( @wCapitalRatio + @wIOURatio + @wCIOURatio)
					end
					else if @wCapitalRatio > 0.1 begin
						set @wCapitalRatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio)
					end
					else if @wIOURatio > 0.1 begin
						set @wIOURatio = 1 - (@wCashRatio + @wCapitalRatio +  @wCIOURatio)
					end
					else if @wCIOURatio > 0.1 begin
						set @wCIOURatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio )
					end
				end
				else if round(@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio, 2) < 1 begin
					if @wIOURatio > 0.1 begin
						set @wIOURatio = 1 - (@wCashRatio + @wCapitalRatio +  @wCIOURatio)
					end
					else if @wCIOURatio > 0.1 begin
						set @wCIOURatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio )
					end
					else if @wCashRatio > 0.1 begin
						set @wCashRatio = 1 - ( @wCapitalRatio + @wIOURatio + @wCIOURatio)
					end
					else if @wCapitalRatio > 0.1 begin
						set @wCapitalRatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio)
					end
				end

			--end

			set @sRollRatioCash = round(@wRolling * @wCashRatio , -4)
			set @sRollRatioCapital = round(@wRolling * @wCapitalRatio , -4)
			set @sRollRatioIOU = round(@wRolling * @wIOURatio , -4)
			set @sRollRatioCIOU = round(@wRolling * @wCIOURatio , -4)
		end -- end of setType = 'Key'

		-- setType <> 'Key'
		-- Normal type : don't have to calc new ratio, just follow the previous one
		else begin 
--print 's020:' + convert(varchar, getdate(), 121)
			set @sLastRollTranDtlRowNo = (select Max(RowId) from test.eRollTranDtl_caga where wTranNo = @wTranNo and wSetType = 'KEY')
			-- use the last Tran Ratio
			set @wCashRatio = (select wRatio from test.eRollTranDtlRatio_caga where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='C')
			set @wCapitalRatio = (select wRatio from test.eRollTranDtlRatio_caga where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='S')
			set @wIOURatio = (select wRatio from test.eRollTranDtlRatio_caga where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='I')
			set @wCIOURatio = (select wRatio from test.eRollTranDtlRatio_caga where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='CI')

			set @sRollRatioCash = round(@wRolling * @wCashRatio , -4)
			set @sRollRatioCapital = round(@wRolling * @wCapitalRatio, -4)
			set @sRollRatioIOU = round(@wRolling * @wIOURatio, -4)
			set @sRollRatioCIOU = round(@wRolling * @wCIOURatio, -4)
		end
		-- test time
--print 's030:' + convert(varchar, getdate(), 121)
		--select @sRollRatioCash, @sRollRatioCapital, @sRollRatioIOU, @sRollRatioCIOU, @wRolling 
		--select @wCashRatio, @wCapitalRatio, @wIOURatio, @wCIOURatio 
		--select * from @eRollTranRecordTT 

		-- double check ratio amount
		-- if not balance, allocate more to IOU to pay less commission to agent
		if round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU - @wRolling, 0) > 0 begin
			if @wCashRatio > 0.1 begin
				set @sRollRatioCash = @wRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
			end
			else if @wCapitalRatio > 0.1 begin
				set @sRollRatioCapital = @wRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU)
			end
			else if @wIOURatio > 0.1 begin
				set @sRollRatioIOU = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU)
			end
			else if @wCIOURatio > 0.1 begin
				set @sRollRatioCIOU = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU)
			end
		end
		else if round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU - @wRolling, 0) < 0 begin
			if @wIOURatio > 0.1 begin
				set @sRollRatioIOU = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU)
			end
			else if @wCIOURatio > 0.1 begin
				set @sRollRatioCIOU = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU)
			end
			else if @wCashRatio > 0.1 begin
				set @sRollRatioCash = @wRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
			end
			else if @wCapitalRatio > 0.1 begin
				set @sRollRatioCapital = @wRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU)
			end
		end

		-- add record to eRollTran
        SET @wFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@wCurrCode, 'HKD', @sYearMth, '', '')), 0)
        --PRINT CONCAT('@wCurrCode: ', @wCurrCode, ', @sYearMth: ', @sYearMth, ', @wFxRate: ', @wFxRate);
		if @sNewTran = 1 begin
			SELECT @sIsOperateTran = CASE WHEN @wCardCode LIKE '%Y%' THEN 'Y' ELSE 'N' END
            SELECT TOP 1 @sIsGrpFirst = 'N' FROM test.eRollTran_caga WHERE wAgentCodeIn = @wAgentCodeIn
            SELECT TOP 1 @sIsCageFirst = 'N' FROM test.eRollTran_caga WHERE wAgentCodeIn = @wAgentCodeIn AND wCompNo = @wCompNo

			insert into test.eRollTran_caga (RowId, wCompNo,[wCageCodeIn],wTranNo ,[wCardCode],[wChipCode],[wDate],[wShift],[wInDateTime],[wOutDateTime]
			   ,[wCounter],[wRollCount],[wAgentCodeIn],[wCurrCode],[wFxRate],[wRolling],wRollingKey, [wCustWinLoss],
               [wStatus],[wStatus_Place],[wStatus_SMS],
               [wPeriodCodeIn],[wUpdBy],[wUpdDt], wAgentStaffName, wTableType,
			   wIsOperateTran, wSettleInstantTranNo, wIsGrpFirst, wIsCageFirst)
			values (@sRollTranRowNo, @wCompNo, @wCageCodeIn, @wTranNo, @wCardCode, 'HK', isnull(@sDate, @vNow), @wShift, @wUpdDt, null
				,@wCounter, 1, @wAgentCodeIn, @wCurrCode,@wFxRate, @wRollTranRolling, @sRollingKey, null, 
                CASE WHEN @sInBackDayInsert = 0 THEN 'O' ELSE 'C' END, 
                CASE WHEN @sInBackDayInsert = 0 THEN NULL ELSE 'C' END,  
                CASE WHEN @sInBackDayInsert = 0 THEN NULL ELSE 'C' END, 
                @sPeriodCodeIn, @wUpdBy, @wUpdDt, @wAgentStaffName, '',
				@sIsOperateTran, @sSettleInstantTranNo, @sIsGrpFirst, @sIsCageFirst)


			DECLARE @sIsVIPOrShareHolder AS		INT = 0;
			SELECT 
            	@sIsVIPOrShareHolder = COUNT(*)
			FROM
				mAgent a
			LEFT JOIN
				eCreditTran ct ON a.wAgentCodeIn=ct.wAgentCodeIn AND ct.wStatus='O'
			WHERE
				a.wAgentCodeIn=@wAgentCodeIn
			AND
			(
				a.wAccountType IN ('3','4','5','6','7')
			OR
				ISNULL(ct.wCapitalAmt,0) > 0
			)

			IF (ISNULL(@sIsVIPOrShareHolder,0) > 0) BEGIN
				EXEC spa.WriteApiLog @wCompNo, 'RollTranInOut', '1', '', 'O', 'DBJOB', '', 0, @sRollTranRowNo, 'O', NULL,'', @pRtnCode output, @pErrMessage output
            END
		end
		else begin
			UPDATE 
            	test.eRollTran_caga 
			SET 
            	wRolling = @wRollTranRolling, wRollingKey=@sRollingKey, 
                wRefNoOperate = @wRefNoOperate, wRefNoForeign = @wRefNoForeign, wRefNoBPlay = @wRefNoBPlay,
                wUpdDt=@wUpdDt, wUpdBy=@wUpdBy 
            WHERE
				 RowID = @sRollTranRowNo 
		end
--print 's040:' + convert(varchar, getdate(), 121)
		
		-- add record to eRollTranDtl
		set @sRollTranDtlRowNo = @sSeqNoRollTranDtl 		

		Insert into test.eRollTranDtl_caga (RowID,wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn , wRollDateTime, 
			wCashType, wRolling, wRollTranBal, wDailyBal, wMthBal, wCageDailyBal, wCageMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wIOURefNo, 
            wAgentCodeIn, wYear, wMonth, wSettleInstantTranNo,wCurrCode,wFxRate)
		values (@sRollTranDtlRowNo,@wCompNo, @wCageCodeIn, @wTranNo, @sSeqNo, @sDate, @wShift, @sPeriodCodeIn , @wRollDateTime, 
			@wCashType, @wRolling,@wRollTranRolling, @wDailyBal, @wMthBal, @wCageDailyBal, @wCageMthBal, @wRemark, @wSetType, @wUpdBy, @wUpdDt, @wPrtPage, @wPrtRow, @wIOURefNo, 
            @wAgentCodeIn, substring(@sPeriodCodeIn, 4, 4), substring(@sPeriodCodeIn, 8, 2), @wSettleInstantTranNo,@wCurrCode,@wFxRate
            )
		--Insert 營運單
		If ISNULL(@wRefNoOperate, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0 BEGIN
        	-- Check Any Changes
            DECLARE @sOriginalOperateRefNo		AS	NVARCHAR(MAX) = ''
			Select @sOriginalOperateRefNo = Left(Main.[wOperateRefNo],Len(Main.[wOperateRefNo])-1)
			From(Select distinct ST2.wTranNo, 
    		       (Select ST1.wOperateTranRefNo + ',' AS [text()]
            		From (SELECT DISTINCT wTranNo, wOperateTranRefNo FROM dbo.eRollTranDtlOperate) ST1
					Where ST1.wTranNo = ST2.wTranNo
		            ORDER BY ST1.wTranNo
            	For XML PATH ('')) [wOperateRefNo]
            From 
            	dbo.eRollTranDtlOperate ST2) Main where wTranNo = @wTranNo
            
        	IF @sOriginalOperateRefNo != @wRefNoOperate BEGIN
            	-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
        		SELECT
        			@sCntInvalidOperateRefNo = COUNT(*)
        		FROM
        			dbo.fnSplit(@wRefNoOperate, ',') refno
        		INNER JOIN
        			vwOperateTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
                	eRollTranDtlOperate AS rtdo ON rtdo.wTranNo != @wTranNo AND rtdo.wOperateTranDtlRID = otd.RowID
                    
                IF @sCntInvalidOperateRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = 'Invalid Operate Ref#. 營運編號已綁定過, 不允許重覆綁定'
					raiserror (@pErrMessage, 11, 1)
            	END
            
            	DELETE eRollTranDtlOperate WHERE wTranNo = @wTranNo
            
	        	INSERT INTO 
    	        	dbo.eRollTranDtlOperate (wTranNo, wReferRID, wOperateTranRefNo, wOperateTranDtlRID, wUpdBy, wUpdDt)
				SELECT 
            		@wTranNo, @sRollTranDtlRowNo, ot.wRefNo, otd.RowID, @wUpdBy, @wUpdDt
            	FROM 
	            	eOperateTran ot
    	        INNER JOIN
        	    	(SELECT DISTINCT item FROM dbo.fnSplit(@wRefNoOperate, ',')) AS refNo ON ot.wRefNo = refNo.item
            	INNER JOIN
            		eOperateTranDtl otd ON ot.RowID = otd.wOperateTranRID
	            WHERE
    	        	otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')

				--  更新場面相關的客人上下數的wOperateType = 'OP'
                /*
                IF (ISNULL(@wRefNoOperate, '') != '') BEGIN
                	UPDATE eCustWinLossTran SET wOperateType = 'OP' WHERE wRollTranNo = @wTranNo AND wOperateType != 'OP'
                END
                */
            END
        END
		--Insert 海外單
		If ISNULL(@wRefNoForeign, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0 BEGIN
        	-- Check Any Changes
            DECLARE @sOriginalForeignRefNo		AS	NVARCHAR(MAX) = ''
			Select @sOriginalForeignRefNo = Left(Main.[wForeignTranRefNo],Len(Main.[wForeignTranRefNo])-1)
			From(Select distinct ST2.wTranNo, 
    		       (Select ST1.wForeignTranRefNo + ',' AS [text()]
            		From (SELECT DISTINCT wTranNo, wForeignTranRefNo FROM dbo.eRollTranDtlForeign) ST1
					Where ST1.wTranNo = ST2.wTranNo
		            ORDER BY ST1.wTranNo
            	For XML PATH ('')) [wForeignTranRefNo]
            From 
            	dbo.eRollTranDtlForeign ST2) Main where wTranNo = @wTranNo
            
        	IF @sOriginalForeignRefNo != @wRefNoForeign BEGIN
            	-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
        		SELECT
        			@sCntInvalidForeignRefNo = COUNT(*)
        		FROM
        			dbo.fnSplit(@wRefNoForeign, ',') refno
        		INNER JOIN
        			vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusForeign <= 5 OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
                	eRollTranDtlForeign AS rtdo ON rtdo.wTranNo != @wTranNo AND rtdo.wForeignTranDtlRID = otd.RowID
                    
                IF @sCntInvalidForeignRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = 'Invalid Foreign Ref#. 海外編號已綁定過, 不允許重覆綁定'
					raiserror (@pErrMessage, 11, 1)
            	END
				
            	DELETE eRollTranDtlForeign WHERE wTranNo = @wTranNo
            
	        	INSERT INTO 
    	        	dbo.eRollTranDtlForeign (wTranNo, wReferRID, wForeignTranRefNo, wForeignTourNo,wForeignTranDtlRID, wUpdBy, wUpdDt)
				SELECT 
            		@wTranNo, @sRollTranDtlRowNo, ot.wRefNo, ot.wForeignTourNo,otd.RowID, @wUpdBy, @wUpdDt
            	FROM 
	            	eForeignTran ot
    	        INNER JOIN
        	    	(SELECT DISTINCT item FROM dbo.fnSplit(@wRefNoForeign, ',')) AS refNo ON ot.wRefNo = refNo.item
            	INNER JOIN
            		eForeignTranDtl otd ON ot.RowID = otd.wForeignTranRID
	            WHERE
    	        	otd.wStatusForeign <= 5 OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1')
            END
        END
        
		-- add records to eRollTranDtlRatio
        --exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio 
		insert into test.eRollTranDtlRatio_caga (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'C', @wCashAmt, case when @wSetType = 'KEY' then @wCashAmt else @sRollRatioCash end, @wCashRatio, @wUpdBy, @wUpdDt)

        --exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 1
		insert into test.eRollTranDtlRatio_caga (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'S', @wCapitalAmt, case when @wSetType = 'KEY' then @wCapitalAmt else @sRollRatioCapital end, @wCapitalRatio, @wUpdBy, @wUpdDt)

        --exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 2
		insert into test.eRollTranDtlRatio_caga (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'I', @wIOUAmt ,case when @wSetType = 'KEY' then @wIOUAmt else @sRollRatioIOU end, @wIOURatio, @wUpdBy, @wUpdDt)

        --exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 3
		insert into test.eRollTranDtlRatio_caga (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'CI', @wCIOUAmt, case when @wSetType = 'KEY' then @wCIOUAmt else @sRollRatioCIOU end, @wCIOURatio, @wUpdBy, @wUpdDt)

		--exec spa.eRollTranDtlRatioDM @pSessionInfo, @pRtnCode, @pErrMessage output, @sRollTranDtlRatioRowNo output, @pRowCompNo, @eRollTranDtlRatioTT

	if (@sBeginTranCount = 0)
	    commit
    
	-- send Email to notice Customer Relationship dept if VIP start rolling
	if @wShift <> 4 and @sSeqNo = 1 begin
		EXEC dbo.spqVIPArrivalEmail @wAgentCodeIn, @wCompNo, @wRolling, @pRtnCode output, @pErrMessage output
	
		/************************************************/
		-- send Email when member card is not received yet
        DECLARE 
        	@sMemberCardNo 			NVARCHAR(MAX)
        SELECT 
        	@sMemberCardNo = COALESCE(@sMemberCardNo + ', ' + CHAR(13) +CHAR(10), '') + ac.wCardNo + 
            CASE WHEN 
            	(wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
            	(wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000')
            THEN '(未取新卡)' ELSE '(未換舊卡)' END
        FROM 
        	mAgentCard ac 
        WHERE 
        	ac.wStatus = 'A' AND wAgentCodeIn = @wAgentCodeIn AND ac.wType IN (3, 6)
        AND
        	NOT (
				-- 新卡
            		((wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
            		(wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000'))
                AND
                -- 已取
                	ac.wIsReceive = 'Y'
                )
        ORDER BY
        	-- 先新卡, 後舊卡
            CASE WHEN 
            	(wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
            	(wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000')
            THEN 0 ELSE 1 END,
        	ac.wType
            
    	IF @sMemberCardNo != '' BEGIN
			DECLARE @sRecipients VARCHAR(MAX) = ''
			DECLARE @sSubject NVARCHAR(100)
			DECLARE @sMessage NVARCHAR(MAX)
			BEGIN TRY
				SELECT @sRecipients = wValue FROM mSysTable WHERE wItemCode = 'NOTIFY_MEMBERCARD' AND wType='EMAIL'
				IF @sRecipients != '' BEGIN
					Set @sSubject = N'戶口' + @wAgentCode + ' ' + @wCName + ' 於 ' + @wCageCName + ' 進場'
					Set @sMessage = N'相關卡號碼#: ' + CHAR(13) + CHAR(10) + @sMemberCardNo
					EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
							@subject = @sSubject,
							@body = @sMessage,
							@body_format = 'TEXT';
				END
			END TRY
			BEGIN CATCH    
			END CATCH
    	END

		-- Send email if 加彩 Rolling Amount >= 1000萬
		IF @wRolling >= (1000 * 10000) BEGIN
			DECLARE @sALRecipients VARCHAR(MAX) = ''
			DECLARE @sALSubject NVARCHAR(100)
			DECLARE @sALMessage NVARCHAR(MAX)
			BEGIN TRY
				SELECT @sALRecipients = wValue
					FROM mSysTable
					Where wItemCode = 'NOTIFY_AL' and wType = 'EMAIL'

				IF @sALRecipients != '' BEGIN
					Set @sALSubject = N'大額進場戶口' + @wAgentCode + N' ' + @wCName + N' 於 ' + @wCageCName + N' 進場'
					Set @sALMessage = N'戶口：(' + @wAgentCode + N') ' + @wCName + N' 在' + convert(varchar, @wUpdDt, 121) + N' 於 ' + @wCageCName + 
									  N' 進場 金額' + convert(nvarchar(10), convert(float, @wRolling/ 10000)) + '萬'
					
					EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sALRecipients,
							@subject = @sALSubject,
							@body = @sALMessage,
							@body_format = 'TEXT';
				END
			END TRY
			BEGIN CATCH    
			END CATCH
    	END
        /************************************************/
	end

--print 's050:' + convert(varchar, getdate(), 121)

    /* RESULT */
    IF @pIsReturnUpdatedData = 'Y' BEGIN
		SELECT @sRollTranDtlRowNo as RowID
			  , [wCompNo] ,[wCageCodeIn]
			  , @wTranNo as wTranNo
			  , @sSeqNo as [wSeqNo] ,@sDate as [wDate] ,@sShift as [wShift], @wRollDateTime AS [wRollDateTime]
			  ,[wCashType] ,[wRolling] 
			  , @wDailyBal AS wDailyBal  , @wMthBal as wMthBal
	          , @wCageDailyBal AS wCageDailyBal  , @wCageMthBal as wCageMthBal
    	      ,[wRemark]
			  ,[wSetType],[wUpdBy]  ,[wUpdDt]  ,[wPrtPage] ,[wPrtRow]
			  ,[wCardCode] ,@sPeriodCodeIn as [wPeriodCodeIn] ,wYearMth = wYear + wMonth ,[wCurrCode] ,[wCounter]
			  ,@wRollTranRolling as wRollTranRolling
			  ,[wAgentCodeIn] ,@wAgentCode AS [wAgentCode] ,[wCName]
			  ,[wCageCName] ,@wCashAmt ,@wCapitalAmt,@wIOUAmt  ,@wCIOUAmt
			  ,@sRollRatioCash AS wCashRatioAmt, @sRollRatioCapital AS wCapitalRatioAmt, @sRollRatioIOU AS wIOURatioAmt, @sRollRatioCIOU AS wCIOURatioAmt
			  ,@wCashRatio  ,@wCapitalRatio  ,@wIOURatio   ,@wCIOURatio ,[wUpdCName]
		from #sVwRollTranDtl 
	END
    set @pRtnCode = 0
    set @pErrMessage = 'OK'
--print 's060:' + convert(varchar, getdate(), 121)
    
    RETURN 0
        
end try
begin catch
	declare @error int, @message nvarchar(4000), @xstate int;
	select @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
        
		SET @message = @message + @pErrMessage;
		IF @sBeginTranCount = 0 BEGIN
        	IF @xstate = 1 OR @xstate = -1 BEGIN
            	-- CREATED Tran but cannot commit
            	ROLLBACK;
            END
            ELSE BEGIN
            	-- NO tran at all
            	RAISERROR (@message, 11, 1);
            END
        END
        ELSE BEGIN
        	-- Using outer layer tran
--        	IF @@TRANCOUNT > @sBeginTranCount BEGIN
--        		ROLLBACK TRANSACTION tranRolling;
--          END
           	RAISERROR (@message, 11, 1);
        END
    
    declare 
    	@vLogInfo 			nvarchar(max),
    	@vApiRtnCode		INT,
        @vApiLogRtnErrMsg	NVARCHAR(MAX)
        
    set @vLogInfo = CAST(@pVwRollTranDtlXML AS NVARCHAR(MAX));
    set @pRtnCode = ISNULL(@pRtnCode, -1);
	exec spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @vApiRtnCode output, @vApiLogRtnErrMsg output

    RETURN -1

END CATCH
/*ENDREGION*/
GO
