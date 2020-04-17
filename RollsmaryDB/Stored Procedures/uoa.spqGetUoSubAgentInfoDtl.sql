SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoSubAgentInfoDtl]
(	
	--account_C2.1
	/*
		exec uoa.spqGetUoSubAgentInfoDtl '1000010180'
		exec uoa.spqGetUoSubAgentInfoDtl '1000010188'	
			
	*/
	@pAgentCodeIn varchar(14),
	@pLocation	AS VARCHAR(50) = 'macau'
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE 
        @sLast1Rolling			NUMERIC(18,4) = 0,
        @sLast2Rolling			NUMERIC(18,4) = 0,
        @sLast3Rolling			NUMERIC(18,4) = 0,
        @sIOUAmt				NUMERIC(18,4) = 0,
		@sIOUAmtDesc			VARCHAR(500),
        @sSIOUAmtF				NUMERIC(18,4) = 0,
		@sSIOUAmtFDesc			VARCHAR(500),
        @sSIOUAmtY				NUMERIC(18,4) = 0,
		@sSIOUAmtYDesc			VARCHAR(500),
        @sSIOUAmtC				NUMERIC(18,4) = 0

	DECLARE @sCompShiftDate datetime
	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	Set @sCompShiftDate = (Select max(wDate) from eCompShift Where wComplete=0)		        
    ;WITH cteLatest3Mth AS (
    	SELECT TOP 3 
        	RowId = ROW_NUMBER() OVER (ORDER BY wYear, wMonth DESC),
        	wYear, wMonth 
        FROM
        	mSettlePeriod 
        WHERE 
        	DATEADD(MONTH, -3, @sCompShiftDate) <= wStartDateTime And wStartDate <= @sCompShiftDate
        GROUP BY 
        	wYear, wMonth 
        ORDER BY 
        	wYear DESC, wMonth DESC
    )
    
    -- ROLLING
	SELECT
       	@sLast1Rolling = SUM(CASE WHEN m.RowId = 1 THEN rtd.wRollingHKD ELSE 0 END),
        @sLast2Rolling = SUM(CASE WHEN m.RowId = 2 THEN rtd.wRollingHKD ELSE 0 END),
        @sLast3Rolling = SUM(CASE WHEN m.RowId = 3 THEN rtd.wRollingHKD ELSE 0 END)
	FROM
    	eRollTran rt WITH (NOLOCK)
    INNER JOIN
       	eRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
	INNER JOIN
     	cteLatest3Mth m ON rtd.wYear = m.wYear AND rtd.wMonth = m.wMonth
	LEFT JOIN 
		mCompany mc on rt.wCompNo = mc.wCompNo
	WHERE
		rt.wAgentCodeIn = @pAgentCodeIn
	AND
		(@pLocation ='' OR wLocation = @pLocation) 
	AND 
		ISNULL(rt.wShowType,'') in ('','BX','E')

	-- IOU
	SELECT
    	@sIOUAmt = SUM(wAmountHKD - wTotSetAmtHKD)
    FROM
    	eIOUTran e
	LEFT JOIN 
		mCompany mc on e.wCompNo = mc.wCompNo
    WHERE
    	wAgentCodeIn = @pAgentCodeIn
    AND
    	e.wStatus = 'O'
    AND
    	RIGHT(wTranType, 1) = 'O'
	AND
		(@pLocation ='' OR wLocation = @pLocation)  

	-- IOU amount desc
	SELECT
		@sIOUAmtDesc = COALESCE(@sIOUAmtDesc + ';', '') + e.wCurrCode + ',' + cast(SUM(wAmountHKD - wTotSetAmtHKD) as varchar(30))    	
    FROM
    	eIOUTran e
	LEFT JOIN 
		mCompany mc on e.wCompNo = mc.wCompNo
    WHERE
    	wAgentCodeIn = @pAgentCodeIn
    AND
    	e.wStatus = 'O'
    AND
    	RIGHT(wTranType, 1) = 'O'
	AND
		(@pLocation ='' OR wLocation = @pLocation) 
	group by e.wCurrCode
    
    -- SIOU
	SELECT
    	@sSIOUAmtF = SUM(CASE WHEN wType = 'F' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END),
        @sSIOUAmtY = SUM(CASE WHEN wType = 'Y' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END),
        @sSIOUAmtC = SUM(CASE WHEN wType = 'C' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END)
    FROM
    	eSpecialIOUTran e
	LEFT JOIN 
		mCompany mc on e.wCompNo = mc.wCompNo
    WHERE
    	wAgentCodeIn = @pAgentCodeIn
    AND
    	e.wStatus = 'O'
    AND
    	RIGHT(wTranType, 1) = 'O'
	AND
		(@pLocation ='' OR wLocation = @pLocation)

	-- SIOU amount desc
	SELECT
    	@sSIOUAmtFDesc = COALESCE(@sSIOUAmtFDesc + ';', '') + e.wCurrCode + ',' + cast(SUM(CASE WHEN wType = 'F' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) as varchar(30)),
        @sSIOUAmtYDesc = COALESCE(@sSIOUAmtYDesc + ';', '') + e.wCurrCode + ',' + cast(SUM(CASE WHEN wType = 'Y' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END) as varchar(30))
    FROM
    	eSpecialIOUTran e
	LEFT JOIN 
		mCompany mc on e.wCompNo = mc.wCompNo
    WHERE
    	wAgentCodeIn = @pAgentCodeIn
    AND
    	e.wStatus = 'O'
    AND
    	RIGHT(wTranType, 1) = 'O'
	AND
		(@pLocation ='' OR wLocation = @pLocation)
	group by e.wCurrCode



	-- CREDIT
	;WITH cteAgentBal AS (
		SELECT 
        	wAgentCodeIn, 
            SUM(wStoreCashChip) AS wStoreCashChip, SUM(wMthInterestAmt) AS wMthInterestAmt,
			SUM(wCapitalAmt) AS wCapitalAmt,SUM(wYellowAmt) AS wYellowAmt
		FROM
        	mAgentBal mab
		INNER JOIN 
			mCompany mc ON mab.wCompNo = mc.wCompNo

        WHERE
        	wAgentCodeIn = @pAgentCodeIn
		AND 
			--wCurrCode = (SELECT TOP 1 wCurrCode FROM mCompany WHERE wLocation = @pLocation)
			mc.wLocation = @pLocation
        GROUP BY 
        	wAgentCodeIn
    )   

	SELECT
		a.wCName AS wAgentCName, a.wIDNo, a.wSex, a.wCreateDate,
        ISNULL(c.wCName, '') AS wNationality, 
		dbo.fnGetReformatTel(a.wTel) AS wTel, 
		dbo.fnGetReformatTel(a.wTelSMS) AS wTelSMS, 
		dbo.fnGetReformatTel(a.wTelSMS_Roll) AS wTelSMS_Roll,
        (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0)) AS wCreditAmt,
        CAST(ct.wCapitalAmt AS NUMERIC(18,4)) AS wCapitalAmt,
		ISNULL(ct.wCreditAmtYellow,0) AS wCreditAmtY,
		ISNULL(ct.wCreditAmtForeign,0) AS wCreditAmtF,
		ISNULL(ct.wCreditYellow_Type,CASE WHEN ct.wCreditAmtYellow is NULL THEN 1 ELSE 0 END) AS wCreditY_Type,
		ISNULL(ct.wCreditForeign_Type,CASE WHEN ct.wCreditAmtForeign is NULL THEN 1 ELSE 0 END) AS wCreditF_Type,
        ab.wMthInterestAmt,
        wLatest3MthRolling = @sLast1Rolling + @sLast2Rolling + @sLast3Rolling,
        wLast1Rolling = @sLast1Rolling,
        wLast2Rolling = @sLast2Rolling,
        wLast3Rolling = @sLast3Rolling,
        wIOUAmt = @sIOUAmt,
		wIOUAmtDesc = @sIOUAmtDesc,
		wSIOUAmtF = @sSIOUAmtF,
		wSIOUAmtFDesc = @sSIOUAmtFDesc,
        wSIOUAmtY = @sSIOUAmtY,
		wSIOUAmtYDesc = @sSIOUAmtYDesc,
        wSIOUAmtC = @sSIOUAmtC
	FROM
		mAgent a 
	LEFT JOIN
		mCountry c on a.wNationality=c.wCountryCode
    LEFT JOIN
    	eCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus = 'O' AND (ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0)) > 0
    LEFT JOIN
    	cteAgentBal ab ON ab.wAgentCodeIn = a.wAgentCodeIn
	WHERE
    	a.wAgentCodeIn = @pAgentCodeIn AND a.wStatus = 'A'

END



GO
