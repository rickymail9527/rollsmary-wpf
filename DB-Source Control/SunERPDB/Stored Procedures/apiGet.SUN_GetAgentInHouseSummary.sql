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
--DECLARE 
--	@pAgentCodeIn	VARCHAR(14) = '4000032376',		
--	@pDate			DATE = '2019-06-11',
--	@pCompNo		INT = 52,
--	@pCageCodeIn	VARCHAR(14) = '5200000001',
--	@pType          VARCHAR(3)='All' 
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
		RollsMary.dbo.mSettlePeriod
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
    	RollsMary.dbo.mAgentLevel  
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
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	SELECT pt.RowID AS PitTranRID
	INTO #tmpPit
	from dbo.PitTran pt  with (nolock)
    INNER JOIN #subAgentCodeInRolling sub ON pt.AgentCodeIn = sub.wAgentCodeIn
	WHERE (pt.PitDate = @pDate or (@pDate is null And pt.PitDate between @sStartDate and @sEndDate))
		  and (pt.CompNo = @pCompNo or @pCompNo =0)
		  AND (pt.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
		  AND pt.RecStatus IN ('A','T')

	SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt
	INTO #tmpPitTranCapital
	FROM  #tmpPit AS pt
	INNER JOIN dbo.PitTranCapital  ptc ON ptc.PitTranRID = pt.PitTranRID 
	AND ptc.RecType = 'Capital' AND ptc.RecStatus = 'A'	
	GROUP BY ptc.PitTranRID

	SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt 
	INTO #tmpPitTranLeave  
	FROM  #tmpPit AS pt
	INNER JOIN dbo.PitTranCapital  ptc ON ptc.PitTranRID = pt.PitTranRID 
	AND ptc.RecType = 'Leave' AND ptc.RecStatus = 'A'
	GROUP BY ptc.PitTranRID
	
	--;With cteAllRollTran AS
	--(
	--	Select RowID, wAgentCodeIn, wTranNo, wRolling, wShowType, wTelbSessionID, wRefNoOperate from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
	--	UNION ALL
	--	Select RowID, wAgentCodeIn, wTranNo, wRolling, wShowType, wTelbSessionID, wRefNoOperate from RollsMary.dbo.eRollTran WITH (nolock)
	--),
	;WITH cteChkContinueByRollTranNo as (
		SELECT pt.RollTranNo AS wRollTranNo
				from dbo.PitTran pt  with (nolock)
				inner join Rollsmary.dbo.eRollTran rt with (nolock) on rt.wTranNo=pt.RollTranNo 
                INNER JOIN #subAgentCodeInRolling sub ON rt.wAgentCodeIn = sub.wAgentCodeIn
				WHERE (pt.PitDate = @pDate or (@pDate is null And pt.PitDate between @sStartDate and @sEndDate))
					  and (pt.CompNo = @pCompNo or @pCompNo =0)
					  AND (pt.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
				--	   and isnull(cwt.wRelateCustWLTranRID ,'0')<>0
    	GROUP BY pt.RollTranNo
	)
	insert into #sCustWinLossTran (RowID , wWinLoss, wRollTranNo, wRelateCustWLTranRID, wAgentCodeIn, wRolling, wShowType, rt.wTelbSessionID, wRefNoOperate)
		SELECT pt.RowID AS RowID ,(ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS wWinLoss, pt.RollTranNo AS RollTranNo,0 AS  wRelateCustWLTranRID, rt.wAgentCodeIn, rt.wRolling, rt.wShowType, rt.wTelbSessionID, rt.wRefNoOperate 
					from 
						dbo.PitTran pt with (nolock)
					LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
					LEFT JOIN  #tmpPitTranCapital ptc  ON ptc.PitTranRID = pt.RowID
			        LEFT JOIN  #tmpPitTranLeave ptl ON ptl.PitTranRID = pt.RowID
					inner join 
						Rollsmary.dbo.eRollTran AS rt with (index(PI_eRollTran01) nolock) on rt.wTranNo=pt.RollTranNo 
					INNER JOIN 
                    	#subAgentCodeInRolling sub ON rt.wAgentCodeIn = sub.wAgentCodeIn
					LEFT JOIN
						cteChkContinueByRollTranNo cte ON pt.RollTranNo = cte.wRollTranNo
					WHERE (pt.PitDate = @pDate 
								or (@pDate is null And pt.PitDate between @sStartDate and @sEndDate)
								or cte.wRollTranNo IS NOT NULL
						  )
						  and (pt.CompNo =@pCompNo or @pCompNo =0)
						  AND (pt.CageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')	

	;With cteWinLossDtl as (
		Select 
			wRollTranNo, max(RowID) as RowID, sum(wWinLoss) as wWinLoss
		from 
			#sCustWinLossTran 
		group by 
			wRollTranNo
	),
	cteRollingCount AS 
	(
		SELECT  cwld.wRollTranNo as wTranNo, COUNT(*) AS wCustomerCount
				from dbo.PitTran pt  with (nolock)
				INNER JOIN cteWinLossDtl cwld ON pt.RowID = cwld.RowID and pt.RollTranNo=cwld.wRollTranNo
				--inner join eRollTran rt with (nolock) on rt.wTranNo=cwt.wRollTranNo 
		GROUP BY cwld.wRollTranNo
	
	),
	--cteAllRollTran AS
	--(
	--	Select RowID, wAgentCodeIn, wTranNo, wRolling, wShowType, wTelbSessionID, wRefNoOperate from RollsMary.arch.vwRollTran WITH (nolock)
	--	UNION ALL
	--	Select RowID, wAgentCodeIn, wTranNo, wRolling, wShowType, wTelbSessionID, wRefNoOperate from RollsMary.dbo.eRollTran WITH (nolock)
	--),
	cteWinLoss AS (
		SELECT pt.RowID, pt.PitDate AS wDate, pt.CompNo AS wCompNo, pt.CageCodeIn AS wCageCodeIn, pt.CurrCode AS wCurrCode , pt.AgentCodeIn AS wAgentCodeIn,  
		 ptc.CustName AS wCustName, 
			 pt.CheckInDT wInDateTime , pt.CheckOutDT  as wOutDateTime,
			 --cwt.wWinLoss as wCustWinLoss, 
			 cwld.wWinLoss as wCustWinLoss, 
			--(isnull(cwt.wCapitalAmt,0) +isnull(cwt.wRollingAmt,0)) as wRolling,
			rt.wRolling as wRolling,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN ISNULL(cwld.wWinLoss, 0) ELSE 0 END AS wCustWinLossA,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN ISNULL(cwld.wWinLoss, 0) ELSE 0 END AS wCustWinLossB,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN ISNULL(rt.wRolling, 0) ELSE 0 END AS wRollingA,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN ISNULL(rt.wRolling, 0) ELSE 0 END AS wRollingB,
			(CASE WHEN pt.RecStatus = 'A' THEN 'O' ELSE 'C' END) AS wStatus,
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
			pt.RollTranNo AS wRollTranNo,
			CASE WHEN ISNULL(rt.wShowType,'') IN ('','BX','E') THEN 'A' 
			     WHEN ISNULL(rt.wShowType,'') IN ('B','BG','BE') THEN 'B' ELSE '' END AS wType
			FROM dbo.PitTran pt  with (nolock)	
			INNER JOIN cteWinLossDtl cwld ON pt.RowID = cwld.RowID
			LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS') 
			LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
			inner join Rollsmary.dbo.eRollTran rt with (nolock) on rt.wTranNo=pt.RollTranNo 
			INNER JOIN cteRollingCount rc ON rc.wTranNo = pt.RollTranNo
	)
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
		INNER JOIN RollsMary.dbo.mCompany c with (nolock) ON cwt.wCompNo = c.wCompNo
		INNER JOIN RollsMary.dbo.mAgent m with (nolock) ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mCurrency curr with (nolock) ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN RollsMary.dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = cwt.wCageCodeIn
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
		INNER JOIN RollsMary.dbo.mCompany c with (nolock) ON cwt.wCompNo = c.wCompNo
		INNER JOIN RollsMary.dbo.mAgent m with (nolock) ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mCurrency curr with (nolock) ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN RollsMary.dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = cwt.wCageCodeIn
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
		INNER JOIN RollsMary.dbo.mCompany c with (nolock) ON cwt.wCompNo = c.wCompNo
		INNER JOIN RollsMary.dbo.mAgent m with (nolock) ON cwt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mCurrency curr with (nolock) ON cwt.wCurrCode = curr.wCurrCode
		INNER JOIN RollsMary.dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = cwt.wCageCodeIn
	WHERE (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) AND cwt.wType = 'B'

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

	;WITH cteTranNoLst AS (
		SELECT 
			pt.RollTranNo AS wRollTranNo	 
		FROM 
			dbo.PitTran pt  WITH (NOLOCK) 
		INNER JOIN 
			#sRtn s ON s.RowID=pt.RowID
		WHERE 
			s.RowID>0
		GROUP BY 
			pt.RollTranNo 
	 ), 
	 cteWinLoss AS (
		SELECT 
			pt.RowID,
			pt.RollTranNo AS wRollTranNo
		FROM dbo.PitTran pt (NOLOCK) 
        INNER JOIN cteTranNoLst tmp ON pt.RollTranNo = tmp.wRollTranNo
		WHERE pt.PitDate <=@sLastDate
	 ), 
	cteRemarkHist AS (
		SELECT			 
			 ptc.UpdDT AS wUpdDt, 
		     ptc.AmtType AS wAmtType,
			 ptc.Amt / 10000 AS wAmt,
			 ptc.LeaveAction AS  wAction,
			 ptc.RecType AS  wRemarkType,
			 wl.wRollTranNo
		FROM cteWinLoss wl
		INNER JOIN dbo.PitTranCapital ptc WITH (NOLOCK)	ON wl.RowID =ptc.PitTranRID
		--WHERE 
		--	 ptc.PitDate IS NULL
	
	),cteTran AS
		(SELECT 			
			 e.wUpdDt AS wDateTime, 
			 e.wAmtType,
			 e.wAmt ,
			 cap.wTitle  AS wAmtDesc,
			 e.wRollTranNo
		FROM cteRemarkHist e
		LEFT JOIN RollsMary.dbo.mLookup cap WITH (NOLOCK) ON cap.wCode=e.wAmtType AND cap.wType='STAGE_CAP_TYPE'
		WHERE e.wRemarkType='CAPITAL' -- and e.wCustWinLossTranRID =@pRowID 
	)
	, cteTranLeave AS
		(SELECT 			
			 e.wUpdDt AS wDateTime, 
			 e.wAmtType,
			 e.wAmt ,
			 cap.wTitle  AS wAmtDesc,
			 e.wAction,
			 e.wRollTranNo		
		FROM cteRemarkHist e
		LEFT JOIN RollsMary.dbo.mLookup cap WITH (NOLOCK) ON cap.wCode=e.wAction AND cap.wType='STAGE_ACT_TYPE'
		WHERE e.wRemarkType='LEAVE'  -- and e.wCustWinLossTranRID =@pRowID 
	),
	cteActionType AS
	 (SELECT 'SM' AS wAmtType, CAST('OUT' AS VARCHAR(5)) AS wActionType		
	),
	cteActionLeave AS
	 (SELECT 'R' AS wAction, CAST('IN' AS VARCHAR(5)) AS wActionType		
	)
	INSERT INTO #sRtn (wTranType, wDateTime, wActionType , wRemark, wRollTranNo)
	SELECT 
		'D', wDateTime, ISNULL(a.wActionType,'OUT') , FORMAT(wAmt,'###,###.####')+ISNULL(wAmtDesc,'') AS wRemark,
		wRollTranNo 
	FROM 
		cteTran e
	LEFT JOIN 
		cteActionType a ON a.wAmtType =e.wAmtType 
	UNION ALL	
	SELECT 
		'D', wDateTime, ISNULL(a.wActionType,'IN') , ISNULL(wAmtDesc,'')+FORMAT(wAmt,'###,###.####') AS wRemark,
		wRollTranNo
	FROM 
		cteTranLeave e
	LEFT JOIN 
		cteActionLeave  a ON a.wAction =e.wAction  
	
	IF(@pDate IS NOT NULL)
	BEGIN
	SELECT 
		'TT_COMPANY' AS wCompNo_TT,
		'TT_CAGE' AS wCageCodeIn_TT,
		'TT_CURRENCY' AS wCurrCode_TT,
		'TT_REMARK_TYPE' AS wActionType_TT, 
		* FROM #sRtn ORDER BY wTranType, wDate, wRollTranNo, wDateTime DESC
	END
	ELSE
	BEGIN
	SELECT 
		'TT_COMPANY' AS wCompNo_TT,
		'TT_CAGE' AS wCageCodeIn_TT,
		'TT_CURRENCY' AS wCurrCode_TT,
		'TT_REMARK_TYPE' AS wActionType_TT,  
		* FROM #sRtn ORDER BY wTranType, wCompNo, wDate DESC, wRollTranNo, wDateTime DESC
	END
		
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#sCustWinLossTran') IS NOT NULL
		DROP TABLE #sCustWinLossTran		
	IF OBJECT_ID('tempdb..#tmpPit') IS NOT NULL
		DROP TABLE #tmpPit
	IF OBJECT_ID('tempdb..#tmpPitTranCapital') IS NOT NULL
		DROP TABLE #tmpPitTranCapital
	IF OBJECT_ID('tempdb..#tmpPitTranLeave') IS NOT NULL
		DROP TABLE #tmpPitTranLeave
END





GO
