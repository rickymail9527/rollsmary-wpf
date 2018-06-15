SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	版面: CRM Dashboard -> 客人
	EXEC [spq].[GetCustomerAgentCodeIn_MDD] '1000010180','',1,'100'
*/
CREATE PROCEDURE [spq].[GetCustomerAgentCodeIn_MDD]
	@pAgentCodeIn	AS varchar(14),
	@pConditionXML	AS XML,
	@pPageNum		AS int,
	@pPageSize		AS int
AS
	
	--For dbml
	/*	
		 Declare @Result Table(
		 RowID bigint,
		  wCustCName nvarchar(30),
		  wTel VARCHAR(20),
		  wLang VARCHAR(20),
		  wSex VARCHAR(20),
		  wIDNo VARCHAR(20),
		  wCreateDateTime Datetime2,
		  wLastActivityDate Datetime2,
		  wHasPreference VARCHAR(1),
		  wRecordCount int
 
		 )
 
		 select * from @Result 
		 return;
	--*/
    SET NOCOUNT ON;
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;

	/***********************************Search Condition***********************************/
	SELECT * INTO #sCon FROM [dbo].[fnGetSearchCondition](@pConditionXML) AS fgsc;
		--SELECT * FROM #sCon;

	   DECLARE
		  @cCustCName			NVARCHAR(30),
		  @cTel					NVARCHAR(150),
		  @cLang				VARCHAR(14),
		  @cSex					CHAR(1),
		  @cBirthDate			DATETIME2,
		  @cBirthDateTo			DATETIME2,
		  @cIDNo				VARCHAR(30),
		  @cCreateDateTime		DATETIME2,
		  @cCreateDateTimeTo	DATETIME2,
		  @cLastActivityDate	DATETIME2,
		  @cLastActivityDateTo	DATETIME2

	   DECLARE
		  @cCustCNameCon					VARCHAR(20),
		  @cTelCon							VARCHAR(20),
		  @cLangCon							VARCHAR(20),
		  @cSexCon							VARCHAR(20),
		  @cBirthDateCon					VARCHAR(20),
		  @cIDNoCon							VARCHAR(20),
		  @cCreateDateTimeCon				VARCHAR(20),
		  @cLastActivityDateCon				VARCHAR(20)

	SELECT @cCustCName = CAST(sc.wValue AS NVARCHAR(30)), @cCustCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCustCName';
	SELECT @cTel = CAST(sc.wValue AS NVARCHAR(150)), @cTelCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wTel';
	SELECT @cLang = CAST(sc.wValue AS VARCHAR(14)), @cLangCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLang';
	SELECT @cSex = CAST(sc.wValue AS VARCHAR(14)), @cSexCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wSex';
	SELECT @cBirthDate = CAST(sc.wValue AS DATETIME2), @cBirthDateTo = CAST(sc.wValue_TO AS DATETIME2), @cBirthDateCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wBirthDate';
	SELECT @cIDNo = CAST(sc.wValue AS VARCHAR(30)), @cIDNoCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wIDNo';
	SELECT @cCreateDateTime = CAST(sc.wValue AS DATETIME2), @cCreateDateTimeTo = CAST(sc.wValue_TO AS DATETIME2), @cCreateDateTimeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCreateDateTime';
	SELECT @cLastActivityDate = CAST(sc.wValue AS DATETIME2), @cLastActivityDateTo = CAST(sc.wValue_TO AS DATETIME2), @cLastActivityDateCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLastActivityDate';
	-----------------------------------------------------------------------------------------------------------------------------------


	WITH
		cteAP AS (
			SELECT DISTINCT mc.RowID FROM dbo.mCustomer mc
			INNER JOIN dbo.mAgentPreference ap
			ON mc.RowID = ap.wRefRid AND ap.wStatus = 'A' AND ap.wRefTable = 'mCustomer'
			WHERE mc.wAgentCodeIn = @pAgentCodeIn
		),
		cteVwCustomer
	    AS (
		    SELECT 
			mc.RowId,
			mc.wCustCName,
			'' AS wTel,
			'' AS wLang,
			mc.wSex,
			mc.wIDNo,
			mc.wCreateDateTime,
			GETDATE() AS 'wLastActivityDate',
			CASE WHEN ap.RowID IS NOT NULL THEN 'Y' ELSE 'N' END AS wHasPreference
		FROM dbo.mCustomer AS mc
		LEFT JOIN cteAP ap ON mc.RowID = ap.RowID
		WHERE
		mc.wAgentCodeIn = @pAgentCodeIn  
		AND (@cCustCName IS NULL OR ((mc.wCustCName = @cCustCName AND @cCustCNameCon = 'EQUAL') OR (mc.wCustCName LIKE '%' + @cCustCName + '%' AND @cCustCNameCon = 'LIKE')))
		AND (@cSex IS NULL OR (mc.wSex = @cSex AND @cSexCon = 'EQUAL'))
		AND (@cIDNo IS NULL OR ((mc.wIDNo = @cIDNo AND @cIDNoCon = 'EQUAL') OR (mc.wIDNo LIKE '%' + @cIDNo + '%' AND @cIDNoCon = 'LIKE')))
		AND ((@cBirthDate IS NULL OR (mc.wBirthDate > @cCreateDateTime)))
		AND ((@cBirthDateTo IS NULL OR (mc.wBirthDate <= @cBirthDateTo)))
		AND ((@cCreateDateTime IS NULL OR (mc.wCreateDateTime > @cCreateDateTime)))
		AND ((@cCreateDateTimeTo IS NULL OR (mc.wCreateDateTime <= @cCreateDateTimeTo)))
		)
		,cteCnt
		AS (
		    SELECT count(cd.RowId) AS wRecordCount 
		    FROM cteVwCustomer cd			
		)
		SELECT 
			   cd.RowID,
			   cd.wCustCName,
			   cd.wTel,
			   cd.wLang,
			   cd.wSex,
			   cd.wIDNo,
			   cd.wCreateDateTime,
			   cd.wLastActivityDate,
			   cd.wHasPreference,
			   cc.wRecordCount
		    FROM cteVwCustomer cd
			     ,cteCnt cc
		    ORDER BY RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS

		    FETCH NEXT @pPageSize ROWS ONLY

			OPTION(RECOMPILE);
RETURN 0

GO
