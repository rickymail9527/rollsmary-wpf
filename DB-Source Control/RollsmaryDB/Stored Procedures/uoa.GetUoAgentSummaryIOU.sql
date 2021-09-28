SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [uoa].[GetUoAgentSummaryIOU]
(	
	/*
	Uo Apps 2015, 
	4.1   Get Agent Marker Summary
	列出戶口批額及借貸概況
	*/

	-- exec uoa.GetUoAgentSummaryIOU '1000010180'
	-- exec uoa.GetUoAgentSummaryIOU '1000031235'
	@pAgentCodeIn varchar(14)
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
/*
	declare  @sRtnLst as TABLE
	(
    	wAgentCodeIn			VARCHAR(14),						-- 戶口
		wCurrCode				VARCHAR(3),							-- 貨幣

		wCredit					NUMERIC(18,4) default 0,			-- 批額
		wCreditCapital			NUMERIC(18,4) default 0,			-- U可簽額
		wCapital				NUMERIC(18,4) default 0,			-- 股本
		wCapitalF				NUMERIC(18,4) default 0,			-- 海外股本
		wMthInterest			NUMERIC(18,4) default 0,			-- 月息
		wCreditC				NUMERIC(18,4) default 0,			-- 個人借貸	
		wCreditO				NUMERIC(18,4) default 0,			-- 營運借貸			
		wCreditF				NUMERIC(18,4) default 0,			-- 海外借貸
		wMasterCasinoCredit		NUMERIC(18,4) default 0,			-- 娛樂場
		
        wIOU					NUMERIC(18,4) default 0,			-- IOU(自己)
		wIOUDnLvl				NUMERIC(18,4) default 0,			-- 下線IOU(不包括自己)
		wIOUOverdue				NUMERIC(18,4) default 0,			-- 過期IOU(自己)
		wIOUOverdueDnLvl		NUMERIC(18,4) default 0,			-- 下線過期IOU(不包括自己)
        wIOUPenalty				NUMERIC(18,4) default 0,			-- 罰息(自己)
		wIOUPenaltyDnLvl		NUMERIC(18,4) default 0				-- 下線罰息(不包括自己)
	);
	select * from @sRtnLst
	return
*/

    DECLARE
    	@sAgentCodeIn varchar(14)

	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
	)
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	
	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())

	INSERT INTO @sCurrLst VALUES ('HKD'), ('RMB'), ('AUD')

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
	SELECT * INTO #subAgentCodeIn FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')
    --------------------------------------------------------------------------------------------------------------------------------
	;WITH cteCredit AS (
		SELECT 
			wAgentCodeIn,
			wCurrCode,
			wCreditAmt AS wCredit,
			wCreditCapitalAmt AS wCreditCapital,
			wCapitalAmt AS wCapital,
			wForeignCapitalAmt AS wCapitalF,
			wMthInterestAmt AS wMthInterest,
			wCashLoanAmt AS wCreditC,
			wCreditAmtYellow AS wCreditO,
			wCreditAmtForeign AS wCreditF,
			wMasterCasinoCreditAmt AS wMasterCasinoCredit
		FROM 
			eCreditTran ct 
		WHERE
			wAgentCodeIn = @sAgentCodeIn 
		AND
			wStatus = 'O'
		AND 
			(wCreditAmt + wCreditCapitalAmt + wCapitalAmt + wForeignCapitalAmt + 
			 wMthInterestAmt + wCashLoanAmt + wCreditAmtYellow + wCreditAmtForeign + wMasterCasinoCreditAmt) > 0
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
        AND
        	e.wStatus = 'O'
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
			wType IN ('Y','F')
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	e.wStatus = 'O'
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
        AND
        	e.wStatus = 'O'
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
        	wTranType IN ('SO','IO','CIO') 
		AND 
			wType IN ('Y','F')
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	e.wStatus = 'O'
		) as rn
		GROUP BY wAgentCodeIn, wCurrCode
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
		AND 
			wMType = 'IOU'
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
		AND 
			wMType = 'IOU'
		GROUP BY
			ioup.wAgentCodeIn, ioup.wCurrCode
	)
	--------------------------------------------------------------------------------------------------------------------------------

	SELECT ISNULL(wAgentCodeIn, @sAgentCodeIn) AS wAgentCodeIn, 
		cl.wCurrCode,
		ISNULL(wCredit, 0) AS wCredit,
		ISNULL(wCreditCapital, 0) AS wCreditCapital,
		ISNULL(wCapital, 0) AS wCapital,
		ISNULL(wCapitalF, 0) AS wCapitalF,
		ISNULL(wMthInterest, 0) AS wMthInterest,
		ISNULL(wCreditC, 0) AS wCreditC,
		ISNULL(wCreditO, 0) AS wCreditO,
		ISNULL(wCreditF, 0) AS wCreditF,
		ISNULL(wMasterCasinoCredit, 0) AS wMasterCasinoCredit,
		ISNULL(wIOU, 0) AS wIOU,
		ISNULL(wIOUOverdue, 0) AS wIOUOverdue,
		ISNULL(wIOUPenalty, 0) AS wIOUPenalty,
		ISNULL(wIOUDnLvl, 0) AS wIOUDnLvl,
		ISNULL(wIOUOverdueDnLvl, 0) AS wIOUOverdueDnLvl,
		ISNULL(wIOUPenaltyDnLvl, 0) AS wIOUPenaltyDnLvl
	FROM
	(
		SELECT	
			i.wAgentCodeIn, i.wCurrCode, 
			c.wCredit, c.wCreditCapital, c.wCapital, c.wCapitalF, c.wMthInterest, 
			c.wCreditC, c.wCreditO, c.wCreditF, c.wMasterCasinoCredit,
			i.wIOU, id.wIOU AS wIOUDnLvl, 
			i.wIOUOverdue, id.wIOUOverdue AS wIOUOverdueDnLvl, 
			ip.wIOUPenalty, ipd.wIOUPenalty AS wIOUPenaltyDnLvl
		FROM 
			cteCredit AS c
			LEFT JOIN cteIOU AS i ON c.wAgentCodeIn = i.wAgentCodeIn AND c.wCurrCode = i.wCurrCode 
			LEFT JOIN cteIOUDnLvl AS id ON c.wAgentCodeIn = id.wAgentCodeIn AND c.wCurrCode = id.wCurrCode
			LEFT JOIN cteIOUPenalty AS ip ON c.wAgentCodeIn = ip.wAgentCodeIn and c.wCurrCode = ip.wCurrCode
			LEFT JOIN cteIOUPenaltyDnLvl as ipd ON c.wAgentCodeIn = ipd.wAgentCodeIn and c.wCurrCode = ipd.wCurrCode

	) rn
	RIGHT JOIN
		@sCurrLst cl ON rn.wCurrCode = cl.wCurrCode

END
GO
