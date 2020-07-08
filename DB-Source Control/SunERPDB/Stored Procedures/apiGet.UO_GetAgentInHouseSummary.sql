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

	SELECT @sStartDate = wStartDate, @sEndDate = wEndDate, @sYearMth = wYear + wMonth from RollsMary.dbo.mSettlePeriod 
		Where wCompNo = (CASE WHEN @pCompNo = 0 THEN 10 ELSE @pCompNo END) 
		AND (@pCageCodeIn = '' OR wCageCodeIn = (CASE WHEN @pCompNo = 0 THEN '1000000001' ELSE @pCageCodeIn END))
		AND @sDate between wStartDate And wEndDate 
	----------------------------------------------
	 -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
    SELECT * INTO #subAgentCodeInRolling FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @pAgentCodeIn, 0, 'N')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pDate;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	--delete from #subAgentCodeInRolling where wAgentCodeIn=@pAgentCodeIn
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wTelbSessionID, wShowType, wRefNoOperate from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wTelbSessionID, wShowType, wRefNoOperate from RollsMary.dbo.eRollTran WITH (nolock)
	), 
	 cteChkContinue as (
		SELECT cast(0 as bigint ) as RowID
				from dbo.PitTran pt  with (nolock)
				inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=pt.RollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (pt.PitDate = @pDate or (@pDate is null And pt.PitDate between @sStartDate and @sEndDate))
					  and (pt.CompNo =@pCompNo or @pCompNo =0)
					  AND (pt.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
					  AND pt.RecStatus <>'D'
					--   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0		
					  --and isnull(cwt.wBatchNo ,'')<>''				
				--GROUP BY wBatchNo
	),
	 cteChkContinueByRollTranNo as (
		SELECT pt.RollTranNo AS wRollTranNo
				from dbo.PitTran pt  with (nolock)
				inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=pt.RollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  and (pt.PitDate = @pDate or (@pDate is null And pt.PitDate between @sStartDate and @sEndDate))
					  and (pt.CompNo =@pCompNo or @pCompNo =0)
					  AND (pt.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
					  AND pt.RecStatus <>'D'
				--	   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0					
	),
	 ctePitTranCapitalAmt
    AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
        ),
	ctePitTranLevelAmt 
	AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
        ),
	cteWinLossDtlWithContinue AS 
	(
		SELECT pt.RowID AS RowID , (ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) AS wWinLoss, pt.RollTranNo AS  wRollTranNo
				from dbo.PitTran pt  with (nolock)
			--	LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			    LEFT JOIN ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
				LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
				inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=pt.RollTranNo 
				WHERE rt.wAgentCodeIn in (select wAgentCodeIn from  #subAgentCodeInRolling)
					  --and (cwt.wDate = @pDate or  @pDate is null)
					  --and (cwt.wDate = @pDate or (@pDate is null And cwt.wDate between @sStartDate and @sEndDate))
					  and (pt.PitDate = @pDate 
							or (@pDate is null And pt.PitDate between @sStartDate and @sEndDate)
							or pt.RollTranNo in (Select wRollTranNo from cteChkContinueByRollTranNo ) 
						  )
					  and (pt.CompNo =@pCompNo or @pCompNo =0)
					  AND (pt.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
					  --and isnull(cwt.wBatchNo ,'')=''
					  and pt.RowID not in (Select RowID from cteChkContinue )
					  AND pt.RecStatus <>'D'
		union all
		Select 
			pt.RowID AS RowID, (ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) AS wWinLoss, pt.RollTranNo AS wRollTranNo
		from  
			dbo.PitTran pt with (nolock) 
		--	LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		inner join 
			cteChkContinue c on c.RowID=pt.RowID
		WHERE pt.RecStatus <>'D'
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
			FROM dbo.PitTran pt with (nolock)
			INNER JOIN cteWinLossDtl cwld ON pt.RowID = cwld.RowID
			inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=pt.RollTranNo 
			WHERE pt.RecStatus <>'D'
	GROUP BY wTranNo
	
	),
	
	cteWinLoss AS (
		SELECT pt.RowID, pt.PitDate AS wDate, pt.CompNo AS wCompNo, pt.CageCodeIn AS wCageCodeIn, pt.CurrCode AS wCurrCode ,  cr.AgentCodeIn AS wAgentCodeIn,  
		 (CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END) AS wCustName, 
			 pt.CheckInDT as wInDateTime , pt.CheckOutDT as wOutDateTime,
			 --cwt.wWinLoss as wCustWinLoss, 
			 cwld.wWinLoss as wCustWinLoss, 
			--(isnull(cwt.wCapitalAmt,0) +isnull(cwt.wRollingAmt,0)) as wRolling,
			rt.wRolling as wRolling,
			pt.RecStatus AS wStatus,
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
			FROM  dbo.PitTran pt  with (nolock)
			INNER JOIN cteWinLossDtl cwld ON pt.RowID = cwld.RowID
			--LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
			 LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
			LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
			LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
			LEFT JOIN RollsMary.dbo.mCustomer AS mcust ON ptc.ReferRID = mcust.RowID AND ptc.CustType = 'TELBCUST'
			INNER JOIN dbo.CustomerRelate cr ON cr.CustomerRID=ptc.ReferRID
		--	inner join RollsMary.dbo.mCustomer c  with (nolock) on c.RowID =cwt.wCustomerRid 
			inner join cteAllRollTran rt WITH (nolock) on rt.wTranNo=pt.RollTranNo 
			INNER JOIN cteRollingCount rc ON rc.wTranNo = pt.RollTranNo
			WHERE pt.RecStatus <>'D'
			
			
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
		INNER JOIN RollsMary.dbo.mCompany c ON cwt.wCompNo = c.wCompNo
		INNER JOIN RollsMary.dbo.mAgent m ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mCurrency curr ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN RollsMary.dbo.mCage AS mc ON mc.wCageCodeIn = cwt.wCageCodeIn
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

	;WITH cteAllRollTran AS
	(
		SELECT RowID, wTranNo, wShowType FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		SELECT RowID, wTranNo, wShowType FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
	), cteAllRollTranDtl AS
	(
		SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wCurrCode, wPeriodCodeIn FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wRolling, wCurrCode, wPeriodCodeIn FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
	)
	INSERT INTO #sRtn (RowID, wCustomer_In,	wCustomer_Out,	wCustomer_Total, 
						wCompNo,wCompCName, wCageCodeIn, wCageCName,
						wAgentCodeIn, wAgentCode, wAgentCName, wCustCName,	
						wDate, wCurrCode, wCurrCName, wRoll, wWinLoss,
						wInDateTime, wOutDateTime, wIsBPlay, wIsTelebet, wIsOperate,	
						wStatus,wCustomerCount)
			
	SELECT 0 AS RowID ,
		0 AS wCustomer_In,
		0 AS wCustomer_Out,
		0 AS wCustomer_Total, 
		0 AS wCompNo,
		'RollingCageTTL' AS wCompCName,
		'' AS wCageCodeIn,
		'RollingCageTTL' AS wCageCName,
		''  AS wAgentCodeIn,
		''  AS wAgentCode,
		'' AS wAgentCName,
		'' AS wCustCName,
		NULL AS wDate,
		rd.wCurrCode AS wCurrCode,
		'' AS wCurrCName,
		SUM(ISNULL(rd.wRolling,0))  AS wRoll,
		0  AS wWinLoss,
		NULL AS wInDateTime,
		NULL AS wOutDateTime,
		'N' AS wIsBPlay, 
		'N' AS wIsTelebet,
		'N' AS wIsOperate,
		'' AS wStatus,
		0 AS wCustomerCount		
	FROM RollsMary.dbo.mSettlePeriod s WITH (NOLOCK) 
				INNER JOIN cteAllRollTranDtl rd WITH (NOLOCK) ON rd.wPeriodCodeIn=s.wPeriodCodeIn
				INNER JOIN cteAllRollTran t WITH (NOLOCK) ON t.wTranNo=rd.wTranNo				
	--Where rd.wAgentCodeIn = @pAgentCodeIn   
	WHERE rd.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #subAgentCodeInRolling)
				AND s.wYear+s.wMonth=@sYearMth 
				AND ISNULL(t.wShowType,'') IN ('','BX','B','BG','E','BE')
				AND (rd.wCompNo =@pCompNo OR @pCompNo =0)				
	GROUP BY rd.wCurrCode 


	IF(@pDate IS NOT NULL)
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
