SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	VIP 會員身份升/降級
*/
CREATE PROCEDURE [dbo].[spaResetAgentAccountType]
(
	@pEmailAction	NVARCHAR(1) = 'N',	-- Y:Send email alert, N: Not Send
	@pUpdateAgent	nvarchar(1) = 'N'	-- Y:Yes, N: No
)
AS
BEGIN
    --"NEW"
    --"NORMAL" - 45 Day (change from "NEW" to "NORMAL")
    --"GOLDEN" 金卡 - 12 Month have 9 M Rolling
    --"VIP" - 3 Month  >= 100M
    --"VVIP" - 3 Month  >= 500M
	
	DECLARE @sAgentCodeIn		varchar(14)
	DECLARE @sLogDesc			NVARCHAR(MAX)
    DECLARE @sSubject			NVARCHAR(100)
    DECLARE @sbody				NVARCHAR(MAX)
	DECLARE @sSendEmail			NVARCHAR(100)
		   
	DECLARE @sEndDate DATETIME
	declare @sVVipRollLtd NUMERIC(18,4) = 500000000
	declare @sVipRollLtd NUMERIC(18,4) = 100000000
	declare @sNormalDay int = 45
	declare @sGoldenMth int = 9
	declare @sToday datetime = getdate()
	declare @sBatchNo int, @num int , @sRowID bigint, @sTotUpdRec int
	
	DECLARE @s45DStartDate	DATETIME
	declare @sDefaltMainCompNo int	
	
	create table #AgtSummary 
	(
		rAgentCodeIn varchar(14) primary key,
		rFrAcctTypeNum INT	,
		rToAcctTypeNum INT,
		rCreateDate datetime
	)

	create table #taPeriod
	(
		rRowNo int, rYearMonth varchar(6) 
	)

	create table #taLast12Roll
	(
		rRowId int identity(1,1) primary key,
		rRowNo int, 
		rYearMonth varchar(6) , 
		rAgentCodeIn varchar(14),
		rRollAmt NUMERIC(18,4)
		UNIQUE Clustered (rAgentCodeIn,rRowNo)
	) 
	create table #taLast12RollTree
	(
		rRowId int identity(1,1) primary key,
		rRowNo int, rYearMonth nvarchar(6) , 
		rAgentCodeIn varchar(14),
		rTreeRollAmt NUMERIC(18,4)
		UNIQUE Clustered (rAgentCodeIn,rRowNo)
	) 
	SET NOCOUNT ON

	SET @sSendEmail = (SELECT wValue FROM mSysTable WHERE wItemCode = 'NOTIFY_AL' and wType = 'EMAIL') --wItemCode='GMAIL_ID')
	SET @sDefaltMainCompNo=dbo.fnGetMainCompNo(null, '');
	SET @sEndDate = CONVERT(DATETIME,CONVERT(NVARCHAR,GETDATE(),111))
	SET @s45DStartDate  = DATEADD(d,-45,@sEndDate)	
	
	-- Store the last 12 month periods
	insert into #taPeriod (rRowNo, rYearMonth)
	select p.wRowNo, p.wYearMonth from
		(select ROW_NUMBER() over (order by wYear + wMonth desc) as wRowNo , wYear + wMonth as wYearMonth
		from (select distinct wYear, wMonth from mSettlePeriod where wStartDateTime < GETDATE() and wCompNo = @sDefaltMainCompNo) as m) as p
	where p.wRowNo <= 12

	-- Init. AgtSummary (agent account type up/down records)
	INSERT INTO #AgtSummary(rAgentCodeIn, rFrAcctTypeNum, rToAcctTypeNum, rCreateDate)
	SELECT wAgentCodeIn, dbo.fnAcctTypeToNum(wAccountType), 0, wCreateDate 
	from mAgent where wType = 'AGENT'
	order by wAgentCodeIn;

	-- calc each agent's rolling amount
	;with RollSum as (
		select d.wTranNo, d.wYear + d.wMonth as wYearMonth, SUM(d.wRolling) as wRolling 
		from eRollTranDtl d
		where d.wRemark not like N'%即%出%'
		group by d.wTranNo, d.wYear, d.wMonth)
	Insert into #taLast12Roll (rRowNo, rYearMonth, rAgentCodeIn, rRollAmt)
	select t.rRowNo, t.rYearMonth, rt.wAgentCodeIn, SUM(rs.wRolling) as wTotRoll
		from #taPeriod t 
			inner join RollSum rs  on rs.wYearMonth = t.rYearMonth 
			inner join eRollTran rt on rt.wTranNo = rs.wTranNo 
		WHERE ISNULL(rt.wShowType,'') in ('','BX','E')
		group by t.rRowNo, t.rYearMonth, rt.wAgentCodeIn		
			
	-- calc each agent's rolling amount with all sub-agent (下線)

	Insert into #taLast12RollTree (rRowNo, rYearMonth, rAgentCodeIn, rTreeRollAmt)
	select ag.rRowNo, ag.rYearMonth, ag.wAgentCodeIn, tot.rTreeRollAmt
	from
		(select m.rRowNo, m.rYearMonth , d.wAgentCodeIn
			from #taPeriod m cross join mAgent d 
			where d.wType = 'AGENT') ag 
		inner join (
			select m.rYearMonth, d.wLvlAgentCodeIn, sum(m.rRollAmt) as rTreeRollAmt
				from #taLast12Roll m inner join mAgentLevel d on m.rAgentCodeIn = d.wAgentCodeIn  
					And (d.wEffectYearMth <= m.rYearMonth And (d.wExpireYearMth='' or d.wExpireYearMth>= m.rYearMonth))	
				group by m.rYearMonth, d.wLvlAgentCodeIn ) tot 
		on ag.rYearMonth = tot.rYearMonth and ag.wAgentCodeIn = tot.wLvlAgentCodeIn 

	--Case 1 : "VVIP" - 3M  >= 500M
	Update #AgtSummary 
		set rToAcctTypeNum = 4
		where rToAcctTypeNum = 0 
		and rAgentCodeIn in	(select rAgentCodeIn from #taLast12RollTree  
			where rRowNo between 1 and 4 
			and rTreeRollAmt > @sVVipRollLtd)

	--Case 2 : "VIP" - 3M  >= 100M
	Update #AgtSummary 
		set rToAcctTypeNum = 3
		where rToAcctTypeNum = 0 
		and rAgentCodeIn in	(select rAgentCodeIn from #taLast12RollTree 
				where rRowNo between 1 and 4 
				and rTreeRollAmt > @sVipRollLtd)
				
	--Case 3 : "GOLDEN" - 12M have 9 M Rolling
	Update #AgtSummary 
		set rToAcctTypeNum = 2
		where rToAcctTypeNum = 0 and rAgentCodeIn in
			(select rAgentCodeIn from #taLast12RollTree 
				group by rAgentCodeIn 
				having COUNT(rRowNo) >= @sGoldenMth )
		
	--Case 4 : "NORMAL" - 45 Day
	Update #AgtSummary 
		set rToAcctTypeNum = 1
		where rToAcctTypeNum = 0 and (rCreateDate <= @s45DStartDate or rFrAcctTypeNum = 1)

	EXEC dbo.spaNextSeq	@pCompNo = 0, @pTableCode = N'eAgentAccountTypeTran', @pSeqNo = @sBatchNo OUTPUT
		
	insert into eAgentAccountTypeTran (wBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeFmNum, wAccountTypeTo, wAccountTypeToNum, wStatus, wUpdBy, wUpdDt)
	select @sBatchNo, @sToday, rAgentCodeIn, dbo.fnAcctTypeNumToText(rFrAcctTypeNum,'EN'), rFrAcctTypeNum, dbo.fnAcctTypeNumToText(rToAcctTypeNum,'EN'), rToAcctTypeNum,
			(CASE WHEN rFrAcctTypeNum > rToAcctTypeNum THEN 'D' ELSE 'U' END), 0, @sToday 
		from #AgtSummary 
		where rFrAcctTypeNum <> rToAcctTypeNum 
		order by rAgentCodeIn  

	--Update the AccountType of the Agent
	set @sTotUpdRec = (select count(*) from eAgentAccountTypeTran where wBatchNo=@sBatchNo)

	if @pUpdateAgent = 'Y' and @sTotUpdRec > 0 begin
		update mAgent 
			set wAccountType = t.wAccountTypeTo 
			from mAgent m inner join eAgentAccountTypeTran t on m.wAgentCodeIn = t.wAgentCodeIn 
			where t.wBatchNo = @sBatchNo

		/* Cancel CRM2011 Old API 20160323
		-- insert update records to eApiLog
		exec spaGetRowID 10, 'eApiLog', @sTotUpdRec, @sRowID output
		---------------------------------
		DECLARE @sRecNum INT
				,@sRID	BIGINT
				,@pRtnCode INT = 0
				,@pErrMsg NVARCHAR(2000) = ''
    	DECLARE curData CURSOR FOR 
			select ROW_NUMBER() over (order by RowID) as wRecNum
				from eAgentAccountTypeTran
				where wBatchNo = @sBatchNo
        OPEN curData
        FETCH NEXT FROM curData INTO @sRecNum
        WHILE (@@FETCH_STATUS = 0) BEGIN
			SET @sRID = @sRecNum + @sRowID;
			EXEC spa.WriteApiLog 10, N'updateAccountType', N'', N'', 'O', 'DBJOB', N'', 0, @sRID, 'O', NULL,'', @pRtnCode output, @pErrMsg output
	        
            FETCH NEXT FROM curData INTO @sRecNum
        END
        
        CLOSE curData
        DEALLOCATE curData
		*/

		/*
	EXEC [spa].[WriteApiLog]
		@pCompNo = 10,
		@pApiName = 'sms',
		@pQueryStr = 'http://202.175.81.208:28083/ssms/send',
		@pPostData = 'type=1&returnMode=1&username=test&password=test66&FromSQL=1&company=3&number=%2b852-93142598&content=%e6%b8%ac%e8%a9%a6123&roomId=102',
		@pTranType = 'O',
		@pSrc = 'Rollex',
		@pResponse = '',
		@pFailCnt = 0,
		@pReferRID = 10000000000,
		@pStatus = 'O',
		@pActionDt = NULL,
		@pType = '',
		@pRtnCode = @pRtnCode OUTPUT,
		@pErrMsg = @pErrMsg OUTPUT
		*/
		---------------------------------
	end
	else begin
		select * from eAgentAccountTypeTran where wBatchNo = @sBatchNo 
	end

	--if @pUpdateAgent = 'Y' and @pEmailAction ='Y' and (select count(*) from eAgentAccountTypeTran where wBatchNo=@sBatchNo) > 0 begin
	if @pUpdateAgent = 'Y' and @pEmailAction ='Y' and @sTotUpdRec > 0 begin
		Declare @sMailCnt int = 0
		SET @sSubject = CONVERT(NVARCHAR,GETDATE()) + N' 會員升級'
		SET @sbody = N'SUNCITY會員升級:' + CHAR(10)+ CHAR(13)  

		DECLARE cu_AgtUpLevel CURSOR FOR	
			SELECT m.wAgentCodeIn, (N' 會員號碼 ' + ISNULL(m.wAgentCode,'') + N' ('  + ISNULL(m.wCName,'')+ ' '+ ISNULL(m.wEName,'') + 
					N') 由' + dbo.fnAcctTypeNumToText(t.wAccountTypeFmNum,'TC')  + N' 升至' + dbo.fnAcctTypeNumToText(t.wAccountTypeToNum,'TC')) AS rLogDesc
			 from mAgent m inner join eAgentAccountTypeTran t on m.wAgentCodeIn = t.wAgentCodeIn 
				where t.wBatchNo = @sBatchNo and t.wStatus='U'
				Order by m.wAgentCode

			OPEN cu_AgtUpLevel
			FETCH NEXT FROM cu_AgtUpLevel INTO @sAgentCodeIn, @sLogDesc
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				set @sMailCnt = @sMailCnt + 1	
				set @sbody = @sbody + CHAR(10)+ CHAR(13) + @sLogDesc 
				FETCH NEXT FROM cu_AgtUpLevel INTO @sAgentCodeIn, @sLogDesc
			END	
		CLOSE cu_AgtUpLevel
		DEALLOCATE cu_AgtUpLevel

		--Send Out the mail for Upgrade User
		if @sMailCnt > 0 begin
			EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sSendEmail,
				@subject = @sSubject,
				@body = @sbody,
				@body_format = 'TEXT' ;
		end 

		set @sMailCnt= 0
		SET @sSubject = CONVERT(NVARCHAR,GETDATE()) + N' 會員降級'
		SET @sbody = N'SUNCITY會員降級:' + CHAR(10)+ CHAR(13) 

		DECLARE cu_AgtDnLevel CURSOR FOR	
			SELECT m.wAgentCodeIn, (N' 會員號碼 ' + ISNULL(m.wAgentCode,'') + N' ('  + ISNULL(m.wCName,'')+ ' '+ ISNULL(m.wEName,'') + 
				N') 由' + dbo.fnAcctTypeNumToText(t.wAccountTypeFmNum,'TC') + N' 降至' + dbo.fnAcctTypeNumToText(t.wAccountTypeToNum,'TC')) AS rLogDesc
			from mAgent m inner join eAgentAccountTypeTran t on m.wAgentCodeIn = t.wAgentCodeIn 
				where t.wBatchNo = @sBatchNo and t.wStatus='D'
				Order by m.wAgentCode

			OPEN cu_AgtDnLevel
			FETCH NEXT FROM cu_AgtDnLevel INTO @sAgentCodeIn, @sLogDesc
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				set @sMailCnt = @sMailCnt + 1		
				set @sbody = @sbody + CHAR(10)+ CHAR(13) + @sLogDesc
				FETCH NEXT FROM cu_AgtDnLevel INTO @sAgentCodeIn, @sLogDesc
			END	
		CLOSE cu_AgtDnLevel
		DEALLOCATE cu_AgtDnLevel

		--Send Out the mail for Downgrade User
		if @sMailCnt > 0 begin
			EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sSendEmail,
				@subject = @sSubject,
				@body = @sbody,
				@body_format = 'TEXT' ;
		end
	end

	drop table #AgtSummary 
	drop table #taLast12Roll 
	drop table #taLast12RollTree 
	drop table #taPeriod 

END






GO
