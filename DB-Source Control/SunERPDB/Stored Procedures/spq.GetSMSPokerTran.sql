SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSPokerTran]
(
    @pPokerTranAgentRollRID AS BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;
	--/*
    DECLARE @sRtn TABLE
    (
		AgentCodeIn				 VARCHAR(14),
		AgentName                NVARCHAR(30),
		AgentCode_Display        NVARCHAR(30),
		AgentNickName            NVARCHAR(40),
		AccountType              VARCHAR(15),
		AppliedBy                NVARCHAR(50),
		DaysAfterAgentCreated    INT,
		LevelType                NVARCHAR(15),
		Country                  NVARCHAR(100),
		Province                 NVARCHAR(20),
        City                     NVARCHAR(20),
        County                   NVARCHAR(20),
        Street                   NVARCHAR(20),
		PlayType	             VARCHAR(10),
		CustCName				 NVARCHAR(50),
		CustNickName			 NVARCHAR(50),

		CRMAgentIdentity         VARCHAR(20),

		SMSRemark                NVARCHAR(200),
		StartTime                DATETIME2(7),
        EndTime                  DATETIME2(7),
		WinLoss                  NUMERIC(18, 4),
		CurrCode				 VARCHAR(3),
		CompNo					 INT,
		CageCodeIn				 VARCHAR(14),

		UsrId					 VARCHAR(15),
		UsrCName				 NVARCHAR(30),
		GameName				 NVARCHAR(30),
		CompCName                NVARCHAR(30),
		IsCredit				 VARCHAR(1),
		IsShare					 VARCHAR(1),
		IsHighDeposit			 VARCHAR(1),
		IsShareMth				 VARCHAR(1)
	)
	--*/

	DECLARE @sAgentCodeIn			   VARCHAR(14),
			@sAgentName                NVARCHAR(30),
			@sAgentCode_Display        NVARCHAR(30),
			@sAgentNickName            NVARCHAR(40),
			@sAccountType                VARCHAR(15),
			@sAppliedBy                NVARCHAR(50),
			@sDaysAfterAgentCreated	   INT,
			@sLevelType                NVARCHAR(15),
			@sCountry                  NVARCHAR(100),
			@sProvince                 NVARCHAR(20),
			@sCity                     NVARCHAR(20),
			@sCounty                   NVARCHAR(20),
			@sStreet                   NVARCHAR(20),
			@sPlayType				   VARCHAR(10),
			@sCustCName				   NVARCHAR(50),
			@sCustNickName			   NVARCHAR(50),
			@sCRMAgentIdentity         VARCHAR(20),
			@sSMSRemark                NVARCHAR(200),
			@sStartTime                DATETIME2(7),
			@sEndTime                  DATETIME2(7),
			@sWinLoss                  NUMERIC(18, 4),
			@sCompNo				   INT,
			@sCageCodeIn			   VARCHAR(14),
			@sCurrCode				   VARCHAR(3),
			@sUsrId					   VARCHAR(15),
			@sUsrCName				   NVARCHAR(30),
			@sGameName				   NVARCHAR(30),
			@sCompCName                NVARCHAR(30),
			@sIsCredit				   VARCHAR(1) = 'N',
            --@sOutStanding NUMERIC(18, 4) = 0,
            @sIsShare				   VARCHAR(1) = 'N',
            @sIsHighDeposit			   VARCHAR(1) = 'N',
            @sIsShareMth			   VARCHAR(1) = 'N'

	SET @sGameName = N'撲克VIP';

	SELECT @sAgentCodeIn		= ptar.AgentCodeIn,
		@sAgentName				= ma.wCName,
		@sAgentCode_Display		= ma.wAgentCode_Display,
		@sAgentNickName			= ma.wNickName,
		@sAccountType           = ma.wAccountType,
		@sAppliedBy				= ISNULL(mlb.wTitle, ''),
		@sDaysAfterAgentCreated = DATEDIFF(DAY, ma.wCreateDate, dbo.fnUTC8Now()),
		@sLevelType             = ISNULL(mla.wTitle, ''),
		@sCountry               = mc.wCName,
        @sProvince              = mcd.wCName + mcd.wCSuffix,
        @sCity                  = mcd2.wCName + mcd2.wCSuffix,
        @sCounty                = mcd3.wCName + mcd3.wCSuffix,
        @sStreet                = mae.wStreetCode,
		@sPlayType				= ptar.PlayType,
		@sCustCName				= (CASE WHEN ptar.PlayType = 'AGENT' THEN ptar.CustCName ELSE ma.wCName END),
		@sCustNickName			= (CASE WHEN ptar.PlayType = 'AGENT' THEN ptar.CustNickName ELSE ma.wNickName END),
		@sSMSRemark				= '',
		@sStartTime				= ptar.StartDT,
		@sEndTime				= ptar.EndDT,
		@sWinLoss				= ptar.WinLossAmt,
		@sCompNo				= pt.CompNo,
		@sCageCodeIn			= pt.CageCodeIn,
		@sCurrCode				= pt.CurrCode,
		@sUsrId					= mu.wUsrId,
		@sUsrCName				= mu.wCName,
		@sCompCName				= mclg.wLineGrpCompCName
	FROM dbo.PokerTranAgentRoll AS ptar
	INNER JOIN dbo.PokerTran AS pt ON pt.RowID = ptar.PokerTranRID
	INNER JOIN Rollsmary.dbo.mCompany AS mcom ON mcom.wCompNo = pt.CompNo
	INNER JOIN RollsMary.dbo.mCompanyLineGrp AS mclg ON mclg.wCompNo = mcom.wCompNo AND mclg.wExpireYearMth = '' AND mclg.wLineGrp = ''
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ptar.AgentCodeIn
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
	LEFT JOIN Rollsmary.dbo.mUsr AS mu ON mu.RowID = ptar.UpdBy
	WHERE ptar.RowID = @pPokerTranAgentRollRID 

	SELECT @sCRMAgentIdentity = ai.wAgentIdentity
    FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

	SELECT @sIsCredit      = (CASE
                              WHEN SUM(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign) > 0 THEN 'Y'
                              ELSE 'N'
                          END
                         ),
       @sIsShare       = CASE
                             WHEN
                             (
                                 SUM(ISNULL(wCapitalAmt, 0)) > 0
                                 OR SUM(ISNULL(wForeignCapitalAmt, 0)) > 0
                             ) THEN 'Y'
                             ELSE 'N'
                         END,
       @sIsHighDeposit = CASE
                             WHEN SUM(ISNULL(wStoreCashChip, 0)) + SUM(ISNULL(wMthInterestAmt, 0)) >= 10000000 THEN 'Y'
                             ELSE 'N'
                         END,
       @sIsShareMth    = CASE WHEN SUM(ISNULL(wMthInterestAmt, 0)) > 0 THEN 'Y' ELSE 'N' END

    FROM Rollsmary.dbo.vwAgentCredit WITH (NOLOCK)
    WHERE wAgentCodeIn = @sAgentCodeIn
          AND wStatus = 'O'
    GROUP BY wAgentCodeIn;

	INSERT INTO @sRtn
	(
	    AgentCodeIn,
	    AgentName,
	    AgentCode_Display,
	    AgentNickName,
	    AccountType,
	    AppliedBy,
	    DaysAfterAgentCreated,
	    LevelType,
	    Country,
	    Province,
	    City,
	    County,
	    Street,
		PlayType,
		CustCName,
		CustNickName,
	    CRMAgentIdentity,
	    SMSRemark,
	    StartTime,
	    EndTime,
	    WinLoss,
		CurrCode,
		UsrId,
		UsrCName,
		GameName,
		CompCName,
		IsCredit,
		IsShare,
		IsHighDeposit,
		IsShareMth
	)
	VALUES
	(   @sAgentCodeIn			   ,
		@sAgentName                ,
		@sAgentCode_Display        ,
		@sAgentNickName            ,
		@sAccountType              ,
		@sAppliedBy                ,
		@sDaysAfterAgentCreated	   ,
		@sLevelType                ,
		@sCountry                  ,
		@sProvince                 ,
		@sCity                     ,
		@sCounty                   ,
		@sStreet                   ,
		@sPlayType				   ,
		@sCustCName				   ,
		@sCustNickName			   ,
		@sCRMAgentIdentity         ,
		@sSMSRemark                ,
		@sStartTime                ,
		@sEndTime                  ,
		@sWinLoss                  ,
		@sCurrCode				   ,
		@sUsrId					   ,
		@sUsrCName				   ,
		@sGameName				   ,
		@sCompCName				   ,
		@sIsCredit				   ,
        @sIsShare				   ,
        @sIsHighDeposit			   ,
        @sIsShareMth
	)

	SELECT * FROM @sRtn AS sr
END;







GO
