SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[RS_APP_GetSubAgentMarker]
(	
	/*
	Uo Apps 2015, 
	9.1   Get Sub Agent Marker (下線管理 - 下線貸款(I)/下線營運(O) / 下線海外(F) )
	*/
	/*
	 exec  [apiGet].[SUN_GetSubAgentMarker] '2200025843', 'HKD','I' ,'S'
	 exec  [apiGet].[SUN_GetSubAgentMarker] '1000010180', 'HKD','' ,'A'
	 exec  [apiGet].[SUN_GetSubAgentMarker] '2200025843', 'HKD','I' ,'D'
	*/

	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3),
	@pIOUType		VARCHAR(1)='',		--下線貸款(I)/下線營運(O) / 下線海外(F) / empty for all
	@pIncludeUnder VARCHAR(5)='S'		-- Default = S, [轉碼/借貸/營運海外] 包括下線
										   --(S = 個人[自己],  A = 全部[自己+他的下線], D = 只是下線) 

)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
	--	wAgentCodeIn			VARCHAR(14) not null,						-- AgentCodeIn
	--	wAgentCode				NVARCHAR(20) not null,						-- 戶口號碼
	--	wAgentCName				NVARCHAR(50) not null,						-- 戶口姓名
	--	wCurDateTime			DATETIME2(7) not null,						-- 借貸日期
	--	wIOUType_TT				VARCHAR(50)	not null,						-- wIOUType Translate type
	--	wIOUType				VARCHAR(1) not null,						-- I: 普通借貸, F:海外, O:營運
	--	wTranType_TT			VARCHAR(50) not null,						-- wTranType Translate Type
	--	wTranType				VARCHAR(5) not null,						-- S:股本 I:IOU CI:公司 IOU
	--	wCurrCode_TT			VARCHAR(50) not null,						-- wCurrCode Translate type
	--	wCurrCode				VARCHAR(3) not null,						-- 貨幣
	--	wIOU					NUMERIC(18,4) not null default 0,			-- 金額
	--	wRefNo					VARCHAR(15) not null,
	--	wCreditDay				INT not null,
	--	wDayPassed				INT not null,
	--	wBorrower				NVARCHAR(30) not null,
	--	wOutstanding			NUMERIC(18,4) not null,
	--	wCompNo_TT				VARCHAR(50) not null,						--	wCompNo Translate type
	--	wCompNo					INT not null,
	--	wCompCName				NVARCHAR(20) not null,
	--	wUpdByCName				NVARCHAR(20) not null,
	--	wIsExpired				CHAR(1) not null,		
	--	wPenalty				NUMERIC(18,4) not null,						-- 罰息
	--	wRemark					NVARCHAR(1500)
	--);
	--select * from @sRtnLst
	--return
	

	CREATE  table  #sRtnList
	(
		wAgentCodeIn			VARCHAR(14) not null,						-- AgentCodeIn
		wAgentCode				NVARCHAR(20) not null,						-- 戶口號碼
		wAgentCName				NVARCHAR(50) not null,						-- 戶口姓名
		wCurDateTime			DATETIME2(7) not null,						-- 借貸日期
		wIOUType_TT				VARCHAR(50)	not null,						-- wIOUType Translate type
		wIOUType				VARCHAR(1) not null,						-- I: 普通借貸, F:海外, O:營運
		wTranType_TT			VARCHAR(50) not null,						-- wTranType Translate Type
		wTranType				VARCHAR(5) not null,						-- S:股本 I:IOU CI:公司 IOU
		wCurrCode_TT			VARCHAR(50) not null,						-- wCurrCode Translate type
		wCurrCode				VARCHAR(3) not null,						-- 貨幣
		wIOU					NUMERIC(18,4) not null default 0,			-- 金額
		wRefNo					VARCHAR(15) not null,
		wCreditDay				INT not null,
		wDayPassed				INT not null,
		wBorrower				NVARCHAR(30) not null,
		wOutstanding			NUMERIC(18,4) not null,
		wCompNo_TT				VARCHAR(50) not null,						--	wCompNo Translate type
		wCompNo					INT not null,
		wCompCName				NVARCHAR(20) not null,
		wUpdByCName				NVARCHAR(20) not null,
		wIsExpired				CHAR(1) not null,		
		wPenalty				NUMERIC(18,4) not null,						-- 罰息
		wRemark					NVARCHAR(1500)
	);

	create  table  #sRtnPenality
	(
		wAgentCodeIn			VARCHAR(14) not null,						-- AgentCodeIn
		wRefNo					VARCHAR(15) not null,
		wPenalty				NUMERIC(18,4) not null,					-- 罰息		
		wMType					varchar(5) not NULL
		
		,UNIQUE (wAgentCodeIn ASC,wRefNo ASC, wMType ASC)
	);

	create  table  #sRtnIOUList
	(
		wIOUType				VARCHAR(1),
		wTranType				VARCHAR(5),
		wCurDateTime			DATETIME2(7),
		wAgentCodeIn			VARCHAR(14) not null,						-- AgentCodeIn
		wCurrCode				VARCHAR(3),
		wAmount					NUMERIC(18,4) not null,	
		wRefNo					VARCHAR(15) not null,
		wCreditDay				INT,
		wDayPassed				INT,
		wCustomerRid			BIGINT,
		wOutstanding			NUMERIC(18,4) not null,	
		wCompNo					INT,
		wIsExpired				VARCHAR(1),
		wUpdBy					BIGINT,
		wRemark					NVARCHAR(1500)

		,UNIQUE (wAgentCodeIn ASC,wRefNo ASC)
	);
	
    DECLARE
    	@sAgentCodeIn varchar(14)
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	
	-- 
	SET @pIncludeUnder=isnull(@pIncludeUnder,'S')

	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	-- Set IOU Type
	SET @pIOUType=isnull(@pIOUType,'')
	SET @pIOUType =(case when @pIOUType ='O' then 'Y' else @pIOUType end)
	
	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())
	
	--SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	--set @pYear = convert(varchar(4),Year(@sCutOffDate))
	--set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)

	set @sYearMth=convert(varchar(6), @sCutOffDate, 112)
	set @pYear =left(@sYearMth ,4)
	set @pMonth =right(@sYearMth, 2)

	--######Testing purpose
	--SET @sYearMth = '201405';
	--set @pYear = '2014'
	--set @pMonth = '05'

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM RollsMary.dbo.mAgent ma with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM RollsMary.dbo.mAgent ma with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
	-- dbo.fnGetLevelListWithFilter 有performance issue? 轉用直get agentlevel 睇睇咩情況
	-- SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')

    SELECT *
    INTO #subAgentCodeIn
    FROM RollsMary.dbo.mAgentLevel
    WHERE wLvlAgentCodeIn = @sAgentCodeIn
		AND ((	wExpireYearMth >= @sYearMth
			    AND wEffectYearMth <= @sYearMth
			)
			OR ISNULL(wExpireYearMth, '') = ''
		    );

	if isnull(@pIncludeUnder,'') in ('','S')	-- 只要Agent 自己	
		delete from #subAgentCodeIn where wAgentCodeIn !=@sAgentCodeIn				
	else if @pIncludeUnder='D'					-- 只是下線	
		delete from #subAgentCodeIn where wAgentCodeIn =@sAgentCodeIn						
	else if @pIncludeUnder!='A'					-- Error Handle - Nothing Return
		delete from #subAgentCodeIn

	/*SELECT * INTO #subAgentCodeIn 
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @sAgentCodeIn 
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')
	*/
    --------------------------------------------------------------------------------------------------------------------------------

	INSERT INTO #sRtnIOUList ( wIOUType, wTranType, wCurDateTime, wAgentCodeIn, wCurrCode, wAmount, wRefNo, wCreditDay, wDayPassed, wCustomerRid, wOutstanding, wCompNo, wIsExpired, wUpdBy, wRemark )
		SELECT 
			'I' AS wIOUType,
			e.wTranType AS wTranType,
			e.wCurDateTime AS wCurDateTime,
			e.wAgentCodeIn AS wAgentCodeIn,
        	e.wCurrCode AS wCurrCode,
			isnull(wAmount,0) as wAmount,
			e.wRefNo AS wRefNo,
			e.wCreditDay AS wCreditDay,
			DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
			e.wCustomerRid,
			(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wOutstanding,
			e.wCompNo AS wCompNo,
			wIsExpired = CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
			e.wUpdBy AS wUpdBy,
			e.wRemark AS wRemark	
		FROM
			RollsMary.dbo.eIOUTran e with (nolock)
		INNER JOIN #subAgentCodeIn al 
			ON e.wAgentCodeIn = al.wAgentCodeIn		
		WHERE
        	wTranType IN ('SO','IO','CIO','PO')
		AND
        	e.wStatus = 'O'
		AND
			(@pCurrCode = '' OR @pCurrCode = e.wCurrCode)
		AND 
			(@pIOUType ='' or e.wIOUType ='I')
		-- Special IOU
		UNION ALL
		SELECT 
			(CASE WHEN e.wType = 'Y' THEN 'O' WHEN e.wType = 'F' THEN 'F' ELSE '' END) AS wIOUType,
			e.wTranType AS wTranType,
			e.wCurDateTime AS wCurDateTime,
			e.wAgentCodeIn as wAgentCodeIn,
			e.wCurrCode as wCurrCode,
			(isnull(wAmount,0) - isnull(wTotSetAmt,0)) as wAmount,
			e.wRefNo AS wRefNo,
			e.wCreditDay AS wCreditDay,
			DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
			e.wCustomerRid,
			(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wOutstanding,
			e.wCompNo AS wCompNo,
			wIsExpired = CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
			e.wUpdBy AS wUpdBy,
			e.wRemark AS wRemark		
		FROM
			RollsMary.dbo.eSpecialIOUTran e WITH (NOLOCK)
		INNER JOIN #subAgentCodeIn al 
			ON e.wAgentCodeIn = al.wAgentCodeIn
		WHERE
        	wTranType IN ('SO','IO','CIO') 
			AND 
				e.wType IN ('Y','F')
			AND
        		wCheckOutDateTime IS NOT NULL
			AND
        		e.wStatus = 'O'
			AND
				(@pCurrCode = '' OR @pCurrCode = e.wCurrCode)
			AND 
				(@pIOUType ='' or e.wType = @pIOUType)

	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	;WITH ctePenalty AS (
		select 
			ip.wAgentCodeIn, 
			wRefNo, 
			sum(CASE WHEN ip.wMType = 'IOU' THEN wCurPenalty - wTotSettleAmt ELSE 0 END) as wIOUPenalty,
			sum(CASE WHEN ip.wMType in ('Y', 'F') THEN wCurPenalty - wTotSettleAmt ELSE 0 END) as wSpecIOUPenalty
		from  
		RollsMary.dbo.eIOUPenalty ip WITH (INDEX(PI_eIOUPenalty03))
		INNER JOIN
    	#subAgentCodeIn al ON ip.wAgentCodeIn = al.wAgentCodeIn 
		where 
			ISNULL(ip.wRefNo,'') !=''
			and ip.wActionType = ''
			and ip.wDisable_Current != 1 
			and ip.wDisable_Permanent != 1 
			and ip.wStatus = 'O'
		group by ip.wAgentCodeIn, wRefNo 
	)
	insert into #sRtnList (wAgentCodeIn, wAgentCode, wAgentCName,
							wCurDateTime, wIOUType_TT,wIOUType,wTranType_TT,wTranType,wCurrCode_TT, wCurrCode,
							wIOU, wRefNo, wCreditDay, wDayPassed, wBorrower, wOutstanding,
							wCompNo_TT,wCompNo, wCompCName, wUpdByCName, wIsExpired, wPenalty,	wRemark)				
	SELECT  iou.wAgentCodeIn As wAgentCodeIn,
		a.wAgentCode AS wAgentCode,
		a.wCName AS wAgentCName,
		iou.wCurDateTime,
		'TT_IOU_TYPE',
		iou.wIOUType AS wIOUType,
		'TT_TRAN_TYPE',
		iou.wTranType AS wTranType,
		'TT_CURRENCY',
		iou.wCurrCode AS wCurrCode,
		iou.wAmount AS wIOU,
		iou.wRefNo AS wRefNo,
		iou.wCreditDay AS wCreditDay,
		iou.wDayPassed AS wDayPassed,
		ISNULL(mc.wCustCName,'') AS wBorrower,
		iou.wOutstanding AS wOutstanding,
		'TT_COMPANY',
		iou.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		isnull(upd.wCName,'') as wUpdByCName,
		iou.wIsExpired AS wIsExpired,
		ISNULL(CASE WHEN iou.wIOUType = 'I' THEN ioup.wIOUPenalty ELSE ioup.wSpecIOUPenalty END, 0) AS wPenalty,		
		iou.wRemark AS wRemark
	FROM #sRtnIOUList iou
	LEFT JOIN ctePenalty ioup 
		ON ioup.wRefNo = iou.wRefNo 
		AND iou.wAgentCodeIn=ioup.wAgentCodeIn 
	INNER JOIN RollsMary.dbo.mAgent a 
		ON iou.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany c 
		ON iou.wCompNo = c.wCompNo
	LEFT JOIN RollsMary.dbo.mUsr upd 
		ON iou.wUpdBy = upd.RowID	
	LEFT JOIN RollsMary.dbo.mCustomer mc 
		ON iou.wCustomerRid=mc.RowID
	ORDER BY iou.wCurDateTime DESC



	insert into #sRtnPenality (wAgentCodeIn, wRefNo , wPenalty, wMType)			
	select 
		ip.wAgentCodeIn, 
		wRefNo, 
		sum(wCurPenalty - wTotSettleAmt) as wPenalty,
		wMType
	from  
		RollsMary.dbo.eIOUPenalty ip WITH (NOLOCK)
	INNER JOIN
    	#subAgentCodeIn al ON ip.wAgentCodeIn = al.wAgentCodeIn 
	where 
		ip.wMType in ('IOU')
		and isnull(ip.wRefNo,'') !=''
		and ip.wActionType = ''
		and ip.wDisable_Current != 1 
		and ip.wDisable_Permanent != 1 
		and ip.wStatus = 'O'
		and ip.wRefNo not in (Select wRefNo from #sRtnList where wIOUType ='I')
	group by 
		ip.wAgentCodeIn, wRefNo, wMType
	union all
	select 
		ip.wAgentCodeIn, 
		wRefNo, 
		sum(wCurPenalty - wTotSettleAmt) as wPenalty,
		wMType
	from  
		RollsMary.dbo.eIOUPenalty ip WITH (NOLOCK)
	INNER JOIN
    	#subAgentCodeIn al ON ip.wAgentCodeIn = al.wAgentCodeIn 
	where 
		ip.wMType in ('Y', 'F')
		and isnull(ip.wRefNo,'') !=''
		and ip.wActionType = ''
		and ip.wDisable_Current != 1 
		and ip.wDisable_Permanent != 1 
		and ip.wStatus = 'O'
		and ip.wRefNo not in (Select wRefNo from #sRtnList where wIOUType !='I' )
	group by 
		ip.wAgentCodeIn, wRefNo, wMType

	delete from #sRtnPenality where wPenalty=0

	insert into #sRtnList (wAgentCodeIn, wAgentCode, wAgentCName,
							wCurDateTime,wIOUType_TT, wIOUType,wTranType_TT,wTranType,wCurrCode_TT, wCurrCode,
							wIOU, wRefNo, wCreditDay, wDayPassed, wBorrower, wOutstanding,
							wCompNo_TT,wCompNo, wCompCName, wUpdByCName, wIsExpired, wPenalty,	wRemark)			
	select 
		iou.wAgentCodeIn As wAgentCodeIn,
		a.wAgentCode AS wAgentCode,
		a.wCName AS wAgentCName,
		iou.wCurDateTime,
		'TT_IOU_TYPE',
		'I' AS wIOUType,
		'TT_TRAN_TYPE',
		iou.wTranType AS wTranType,
		'TT_CURRENCY',
		iou.wCurrCode AS wCurrCode,
		iou.wAmount AS wIOU,
		iou.wRefNo AS wRefNo,
		iou.wCreditDay AS wCreditDay,
		DATEDIFF(DAY, iou.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
		isnull(mc.wCustCName,'') AS wBorrower,
		0  AS wOutstanding,
		'TT_COMPANY',
		iou.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		isnull(upd.wCName,'') as wUpdByCName,
		'Y' AS wIsExpired,
		e.wPenalty,		
		iou.wRemark AS wRemark		
	from 
		#sRtnPenality e
	inner join 
		RollsMary.dbo.mAgent a on a.wAgentCodeIn=e.wAgentCodeIn
	inner join 
		RollsMary.dbo.eIOUTran iou on iou.wRefNo=e.wRefNo and e.wAgentCodeIn=iou.wAgentCodeIn and right(iou.wTranType, 1)='O'
	inner join 
		RollsMary.dbo.mCompany c on c.wCompNo = iou.wCompNo 
	LEFT JOIN 
		RollsMary.dbo.mCustomer mc on iou.wCustomerRid = mc.RowID
	LEFT JOIN
		RollsMary.dbo.mUsr upd ON iou.wUpdBy = upd.RowID	
	where 
		e.wMType='IOU'
	union all
	select 
		ioup.wAgentCodeIn As wAgentCodeIn,
		a.wAgentCode AS wAgentCode,
		a.wCName AS wAgentCName,
		ioup.wCurDateTime,
		'TT_IOU_TYPE',
		(case when wMType='Y' then 'O' else 'F' end) AS wIOUType,
		'TT_TRAN_TYPE',
		ioup.wTranType AS wTranType,
		'TT_CURRENCY',
		ioup.wCurrCode AS wCurrCode,
		ioup.wAmount AS wIOU,
		ioup.wRefNo AS wRefNo,
		ioup.wCreditDay AS wCreditDay,
		DATEDIFF(DAY, ioup.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
		isnull(mc.wCustCName,'') AS wBorrower,
		0  AS wOutstanding,
		'TT_COMPANY',
		ioup.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		isnull(upd.wCName,'') as wUpdByCName,
		'Y' AS wIsExpired,
		e.wPenalty,		
		ioup.wRemark AS wRemark		
	from 
		#sRtnPenality e
	inner join 
		RollsMary.dbo.mAgent a on a.wAgentCodeIn=e.wAgentCodeIn
	inner join 
		RollsMary.dbo.eSpecialIOUTran ioup on ioup.wRefNo=e.wRefNo and e.wAgentCodeIn=ioup.wAgentCodeIn and right(ioup.wTranType, 1)='O'
	inner join 
		RollsMary.dbo.mCompany c on c.wCompNo =ioup.wCompNo 
	LEFT JOIN 
		RollsMary.dbo.mCustomer mc on ioup.wCustomerRid=mc.RowID
	LEFT JOIN
		RollsMary.dbo.mUsr upd ON ioup.wUpdBy = upd.RowID	
	where e.wMType in ('Y','F')


	Select * from #sRtnList ORDER BY wCurDateTime DESC

	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
		DROP TABLE #subAgentCodeIn
	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList
	IF OBJECT_ID('tempdb..#sRtnPenality') IS NOT NULL
		DROP TABLE #sRtnPenality
	IF OBJECT_ID('tempdb..#sRtnIOUList') IS NOT NULL
		DROP TABLE #sRtnIOUList
END


GO
