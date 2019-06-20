SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentInHouseSummary]
(	
	/*
	CRMDB
		9.0 Get Last x Trans of Agent In House Summary 	對上x次的入場記錄 
		戶口動態 (一日場面狀況）
	*/
	-- exec [apiGet].[CRMDB_GetAgentInHouseSummary] '1000010180', 3	
	
	@pAgentCodeIn		VARCHAR(14),				
	@pLastCheckInTran	INT = 3
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	DECLARE @sRtnLst AS TABLE (
		RowID           BIGINT,
		wCustomer_In    INT,
		wCustomer_Out   INT,
		wCustomer_Total INT,
		wCompNo_TT      VARCHAR(50),                       -- wCompNo Translate type
		wCompNo         INT,                               -- 公司編號
		wCompCName      NVARCHAR(20),                      -- 公司名稱
		wCageCodeIn_TT  VARCHAR(50),                       -- wCageCodeIn Translate type
		wCageCodeIn     VARCHAR(14),
		wCageCName      NVARCHAR(30),
		wAgentCodeIn    VARCHAR(14),                       -- AgentCodeIn
		wAgentCode      NVARCHAR(20),                      -- 戶口號碼
		wAgentCName     NVARCHAR(30),                      -- 戶口姓名
		wCustCName      NVARCHAR(30),                      -- 客人姓名
		wDate           DATE,                              -- 轉碼日期
		wCurrCode_TT    VARCHAR(50),                       -- wCurrCode Translate Type
		wCurrCode       VARCHAR(3),                        -- 貨幣碼
		wCurrCName      NVARCHAR(20),                      -- 貨幣名稱
		wRoll           NUMERIC(18, 4) NOT NULL DEFAULT 0, -- 轉碼
		wWinLoss        NUMERIC(18, 4) NOT NULL DEFAULT 0, -- 上下數
		wInDateTime     DATETIME2(7),                      -- 進場時間
		wOutDateTime    DATETIME2(7),                      -- 離場時間
		wIsBPlay        VARCHAR(1)     DEFAULT 'N',        -- Y: 是B數
		wIsTelebet      VARCHAR(1)     DEFAULT 'N',        -- Y: 是電投
		wIsOperate      VARCHAR(1)     DEFAULT 'N',        -- Y: 是營運
		--wCapitalRemark  NVARCHAR(2000),                    -- 本金備註 in JSON format
		wStatus         CHAR(1),
		wCustomerCount  INT,
		wRollTranNo     VARCHAR(14),
		wTranType       VARCHAR(10)    DEFAULT (''),
		wDateTime       DATETIME2(7),
		wActionType_TT  VARCHAR(50),
		wActionType     VARCHAR(3),
		wRemark         NVARCHAR(50)
	);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;
	

	CREATE TABLE #sRtn
	(
		RowID					BIGINT,
		wCustomer_In			INT,
		wCustomer_Out			INT,
		wCustomer_Total			INT, 
		wCompNo					INT,								-- 公司編號
		wCompCName				NVARCHAR(20),						-- 公司名稱
		wCageCodeIn				VARCHAR(14),
		wCageCName				NVARCHAR(30),
		wAgentCodeIn			VARCHAR(14),						-- AgentCodeIn
		wAgentCode				NVARCHAR(20),						-- 戶口號碼
		wAgentCName				NVARCHAR(30),						-- 戶口姓名
		wCustCName				NVARCHAR(30),						-- 客人姓名
		wDate					DATE,								-- 轉碼日期
		wCurrCode				VARCHAR(3),							-- 貨幣碼
		wCurrCName				NVARCHAR(20),						-- 貨幣名稱
		wRoll					NUMERIC(18,4) default 0,			-- 轉碼
		wWinLoss				NUMERIC(18,4) default 0,			-- 上下數
		wInDateTime				DATETIME2(7),						-- 進場時間
		wOutDateTime			DATETIME2(7),						-- 離場時間
		wIsBPlay				VARCHAR(1) default 'N',				-- Y: 是B數
		wIsTelebet				VARCHAR(1) default 'N',				-- Y: 是電投
		wIsOperate				VARCHAR(1) default 'N',				-- Y: 是營運
		--wCapitalRemark			NVARCHAR(2000),						-- 本金備註 in JSON format
		wStatus					CHAR(1),
		wCustomerCount			INT,
		wRollTranNo				varchar(14),
		wTranType				varchar(10) default(''),
		wDateTime				DATETIME2(7),
		wActionType				varchar(3),
		wRemark					nvarchar(50)		
	)

	DECLARE @sTranDate Date,
			@sCompNo INT=0, 
			@sStartDate DATE,
			@sEndDate DATE, 
			@sYearMth VARCHAR(6),
			@sDefaultMainCompNo INT,
			@sDate DATE = GETDATE()  -- 按貴賓廳排序

	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sDate = '2014-05-26';
		SET @sTranDate = @sDate
	END
	ELSE
	BEGIN
		Select Top 1 @sTranDate=wDate from eCompShift where wCompNo=10 and wComplete=0	
	END

	SELECT @sStartDate = wStartDate, @sEndDate = wEndDate, @sYearMth = wYear + wMonth from mSettlePeriod 
		Where wCompNo = (CASE WHEN @sCompNo = 0 THEN 10 ELSE @sCompNo END) And @sDate between wStartDate And wEndDate 
	
	
	----------------------------------------------
	 -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
    --SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn, 0, 'N')
	
	CREATE TABLE #subAgentCodeInRolling (
		wAgentCodeIn varchar(14)
	)

	insert into #subAgentCodeInRolling 
		Select @pAgentCodeIn

	SELECT rt.RowID, rt.wAgentCodeIn, rt.wTranNo, rt.wRolling, rt.wShowType, rt.wTelbSessionID, rt.wRefNoOperate INTO #sAllRollTran
	FROM dbo.eRollTran  rt WITH (nolock)
	INNER JOIN #subAgentCodeInRolling a WITH (nolock) ON rt.wAgentCodeIn = a.wAgentCodeIn
	Where
		 (rt.wCompNo =@sCompNo or @sCompNo =0)
	UNION ALL
	SELECT art.RowID, art.wAgentCodeIn, art.wTranNo, art.wRolling, art.wShowType, art.wTelbSessionID, art.wRefNoOperate 
	FROM arch.vwRollTran art WITH (nolock)
	INNER JOIN #subAgentCodeInRolling a WITH (nolock) ON art.wAgentCodeIn = a.wAgentCodeIn
	Where
		 (art.wCompNo =@sCompNo or @sCompNo =0)

	SELECT rd.RowID, rd.wAgentCodeIn, rd.wCurrCode, wRolling, wCompNo, wYear, wMonth INTO #sAllRollTranDtl
	FROM dbo.eRollTranDtl rd WITH (nolock)
	INNER JOIN #subAgentCodeInRolling sa
	ON rd.wAgentCodeIn = sa.wAgentCodeIn
	Where rd.wYear+rd.wMonth=@sYearMth 
				and (rd.wCompNo =@sCompNo or @sCompNo =0)
	UNION ALL
	Select ard.RowID, ard.wAgentCodeIn, ard.wCurrCode, ard.wRolling, ard.wCompNo, ard.wYear, ard.wMonth
	FROM arch.vwRollTranDtl ard WITH (nolock)
	INNER JOIN #subAgentCodeInRolling sa
	ON ard.wAgentCodeIn = sa.wAgentCodeIn
	Where ard.wYear+ard.wMonth=@sYearMth 
				and (ard.wCompNo =@sCompNo or @sCompNo =0)

	--delete from #subAgentCodeInRolling where wAgentCodeIn=@pAgentCodeIn
	
	create table #sCustWinLossTran
	(
		RowID					bigint,
		wWinLoss				numeric(18,4), 
		wRollTranNo				varchar(14), 
		wRelateCustWLTranRID	bigint, 
		wAgentCodeIn			varchar(14), 
		wRolling				numeric(18,4), 
		wShowType				varchar(3), 
		wTelbSessionID		    bigint, 
		wRefNoOperate			varchar(200)
	)
	CREATE NONCLUSTERED INDEX IDX_CustWinLossTran ON #sCustWinLossTran (RowID) 

	
	;with cteChkContinueByRollTranNo as (
		SELECT cwt.wRollTranNo
				from eCustWinLossTran cwt  with (nolock)
				inner join #sAllRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@sCompNo or @sCompNo =0)
					   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0					
	)
	insert into #sCustWinLossTran (RowID , wWinLoss, wRollTranNo, wRelateCustWLTranRID, wAgentCodeIn, wRolling, wShowType, rt.wTelbSessionID, wRefNoOperate)
		SELECT cwt.RowID AS RowID , cwt.wWinLoss, wRollTranNo, wRelateCustWLTranRID, wAgentCodeIn, wRolling, wShowType, rt.wTelbSessionID, wRefNoOperate 
					from 
						dbo.eCustWinLossTran cwt  with (index(PI_eCustWinLossTran03) nolock)
					inner join 
						#sAllRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
					WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
						  and (cwt.wDate = @sTranDate 
								or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate)
								or cwt.wRollTranNo in (Select wRollTranNo from cteChkContinueByRollTranNo ) 
						  )
						  and (cwt.wCompNo =@sCompNo or @sCompNo =0)	


	;With cteChkContinue as (
		Select  
			cast(cwt.wRelateCustWLTranRID as bigint ) as RowID
		from 
			#sCustWinLossTran  cwt
		where 
			isnull(cwt.wRelateCustWLTranRID ,'0')<>0
		group by
			cast(cwt.wRelateCustWLTranRID as bigint )				
		/*
		SELECT cast(cwt.wRelateCustWLTranRID as bigint ) as RowID
				from eCustWinLossTran cwt with (nolock)
				inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@sCompNo or @sCompNo =0)
					   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0		
		*/
			
	),
	cteWinLossDtlWithContinue AS 
	(
		Select  
			cwt.RowID AS RowID , cwt.wWinLoss, wRollTranNo
		from 
			#sCustWinLossTran  cwt
		where 
			cwt.RowID not in (Select RowID from cteChkContinue )

		/*SELECT cwt.RowID AS RowID , cwt.wWinLoss, wRollTranNo
				from eCustWinLossTran cwt  with (nolock)
				inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  --and (cwt.wDate = @sTranDate or  @sTranDate is null)
					  --and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@sCompNo or @sCompNo =0)

					  --and isnull(cwt.wBatchNo ,'')=''
					  and cwt.RowID not in (Select RowID from cteChkContinue )
		*/
		union all
		Select 
			cwt.RowID AS RowID, cwt.wWinLoss, wRollTranNo
		from  
			dbo.eCustWinLossTran cwt  with (index(PK_eCustWinLossTran) nolock) 
			--#sCustWinLossTran cwt  with (nolock) 
		inner join 
			cteChkContinue c on c.RowID=cwt.RowID
		/*
		SELECT MAX(cwt.RowID) AS RowID
				--MAX(cwt.RowID) AS RowID
				from eCustWinLossTran cwt  with (nolock)
				inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  --and (cwt.wDate = @sTranDate or  @sTranDate is null)
					  --and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wDate = @sTranDate or (@sTranDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@sCompNo or @sCompNo =0)
					  and isnull(cwt.wBatchNo ,'')<>''
					 -- and (m.wYear + m.wMonth =@sYearMth)
				GROUP BY wBatchNo, wRollTranNo
				*/
	
	), 
	cteWinLossDtl as (
		Select 
			wRollTranNo, max(RowID) as RowID, sum(wWinLoss) as wWinLoss
		from 
			cteWinLossDtlWithContinue 
		group by 
			wRollTranNo
	),
	cteRollingCount AS 
	(
		SELECT  cwld.wRollTranNo as wTranNo, COUNT(*) AS wCustomerCount
				from eCustWinLossTran cwt  with (nolock)
				INNER JOIN cteWinLossDtl cwld ON cwt.RowID = cwld.RowID and cwt.wRollTranNo=cwld.wRollTranNo
				--inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
		GROUP BY cwld.wRollTranNo
	
	),
	
	cteWinLoss AS (
		SELECT cwt.RowID, cwt.wDate, cwt.wCompNo, cwt.wCageCodeIn, cwt.wCurrCode ,  c.wAgentCodeIn,  c.wCustCName AS wCustName, 
			 cwt.wRealStartTime as wInDateTime , cwt.wEndTime as wOutDateTime,
			 --cwt.wWinLoss as wCustWinLoss, 
			 cwld.wWinLoss as wCustWinLoss, 
			--(isnull(cwt.wCapitalAmt,0) +isnull(cwt.wRollingAmt,0)) as wRolling,
			rt.wRolling as wRolling,
			cwt.wStatus,
			rc.wCustomerCount,
			(CASE WHEN (rt.wAgentCodeIn!= @pAgentCodeIn and rt.wShowType ='BX') THEN 
					'Y'
				ELSE (
						CASE WHEN ISNULL(rt.wShowType, '') NOT IN ('B','BG', 'BE') THEN 
								'N' 
							ELSE 
								'Y' 
						END) 
					END) AS wIsBPlay,
			(CASE WHEN ISNULL(rt.wTelbSessionID, '') = '' THEN 'N' ELSE 'Y' END) AS wIsTelebet,
			(CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN 'N' ELSE 'Y' END) AS wIsOperate,
			cwt.wRollTranNo
			from eCustWinLossTran cwt  with (nolock)
			INNER JOIN cteWinLossDtl cwld ON cwt.RowID = cwld.RowID
			inner join mCustomer c  with (nolock) on c.RowID =cwt.wCustomerRid 
			inner join #sAllRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
			INNER JOIN cteRollingCount rc ON rc.wTranNo = cwt.wRollTranNo
			
			
				 -- and (m.wYear + m.wMonth =@sYearMth)

		--SELECT wRollTranNo, MAX(c.wCustCName) AS wCustName,
		--max(wCapitalRemark) as wCapitalRemark
		--from eCustWinLossTran cwt
		--INNER JOIN eRollTran rt ON rt.wTranNo = cwt.wRollTranNo
		--LEFT JOIN mCustomer c on c.RowID =cwt.wCustomerRid 
		--WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
		--GROUP BY wRollTranNo
	)
	/*,	
	cteRoll AS (
		Select rd.wTranNo , 
			rd.wCurrCode,
			SUM(rd.wRolling) AS wRolling
    	From mSettlePeriod s WITH (NOLOCK) 
			inner Join eRollTranDtl rd WITH (NOLOCK) on rd.wPeriodCodeIn=s.wPeriodCodeIn
			inner Join eRollTran t WITH (NOLOCK) on t.wTranNo=rd.wTranNo
			inner join mCompany mc on mc.wCompNo = rd.wCompNo				
		Where t.wAgentCodeIn = @pAgentCodeIn  
				And s.wYear+s.wMonth=@sYearMth 
				AND ISNULL(t.wShowType,'') in ('','BX')
				AND (rd.wCompNo = @sCompNo OR @sCompNo = 0)
				--AND (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			Group by rd.wTranNo, rd.wCurrCode
	)*/
	INSERT INTO #sRtn (RowID, wCustomer_In,	wCustomer_Out,	wCustomer_Total, 
						wCompNo,wCompCName, wCageCodeIn, wCageCName,
						wAgentCodeIn, wAgentCode, wAgentCName, wCustCName,	
						wDate, wCurrCode, wCurrCName, wRoll, wWinLoss,
						wInDateTime, wOutDateTime, wIsBPlay, wIsTelebet, wIsOperate,	
						wStatus,wCustomerCount, wRollTranNo)
	SELECT TOP (@pLastCheckinTran)
		cwt.RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		cwt.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		mc.wCageCodeIn AS wCageCodeIn,
		mc.wCName AS wCageCName,
		cwt.wAgentCodeIn AS wAgentCodeIn,
		m.wAgentCode AS wAgentCode,
		m.wCName AS wAgentCName,
		cwt.wCustName AS wCustCName,
		cwt.wDate,
		cwt.wCurrCode AS wCurrCode,
		curr.wCName AS wCurrCName,
		cwt.wRolling AS wRoll,
		cwt.wCustWinLoss AS wWinLoss,
		cwt.wInDateTime AS wInDateTime,
		cwt.wOutDateTime AS wOutDateTime,
		cwt.wIsBPlay, 
		cwt.wIsTelebet,
		cwt.wIsOperate,
		--'' AS wCapitalRemark,
		cwt.wStatus,
		cwt.wCustomerCount,
		cwt.wRollTranNo 
	FROM cteWinLoss cwt
		INNER JOIN mCompany c with (nolock) ON cwt.wCompNo = c.wCompNo
		INNER JOIN mAgent m with (nolock) ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN mCurrency curr with (nolock) ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = cwt.wCageCodeIn
	ORDER BY
		cwt.wInDateTime DESC
				
	/*
	WHERE
		(@pAgentCodeIn = '' OR @pAgentCodeIn = rt.wAgentCodeIn)
	AND
		(@sCompNo = 0 OR @sCompNo = rt.wCompNo)
	AND
		(
			(@sTranDate is null)-- AND rt.wDate BETWEEN @sStartDate AND @sEndDate) 
			OR 
			@sTranDate = rt.wDate
		)
	AND
		c.wStatus='A' 
	AND 
		c.wNotForRolling = 0
	*/

	
		

	declare @sCustomer_In int
	declare @sCustomer_Out int
	Select  @sCustomer_In=sum((case when wStatus='O' then 1 else 0 end)),
			@sCustomer_Out=sum((case when wStatus='C' then 1 else 0 end))
		from #sRtn 
	update e set e.wCustomer_In =@sCustomer_In,
				 e.wCustomer_Out =@sCustomer_Out,
				 e.wCustomer_Total =@sCustomer_In +@sCustomer_Out 
	from #sRtn e 


	INSERT INTO #sRtn (RowID, wCustomer_In,	wCustomer_Out,	wCustomer_Total, 
						wCompNo,wCompCName, wCageCodeIn, wCageCName,
						wAgentCodeIn, wAgentCode, wAgentCName, wCustCName,	
						wDate, wCurrCode, wCurrCName, wRoll, wWinLoss,
						wInDateTime, wOutDateTime, wIsBPlay, wIsTelebet, wIsOperate,	
						wStatus,wCustomerCount)
			
	Select 0 as RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		0 AS wCompNo,
		'RollingCageTTL' AS wCompCName,
		'' AS wCageCodeIn,
		'RollingCageTTL' AS wCageCName,
		''  AS wAgentCodeIn,
		''  AS wAgentCode,
		'' AS wAgentCName,
		'' AS wCustCName,
		null as wDate,
		rd.wCurrCode AS wCurrCode,
		'' AS wCurrCName,
		sum(isnull(rd.wRolling,0))  AS wRoll,
		0  AS wWinLoss,
		null AS wInDateTime,
		null AS wOutDateTime,
		'N' as wIsBPlay, 
		'N' as wIsTelebet,
		'N' as wIsOperate,
		'' as wStatus,
		0 as wCustomerCount		
	from
		#sAllRollTranDtl rd WITH (NOLOCK) 				
	Where rd.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeInRolling)
				And rd.wYear+rd.wMonth=@sYearMth 
				and (rd.wCompNo =@sCompNo or @sCompNo =0)				
	Group by rd.wCurrCode 


	declare @sLastDate datetime
	Select @sLastDate=max(wDate) from #sRtn where wCompNo>0

	;with cteTranNoLst as (
		select 
			e.wRollTranNo	 
		from 
			eCustWinLossTran e with (index(PI_eCustWinLossTran03) nolock) 
		inner join 
			#sRtn s on s.RowID=e.RowID
		where 
			s.RowID>0
		group by 
			e.wRollTranNo 
	 ), 
	 cteWinLoss as (
		Select 
			RowID,
			wRollTranNo
		from eCustWinLossTran with (nolock)
		where wRollTranNo  in (Select wRollTranNo from cteTranNoLst)
			and wDate <=@sLastDate
	 ), 
	cteRemarkHist as (
		select			 
			 e.wUpdDt, 
			 e.wAmtType,
			 e.wAmt, e.wAction,
			 e.wRemarkType,
			 wl.wRollTranNo
		from 
			dbo.eCustWinLossRemark e with (nolock)
		inner join 
			cteWinLoss wl on wl.RowID =e.wCustWinLossTranRID
		where 
			--wCustWinLossTranRID in (select RowID from cteWinLoss)
			 e.wDate is null
			AND e.wInputType = ''
	),cteTran as
		(select 			
			 e.wUpdDt as wDateTime, 
			 e.wAmtType,
			 e.wAmt ,
			 cap.wTitle  as wAmtDesc,
			 e.wRollTranNo
		from cteRemarkHist e
		left join mLookup cap with (nolock) on cap.wCode=e.wAmtType and cap.wType='STAGE_CAP_TYPE'
		where e.wRemarkType='CAPITAL' -- and e.wCustWinLossTranRID =@pRowID 
	)
	, cteTranLeave as
		(select 			
			 e.wUpdDt as wDateTime, 
			 e.wAmtType,
			 e.wAmt ,
			 cap.wTitle  as wAmtDesc,
			 e.wAction,
			 e.wRollTranNo		
		from cteRemarkHist e
		left join mLookup cap with (nolock) on cap.wCode=e.wAction and cap.wType='STAGE_ACT_TYPE'
		where e.wRemarkType='LEAVE'  -- and e.wCustWinLossTranRID =@pRowID 
	),
	cteActionType as
	 (Select 'SM' as wAmtType, cast('OUT' as varchar(5)) as wActionType		
	),
	cteActionLeave as
	 (Select 'R' as wAction, cast('IN' as varchar(5)) as wActionType		
	)
	insert into #sRtn (wTranType, wDateTime, wActionType , wRemark, wRollTranNo)
	select 
		'D', wDateTime, isnull(a.wActionType,'OUT') , FORMAT(wAmt,'###,###.####')+isnull(wAmtDesc,'') as wRemark,
		wRollTranNo 
	from 
		cteTran e
	left join 
		cteActionType a on a.wAmtType =e.wAmtType 
	union all	
	select 
		'D', wDateTime, isnull(a.wActionType,'IN') , isnull(wAmtDesc,'')+FORMAT(wAmt,'###,###.####') as wRemark,
		wRollTranNo
	from 
		cteTranLeave e
	left join 
		cteActionLeave  a on a.wAction =e.wAction  
	
	IF(@sTranDate is not null)
	BEGIN
	SELECT 
		'TT_COMPANY' AS wCompNo_TT,
		'TT_CAGE' AS wCageCodeIn_TT,
		'TT_CURRENCY' AS wCurrCode_TT,
		'TT_REMARK_TYPE' AS wActionType_TT, 
		* FROM #sRtn ORDER BY wTranType, wDate, wRollTranNo, wDateTime desc
	END
	ELSE
	BEGIN
	SELECT 
		'TT_COMPANY' AS wCompNo_TT,
		'TT_CAGE' AS wCageCodeIn_TT,
		'TT_CURRENCY' AS wCurrCode_TT,
		'TT_REMARK_TYPE' AS wActionType_TT,  
		* FROM #sRtn ORDER BY wTranType, wCompNo, wDate DESC, wRollTranNo, wDateTime desc
	END
		
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#sCustWinLossTran') IS NOT NULL
		DROP TABLE #sCustWinLossTran
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END

GO
