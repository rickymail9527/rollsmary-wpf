SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAccountTypeByAgentCode]
(
	/*
		exec spqGetAgentByAgentCode '', 'AAV616', '', 0, 0
		exec spqGetAgentByAgentCode '', '0011', '', 0, 0
		exec spqGetAgentByAgentCode '', '001組 1', '', 0, 0
		exec spqGetAgentByAgentCode '', '001組 1671Y', '', 0, 0,'Y'
		exec spqGetAgentByAgentCode '', '001組 1', '', 0, 0,''
	*/
	@pLineGrp AS		NVARCHAR(10),
    @pAgentCode AS		NVARCHAR(20),
    @pAgentCodeIn AS	VARCHAR(15),
    @pCompNo AS			INT = 0,
    @pUserRid AS		BIGINT = 0,
	@pIncludeTerminate	VARCHAR='',
	@pLocation			VARCHAR(50)='macau',
	@pRtnAccountType    VARCHAR(10) OUTPUT,
	@pCapitalAmt		numeric(18,4) OUTPUT
)
AS
BEGIN
SET NOCOUNT ON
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
		AND
    		ISNULL(wForCompNo, @pCompNo) = @pCompNo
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
		SELECT RowID, wAgentCodeIn, wStatus, wCapitalAmt FROM dbo.eCreditTran AS ect WITH (nolock)
		--UNION ALL
		--SELECT RowID, wAgentCodeIn, wStatus, wCapitalAmt FROM arch.vwCreditTran AS vct WITH (nolock)
	)

	SELECT TOP 1
		@pRtnAccountType = a.wAccountType, @pCapitalAmt = ct.wCapitalAmt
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
		(@pIncludeTerminate!='' OR a.wStatus='A')
	AND
		a.wType IN ('AGENT','STORE','STOREC')
	
END




GO
