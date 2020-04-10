SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentInHouseSummary]
(	
	/*
	SUN Apps 2016, 
	3.1   Get Agent In House Summary 
	戶口動態 (一日場面狀況）
	*/

	-- exec [apiGet].[SUN_GetAgentInHouseSummary] '4000031468','2016-02-29', 40 -- 依日期
	-- exec [apiGet].[SUN_GetAgentInHouseSummary] '1000010180','2014-07-30', 10,'',	@pType='A'	
	-- exec [apiGet].[SUN_GetAgentInHouseSummary] '1000010180', null, 0			-- 依貴賓廳 (ALL)
	
	@pAgentCodeIn	VARCHAR(14),		
	@pDate			DATE,
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pPageNo		INT = 0,
	@pPageSize		INT = 100,
	@pType          VARCHAR(3)='' 
)
AS
BEGIN
	SET NOCOUNT ON;

	--FOR DBML
	
	--DECLARE @sRtnLst AS TABLE (
	--	RowID           BIGINT,
	--	wCustomer_In    INT,
	--	wCustomer_Out   INT,
	--	wCustomer_Total INT,
	--	wCompNo_TT      VARCHAR(50),                -- wCompNo Translate type
	--	wCompNo         INT,                        -- 公司編號
	--	wCompCName      NVARCHAR(20),               -- 公司名稱
	--	wCageCodeIn_TT  VARCHAR(50),                -- wCageCodeIn translate type
	--	wCageCodeIn     VARCHAR(14),                -- CageCodeIn
	--	wCageCName      NVARCHAR(30),               -- Cage
	--	wAgentCodeIn    VARCHAR(14),                -- AgentCodeIn
	--	wAgentCode      NVARCHAR(20),               -- 戶口號碼
	--	wAgentCName     NVARCHAR(50),               -- 戶口姓名
	--	wCustCName      NVARCHAR(30),               -- 客人姓名
	--	wDate           DATE,                       -- 轉碼日期
	--	wCurrCode_TT    VARCHAR(50),                -- wCurrCode Translate Type
	--	wCurrCode       VARCHAR(3),                 -- 貨幣碼
	--	wCurrCName      NVARCHAR(20),               -- 貨幣名稱
	--	wRoll           NUMERIC(18, 4) DEFAULT 0,   -- 轉碼
	--	wWinLoss        NUMERIC(18, 4) DEFAULT 0,   -- 上下數
	--	wInDateTime     DATETIME2(7),               -- 進場時間
	--	wOutDateTime    DATETIME2(7),               -- 離場時間
	--	wIsBPlay        VARCHAR(1)     DEFAULT 'N', -- Y: 是B數
	--	wIsTelebet      VARCHAR(1)     DEFAULT 'N', -- Y: 是電投
	--	wIsOperate      VARCHAR(1)     DEFAULT 'N', -- Y: 是營運
	--	wCapitalRemark  NVARCHAR(2000),             -- 本金備註 in JSON format
	--	wStatus         CHAR(1),
	--	wCustomerCount  INT,
	--	wRollTranNo     VARCHAR(14),
	--	wTranType       VARCHAR(10)    DEFAULT (''),
	--	wDateTime       DATETIME2(7),
	--	wActionType_TT  VARCHAR(50),
	--	wActionType     VARCHAR(3),
	--	wRemark         NVARCHAR(50),
	--	wType           VARCHAR(3)
	--);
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
		wCageCodeIn				VARCHAR(14),						-- CageCodeIn
		wCageCName				NVARCHAR(30),						-- Cage
		wAgentCodeIn			VARCHAR(14),						-- AgentCodeIn
		wAgentCode				NVARCHAR(20),						-- 戶口號碼
		wAgentCName				NVARCHAR(50),						-- 戶口姓名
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
		wRemark					nvarchar(50),
		wType                   VARCHAR(3)		
	)

	DECLARE @sStartDate DATE,
			@sEndDate DATE, 
			@sYearMth VARCHAR(6),
			@sDefaultMainCompNo INT,
			@sDate DATE = GETDATE()  -- 按貴賓廳排序

	--######Testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sDate = '2014-05-28';
	END

	SELECT
		@sStartDate = wStartDate,
		@sEndDate = wEndDate,
		@sYearMth = wYear + wMonth
	FROM
		mSettlePeriod
	WHERE
		wCompNo = ( CASE WHEN @pCompNo = 0 THEN 10
						 ELSE @pCompNo
					END )
		AND (@pCageCodeIn = '' OR wCageCodeIn = (CASE WHEN @pCompNo = 0 THEN '1000000001' ELSE @pCageCodeIn END))
		AND @sDate BETWEEN wStartDate AND wEndDate; 
	----------------------------------------------
	 -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
    --SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn, 0, 'N')
	SELECT * INTO #subAgentCodeInRolling
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @pAgentCodeIn
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')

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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sStartDate)

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchTeamMembers VARCHAR(1),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sStartDate;
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wShowType, wTelbSessionID, wRefNoOperate from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wShowType, wTelbSessionID, wRefNoOperate from dbo.eRollTran WITH (nolock)
	),
	cteChkContinueByRollTranNo as (
		SELECT cwt.wRollTranNo
				from eCustWinLossTran cwt  with (nolock)
				inner join cteAllRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
                INNER JOIN #subAgentCodeInRolling sub ON rt.wAgentCodeIn = sub.wAgentCodeIn
				WHERE (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@pCompNo or @pCompNo =0)
					  AND (cwt.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
					   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0
    	GROUP BY cwt.wRollTranNo
	)
	insert into #sCustWinLossTran (RowID , wWinLoss, wRollTranNo, wRelateCustWLTranRID, wAgentCodeIn, wRolling, wShowType, rt.wTelbSessionID, wRefNoOperate)
		SELECT cwt.RowID AS RowID , cwt.wWinLoss, cwt.wRollTranNo, wRelateCustWLTranRID, rt.wAgentCodeIn, wRolling, wShowType, rt.wTelbSessionID, wRefNoOperate 
					from 
						dbo.eCustWinLossTran cwt  with (index(PI_eCustWinLossTran03) nolock)
					inner join 
						cteAllRollTran rt with (index(PI_eRollTran01) nolock) on rt.wTranNo=cwt.wRollTranNo 
					INNER JOIN 
                    	#subAgentCodeInRolling sub ON rt.wAgentCodeIn = sub.wAgentCodeIn
					LEFT JOIN
						cteChkContinueByRollTranNo cte ON cwt.wRollTranNo = cte.wRollTranNo
					WHERE (cwt.wDate = @pDate 
								or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate)
								or cte.wRollTranNo IS NOT NULL
						  )
						  and (cwt.wCompNo =@pCompNo or @pCompNo =0)
						  AND (cwt.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')	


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
					  and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@pCompNo or @pCompNo =0)
					   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0		
		*/
			
	),
	cteWinLossDtlWithContinue AS 
	(
		Select  
			cwt.RowID AS RowID , cwt.wWinLoss, wRollTranNo
		from 
			#sCustWinLossTran  cwt
        LEFT JOIN
        	cteChkContinue cc ON cwt.RowID = cc.RowID
		where 
			cc.RowID IS NULL

		/*SELECT cwt.RowID AS RowID , cwt.wWinLoss, wRollTranNo
				from eCustWinLossTran cwt  with (nolock)
				inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  --and (cwt.wDate = @pDate or  @pDate is null)
					  --and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@pCompNo or @pCompNo =0)

					  --and isnull(cwt.wBatchNo ,'')=''
					  and cwt.RowID not in (Select RowID from cteChkContinue )
		*/
		union all
		Select 
			cwt.RowID AS RowID, cwt.wWinLoss, wRollTranNo
		from  
			dbo.eCustWinLossTran cwt  with (index(PK_eCustWinLossTran) nolock) 
		inner join 
			cteChkContinue c on c.RowID=cwt.RowID
		/*
		SELECT MAX(cwt.RowID) AS RowID
				--MAX(cwt.RowID) AS RowID
				from eCustWinLossTran cwt  with (nolock)
				inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  --and (cwt.wDate = @pDate or  @pDate is null)
					  --and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@pCompNo or @pCompNo =0)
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
	cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wShowType, wTelbSessionID, wRefNoOperate from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wShowType, wTelbSessionID, wRefNoOperate from dbo.eRollTran WITH (nolock)
	),
	cteWinLoss AS (
		SELECT cwt.RowID, cwt.wDate, cwt.wCompNo, cwt.wCageCodeIn, cwt.wCurrCode ,  c.wAgentCodeIn,  c.wCustCName AS wCustName, 
			 cwt.wRealStartTime as wInDateTime , cwt.wEndTime as wOutDateTime,
			 --cwt.wWinLoss as wCustWinLoss, 
			 cwld.wWinLoss as wCustWinLoss, 
			--(isnull(cwt.wCapitalAmt,0) +isnull(cwt.wRollingAmt,0)) as wRolling,
			rt.wRolling as wRolling,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN ISNULL(cwld.wWinLoss, 0) ELSE 0 END AS wCustWinLossA,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN ISNULL(cwld.wWinLoss, 0) ELSE 0 END AS wCustWinLossB,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN ISNULL(rt.wRolling, 0) ELSE 0 END AS wRollingA,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN ISNULL(rt.wRolling, 0) ELSE 0 END AS wRollingB,
			cwt.wStatus,
			rc.wCustomerCount,
			(CASE WHEN (rt.wAgentCodeIn!= @pAgentCodeIn and rt.wShowType ='BX') THEN 
					'Y'
				ELSE (
						CASE WHEN ISNULL(rt.wShowType, '') NOT IN ('B','BG','BE') THEN 
								'N' 
							ELSE 
								'Y' 
						END) 
					END) AS wIsBPlay,
			(CASE WHEN ISNULL(rt.wTelbSessionID, '') = '' THEN 'N' ELSE 'Y' END) AS wIsTelebet,
			(CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN 'N' ELSE 'Y' END) AS wIsOperate,
			cwt.wRollTranNo,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' 
			     WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' ELSE '' END AS wType
			from eCustWinLossTran cwt  with (nolock)
			INNER JOIN cteWinLossDtl cwld ON cwt.RowID = cwld.RowID
			inner join mCustomer c  with (nolock) on c.RowID =cwt.wCustomerRid 
			inner join cteAllRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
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
				AND (rd.wCompNo = @pCompNo OR @pCompNo = 0)
				--AND (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			Group by rd.wTranNo, rd.wCurrCode
	)*/
	INSERT INTO #sRtn (RowID, wCustomer_In,	wCustomer_Out,	wCustomer_Total, 
						wCompNo,wCompCName, wCageCodeIn, wCageCName,
						wAgentCodeIn, wAgentCode, wAgentCName, wCustCName,	
						wDate, wCurrCode, wCurrCName, wRoll, wWinLoss,
						wInDateTime, wOutDateTime, wIsBPlay, wIsTelebet, wIsOperate,	
						wStatus,wCustomerCount, wRollTranNo,wType)
	SELECT 
		cwt.RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		cwt.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		cwt.wCageCodeIn AS wCageCodeIn,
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
		cwt.wRollTranNo,
		'All' as wType 
	FROM cteWinLoss cwt
		INNER JOIN mCompany c with (nolock) ON cwt.wCompNo = c.wCompNo
		INNER JOIN mAgent m with (nolock) ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN mCurrency curr with (nolock) ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = cwt.wCageCodeIn
	WHERE (ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = '')
  UNION ALL 
    SELECT 
		cwt.RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		cwt.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		cwt.wCageCodeIn AS wCageCodeIn,
		mc.wCName AS wCageCName,
		cwt.wAgentCodeIn AS wAgentCodeIn,
		m.wAgentCode AS wAgentCode,
		m.wCName AS wAgentCName,
		cwt.wCustName AS wCustCName,
		cwt.wDate,
		cwt.wCurrCode AS wCurrCode,
		curr.wCName AS wCurrCName,
		cwt.wRollingA AS wRoll,
		cwt.wCustWinLossA AS wWinLoss,
		cwt.wInDateTime AS wInDateTime,
		cwt.wOutDateTime AS wOutDateTime,
		cwt.wIsBPlay, 
		cwt.wIsTelebet,
		cwt.wIsOperate,
		--'' AS wCapitalRemark,
		cwt.wStatus,
		cwt.wCustomerCount,
		cwt.wRollTranNo,
		'A' as wType 
	FROM cteWinLoss cwt
		INNER JOIN mCompany c with (nolock) ON cwt.wCompNo = c.wCompNo
		INNER JOIN mAgent m with (nolock) ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN mCurrency curr with (nolock) ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = cwt.wCageCodeIn
	WHERE (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND cwt.wType = 'A'
UNION ALL
    SELECT 
		cwt.RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		cwt.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		cwt.wCageCodeIn AS wCageCodeIn,
		mc.wCName AS wCageCName,
		cwt.wAgentCodeIn AS wAgentCodeIn,
		m.wAgentCode AS wAgentCode,
		m.wCName AS wAgentCName,
		cwt.wCustName AS wCustCName,
		cwt.wDate,
		cwt.wCurrCode AS wCurrCode,
		curr.wCName AS wCurrCName,
		cwt.wRollingB AS wRoll,
		cwt.wCustWinLossB AS wWinLoss,
		cwt.wInDateTime AS wInDateTime,
		cwt.wOutDateTime AS wOutDateTime,
		cwt.wIsBPlay, 
		cwt.wIsTelebet,
		cwt.wIsOperate,
		--'' AS wCapitalRemark,
		cwt.wStatus,
		cwt.wCustomerCount,
		cwt.wRollTranNo,
		'B' as wType 
	FROM cteWinLoss cwt
		INNER JOIN mCompany c with (nolock) ON cwt.wCompNo = c.wCompNo
		INNER JOIN mAgent m with (nolock) ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN mCurrency curr with (nolock) ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = cwt.wCageCodeIn
	WHERE (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) AND cwt.wType = 'B'
	/*
	WHERE
		(@pAgentCodeIn = '' OR @pAgentCodeIn = rt.wAgentCodeIn)
	AND
		(@pCompNo = 0 OR @pCompNo = rt.wCompNo)
	AND
		(
			(@pDate is null)-- AND rt.wDate BETWEEN @sStartDate AND @sEndDate) 
			OR 
			@pDate = rt.wDate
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

	--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')
	   --2018-07-31 Total &  Dtl數據不一致, 所以更改, 另外不應該取整月 rd.wYear+rd.wMonth=@sYearMth
	   /*
	;With cteAllRollTranDtl AS
	(
		Select rd.RowID, rd.wCurrCode,rd.wRolling, rd.wAgentCodeIn,rd.wYear, rd.wMonth, rd.wCompNo, rd.wCageCodeIn, rt.wShowType,rd.wTranNo 
		from arch.vwRollTranDtl rd WITH (nolock)
		LEFT JOIN arch.vwRollTran rt on rd.wTranNo = rt.wTranNo
		WHERE @sUseArch = 'Y'
		UNION ALL
		Select rd.RowID, rd.wCurrCode,rd.wRolling, rd.wAgentCodeIn, rd.wYear, rd.wMonth, rd.wCompNo, rd.wCageCodeIn, rt.wShowType ,rd.wTranNo
		from dbo.eRollTranDtl rd WITH (nolock)
		LEFT JOIN dbo.eRollTran rt on rd.wTranNo = rt.wTranNo
	),cteAllRollTranDtlRoll AS 
	(
	   SELECT rd.*,
	   CASE WHEN ISNULL(rd.wShowType,'') IN ('','BX','E') THEN ISNULL(rd.wRolling, 0) ELSE 0 END AS wRollingA,
	   CASE WHEN ISNULL(rd.wShowType,'') IN ('B','BG','BE') THEN ISNULL(rd.wRolling, 0) ELSE 0 END AS wRollingB,
	   CASE WHEN ISNULL(rd.wShowType,'') IN ('','BX','E') THEN 'A' 
			     WHEN ISNULL(rd.wShowType,'') IN ('B','BG','BE') THEN 'B' ELSE '' END AS wType
	   FROM cteAllRollTranDtl rd INNER JOIN
	        #sRtn r ON rd.wTranNo = r.wRollTranNo 
	
	   Where rd.wYear+rd.wMonth=@sYearMth 
				AND (rd.wCompNo =@pCompNo OR @pCompNo =0)
				AND (rd.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
			
	)	*/
	INSERT INTO #sRtn (RowID, wCustomer_In,	wCustomer_Out,	wCustomer_Total, 
						wCompNo,wCompCName, wCageCodeIn, wCageCName,
						wAgentCodeIn, wAgentCode, wAgentCName, wCustCName,	
						wDate, wCurrCode, wCurrCName, wRoll, wWinLoss,
						wInDateTime, wOutDateTime, wIsBPlay, wIsTelebet, wIsOperate,	
						wStatus,wCustomerCount,wType)
			
	Select 0 as RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		0 AS wCompNo,
		'RollingCageTTL' AS wCompCName,
		0 AS wCageCodeIn,
		'RollingCageTTL' AS wCageCName,
		''  AS wAgentCodeIn,
		''  AS wAgentCode,
		'' AS wAgentCName,
		'' AS wCustCName,
		null as wDate,
		rd.wCurrCode AS wCurrCode,
		'' AS wCurrCName,
		sum(isnull(rd.wRoll,0))  AS wRoll,
		0  AS wWinLoss,
		null AS wInDateTime,
		null AS wOutDateTime,
		'N' AS wIsBPlay, 
		'N' AS wIsTelebet,
		'N' AS wIsOperate,
		'' AS wStatus,
		0 AS wCustomerCount,	
		'All' AS wType	
	FROM #sRtn rd
	/*
		cteAllRollTranDtlRoll rd WITH (NOLOCK)
    INNER JOIN
    	#subAgentCodeInRolling sub ON rd.wAgentCodeIn = sub.wAgentCodeIn
		*/
	WHERE rd.wType = 'All' 		
	GROUP BY rd.wCurrCode 
UNION ALL
   Select 0 as RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		0 AS wCompNo,
		'RollingCageTTL' AS wCompCName,
		0 AS wCageCodeIn,
		'RollingCageTTL' AS wCageCName,
		''  AS wAgentCodeIn,
		''  AS wAgentCode,
		'' AS wAgentCName,
		'' AS wCustCName,
		null as wDate,
		rd.wCurrCode AS wCurrCode,
		'' AS wCurrCName,
		sum(isnull(rd.wRoll,0))  AS wRoll,
		0  AS wWinLoss,
		null AS wInDateTime,
		null AS wOutDateTime,
		'N' AS wIsBPlay, 
		'N' AS wIsTelebet,
		'N' AS wIsOperate,
		'' AS wStatus,
		0 AS wCustomerCount,	
		'A' AS wType	
	FROM #sRtn rd
		/*
		cteAllRollTranDtlRoll rd WITH (NOLOCK)
    INNER JOIN
    	#subAgentCodeInRolling sub ON rd.wAgentCodeIn = sub.wAgentCodeIn*/
	WHERE rd.wType = 'A' 	-- (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND rd.wType='A'			
	GROUP BY rd.wCurrCode 
UNION ALL 
    Select 0 as RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		0 AS wCompNo,
		'RollingCageTTL' AS wCompCName,
		0 AS wCageCodeIn,
		'RollingCageTTL' AS wCageCName,
		''  AS wAgentCodeIn,
		''  AS wAgentCode,
		'' AS wAgentCName,
		'' AS wCustCName,
		null as wDate,
		rd.wCurrCode AS wCurrCode,
		'' AS wCurrCName,
		sum(isnull(rd.wRoll,0))  AS wRoll,
		0  AS wWinLoss,
		null AS wInDateTime,
		null AS wOutDateTime,
		'N' AS wIsBPlay, 
		'N' AS wIsTelebet,
		'N' AS wIsOperate,
		'' AS wStatus,
		0 AS wCustomerCount,	
		'B' AS wType	
	FROM #sRtn rd
	/*	cteAllRollTranDtlRoll rd WITH (NOLOCK)
    INNER JOIN
    	#subAgentCodeInRolling sub ON rd.wAgentCodeIn = sub.wAgentCodeIn */
	WHERE  rd.wType = 'B' --(ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) AND rd.wType='B'			
	GROUP BY rd.wCurrCode 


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
			cwt.RowID,
			cwt.wRollTranNo
		from eCustWinLossTran cwt (nolock) 
        INNER JOIN cteTranNoLst tmp ON cwt.wRollTranNo = tmp.wRollTranNo
		where wDate <=@sLastDate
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
			 e.wDate is null
	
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
	
	IF(@pDate is not null)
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
END
GO
