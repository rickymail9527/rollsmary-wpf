SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetAgentInHouseSummary]
(	
	/*
	Uo Apps 2015, 
	3.1   Get Agent In House Summary 
	戶口動態 (一日場面狀況）
	*/

	-- exec [apiGet].[UO_GetAgentInHouseSummary] '4000031468', '2016-02-29', 40 -- 依日期
	-- exec [apiGet].[UO_GetAgentInHouseSummary] '1000010180', null, 10			-- 依貴賓廳 
	-- exec [apiGet].[UO_GetAgentInHouseSummary] '1000010180', null, 0			-- 依貴賓廳 (ALL)
	
	@pAgentCodeIn	VARCHAR(14),		
	@pDate			DATE,
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pPageNo		INT = 0,
	@pPageSize		INT = 100

)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	--DECLARE @sRtnLst AS TABLE (
	--	RowID           BIGINT,
	--	wCustomer_In    INT,
	--	wCustomer_Out   INT,
	--	wCustomer_Total INT,
	--	wCompNo_TT      VARCHAR(50),                -- wCompNo Translate type
	--	wCompNo         INT,                        -- 公司編號
	--	wCompCName      NVARCHAR(20),               -- 公司名稱
	--	wCageCodeIn_TT  VARCHAR(50),                -- wCageCodeIn Translate type
	--	wCageCodeIn     VARCHAR(14),                -- CageCodeIn
	--	wCageCName      NVARCHAR(30),               -- Cage
	--	wAgentCodeIn    VARCHAR(14),                -- AgentCodeIn
	--	wAgentCode      NVARCHAR(20),               -- 戶口號碼
	--	wAgentCName     NVARCHAR(30),               -- 戶口姓名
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
	--												--	wCapitalRemark			NVARCHAR(2000),						-- 本金備註 in JSON format
	--	wStatus         CHAR(1),
	--	wCustomerCount  INT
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
		wCustomerCount			INT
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

	SELECT @sStartDate = wStartDate, @sEndDate = wEndDate, @sYearMth = wYear + wMonth from mSettlePeriod 
		Where wCompNo = (CASE WHEN @pCompNo = 0 THEN 10 ELSE @pCompNo END) 
		AND (@pCageCodeIn = '' OR wCageCodeIn = (CASE WHEN @pCompNo = 0 THEN '1000000001' ELSE @pCageCodeIn END))
		AND @sDate between wStartDate And wEndDate 
	----------------------------------------------
	 -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
    SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn, 0, 'N')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	--delete from #subAgentCodeInRolling where wAgentCodeIn=@pAgentCodeIn
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wTelbSessionID, wShowType, wRefNoOperate from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wTelbSessionID, wShowType, wRefNoOperate from dbo.eRollTran WITH (nolock)
	), 
	 cteChkContinue as (
		SELECT cast(cwt.wRelateCustWLTranRID as bigint ) as RowID
				from eCustWinLossTran cwt  with (nolock)
				inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@pCompNo or @pCompNo =0)
					  AND (cwt.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
					   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0		
					  --and isnull(cwt.wBatchNo ,'')<>''				
				--GROUP BY wBatchNo
	),
	 cteChkContinueByRollTranNo as (
		SELECT cwt.wRollTranNo
				from eCustWinLossTran cwt  with (nolock)
				inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wCompNo =@pCompNo or @pCompNo =0)
					  AND (cwt.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
					   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0					
	)
	,
	cteWinLossDtlWithContinue AS 
	(
		SELECT cwt.RowID AS RowID , cwt.wWinLoss, wRollTranNo
				from eCustWinLossTran cwt  with (nolock)
				inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=cwt.wRollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  --and (cwt.wDate = @pDate or  @pDate is null)
					  --and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (cwt.wDate = @pDate 
							or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate)
							or cwt.wRollTranNo in (Select wRollTranNo from cteChkContinueByRollTranNo ) 
						  )
					  and (cwt.wCompNo =@pCompNo or @pCompNo =0)
					  AND (cwt.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
					  --and isnull(cwt.wBatchNo ,'')=''
					  and cwt.RowID not in (Select RowID from cteChkContinue )
		union all
		Select 
			cwt.RowID AS RowID, cwt.wWinLoss, wRollTranNo
		from  
			eCustWinLossTran cwt  with (nolock) 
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
			max(RowID) as RowID, sum(wWinLoss) as wWinLoss
		from 
			cteWinLossDtlWithContinue 
		group by 
			wRollTranNo
	),
	cteRollingCount AS 
	(
	SELECT rt.wTranNo,COUNT(*) AS wCustomerCount
			from eCustWinLossTran cwt  with (nolock)
			INNER JOIN cteWinLossDtl cwld ON cwt.RowID = cwld.RowID
			inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=cwt.wRollTranNo 
	GROUP BY wTranNo
	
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
						CASE WHEN ISNULL(rt.wShowType, '') NOT IN ('B','BG','BE') THEN 
								'N' 
							ELSE 
								'Y' 
						END) 
					END) AS wIsBPlay,
			(CASE WHEN ISNULL(rt.wTelbSessionID, '') = '' THEN 'N' ELSE 'Y' END) AS wIsTelebet,
			(CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN 'N' ELSE 'Y' END) AS wIsOperate
			from eCustWinLossTran cwt  with (nolock)
			INNER JOIN cteWinLossDtl cwld ON cwt.RowID = cwld.RowID
			inner join mCustomer c  with (nolock) on c.RowID =cwt.wCustomerRid 
			inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=cwt.wRollTranNo 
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
						wStatus,wCustomerCount)
	SELECT 
		cwt.RowID ,
		0 as wCustomer_In,
		0 as wCustomer_Out,
		0 as wCustomer_Total, 
		cwt.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		cwt.wCageCodeIn,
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
		cwt.wCustomerCount 
	FROM cteWinLoss cwt
		INNER JOIN mCompany c ON cwt.wCompNo = c.wCompNo
		INNER JOIN mAgent m ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN mCurrency curr ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN dbo.mCage AS mc ON mc.wCageCodeIn = cwt.wCageCodeIn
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

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wCurrCode, wPeriodCodeIn from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wCurrCode, wPeriodCodeIn from dbo.eRollTranDtl WITH (nolock)
	)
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
	From mSettlePeriod s WITH (NOLOCK) 
				inner Join cteAllRollTranDtl rd WITH (nolock) on rd.wPeriodCodeIn=s.wPeriodCodeIn
				inner Join cteAllRollTran t WITH (nolock) on t.wTranNo=rd.wTranNo				
	--Where rd.wAgentCodeIn = @pAgentCodeIn   
	Where rd.wAgentCodeIn in (Select wAgentCodeIn from #subAgentCodeInRolling)
				And s.wYear+s.wMonth=@sYearMth 
				AND ISNULL(t.wShowType,'') in ('','BX','B','BG','E','BE')
				and (rd.wCompNo =@pCompNo or @pCompNo =0)				
	Group by rd.wCurrCode 


	IF(@pDate is not null)
	BEGIN
	SELECT 
		'TT_COMPANY' AS wCompNo_TT,
		'TT_CAGE' AS wCageCodeIn_TT,
		'TT_CURRENCY' AS wCurrCode_TT,
		* FROM #sRtn ORDER BY wDate
	END
	ELSE
	BEGIN
	SELECT 
		'TT_COMPANY' AS wCompNo_TT,
		'TT_CAGE' AS wCageCodeIn_TT,
		'TT_CURRENCY' AS wCurrCode_TT,
		* FROM #sRtn ORDER BY wCompNo, wDate DESC
	END
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
END

GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentInHouseSummary] TO [ITUserSU]
GO
