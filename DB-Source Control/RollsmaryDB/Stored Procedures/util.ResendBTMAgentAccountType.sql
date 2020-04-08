SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[ResendBTMAgentAccountType]
(
	--Example: EXEC util.ResendBTMAgentAccountType @pAgentCodeCVS = '001組 9999,001組 2'
	@pAgentCodeCVS			AS NVARCHAR(4000)
)
AS
BEGIN
	SET NOCOUNT ON;
        
    DECLARE 
    	@sURLBTM			NVARCHAR(4000),
        @sAPILogRtnCode		INT,
        @sAPILogErrMsg		NVARCHAR(MAX),
        @sAgentCodeIn		NVARCHAR(36),
        @sPostData			NVARCHAR(MAX)
    
    
	SELECT @sURLBTM = wValue FROM mSysTable WHERE wItemCode = 'URL_BTM_AGENT_ACCOUNT_TYPE';
	/*
	WITH cteExcludeLineGrp AS (
		SELECT wLineGrp = CAST(wLineGrp AS VARCHAR(10)) FROM dbo.mCompanyLineGrp WHERE wLineGrp != '' AND wExpireYearMth = '' GROUP BY wLineGrp
	)
    SELECT
    	wAgentCodeIn,
    	wPostData = CONCAT('system_id=ACSRollex&license_key=42e1b32782cf58bc453499d5177c6c7d&FromSQL=1&agent_code_id=', wAgentCodeIn,'&agent_code=', wAgentCode, '&new_level=', wAccountType, '&old_level=', wAccountType)
    FROM
    	mAgent a
	LEFT JOIN
		cteExcludeLineGrp lg ON a.wLineGrp = lg.wLineGrp
    WHERE
    	wType = 'AGENT'
    AND
    	((@pAgentCodeCVS = '' AND wStatus IN ('A', 'I') AND lg.wLineGrp IS NULL) OR wAgentCode IN (SELECT item FROM dbo.fnSplit(@pAgentCodeCVS, ',')))
	*/

    
    DECLARE sCur CURSOR FOR 
	WITH cteExcludeLineGrp AS (
		SELECT wLineGrp = CAST(wLineGrp AS VARCHAR(10)) FROM dbo.mCompanyLineGrp WHERE wLineGrp != '' AND wExpireYearMth = '' GROUP BY wLineGrp
	)
    SELECT
    	wAgentCodeIn,
    	wPostData = CONCAT('system_id=ACSRollex&license_key=42e1b32782cf58bc453499d5177c6c7d&FromSQL=1&agent_code_id=', wAgentCodeIn,'&agent_code=', wAgentCode, '&new_level=', wAccountType, '&old_level=', wAccountType)
    FROM
    	mAgent a
	LEFT JOIN
		cteExcludeLineGrp lg ON a.wLineGrp = lg.wLineGrp
    WHERE
    	wType = 'AGENT'
    AND
    	((@pAgentCodeCVS = '' AND wStatus IN ('A', 'I') AND lg.wLineGrp IS NULL) OR wAgentCode IN (SELECT item FROM dbo.fnSplit(@pAgentCodeCVS, ',')))
    
    OPEN sCur
    FETCH NEXT FROM sCur INTO @sAgentCodeIn, @sPostData
	WHILE @@FETCH_STATUS = 0 BEGIN        
		-- BTM Card
		-- UAT &license_key=testing123456
		-- LIVE &license_key=42e1b32782cf58bc453499d5177c6c7d
        -- PRINT CONCAT('SYNC: ', @sAgentCodeIn);
        
        EXEC [spa].[WriteApiLog]
			@pCompNo = 10,
			@pApiName = N'BTMAgentAccType',
			@pQueryStr = @sURLBTM,
			@pPostData = @sPostData,
			@pTranType = 'O',
			@pSrc = 'Resync',
			@pResponse = N'',
			@pFailCnt = 0,
			@pReferRID = @sAgentCodeIn,
			@pStatus = 'O',
			@pActionDt = NULL,
			@pType = '',
			@pRtnCode = @sAPILogRtnCode OUTPUT,
			@pErrMsg = @sAPILogErrMsg OUTPUT
    	FETCH NEXT FROM sCur INTO @sAgentCodeIn, @sPostData
    END
    
    CLOSE sCur
    DEALLOCATE sCur;
    
END


GO
