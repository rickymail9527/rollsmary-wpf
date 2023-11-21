SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentProfile]
(
	/*
		SUN CRM 1.2 GetAgentProfile

		exec [apiGet].[SUNCRM_GetAgentProfile] '1000010180'
	*/

	@pAgentCodeIn AS		VARCHAR(14)
)
AS
BEGIN
	
	

	declare @Result TABLE  (
	   wAgentCodeIn					VARCHAR(14),
	   wAgentCode_Display			NVARCHAR(30),
	   wCName						NVARCHAR(50),
	   wNickName					NVARCHAR(40),
	   wAccountType					VARCHAR(10),
	   wAgent_identity				VARCHAR(15),
	   wAgent_identity_dtl			VARCHAR(20),
	   wAgentTypeAP					VARCHAR(15),
	   wAgentType					VARCHAR(15),
	   wIsDirectCreditAcc			CHAR(1),
	   wSex							CHAR(1),
	   wLang1						NVARCHAR(50),
	   wNationality					NVARCHAR(400),
	   wBirthDate					DATE,
	   wBirthDiffDate				INT,
	   wCreateDate					DATETIME2(7),
	   wIOUContractNo				NVARCHAR(20),
	   wCreateDateDiff				INT,
	   wIsNewRegistered				CHAR(1),
	   wRelationAc					NVARCHAR(MAX),
	   wLastHLDate					DATETIME2(7),
	   wUpAgentCodeIn				VARCHAR(14),
	   wUpAgentCode_Display			NVARCHAR(30),
	   wUpCName						NVARCHAR(30),
	   wUpNickName					NVARCHAR(40),
	   wMDBossCodeIn				VARCHAR(14),
	   wMDBossName					NVARCHAR(30)
    );
	
	--select * from @Result 
	--return;
	

	DECLARE	@sRelatedAgent TABLE (
		 [wAgentCodeIn] VARCHAR(14),
		 [wAgentCode] NVARCHAR(20),
		 [wAgentCode_Display] NVARCHAR(30),
		 [wRelation] VARCHAR(30)
		);

	DECLARE	@sAgentIdentity TABLE (
		 [wShareLevel] INT,
		 [wAgentLevel] INT,
		 [wIsCapital] CHAR(1),
		 [wDirectCredit] CHAR(1),
		 [wIsCredit] CHAR(1),
		 [wAgentType] VARCHAR(15),
		 [wIsDownLevel] CHAR(1),
		 [wAgentIdentity] VARCHAR(20)
		);

	DECLARE @sRelatedAgentStr NVARCHAR(MAX) = '';

	INSERT	INTO @sRelatedAgent
			EXEC spq.GetAgentRelation_Display @pAgentCodeIn = @pAgentCodeIn, -- varchar(14)
				@pOtherAgent = 'N'; -- char(1)

	SELECT @sRelatedAgentStr = coalesce(@sRelatedAgentStr + ',', '') + sra.wAgentCode_Display FROM @sRelatedAgent AS sra WHERE ISNULL(sra.wAgentCode_Display, '') <> '';

	INSERT	INTO @sAgentIdentity
	SELECT
		wShareLevel,
		wAgentLevel,
		wIsCapital,
		wDirectCredit,
		wIsCredit,
		wAgentType,
		wIsDownLevel,
		wAgentIdentity
	FROM
		[dbo].[fnGetAgentIdentity](@pAgentCodeIn);

	
	DECLARE @sLastHLDate DATETIME2(7)
	;With cteEasyBetSessionID AS(
        SELECT ett.wSessionID 
		FROM dbo.eTelebetTran ett WITH (NOLOCK)
		WHERE ett.wAgentCodeIn = @pAgentCodeIn
	)	
	Select rt.RowID, rt.wTranNo, rt.wAgentCodeIn, rt.wInDateTime, rt.wDate
	INTO #sAllRollTran
	FROM arch.vwRollTran rt WITH (nolock)
	LEFT JOIN cteEasyBetSessionID cebs
		ON cebs.wSessionID = rt.wTelbSessionID
    WHERE   
		rt.wAgentCodeIn = @pAgentCodeIn
		AND cebs.wSessionID IS NULL
	UNION ALL
	Select rt.RowID, rt.wTranNo, rt.wAgentCodeIn, rt.wInDateTime, rt.wDate
	FROM dbo.eRollTran rt WITH (nolock)
	LEFT JOIN cteEasyBetSessionID cebs
		ON cebs.wSessionID = rt.wTelbSessionID
    WHERE  
		rt.wAgentCodeIn = @pAgentCodeIn
		AND cebs.wSessionID IS NULL

	CREATE TABLE #sLastTran
	(
		wLastTranDt DATETIME2 ,
		wLastTranAction_Title NVARCHAR(10) ,
		wLastTranAction_TextColor VARCHAR(20) ,
		wLastTranAction_BGColor VARCHAR(20)
	);

	INSERT  INTO #sLastTran
	( wLastTranDt ,
		wLastTranAction_Title ,
		wLastTranAction_TextColor ,
		wLastTranAction_BGColor					
	)
	( SELECT    MAX(ert.wInDateTime) AS wDate ,
				N'入場' AS wTitle ,
				'#FFFFFF' AS wText ,
				'#54b65c' AS wBG
		FROM      #sAllRollTran AS ert WITH ( NOLOCK )
		WHERE     ert.wAgentCodeIn = @pAgentCodeIn
		UNION
		SELECT    MAX(ect.wCurDateTime) AS wDate ,
				N'存/取款' AS wTitle ,
				'#FFFFFF' AS wText ,
				'#e5b855' AS wBG
		FROM      dbo.eChipTran AS ect WITH (NOLOCK)
		WHERE     ect.wAgentCodeIn = @pAgentCodeIn
				AND ect.wIsInternal = 'N'
		UNION
		SELECT    MAX(eet.wCurDateTime) AS wDate ,
				N'消費' AS wTitle ,
				'#FFFFFF' AS wText ,
				'#e565a3' AS wBG
		FROM      dbo.eExpTran AS eet WITH (NOLOCK)
		WHERE     eet.wExpGroup IN ( 'CRM', 'RCRM' )
				AND eet.wAgentCodeIn = @pAgentCodeIn
		UNION
		SELECT    MAX(eit.wCurDateTime) AS wDate ,
				N'出M' AS wTitle ,
				'#FFFFFF' AS wText ,
				'#50c1c9' AS wBG
		FROM      dbo.eIOUTran AS eit WITH (NOLOCK)
		WHERE     eit.wTranType IN ( 'IO', 'CIO', 'SO','PO' )
				AND eit.wAgentCodeIn = @pAgentCodeIn
		UNION
		SELECT    MAX(esit.wCurDateTime) AS wDate ,
				N'出M' AS wTitle ,
				'#FFFFFF' AS wText ,
				'#50c1c9' AS wBG
		FROM      dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
		WHERE     esit.wTranType IN ( 'SO', 'IO', 'CIO', 'TSO', 'CWO' )
				AND esit.wAgentCodeIn = @pAgentCodeIn
	);
	
	SELECT TOP 1 @sLastHLDate = MAX(ert.wLastTranDt)
	FROM #sLastTran ert 	

	;WITH    cteCaptial
                AS (
                    SELECT
                    ab.wAgentCodeIn
                    FROM
                    [RollsMary].[dbo].[mAgentBal] ab WITH (NOLOCK)
                    WHERE
					ab.wAgentCodeIn = @pAgentCodeIn AND 
                    (ab.wCapitalAmt > 0 OR
                    ab.wForeignCapitalAmt > 0)

                    GROUP BY
                    ab.wAgentCodeIn
                    )
	SELECT 
		ma.wAgentCodeIn
		,ma.wAgentCode_Display
		,ma.wCName
		,ma.wNickName
		,ma.wAccountType
		,CASE WHEN ma.wShareLevel = 2 AND cap.wAgentCodeIn IS NOT NULL THEN 'S2' WHEN cap.wAgentCodeIn IS NOT NULL THEN 'S' ELSE ISNULL(ma.wIsDirectCreditAcc,'N') END	AS wAgent_identity	--S = 股東 | S2 = 二線股東 | Y = 直接授信 | N = AGENT
		,sai.wAgentIdentity AS wAgent_identity_dtl
		,ISNULL(ma.wAgentType, '') AS wAgentTypeAP
		,'' AS wAgentType
		,ISNULL(ma.wIsDirectCreditAcc, 'N') AS wIsDirectCreditAcc
		,ma.wSex
		,mlu.wTitle AS wLang1
		,isnull(mc.wCName,'') + (CASE WHEN (ma.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
															     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE '' END) AS wNationality
		,ma.wBirthDate
		,Case When DATEDIFF(day,  GETDATE(), DATEADD(YEAR, DATEDIFF(YEAR, ma.wBirthDate, dbo.fnUTC8Now()), ma.wBirthDate)) > 0 Then
			DATEDIFF(day, GETDATE(),DATEADD(YEAR, DATEDIFF(YEAR, ma.wBirthDate, dbo.fnUTC8Now()), ma.wBirthDate))
		 Else 
			DATEDIFF(day, DATEADD(YEAR, DATEDIFF(YEAR, ma.wBirthDate,dbo.fnUTC8Now()) + 1, ma.wBirthDate), dbo.fnUTC8Now()) * -1
		 End AS wBirthDiffDate
		,ma.wCreateDate
        ,ISNULL(ma.wIOUContractNo, '') AS wIOUContractNo
		,DATEDIFF(DAY,ma.wCreateDate,dbo.fnUTC8Now()) AS wCreateDateDiff
		,CASE WHEN DATEDIFF(DAY,ma.wCreateDate,dbo.fnUTC8Now()) <= 15 THEN 'Y' ELSE 'N' END AS wIsNewRegistered
		,@sRelatedAgentStr AS wRelationAc
		,@sLastHLDate AS wLastHLDate
		,maup.wAgentCodeIn AS wUpAgentCodeIn
		,maUp.wAgentCode_Display AS wUpAgentCode_Display
		,maUp.wCName AS wUpCName
		,maUp.wNickName AS wUpNickName
		,(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wAgentCodeIn ELSE '' END) AS wMDBossCodeIn
		,(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wCName ELSE '' END) As wMDBossName
	FROM dbo.mAgent ma 
	INNER JOIN mAgent maUp ON ma.wUpLvlAgentCodeIn = maUp.wAgentCodeIn
	LEFT JOIN mAgentExt ae ON ae.wAgentCodeIn = ma.wAgentCodeIn 
	LEFT JOIN dbo.mAgent ma2 ON ma2.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND ma2.wAuthIdentity = 'MDBOSS' AND ma2.wType = 'AUTH' AND ma2.wStatus = 'A'
	LEFT JOIN cteCaptial cap ON cap.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mLookUp AS mlu ON ma.wLang1 = mlu.wCode AND mlu.wType = 'ACCT_SPOKEN'
	LEFT JOIN dbo.mCountry AS mc ON ma.wNationality = mc.wCountryCode
	LEFT JOIN mCountryDtl cd_Pro ON ae.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_City ON ae.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_Coun ON ae.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN mCountryDtl cd_Street ON ae.wStreetCode = cd_Street.wCountryDtlCode
	JOIN @sAgentIdentity AS sai ON 1 = 1
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
        DROP TABLE #sAllRollTran;

	IF OBJECT_ID('tempdb..#sLastTran') IS NOT NULL
		DROP TABLE #sLastTran;
END


GO
