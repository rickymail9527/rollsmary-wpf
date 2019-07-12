SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByAgentCode_WebApi]
(
	/*
		exec spq.GetAgentByAgentCode '', 'AAV616', '', 0, 0
		exec spq.GetAgentByAgentCode '', '0011', '', 0, 0
		exec spq.GetAgentByAgentCode '', '001組 1', '', 0, 0
		exec spq.GetAgentByAgentCode '', '001組 1671Y', '', 0, 0,'Y'
		exec spq.GetAgentByAgentCode '', '', '1000031203', 33, 0,'I','manila'
	*/
	@pLineGrp AS		NVARCHAR(10),
    @pAgentCode AS		NVARCHAR(20),
    @pAgentCodeIn AS	VARCHAR(14),
    @pCompNo AS			INT = 0,
    @pUserRid AS		BIGINT = 0,
	@pIncludeTerminate	VARCHAR='',
	@pLocation			VARCHAR(50)='macau'

)
AS
BEGIN
SET NOCOUNT ON
	SET @pCompNo = ISNULL(@pCompNo, 0); -- 如果不加，则ISNULL(wForCompNo, @pCompNo) = @pCompNo在pCompNo = NULL的情况下不成立
	IF (@pAgentCode != '' AND @pAgentCodeIn = '')
	BEGIN
		-- PRINT @pAgentCode;		
		SELECT TOP 1 @pAgentCodeIn = wAgentCodeIn FROM mAgent 
				WHERE (@pIncludeTerminate!='' OR wStatus='A') AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) 
						And wType Not In ('AUTH')
	END	
	PRINT @pAgentCodeIn;

	DECLARE
		@sUserDept AS	VARCHAR(15) = ''

	SELECT @sUserDept = wDept FROM mUsr WHERE RowID = @pUserRid

	;WITH cteChipBBal AS (
		SELECT 
    		SUM(ab.wStoreCashChip) AS wStoreCashChip, 
            SUM(ab.wMthInterestAmt) AS wMthInterestAmt
		FROM
    		mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	mCompany mc ON ab.wCompNo = mc.wCompNo
		WHERE
    		ab.wAgentCodeIn = @pAgentCodeIn 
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
    		mAgentRemarkHis arh WITH (NOLOCK)
		WHERE
    		wAgentCodeIn = @pAgentCodeIn
		AND
    		ISNULL(arh.wExpireDatetime, '9999-12-31') >= GETDATE()
  --	AND
  --  		ISNULL(wForCompNo, @pCompNo) = @pCompNo
		AND
    		(wLocation = '' OR ',' + wLocation + ',' LIKE '%,' + @sUserDept + ',%')
	),
    cteMLookup AS (
    	SELECT 
        	* 
        FROM 
        	mLookup lu WITH (NOLOCK)
        WHERE 
        	wType IN ('AGENTLEVEL', 'AGENTTYPE')
        AND 
        	(lu.wUserLineGrp IS NULL OR lu.wUserLineGrp = @pLineGrp) 
        AND 
        	lu.wActive = 'Y'
    ),
	cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wStatus, wCapitalAmt, wCreditDay, wCreditAmt, wPercent FROM dbo.eCreditTran AS ect WITH (nolock)
		--UNION ALL
		--SELECT RowID, wAgentCodeIn, wStatus, wCapitalAmt, wCreditDay, wCreditAmt, wPercent FROM arch.vwCreditTran AS vct WITH (nolock)
	)

	SELECT 
		a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, a.wAgentCode, a.wAgentCodeIn, a.wAgentCode_Src, (CASE WHEN (a.wAgentCode_Old = '') THEN a.wAgentCode ELSE a.wAgentCode_Old END) AS wAgentCode_Old, 
		a.wAgentCode_Display, a.wShareGrp,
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
		arh.wHighImportance ,
        arh.wLowImportance,
		a.wEliteMember AS wEliteMember,
		a.wNationality
	FROM
		mAgent a WITH (NOLOCK)
	LEFT JOIN
		cteAllCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus='O'
	LEFT JOIN
		mAgentCard ac WITH (NOLOCK) ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType ='30'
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
		a.wAgentCodeIn = @pAgentCodeIn
	AND
		(@pIncludeTerminate='T' OR a.wStatus='A' OR a.wStatus = @pIncludeTerminate)
	AND
		a.wType IN ('AGENT','STORE','STOREC')

END




GO
