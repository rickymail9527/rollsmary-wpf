SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- [spq].[GetRollingDaily_FilterList] '',''
CREATE PROCEDURE [spq].[GetRollingDaily_FilterList]
(
	@pLineGrp AS		NVARCHAR(10),
	@pLocation			VARCHAR(50)
)
AS
BEGIN
	DECLARE 
			@dCompNo	  AS INT = 0;

	DECLARE @dAgentCodeInLst AS TABLE(
		wAgentCodeIn VARCHAR(14)
	);

	DECLARE	@dList TABLE
	(
		RowId int,
		item varchar(8000)
	)
	
			
	DECLARE @_filterStr AS VARCHAR(8000);
	SELECT @_filterStr = wValue FROM mSysTable WHERE wItemCode = 'ROLLDAILY_FILTER'
	INSERT INTO @dList
	SELECT * FROM
	dbo.fnSplit(@_filterStr,',');

	-- SELECT * FROM @dList
	
		-- PRINT @pAgentCode;	
	INSERT INTO @dAgentCodeInLst
	SELECT  wAgentCodeIn FROM dbo.mAgent WITH (NOLOCK)
		WHERE wStatus='A' 
		--AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) 
		AND (EXISTS(SELECT * FROM @dList WHERE item IN (wAgentCode, wAgentCode_Old, wAgentCode_Src)))
		And wType Not In ('AUTH')


	DECLARE
		@sUserDept AS	VARCHAR(15) = '';
    
	SELECT @sUserDept = wDept FROM mUsr WHERE RowID = 0

	;WITH cteChipBBal AS (
		SELECT 
    		SUM(ab.wStoreCashChip) AS wStoreCashChip, 
            SUM(ab.wMthInterestAmt) AS wMthInterestAmt
		FROM
    		dbo.mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	dbo.mCompany mc WITH (NOLOCK) ON ab.wCompNo = mc.wCompNo
		WHERE
    		--ab.wAgentCodeIn = @dAgentCodeIn 
			EXISTS(SELECT * FROM @dAgentCodeInLst d WHERE ab.wAgentCodeIn = d.wAgentCodeIn)
		AND
			ab.wCurrCode  = (SELECT TOP 1 wCurrCode FROM mCompany WHERE wLocation = @pLocation)
		AND
			mc.wLocation = @pLocation
	),
	cteAgentRemark AS (
		SELECT
    		SUM(CASE WHEN wImportance >= 5 THEN 1 ELSE 0 END) AS wHighImportance,
			SUM(CASE WHEN wImportance < 5 THEN 1 ELSE 0 END) AS wLowImportance
		FROM
    		dbo.mAgentRemarkHis arh WITH (NOLOCK)
		WHERE
    		--wAgentCodeIn = @dAgentCodeIn
			EXISTS(SELECT * FROM @dAgentCodeInLst d WHERE arh.wAgentCodeIn = d.wAgentCodeIn)
		AND
    		ISNULL(arh.wExpireDatetime, '9999-12-31') >= GETDATE()
		AND
    		ISNULL(wForCompNo, @dCompNo) = @dCompNo
		AND
    		(wLocation = '' OR ',' + wLocation + ',' LIKE '%,' + @sUserDept + ',%')
	),
    cteMLookup AS (
    	SELECT 
        	* 
        FROM 
        	dbo.mLookup lu WITH (NOLOCK)
        WHERE 
        	wType IN ('AGENTLEVEL', 'AGENTTYPE')
        AND 
        	(lu.wUserLineGrp IS NULL OR lu.wUserLineGrp = @pLineGrp) 
        AND 
        	lu.wActive = 'Y'
    ),
	cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wCreditDay, wCreditAmt, wCapitalAmt, wPercent, wStatus, wForeignCapitalAmt, wFxRate FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCurrCode, wCreditDay, wCreditAmt, wCapitalAmt, wPercent, wStatus, wForeignCapitalAmt, wFxRate FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteCreateTran AS (
		SELECT 
			ct.wAgentCodeIn,
        	SUM(CASE WHEN wCurrCode = 'HKD' THEN wCreditDay ELSE 0 END) AS wCreditDay,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCreditAmt ELSE 0 END) AS wCreditAmt,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN wForeignCapitalAmt * ct.wFxRate ELSE 0 END) AS wCapitalAmt,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wPercent ELSE 0 END) AS wPercent
        FROM 
        	cteAllCreditTran ct WITH (NOLOCK)
        WHERE 
        	ct.wStatus='O'
		GROUP BY 
			ct.wAgentCodeIn
	)
	SELECT 
		a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, a.wAgentCode, a.wAgentCodeIn, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wShareGrp,
		a.wRelateAgentCodeIn, a.wUpLvlAgentCodeIn, a.wAgentLevel, 
		a.wCName, a.wEName, a.wSex, a.wLang1, a.wAccountType, a.wCreateDate, a.wLineGrp, a.wStatus, a.wCurAgentCodeIn, a.wType, a.wWrittenLang,
		a.wStoreLock, a.wStoreNegative, wStoreNegativeAmt = ISNULL(a.wStoreNegativeAmt, 0), 
        a.wSmsSingleRoom, wAgentType = luAT.wTitle,
		a.wIDNo, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wTelSMS_Exp, 
        a.wIVRPwd, a.wNoIVR,
        wLevelType = luAL.wTitle,
		ct.wCreditDay, CONVERT(NUMERIC(18,4), ct.wCreditAmt) AS wCreditAmt, ct.wCapitalAmt, ct.wPercent,
		ac.wCardNo as wCardNo,
		ab.wStoreCashChip AS wGrpTotAmt_Cash, ab.wMthInterestAmt AS wMthInterestAmt, 
		arh.*,
		a.wEliteMember AS wEliteMember
	FROM
		dbo.mAgent a WITH (NOLOCK)
	LEFT JOIN
		cteCreateTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
	LEFT JOIN
		dbo.mAgentCard ac WITH (NOLOCK) ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType ='30'
    LEFT JOIN
    	cteMLookup luAL ON luAL.wType = 'AGENTLEVEL' AND luAL.wCode = a.wLevelType
    LEFT JOIN
    	cteMLookup luAT ON luAT.wType = 'AGENTTYPE' AND luAT.wCode = a.wLevelType	
	CROSS JOIN
		cteChipBBal AS ab
	CROSS JOIN
		cteAgentRemark arh
	WHERE
		(@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
	AND
		-- a.wAgentCodeIn = @dAgentCodeIn
		EXISTS(SELECT * FROM @dAgentCodeInLst d WHERE a.wAgentCodeIn = d.wAgentCodeIn)
	AND
		a.wStatus='A'
	AND
		a.wType IN ('AGENT','STORE','STOREC')
END

GO
