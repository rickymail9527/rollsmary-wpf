SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--select wType, * from mAgent where wAgentCode_Old like N'%16666%'

CREATE PROCEDURE  [apiGet].[UO_GetAgentMakerSummary]
(	
	/*
	Uo Apps 2015, 
	4.1   Get Agent Marker Summary
	列出戶口批額及借貸概況
	*/

	-- exec [apiGet].[UO_GetAgentMakerSummary] '1000010180'
	-- exec [apiGet].[UO_GetAgentMakerSummary] '4000029818'
	@pAgentCodeIn varchar(14)
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	declare  @sRtnLst as TABLE
	(
    	wAgentCodeIn			VARCHAR(14),						-- 戶口
		wCurrCode				VARCHAR(3),							-- 貨幣
		wCreditTotal			NUMERIC(18,4) default 0,			-- 總批額([批+U可簽]+營運+海外+股本+月息+娛樂場額+個人)
		wCredit					NUMERIC(18,4) default 0,			-- 批額([批+U可簽])
		wCreditCapital			NUMERIC(18,4) default 0,			-- U可簽額
		wCapital				NUMERIC(18,4) default 0,			-- 股本
		wCapitalF				NUMERIC(18,4) default 0,			-- 海外股本
		wMthInterest			NUMERIC(18,4) default 0,			-- 月息
		wMasterCasinoCredit		NUMERIC(18,4) default 0,			-- 娛樂場
		wCreditC				NUMERIC(18,4) default 0,			-- 個人借貸	
		wCreditO				NUMERIC(18,4) default 0,			-- 營運借貸			
		wCreditF				NUMERIC(18,4) default 0,			-- 海外借貸		
		
        wIOU					NUMERIC(18,4) default 0,			-- IOU(自己)
		wIOUDnLvl				NUMERIC(18,4) default 0,			-- 下線IOU(不包括自己)
		wIOUOverdue				NUMERIC(18,4) default 0,			-- 過期IOU(自己)
		wIOUOverdueDnLvl		NUMERIC(18,4) default 0,			-- 下線過期IOU(不包括自己)
        wIOUPenalty				NUMERIC(18,4) default 0,			-- 罰息(自己)
		wIOUPenaltyDnLvl		NUMERIC(18,4) default 0,			-- 下線罰息(不包括自己)
		wFreezeAmtTotal			NUMERIC(18,4) default 0,			-- 凍結貸款(自己+下線)
		wFreezeAmt				NUMERIC(18,4) default 0,			-- 凍結貸款(自己)
		wFreezeAmtUnderLine		NUMERIC(18,4) default 0,				-- 凍結貸款(下線不包括自己)
		wFreezePenaltyTotal		NUMERIC(18,4) default 0,			--凍結罰息(自己+下線)
		wFreezePenalty			NUMERIC(18,4) default 0,			--凍結罰息(自己)
		wFreezePenaltyUnderLine	NUMERIC(18,4) default 0				--凍結罰息(下線)
	);
	--select * from @sRtnLst
	--return
	

    DECLARE
    	@sAgentCodeIn varchar(14)

	DECLARE @sCurrLst AS TABLE
	(
		wAgentCodeIn varchar(14),
		wCurrCode VARCHAR(3)
	)
	
	DECLARE @sRtnList AS TABLE
	(
		wAgentCodeIn	VARCHAR(14), 
		wCurrCode		VARCHAR(3),
		wCreditTotal	NUMERIC(18,4),
		wCredit			NUMERIC(18,4),
		wCreditCapital  NUMERIC(18,4),
		wCapital		NUMERIC(18,4),
		wCapitalF		NUMERIC(18,4),
		wMthInterest	NUMERIC(18,4),
		wMasterCasinoCredit  NUMERIC(18,4),
		wCreditC		NUMERIC(18,4),
		wCreditO		NUMERIC(18,4),
		wCreditF		NUMERIC(18,4),		
		wIOU			NUMERIC(18,4),
		wIOUOverdue		NUMERIC(18,4),
		wIOUPenalty		NUMERIC(18,4),
		wIOUDnLvl		NUMERIC(18,4),
		wIOUOverdueDnLvl  NUMERIC(18,4),
		wIOUPenaltyDnLvl  NUMERIC(18,4)
	)
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	
	-- Check Agent Exists
	if Not Exists (Select wAgentCodeIn from mAgentBal with (nolock) where wAgentCodeIn  = @pAgentCodeIn)
	begin
		Select * from @sRtnList 
		return 
	end 

	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())

	INSERT INTO @sCurrLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('AUD'), ('KRW'), ('PHP')
	
	update @sCurrLst set wAgentCodeIn =@sAgentCodeIn 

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
	SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')
	/*SELECT * INTO #subAgentCodeIn 
    FROM 
    	mAgentLevel  
	where 
    	wLvlAgentCodeIn = @sAgentCodeIn 
	and 
    	((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) or isNull(wExpireYearMth,'') = '')
	*/
    --------------------------------------------------------------------------------------------------------------------------------
	;WITH cteCredit AS (
		SELECT 
			wAgentCodeIn,
			wCurrCode,
			isnull(wCreditAmt,0)+isnull(wCreditCapitalAmt,0) AS wCredit,	--批額(批+U可簽)			
			isnull(wCreditCapitalAmt,0) AS wCreditCapital,			--批額(U可簽額)
			isnull(wCapitalAmt,0) AS wCapital,						--批額(股本)
			isnull(wForeignCapitalAmt,0) AS wCapitalF,				--批額(海外)
			isnull(wMthInterestAmt,0) AS wMthInterest,				--批額(月息)
			isnull(wMasterCasinoCreditAmt,0) AS wMasterCasinoCredit,--批額(娛樂場額)
			isnull(wCashLoanAmt,0) AS wCreditC,						--批額(個人)
			isnull(wCreditAmtYellow,0) AS wCreditO,					--批額(營運)
			isnull(wCreditAmtForeign,0) AS wCreditF					--海外股本
		FROM 
			eCreditTran ct 
		WHERE
			wAgentCodeIn = @sAgentCodeIn 
		AND
			wStatus = 'O'
		--AND 
		--	(wCreditAmt + wCreditCapitalAmt + wCapitalAmt + wForeignCapitalAmt + 
		--	 wMthInterestAmt + wCashLoanAmt + wCreditAmtYellow + wCreditAmtForeign + wMasterCasinoCreditAmt) > 0
	),
	--------------------------------------------------------------------------------------------------------------------------------

	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	cteIOU AS
	(
    	SELECT wAgentCodeIn, wCurrCode,
				SUM(wIOU) as wIOU, SUM(wIOUOverdue) AS wIOUOverdue 
		FROM
		(
		SELECT 
			e.wAgentCodeIn AS wAgentCodeIn,
        	e.wCurrCode AS wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	eIOUTran e WITH (NOLOCK)
        WHERE
			e.wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO')
        --AND
        --	e.wStatus = 'O'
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
			e.wAgentCodeIn as wAgentCodeIn,
        	e.wCurrCode as wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO') 
		AND 
			e.wType IN ('Y','F')
        --AND
        --	wCheckOutDateTime IS NOT NULL
        --AND
        --	e.wStatus = 'O'
		AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		AND (
			(
				e.wStatus = 'O'
				OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
				)			
			)
		--and isnull(e.wBadDebt, 'N') = 'N'
		) as rn
		GROUP BY wAgentCodeIn, wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU Under (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	cteIOUDnLvl AS
	(
    	SELECT wAgentCodeIn, wCurrCode,
				SUM(wIOU) as wIOU, SUM(wIOUOverdue) AS wIOUOverdue 
		FROM
		(
		SELECT 
			e.wAgentCodeIn AS wAgentCodeIn,
        	e.wCurrCode AS wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	eIOUTran e WITH (NOLOCK)
		INNER JOIN
    		#subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
        WHERE
			e.wAgentCodeIn <> @sAgentCodeIn  
        AND
        	wTranType IN ('SO','IO','CIO')
        --AND
        --	e.wStatus = 'O'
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
			e.wAgentCodeIn as wAgentCodeIn,
        	e.wCurrCode as wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		INNER JOIN
    		#subAgentCodeIn al ON e.wAgentCodeIn = al.wAgentCodeIn
        WHERE
			e.wAgentCodeIn <> @sAgentCodeIn 
        AND
        	e.wTranType IN ('SO','IO','CIO') 
			--e.wTranType in ('SO', 'IO', 'CIO','TSO','CWO')
		AND 
			e.wType IN ('Y','F')
        --AND
        --	wCheckOutDateTime IS NOT NULL
        --AND
        --	e.wStatus = 'O'
		AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		AND (
			(
				e.wStatus = 'O'
				OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
				)			
			)
		--and isnull(e.wBadDebt, 'N') = 'N'
		) as rn
		GROUP BY wAgentCodeIn, wCurrCode
	),
	-- Header
	cteIOUDnLvlHdr as 
	( Select @sAgentCodeIn as wAgentCodeIn, 
			wCurrCode,
			SUM(wIOU) as wIOU, SUM(wIOUOverdue) AS wIOUOverdue 
			from cteIOUDnLvl
			group by wCurrCode 
	),
	--------------------------------------------------------------------------------------------------------------------------------            
    -- Get IOU Penalty
    cteIOUPenalty AS
	(
		SELECT 
			ioup.wAgentCodeIn,
			ioup.wCurrCode,
			SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty
		FROM
    		eIOUPenalty ioup WITH (NOLOCK)
		WHERE
    		wAgentCodeIn = @sAgentCodeIn
		AND
    		iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
		AND
    		ioup.wStatus = 'O'
		AND
    		ioup.wDisable_Current = 0
		AND
    		ioup.wDisable_Permanent = 0
		AND
    		wActionType = ''
		--AND 
		--	wMType = 'IOU'
		GROUP BY
			ioup.wAgentCodeIn, ioup.wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------            
    -- Get IOU Penalty Under
    cteIOUPenaltyDnLvl AS
	(
		SELECT 
			ioup.wAgentCodeIn,
			ioup.wCurrCode,
			SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty
		FROM
    		eIOUPenalty ioup WITH (NOLOCK)
		INNER JOIN
    		#subAgentCodeIn al ON ioup.wAgentCodeIn = al.wAgentCodeIn
		WHERE
    		ioup.wAgentCodeIn <> @sAgentCodeIn
		AND
    		iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
		AND
    		ioup.wStatus = 'O'
		AND
    		ioup.wDisable_Current = 0
		AND
    		ioup.wDisable_Permanent = 0
		AND
    		wActionType = ''
		--AND 
		--	wMType = 'IOU'
		GROUP BY
			ioup.wAgentCodeIn, ioup.wCurrCode
	),
	cteIOUPenaltyDnLvlHdr AS
	(Select  @sAgentCodeIn as wAgentCodeIn, 
				wCurrCode,
				SUM(wIOUPenalty) as wIOUPenalty
		from cteIOUPenaltyDnLvl
		group by wCurrCode 
	),
	-- Get Freeze IOU
	cteFreezeIOU AS (
		/*
			SELECT
			wAgentCodeIn = al.wLvlAgentCodeIn,
			ab.wCurrCode, 
			wFreezeAmtTotal=isnull(SUM(ab.wFreezeAmt),0),
			wFreezeAmt=isnull(SUM(CASE WHEN ab.wAgentCodeIn = al.wLvlAgentCodeIn THEN ab.wFreezeAmt END),0),
			wFreezeAmtUnderLine=isnull(SUM(CASE WHEN ab.wAgentCodeIn != al.wLvlAgentCodeIn THEN ab.wFreezeAmt END),0)	   
		FROM 
			dbo.mAgentBal ab WITH (NOLOCK)
		INNER JOIN
			dbo.mAgentLevel al ON ab.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN
			dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ab.wCurrCode = cur.wCurr
		WHERE
			al.wLvlAgentCodeIn = @sAgentCodeIn
		AND
			al.wExpireYearMth = ''
		group by al.wLvlAgentCodeIn, ab.wCurrCode
		*/
		SELECT 			
			crf.wAgentCodeIn,
			crf.wCurrCode,
			wFreezeAmtTotal=isnull(SUM(crf.wFreezeAmt - crf.wSettleAmt),0),
			wFreezeAmt = isnull(SUM((case when crf.wIOUAgentCodeIn=crf.wAgentCodeIn then (crf.wFreezeAmt - crf.wSettleAmt) else 0 end)),0),
			wFreezeAmtUnderLine = isnull(SUM((case when crf.wIOUAgentCodeIn!=crf.wAgentCodeIn then (crf.wFreezeAmt - crf.wSettleAmt) else 0 end)),0)
		FROM 
			dbo.eCapitalTranFreezeDtl crf
		WHERE
			crf.wAgentCodeIn = @sAgentCodeIn			
		group by 
			crf.wAgentCodeIn, crf.wCurrCode	
	),
	cteFreezePenalty AS(
		SELECT 
		wAgentCodeIn   = @pAgentCodeIn,
		wCurrCode =		eipadt.wCurrCode,
		wFreezePenalty = SUM(IIF(eipadt.wAgentCodeIn = @pAgentCodeIn,wAmount,0)),
		wFreezePenaltyUnderLine = SUM(IIF(eipadt.wAgentCodeIn=@pAgentCodeIn,0,wAmount)),
		wFreezePenaltyTotal =  SUM(IIF(eipadt.wAgentCodeIn = @pAgentCodeIn,wAmount,0))+  SUM(IIF(eipadt.wAgentCodeIn=@pAgentCodeIn,0,wAmount))
		FROM dbo.eIOUPenaltyAgentDtlTran AS eipadt
		INNER JOIN #subAgentCodeIn AS saci ON saci.wAgentCodeIn = eipadt.wAgentCodeIn
		GROUP BY eipadt.wCurrCode
	)
	--------------------------------------------------------------------------------------------------------------------------------

	SELECT ISNULL(wAgentCodeIn, @sAgentCodeIn) AS wAgentCodeIn, 
		rn.wCurrCode,
		ISNULL(wCreditTotal,0) AS wCreditTotal,
		ISNULL(wCredit, 0) AS wCredit,
		ISNULL(wCreditCapital, 0) AS wCreditCapital,
		ISNULL(wCapital, 0)+ISNULL(wCapitalF,0) AS wCapital,
		ISNULL(wCapitalF, 0) AS wCapitalF,
		ISNULL(wMthInterest, 0) AS wMthInterest,
		ISNULL(wMasterCasinoCredit, 0) AS wMasterCasinoCredit,
		ISNULL(wCreditC, 0) AS wCreditC,
		ISNULL(wCreditO, 0) AS wCreditO,
		ISNULL(wCreditF, 0) AS wCreditF,		
		ISNULL(wIOU, 0) AS wIOU,
		ISNULL(wIOUOverdue, 0) AS wIOUOverdue,
		ISNULL(wIOUPenalty, 0) AS wIOUPenalty,
		ISNULL(wIOUDnLvl, 0) AS wIOUDnLvl,
		ISNULL(wIOUOverdueDnLvl, 0) AS wIOUOverdueDnLvl,
		ISNULL(wIOUPenaltyDnLvl, 0) AS wIOUPenaltyDnLvl,
		ISNULL(wFreezeAmtTotal, 0) AS wFreezeAmtTotal,
		ISNULL(wFreezeAmt, 0) AS wFreezeAmt,
		ISNULL(wFreezeAmtUnderLine, 0) AS wFreezeAmtUnderLine,
		ISNULL(rn.wFreezePenaltyTotal,0) AS wFreezePenaltyTotal,
		ISNULL(rn.wFreezePenalty,0) AS wFreezePenalty,
		ISNULL(rn.wFreezePenaltyUnderLine,0) AS wFreezePenaltyUnderLine
	FROM
	(
		SELECT	
			i.wAgentCodeIn, 
			cl.wCurrCode,
			--i.wCurrCode, 
			(c.wCredit+ c.wCapital+ c.wCapitalF+c.wMthInterest+c.wMasterCasinoCredit+ c.wCreditC+ c.wCreditO ) as wCreditTotal,
			c.wCredit, c.wCreditCapital, c.wCapital, c.wCapitalF, c.wMthInterest, 
			c.wCreditC, c.wCreditO, c.wCreditF, c.wMasterCasinoCredit,			
			i.wIOU, id.wIOU AS wIOUDnLvl, 
			i.wIOUOverdue, id.wIOUOverdue AS wIOUOverdueDnLvl, 
			ip.wIOUPenalty, ipd.wIOUPenalty AS wIOUPenaltyDnLvl,
			freeze.wFreezeAmtTotal, freeze.wFreezeAmt, freeze.wFreezeAmtUnderLine,
			freezepenalty.wFreezePenaltyTotal,freezepenalty.wFreezePenalty,freezepenalty.wFreezePenaltyUnderLine
		FROM @sCurrLst cl 
			left join cteCredit AS c on c.wCurrCode =cl.wCurrCode and c.wAgentCodeIn =cl.wAgentCodeIn 
			LEFT JOIN cteIOU AS i ON cl.wAgentCodeIn = i.wAgentCodeIn AND cl.wCurrCode = i.wCurrCode 
			LEFT JOIN cteIOUDnLvlHdr AS id ON cl.wAgentCodeIn = id.wAgentCodeIn AND cl.wCurrCode = id.wCurrCode
			LEFT JOIN cteIOUPenalty AS ip ON cl.wAgentCodeIn = ip.wAgentCodeIn and cl.wCurrCode = ip.wCurrCode
			LEFT JOIN cteIOUPenaltyDnLvlHdr as ipd ON cl.wAgentCodeIn = ipd.wAgentCodeIn and cl.wCurrCode = ipd.wCurrCode
			LEFT JOIN cteFreezeIOU as freeze ON cl.wAgentCodeIn = freeze.wAgentCodeIn and cl.wCurrCode = freeze.wCurrCode
			LEFT JOIN cteFreezePenalty AS freezepenalty ON freezepenalty.wAgentCodeIn = cl.wAgentCodeIn AND freezepenalty.wCurrCode = cl.wCurrCode

	) rn
	--RIGHT JOIN
	--	@sCurrLst cl ON rn.wCurrCode = cl.wCurrCode

END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentMakerSummary] TO [ITUserSU]
GO
