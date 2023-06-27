SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [mtb].[GetSMSTelbTranManage]
(
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
    @pRowID AS BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

	 /*
	 DECLARE @sRtn TABLE
    (
        RowID				BIGINT,
		FundInCount			INT,
		TelebetTranDtlType	VARCHAR(15),
		AgentWrittenLang	VARCHAR(50),
		AdmissionID			BIGINT,
		AgentIdentity		VARCHAR(20),
		AgentType			NVARCHAR(50),
		AgentCodeIn			VARCHAR(14),
		AgentCName			NVARCHAR(50),
		AgentEName			NVARCHAR(40),
		AgentCode_Display	NVARCHAR(30),
		AgentNickName		NVARCHAR(40),
		AppliedBy			NVARCHAR(50),
		WinLossAmt			NUMERIC(18,4),
		RollingAmt			NUMERIC(18,4),
		CustCurTableBalAmt	NUMERIC(18,4),
		TipsAmt				NUMERIC(18,4),
		CurrCode			VARCHAR(3),
		Ratio				NUMERIC(18,4),
		CustCName			NVARCHAR(30),
		CustEName			NVARCHAR(40),
		Country				NVARCHAR(100),
        Province			NVARCHAR(20),
        City				NVARCHAR(20),
        County				NVARCHAR(20),
		LevelType			NVARCHAR(15),
		StartDT				DATETIME2(7),
		EndDT				DATETIME2(7),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		UsrID				VARCHAR(15),
		IsShare				VARCHAR(1)
    );

    SELECT *
    FROM @sRtn AS sr;
    RETURN;
	--*/

	DECLARE @sFundInCount INT 
	DECLARE @sTelebetTranDtlType VARCHAR(15),
			@sAgentWrittenLang VARCHAR(50) = '',
			@sAdmissionID BIGINT,
			@sAgentIdentity VARCHAR(20),
			@sAgentType NVARCHAR(50),
			@sAgentCodeIn VARCHAR(14),
			@sAgentCName NVARCHAR(50),
			@sAgentEName NVARCHAR(40),
			@sAgentCode_Display NVARCHAR(30),
			@sAgentNickName NVARCHAR(40),
			@sAppliedBy NVARCHAR(50),
			@sWinLossAmt NUMERIC(18,4) = 0,
			@sRollingAmt NUMERIC(18,4) = 0,
			@sCustCurTableBalAmt NUMERIC(18,4) = 0,
			@sTipsAmt NUMERIC(18,4) = 0,
			@sCurrCode VARCHAR(3),
			@sRatio NUMERIC(18,4),
			@sCustCName NVARCHAR(30),
			@sCustEName NVARCHAR(40),
			@sCountry NVARCHAR(100),
            @sProvince NVARCHAR(20),
            @sCity NVARCHAR(20),
            @sCounty NVARCHAR(20),
			@sLevelType NVARCHAR(15),
			@sStartDT DATETIME2(7),
			@sEndDT DATETIME2(7),
			@sIsShare VARCHAR(1) = 'N',
			@sAccountType VARCHAR(15),
			@sCompName NVARCHAR(30)


	SELECT @sTelebetTranDtlType = ttd.ActionType , @sAgentCodeIn = tt.AgentCodeIn, @sAdmissionID = tt.AdmissionID, @sCurrCode = tt.CurrCode
	FROM dbo.TelebetTranDtl AS ttd 
	INNER JOIN dbo.TelebetTran AS tt ON ttd.AdmissionID = tt.AdmissionID
	WHERE ttd.RowID = @pRowID

	IF(@sTelebetTranDtlType IN ('FUND_IN','FUND_IN_REQUEST','TRANSFER_FUND_IN')) BEGIN
		SELECT @sFundInCount = COUNT(1) FROM dbo.TelebetTranDtl AS ttd
		INNER JOIN dbo.TelebetTranDtl AS ttd2 ON ttd2.AdmissionID = ttd.AdmissionID AND ttd2.SysStatus = 'C' AND ttd2.ActionType IN ('FUND_IN','FUND_IN_REQUEST','TRANSFER_FUND_IN')
		WHERE ttd.RowID = @pRowID AND ttd.SysStatus = 'C'
	END

	 SELECT @sAgentIdentity = ai.wAgentIdentity,
           @sAgentType     = (CASE WHEN ai.wIsCapital = 'Y' THEN 'AGENT' ELSE @sAgentType END)
    FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

	SELECT @sAgentCName = ma.wCName, 
		   @sAgentEName = ma.wEName,
		   @sAgentCode_Display = ma.wAgentCode_Display,
		   @sAgentCodeIn = ma.wAgentCodeIn,
		   @sAgentNickName = ma.wNickName, 
		   @sLevelType = ISNULL(mla.wTitle, ''),
		   @sCountry = mc.wCName,
           @sProvince = mcd.wCName + mcd.wCSuffix,
           @sCity = mcd2.wCName + mcd2.wCSuffix,
           @sCounty = mcd3.wCName + mcd3.wCSuffix,
		   @sAgentWrittenLang      = ma.wWrittenLang,
		   @sAccountType = ma.wAccountType
	FROM RollsMary.dbo.mAgent AS ma 
	LEFT JOIN Rollsmary.dbo.mAgentExt   AS mae
        ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN Rollsmary.dbo.mLookUp     AS mla
        ON ma.wLevelType = mla.wCode
           AND mla.wType = 'AGENTLEVEL'
	LEFT JOIN Rollsmary.dbo.mLookUp     AS mlb
        ON ma.wAppliedBy = mlb.wCode
           AND mlb.wType = 'ACCT_APPLIEDBY'
	LEFT JOIN Rollsmary.dbo.mCountry    AS mc
        ON mc.wCountryCode = ma.wNationality
    LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd
        ON mcd.wCountryDtlCode = mae.wProvinceCode
    LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd2
        ON mcd2.wCountryDtlCode = mae.wCityCode
    LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd3
        ON mcd3.wCountryDtlCode = mae.wCountyCode
	WHERE ma.wAgentCodeIn = @sAgentCodeIn

	IF	EXISTS (
		SELECT 1 
		FROM RollsMary.dbo.mAgent ma
		WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn
		AND ma.wType = 'AUTH' 
		AND ma.wAuthIdentity = 'MDBOSS'
		AND ma.wStatus = 'A'
	)
	BEGIN
		SELECT 
			@sCountry = mc.wCName,
			@sProvince = mcd.wCName + mcd.wCSuffix,
			@sCity = mcd2.wCName + mcd2.wCSuffix,
			@sCounty = mcd3.wCName + mcd3.wCSuffix
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN Rollsmary.dbo.mAgentExt   AS mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN Rollsmary.dbo.mCountry    AS mc
			ON mc.wCountryCode = ma.wNationality
		LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd
			ON mcd.wCountryDtlCode = mae.wProvinceCode
		LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd2
			ON mcd2.wCountryDtlCode = mae.wCityCode
		LEFT JOIN Rollsmary.dbo.mCountryDtl AS mcd3
			ON mcd3.wCountryDtlCode = mae.wCountyCode
		WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn
		AND ma.wType = 'AUTH' 
		AND ma.wAuthIdentity = 'MDBOSS'
		AND ma.wStatus = 'A'
	END

	SELECT @sRatio = tt.Ratio, 
		@sCustCName = c.wCustCName, 
		@sCustEName = c.wCustEName, 
		@sStartDT = tt.CrtTimestamp, 
		@sEndDT = tt.CheckOutDT,
		@sCompName = mc.wCName
	FROM dbo.TelebetTranDtl AS ttd
	INNER JOIN dbo.TelebetTran AS tt ON tt.AdmissionID = ttd.AdmissionID
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = tt.AgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ttd.CompNo
	LEFT JOIN RollsMary.dbo.mCustomer AS c ON c.RowID = tt.CustomerRID
	WHERE ttd.RowID = @pRowID
	
	SELECT @sWinLossAmt = tghb.AdmissionID, @sCustCurTableBalAmt = tghb.CustCurTableBal, @sRollingAmt = tghb.RollingAmt, @sTipsAmt = tghb.Tips
	FROM dbo.TelebetGameHistBal tghb
	WHERE tghb.AdmissionID = @sAdmissionID

	SELECT 
		   --@sIsCredit      = (CASE
     --                             WHEN SUM(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign) > 0 THEN 'Y'
     --                             ELSE 'N'
     --                         END
     --                        ),
           @sIsShare       = CASE
                                 WHEN
                                 (
                                     SUM(ISNULL(wCapitalAmt, 0)) > 0
                                     OR SUM(ISNULL(wForeignCapitalAmt, 0)) > 0
                                 ) THEN 'Y'
                                 ELSE 'N'
                             END
           --@sIsHighDeposit = CASE
           --                      WHEN SUM(ISNULL(wStoreCashChip, 0)) + SUM(ISNULL(wMthInterestAmt, 0)) >= 10000000 THEN 'Y'
           --                      ELSE 'N'
           --                  END,
           --@sIsShareMth    = CASE WHEN SUM(ISNULL(wMthInterestAmt, 0)) > 0 THEN 'Y' ELSE 'N' END
    FROM Rollsmary.dbo.vwAgentCredit WITH (NOLOCK)
    WHERE wAgentCodeIn = @sAgentCodeIn
          AND wStatus = 'O'
    GROUP BY wAgentCodeIn;

	SELECT ttd.RowID,
			@sFundInCount AS FundInCount,
			@sTelebetTranDtlType AS TelebetTranDtlType,
			@sAgentWrittenLang AS AgentWrittenLang,
			@sAdmissionID AS AdmissionID,
			@sAgentIdentity AS CRMAgentIdentity,
			@sAgentType AS AgentType,
			@sAgentCodeIn AS AgentCodeIn,
			@sAgentCName AS AgentCName,
			@sAgentEName AS AgentEName,
			@sAgentCode_Display AS AgentCode_Display,
			@sAgentNickName AS AgentNickName,
			@sAppliedBy AS AppliedBy,
			@sWinLossAmt AS WinLossAmt,
			@sRollingAmt AS RollingAmt,
			@sCustCurTableBalAmt AS CustCurTableBalAmt,
			@sTipsAmt AS TipsAmt,
			@sCurrCode AS CurrCode,
			@sRatio AS Ratio,
			@sCustCName AS CustCName,
			@sCustEName AS CustEName,
			@sCountry AS Country,
            @sProvince AS Province,
            @sCity AS City,
            @sCounty AS County,
			@sLevelType AS LevelType,
			@sStartDT AS StartDT,
			@sEndDT AS EndDT,
			ttd.UpdBy,
			ttd.UpdDT,
			mu.wUsrId AS UsrID,
			@sIsShare AS IsShare,
			mu.wCName AS UpdByCName,
			@sAccountType AS AccountType,
			@sCompName AS CompName
	FROM dbo.TelebetTranDtl AS ttd
	INNER JOIN dbo.TelebetTran AS tt ON ttd.AdmissionID = tt.AdmissionID
	LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = ttd.UpdBy

END
GO
