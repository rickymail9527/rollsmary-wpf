SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode] (
/*
版面：查數易->集團概況 -->借貸(折算港幣總和Popup)
2020-06-01_15:35:23  OP#38394, OP#38832 HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷

*/
	-- exec spq.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode '1000010180','Y', 'AUD'	
	-- exec spq.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode '1000010180','N', 'PHP'	
	@pAgentCodeIn VARCHAR(18),
	@pIsUpAgent varchar(1) = 'N',
	@pCurrCode varchar(3)=''
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	/*
	--	For DBML
	DECLARE @ResultData TABLE
	(
		wCompName		NVARCHAR(60)
		,wCageCName		NVARCHAR(60)
		,wRefNo			VARCHAR(15)
		,wAgentCode		NVARCHAR(40)
		,wAgentCName	NVARCHAR(60)
		,wCurDateTime	DATETIME2
		,wBorrower		NVARCHAR(60)
		,wCurrCode		VARCHAR(3)
		,wAmount		NUMERIC(18,4)
		,wOutstanding	NUMERIC(18,4)
		,wMType			VARCHAR(5)
		,wRollSource	VARCHAR(15)
		,wIOUType		VARCHAR(5)
		,wCreditDay		INT
		,wDaysPassed	INT
		,wRemark		NVARCHAR(3000)
		,wUpdBy			NVARCHAR(60)

	)
	
	SELECT * FROM @ResultData
	RETURN
	--*/

	CREATE TABLE #RtnData
	(
		wCompName		NVARCHAR(60)
		,wCageCName		NVARCHAR(60)
		,wRefNo			VARCHAR(15)
		,wAgentCode		NVARCHAR(40)
		,wAgentCName	NVARCHAR(60)
		,wCurDateTime	DATETIME2
		,wBorrower		NVARCHAR(60)
		,wCurrCode		VARCHAR(3)
		,wAmount		NUMERIC(18,4)
		,wOutstanding	NUMERIC(18,4)
		,wMType			VARCHAR(5)
		,wRollSource	VARCHAR(15)
		,wIOUType		VARCHAR(5)
		,wCreditDay		INT
		,wDaysPassed	INT
		,wRemark		NVARCHAR(3000)
		,wUpdBy			NVARCHAR(60)
		,wRefRID		BIGINT default(0)		
	)
	
	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)		
		,wUpLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl (wAgentCodeIn ASC)

	--OP#38394 外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC;

	--Get Agent 
	if @pIsUpAgent='Y'
	begin
		INSERT INTO #tmpAgentLvl (wAgentCodeIn ,wUpLvlAgentCodeIn)
			SELECT 
				lv.wAgentCodeIn, ag.wUpLvlAgentCodeIn
			FROM 
				dbo.mAgentLevel lv
			INNER JOIN 
				dbo.mAgent ag ON lv.wAgentCodeIn = ag.wAgentCodeIn
			WHERE 
				lv.wLvlAgentCodeIn = @pAgentCodeIn 	
				AND lv.wExpireYearMth = ''
	end
	else
	begin
		INSERT INTO #tmpAgentLvl (wAgentCodeIn ,wUpLvlAgentCodeIn)
			SELECT 
				@pAgentCodeIn, @pAgentCodeIn
	end
	
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid, wAgentCodeIn, wPeriodCodeIn, wCompNo FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid, wAgentCodeIn, wPeriodCodeIn, wCompNo FROM arch.vwIOUTran AS vit WITH ( NOLOCK )
	)
	INSERT INTO #RtnData (wCompName, wCageCName, wRefNo,wAgentCode, wAgentCName, wCurDateTime, wBorrower, wCurrCode, wAmount, wOutstanding,
						wMType, wRollSource, wIOUType, wCreditDay, wDaysPassed, wRemark, wUpdBy, wRefRID)
	SELECT 
		c.wCName as wCompName
		,cg.wCName
		,agiou.wRefNo
		,ag.wAgentCode
		,ag.wCName as wAgentCName
		,agiou.wCurDateTime
		,'' as wBorrower
		,agiou.wCurrCode
		,wAmount
		,wOutstanding
		,wMType
		,wRollSource
		,(CASE WHEN agiou.wMType = 'F' THEN 'FIOU'
			WHEN agiou.wMType = 'Y' THEN 'YIOU'
			ELSE agiou.wMType END )
				AS wIOUType
		,wCreditDay
		,DATEDIFF(DAY,ISNULL(wCheckOutDateTime,dbo.fnUTC8Now()),dbo.fnUTC8Now()) + 1 AS wDaysPassed
		,'' as wRemark
		,0 as wUpdBy
		,wRefRID
	FROM 
		dbo.mAgentIOU agiou WITH (NOLOCK)
	INNER JOIN 
		#tmpAgentLvl lv ON lv.wAgentCodeIn=agiou.wAgentCodeIn
	INNER JOIN 
		dbo.mAgent ag WITH (NOLOCK) ON ag.wAgentCodeIn =agiou.wAgentCodeIn	
	INNER JOIN
		dbo.mCompany c WITH (NOLOCK) ON c.wCompNo=agiou.wCompNo
	INNER JOIN
		dbo.mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = agiou.wCageCodeIn
	--OP#38394 以下Join是爲了HIDE前外團櫃(如果是eIOUTran記錄，並且是前外團櫃數， 則不取出來) 2020-06-01_15:35:23
	LEFT JOIN
		cteAllIOUTran iou ON agiou.wMType IN('IOU','CH') AND iou.RowID = agiou.wRefRID 
	LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
	OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
				WHERE ag.wLineGrp = mclg.wLineGrp
					AND iou.wCompNo = mclg.wCompNo 
					AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg2
	WHERE 
		agiou.wOutstanding <> 0
		AND (isnull(@pCurrCode,'') = '' OR agiou.wCurrCode = @pCurrCode)
		AND (@pIsUpAgent='Y' OR (@pIsUpAgent='N' AND agiou.wMType !='CH') )
		AND NOT ((ISNULL(ag.wLineGrp,'') = 'R' OR ISNULL(ag.wLineGrp,'') = N'OW線' OR ISNULL(ag.wLineGrp,'') = 'F') AND mclg2.RowID IS NOT NULL)  --2020-06-01 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄

	-- Update related IOU Info
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid FROM arch.vwIOUTran AS vit WITH ( NOLOCK )
	)
	update r set
		r.wBorrower=ISNULL(mc.wCustCName,''),
		r.wRemark=isnull(iou.wRemark,''),
		r.wUpdBy =u.wCName
	from 
		#RtnData r
	inner join
		cteAllIOUTran iou on iou.RowID=r.wRefRID
	inner join 
		dbo.mUsr u on u.RowID=iou.wUpdBy
	left Join 
		mCustomer mc WITH (NOLOCK)  on mc.RowID = iou.wCustomerRid
	where 
		r.wMType in ('IOU','CH');

	-- Update related Special IOU Info.
	;WITH cteAllSpecialIOUTran AS (
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid FROM dbo.eSpecialIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wRemark, wUpdBy, wCustomerRid FROM arch.vwSpecialIOUTran AS vit WITH ( NOLOCK )
	)
	update r set
		r.wBorrower=ISNULL(mc.wCustCName,''),
		r.wRemark=isnull(iou.wRemark,''),
		r.wUpdBy =u.wCName
	from 
		#RtnData r
	inner join
		cteAllSpecialIOUTran iou with (nolock) on iou.RowID=r.wRefRID
	left Join 
		mCustomer mc WITH (NOLOCK)  on mc.RowID = iou.wCustomerRid
	inner join 
		dbo.mUsr u on u.RowID=iou.wUpdBy
	where 
		r.wMType in ('Y', 'F')



	--Return Data
	Select 
		wCompName
		,wCageCName
		,wRefNo		
		,wAgentCode	
		,wAgentCName
		,wCurDateTime
		,wBorrower	
		,wCurrCode	
		,wAmount	
		,wOutstanding
		,wMType		
		,wRollSource	
		,wIOUType		
		,wCreditDay		
		,wDaysPassed	
		,wRemark		
		,wUpdBy			
	from 
		#RtnData
	
	IF object_id('tempdb..#RtnData') IS NOT NULL
		DROP TABLE #RtnData
	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl
	IF object_id('tempdb..#ResultData_UpLvl_Dtl') IS NOT NULL
		DROP TABLE #ResultData_UpLvl_Dtl

END
GO
