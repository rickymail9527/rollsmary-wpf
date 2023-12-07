SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[SUN_GetAgentMarkerDetailByType]
(	
	/*
	一熊 SUN Apps 2015, 
	4.2   Get Agent Marker Detail by Type 
	貸款批額-Marker明細

	2020-06-30 OP#38950, 加罰息到期日（個人）wIOUPenalty_CH_ExpiryDate字段（參考spq.GetAgentSummaryCredit_IOUPenalty_V2）
	*/

	-- exec [apiGet].[SUN_GetAgentMarkerDetailByType] '1000010180', 'HKD', 'marker',1,1000
	-- exec [apiGet].[SUN_GetAgentMarkerDetailByType] '1000010180', 'HKD', 'marker_u'
	-- exec [apiGet].[SUN_GetAgentMarkerDetailByType] '1000010180', 'HKD', 'overdue'
	-- exec [apiGet].[SUN_GetAgentMarkerDetailByType] '1000010180', 'HKD', 'overdue_u'
	@pAgentCodeIn	VARCHAR(14),
	@pCurrCode		VARCHAR(3),
	@pShowType		VARCHAR(10),			-- marker: 借貸(自己), marker_u: 借貸(下線), overdue: 過期借貸(自己), overdue_u: 過期借貸(下線)
	@pPageNo		INT = 0,
	@pPageSize		INT = 100

)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(
		wIOUType_TT				VARCHAR(50),						-- wIOUType Translate Type
    	wIOUType				VARCHAR(1),							-- I: 普通借貸, F:海外, O:營運
		wCurDateTime			DATETIME2(7),						-- 借貸日期
		wAgentCodeIn			VARCHAR(14),						-- AgentCodeIn
		wAgentCode				NVARCHAR(20),						-- 戶口號碼
		wAgentCName				NVARCHAR(50),						-- 戶口姓名
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
		wCurrCode				VARCHAR(3),							-- 貨幣
		wAmt					NUMERIC(18,4) default 0,			-- 金額
		wTranType_TT			VARCHAR(50),						-- wTranType Translate Type
		wTranType				VARCHAR(5) not null,				-- S:股本 I:IOU CI:公司 IOU
		wRefNo					VARCHAR(15) not null,
		wCreditDay				INT not null,
		wDayPassed				INT not null,
		wBorrower				NVARCHAR(30) not null,
		wOutstanding			NUMERIC(18,4) not null,
		wCompNo_TT				VARCHAR(50),						--	wCompNo Translate Type
		wCompNo					INT not null,
		wCompCName				NVARCHAR(20) not null,
		wUpdByCName				NVARCHAR(20) not null,
		wIsExpired				CHAR(1) not null,		
		wPenalty				NUMERIC(18,4) not null,						-- 罰息
		wIOUPenalty_CH_ExpiryDate DATE,                             --2020-06-30 OP#38950, 加罰息到期日（個人）
		wRemark					VARCHAR(500)
	);
	select * from @sRtnLst
	return
	*/

    DECLARE
    	@sAgentCodeIn varchar(14)
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	
	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())
	
	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	--######Testing purpose
	--SET @sYearMth = '201405';
	--set @pYear = '2014'
	--set @pMonth = '05'

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
	-- dbo.fnGetLevelListWithFilter 有performance issue? 轉用直get agentlevel 睇睇咩情況
	--SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')

	/*SELECT * INTO #subAgentCodeIn 
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @sAgentCodeIn 
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')
	*/

	SELECT wAgentCodeIn INTO #subAgentCodeIn FROM dbo.mAgentLevel ca WHERE ca.wLvlAgentCodeIn = @sAgentCodeIn AND ca.wExpireYearMth = ''
    --------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)

	SELECT rn.*, c.wCName as wCompCName, upd.wCName as wUpdByCName
	FROM
	(
		SELECT 
			'TT_IOU_TYPE' as wIOUType_TT,
			'I' AS wIOUType,
			e.wCurDateTime AS wCurDateTime,
			e.wAgentCodeIn AS wAgentCodeIn,
			ag.wAgentCode as wAgentCode,
			ag.wCName	as wAgentCName, 
			'TT_CURRENCY' AS wCurrCode_TT,
        	e.wCurrCode AS wCurrCode,
			(CASE WHEN @pShowType IN ('marker','marker_u') THEN
						(isnull(wAmount,0) - isnull(wTotSetAmt,0))
				  WHEN @pShowType IN('overdue','overdue_u') THEN
						(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END)
				  ELSE 0
			 END) AS wAmt,
			'TT_TRAN_TYPE' as wTranType_TT,
			e.wTranType,
			e.wRefNo AS wRefNo,
			e.wCreditDay AS wCreditDay,
			DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
			isnull(mc.wCustCName,'') AS wBorrower,
			(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wOutstanding,
			'TT_COMPANY' as wCompNo_TT,
			e.wCompNo AS wCompNo,
			wIsExpired = CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
			e.wUpdBy AS wUpdBy,
			e.wRemark AS wRemark,
			isnull(ioup.wPenalty,0) as wPenalty,
			--2020-06-30 OP#38950, 加罰息到期日（個人）,取最小
			wIOUPenalty_CH_ExpiryDate = IIF(e.wIOUType = 'CH',   
									CAST(DATEADD(MONTH,1, DATEADD(DAY,e.wCreditDay,
									IIF(ioup.wRefNo IS NOT NULL,--有罰息
									 DATEADD(MONTH,DATEDIFF(MONTH,CAST(SUBSTRING(e.wPeriodCodeIn,4,6) +'01' AS DATE),CAST(ioup.wPeriodCodeIn + '01' AS DATE)),ISNULL(e.wCheckOutDateTime,e.wCurDateTime)), --借款日期 + 罰息週期的月份差
									ISNULL(e.wCheckOutDateTime,e.wCurDateTime)))) AS DATE), --沒有罰息直接用借款日期
									NULL)
        FROM
        	eIOUTran e WITH (NOLOCK)
		INNER JOIN
    		#subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN 
			mAgent ag with (nolock) on ag.wAgentCodeIn=e.wAgentCodeIn
		LEFT JOIN 
			mCustomer mc on e.wCustomerRid=mc.RowID
		LEFT JOIN 
			(select ip.wAgentCodeIn, 
				wRefNo,
				MIN(SUBSTRING(wPeriodCodeIn,4,6)) AS wPeriodCodeIn,  --取最小
				sum(wCurPenalty - wTotSettleAmt) as wPenalty				
				from  
				eIOUPenalty ip
				INNER JOIN
    			#subAgentCodeIn al ON ip.wAgentCodeIn = al.wAgentCodeIn 
				where ip.wMType ='IOU'
					  and isnull(ip.wRefNo,'') !=''
					  and ip.wActionType = ''
				 	  and ip.wDisable_Current != 1 
					  and ip.wDisable_Permanent != 1 
					  and ip.wStatus = 'O'
				group by ip.wAgentCodeIn, wRefNo 
			) ioup on ioup.wRefNo =e.wRefNo and e.wAgentCodeIn=ioup.wAgentCodeIn  
        WHERE
			(
				(@pshowType IN ('marker', 'overdue') AND e.wAgentCodeIn = @sAgentCodeIn) OR
				(@pshowType IN ('marker_u', 'overdue_u') AND e.wAgentCodeIn <> @sAgentCodeIn)
			)
        AND
        	wTranType IN ('SO','IO','CIO','PO')
        --AND
        --	e.wStatus = 'O'
		AND
			(@pCurrCode = '' OR @pCurrCode = e.wCurrCode)
		AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		AND (
			(
				e.wStatus = 'O'
				OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
				)			
			)
		--and isnull(e.wBadDebt, 'N') = 'N'
		-- Special IOU
		UNION ALL
		SELECT 
			'TT_IOU_TYPE' as wIOUType_TT,
			(CASE WHEN e.wType = 'Y' THEN 'O' WHEN e.wType = 'F' THEN 'F' ELSE '' END) AS wIOUType,
			e.wCurDateTime AS wCurDateTime,
			e.wAgentCodeIn as wAgentCodeIn,
			ag.wAgentCode as wAgentCode,
			ag.wCName	as wAgentCName, 
			'TT_CURRENCY' as wCurrCode_TT,
			e.wCurrCode as wCurrCode,
			(CASE WHEN @pShowType IN ('marker','marker_u') THEN
						(isnull(wAmount,0) - isnull(wTotSetAmt,0))
				  WHEN @pShowType IN('overdue','overdue_u') THEN
						(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END)
				  ELSE 0
			 END) AS wAmt,
			 'TT_TRAN_TYPE' as wTranType_TT,
			e.wTranType,
		 	e.wRefNo AS wRefNo,
			e.wCreditDay AS wCreditDay,
			DATEDIFF(DAY, e.wCurDateTime, @sCutOffDate) + 1 AS wDayPassed,
			isnull(mc.wCustCName,'') AS wBorrower,
			(isnull(wAmount,0) - isnull(wTotSetAmt,0)) AS wOutstanding,
			'TT_COMPANY' as wCompNo_TT,
			e.wCompNo AS wCompNo,
			wIsExpired = CASE WHEN (DATEDIFF(DAY, e.wCheckOutDateTime, @sCutOffDate) + 1 >= ISNULL(e.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
			e.wUpdBy AS wUpdBy,
			e.wRemark AS wRemark,
			isnull(ioup.wPenalty,0) as wPenalty,
			NULL AS wIOUPenalty_CH_ExpiryDate
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		INNER JOIN
    		#subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN 
			mAgent ag with (nolock) on ag.wAgentCodeIn=e.wAgentCodeIn 
        LEFT JOIN 
			mCustomer mc on e.wCustomerRid=mc.RowID
		LEFT JOIN 
			(select ip.wAgentCodeIn, 
				wRefNo, 
				sum(wCurPenalty - wTotSettleAmt) as wPenalty				
				from  
				eIOUPenalty ip
				INNER JOIN
    			#subAgentCodeIn al ON ip.wAgentCodeIn = al.wAgentCodeIn 
				where ip.wMType in ('Y', 'F')
					  and isnull(ip.wRefNo,'') !=''
					  and ip.wActionType = ''
					  and ip.wDisable_Current != 1 
					  and ip.wDisable_Permanent != 1 
					  and ip.wStatus = 'O'
				group by ip.wAgentCodeIn, wRefNo 
			) ioup on ioup.wRefNo =e.wRefNo and e.wAgentCodeIn=ioup.wAgentCodeIn
		WHERE
			(
				(@pshowType IN ('marker', 'overdue') AND e.wAgentCodeIn = @sAgentCodeIn) OR
				(@pshowType IN ('marker_u', 'overdue_u') AND e.wAgentCodeIn <> @sAgentCodeIn)
			)
        AND
        	wTranType IN ('SO','IO','CIO') 
		AND 
			e.wType IN ('Y','F')
       -- AND
       -- 	wCheckOutDateTime IS NOT NULL
        --AND
       -- 	e.wStatus = 'O'
		AND
			(@pCurrCode = '' OR @pCurrCode = e.wCurrCode)
		AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		AND (
			(
				e.wStatus = 'O'
				OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
				)			
			)
		--and isnull(e.wBadDebt, 'N') = 'N'
	) rn
	INNER JOIN
		mCompany c ON rn.wCompNo = c.wCompNo
	LEFT JOIN
		mUsr upd ON rn.wUpdBy = upd.RowID	
	ORDER BY 
		wIOUType, wCurDateTime DESC
END

GO
