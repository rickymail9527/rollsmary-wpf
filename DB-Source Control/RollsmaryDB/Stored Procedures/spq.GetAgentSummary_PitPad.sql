SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_PitPad] (
    /*
		exec spq.GetAgentSummary_PitPad '','aa11',''
	*/
    @pCageCodeIn	VARCHAR(14),
    @pAgentCode AS	NVARCHAR(20),
    @pAgentCodeIn	VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- For DBML
    /*
    DECLARE @sRtn TABLE (
	   RowID				BIGINT			NOT NULL,
	   wCompNo				INT				NOT NULL,
	   wCageCodeIn			VARCHAR(14)		NOT NULL,
	   wAgentCode_Old		NVARCHAR(20),
	   wAgentCode_Display	NVARCHAR(42),
	   wAgentCodeIn			VARCHAR(14)		NOT NULL,
	   wCName				NVARCHAR(50),
	   wNickName			NVARCHAR(40),
	   wSex					CHAR(1)			NOT NULL,
	   wBirthDate			DATE,
	   wTel					NVARCHAR(150),
	   wAccountType			VARCHAR(10),
	   wCreateDate			DATETIME2(7)	NOT NULL,
	   wStatus				CHAR(1)			NOT NULL,
	   wUpdBy				BIGINT,
	   wUpdDt				DATETIME2(7),
	   wLang1CName			NVARCHAR(20),
	   wProvinceName		NVARCHAR(100),
	   wAgentType			VARCHAR(15),
	   wCapitalAmt			NUMERIC(18, 4)	NOT NULL,
	   wMthInterestAmt		NUMERIC(18, 4)	NOT NULL,
	   wMarketLevelType		VARCHAR(20),
	   wIsPatron			CHAR(1)
    );

    SELECT * FROM @sRtn AS sr;
    RETURN;
    --*/	

    SET @pAgentCode = ISNULL(@pAgentCode, '');
	
    IF ISNULL(@pAgentCodeIn, '') = ''
	  AND (	NOT ISNULL(@pAgentCode, '') = ''
		 )
    BEGIN
	   SELECT TOP 1
		  @pAgentCodeIn = wAgentCodeIn
	   FROM mAgent
	   WHERE wStatus IN ('A', 'I')
		    AND (	  wAgentCode = @pAgentCode
				  OR wAgentCode_Old = @pAgentCode
				  OR wAgentCode_Src = @pAgentCode
			   )
		    AND wType NOT IN ('AUTH');
    END;

	/*
	DECLARE @sYearMth VARCHAR(6) = '201806'

	SELECT ma.wAgentCode_Old, mal.* FROM dbo.mAgentLevel mal
	INNER JOIN dbo.mAgent ma
	 ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE mal.wAgentCodeIn = '1000010989'
	AND mal.wEffectYearMth <= @sYearMth
	AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sYearMth)
	ORDER BY mal.wAgentLevel

	select * from mAgentLevel where wagentcodein = '1000010989'
	*/

    ;WITH cteAgentBal AS
    (
	   SELECT
		  ab.wAgentCodeIn,
		  wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1)),
		  wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
	   FROM mAgentBal ab WITH (NOLOCK)
	   LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
	   INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
	   INNER JOIN dbo.mCage cg ON cg.wCageCodeIn = ab.wCageCodeIn
	   INNER JOIN (SELECT wAgentCodeIn, wUpLvlAgentCodeIn FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn) AS aFil ON ab.wAgentCodeIn = aFil.wAgentCodeIn
																							   OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
	   GROUP BY ab.wAgentCodeIn
    )
    SELECT
	   a.RowID,
	   a.wCompNo,
	   a.wCageCodeIn,
	   a.wAgentCode_Old,
	   (CASE WHEN a.wLineGrp = 'V' THEN '(' + a.wAgentCode_Old + ')' + a.wAgentCode ELSE a.wAgentCode_Display END) AS wAgentCode_Display,
	   a.wAgentCodeIn,
	   CASE WHEN ISNULL(a.wCName, '') = '' THEN a.wEName ELSE a.wCName END AS wCName,
	   a.wNickName,
	   a.wBirthDate,
	   a.wTel,
	   a.wAccountType,
	   a.wCreateDate,
	   a.wStatus,
	   a.wUpdBy,
	   a.wUpdDt,
	   al.wCName AS wLang1CName,
	   cd_Pro.wCName AS wProvinceName,
	   a.wAgentType,
	   ISNULL(ab.wCapitalAmt, 0) AS wCapitalAmt,
	   ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt,
	   wMarketLevelType = ISNULL(ae.wMarketLevelType, 'EMPTY'),
	   ae.wIsPatron
    FROM (SELECT * FROM mAgent (NOLOCK) WHERE wAgentCodeIn = @pAgentCodeIn) AS a
	LEFT JOIN mAgentExt ae (NOLOCK) ON a.wAgentCodeIn = ae.wAgentCodeIn
    LEFT JOIN mAgentLang al ON a.wLang1 = al.wLangCode
    LEFT JOIN mCountryDtl cd_Pro ON ae.wProvinceCode = cd_Pro.wCountryDtlCode
    LEFT JOIN cteAgentBal ab ON ab.wAgentCodeIn = a.wAgentCodeIn
	;

END;

GO
