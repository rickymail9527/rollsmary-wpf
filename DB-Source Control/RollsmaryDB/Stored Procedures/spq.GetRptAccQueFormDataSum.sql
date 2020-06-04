SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAccQueFormDataSum]
	/* 開戶問卷調查結果數據報表 
		declare @sCompNoXML xml
		set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
		EXEC [spq].[GetRptAccQueFormDataSum] @sCompNoXML, '2016-11-01', null, 1, '','SATISFIED','','',''
	*/
	
	@pCompNoXML	XML,
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pVersion INT = 1,
	@pQ1Ans VARCHAR(100),
    @pQ2Ans VARCHAR(100),
    @pQ3Ans VARCHAR(100),
    @pQ4Ans VARCHAR(100),
    @pQ5Ans VARCHAR(100)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON
	
	DECLARE @sRtn TABLE (
		wQuestionNo INT,
		wAnswerType VARCHAR(100),
		wCount		INT
	)
	
	--For dbml
	--select * from @sRtn return
	--Answer Filter Table
	DECLARE @sQ1Ans TABLE
	(
		wValue VARCHAR(100)
	)
	DECLARE @sQ2Ans TABLE
	(
		wValue VARCHAR(100)
	)
	DECLARE @sQ3Ans TABLE
	(
		wValue VARCHAR(100)
	)
	DECLARE @sQ4Ans TABLE
	(
		wValue VARCHAR(100)
	)

	DECLARE @sQ5Ans TABLE
	(
		wValue VARCHAR(100)
	)

	Insert into @sQ1Ans Select item from dbo.fnSplit(@pQ1Ans, ',');

	Insert into @sQ2Ans Select item from dbo.fnSplit(@pQ2Ans, ',');

	Insert into @sQ3Ans Select item from dbo.fnSplit(@pQ3Ans, ',');

	Insert into @sQ4Ans Select item from dbo.fnSplit(@pQ4Ans, ',');

	Insert into @sQ5Ans Select item from dbo.fnSplit(@pQ5Ans, ',');

	DECLARE	@sDocHandle INT;

	DECLARE @sCompList TABLE
	(
		wCompNo int PRIMARY KEY
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		@sCompList
	SELECT distinct
		*	
	FROM
	OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wCompNo INT
	);
	
	SELECT eqr.* INTO #sTempQuestionnaireResult
	FROM dbo.eQuestionnaireResult eqr
	INNER JOIN @sCompList c 
		ON c.wCompNo = eqr.wCompNo
	WHERE 
		eqr.wVersion = @pVersion
		AND ( eqr.wUpdDt >= @pFmDate
		OR @pFmDate IS NULL )
		AND ( eqr.wUpdDt <= @pToDate
		OR @pToDate IS NULL )

	;WITH cteQ1AnswerSplit AS
	(
		SELECT x.item AS wValue
		FROM #sTempQuestionnaireResult t
		cross apply (select item from dbo.fnSplit(t.wValue,',') ) x
		where t.wQuestion = 'Q1'
	)
	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		1,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(ans.wCode, tqr.wValue) > 0 AND (@pQ1Ans = '' OR PATINDEX(q1Ans.wValue,tqr.wValue) > 0) THEN 1 END) AS wCount
	FROM
		cteQ1AnswerSplit tqr
	CROSS APPLY (Select wCode FROM mLookUp where wType = 'ACCT_RECOMTYPE') ans
	CROSS APPLY (Select wValue from @sQ1Ans) q1Ans
	Group by ans.wCode

	;WITH cteQ2AnswerSplit AS
	(
		SELECT x.item AS wValue
		FROM #sTempQuestionnaireResult t
		cross apply (select item from dbo.fnSplit(t.wValue,',') ) x
		where t.wQuestion = 'Q2'
	)
	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		2,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(ans.wCode, tqr.wValue) > 0 AND (@pQ2Ans = '' OR PATINDEX(q2Ans.wValue,tqr.wValue) > 0) THEN 1 END) AS wCount
	FROM
		cteQ2AnswerSplit tqr
	CROSS APPLY (
		SELECT wCode FROM mLookUp 
		WHERE 
			(@pVersion = 1 AND wType = 'ACCT_SATIS')
			OR (@pVersion = 2 AND wType = 'ACCT_SERVICE')
			) ans
		CROSS APPLY (Select wValue from @sQ2Ans) q2Ans
	Group by ans.wCode

	;WITH cteQ3AnswerSplit AS
	(
		SELECT x.item AS wValue
		FROM #sTempQuestionnaireResult t
		cross apply (select item from dbo.fnSplit(t.wValue,',') ) x
		where t.wQuestion = 'Q3'
	)
	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		3,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(ans.wCode, tqr.wValue) > 0 AND (@pQ3Ans = '' OR PATINDEX(q3Ans.wValue,tqr.wValue) > 0) THEN 1 END) AS wCount
	FROM
		cteQ3AnswerSplit tqr
	CROSS APPLY (
		SELECT wCode FROM mLookUp 
		WHERE 
			(@pVersion = 1 AND wType = 'ACCT_SATIS')
			OR (@pVersion = 2 AND wType = 'ACCT_SATIS2')
			) ans
	CROSS APPLY (Select wValue from @sQ3Ans) q3Ans
	Group by ans.wCode

	;WITH cteQ4AnswerSplit AS
	(
		SELECT x.item AS wValue
		FROM #sTempQuestionnaireResult t
		cross apply (select item from dbo.fnSplit(t.wValue,',') ) x
		where t.wQuestion = 'Q4'
	)
	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		4,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(ans.wCode, tqr.wValue) > 0 AND (@pQ4Ans = '' OR PATINDEX(q4Ans.wValue,tqr.wValue) > 0) THEN 1 END) AS wCount
	FROM
		cteQ4AnswerSplit tqr
	CROSS APPLY (
		SELECT wCode FROM mLookUp 
		WHERE 
			(@pVersion = 1 AND wType = 'ACCT_EXP')
			OR (@pVersion = 2 AND wType = 'ACCT_IMPRESSION')
			) ans
	CROSS APPLY (Select wValue from @sQ4Ans) q4Ans
	Group by ans.wCode

	;WITH cteQ5AnswerSplit AS
	(
		SELECT x.item AS wValue
		FROM #sTempQuestionnaireResult t
		cross apply (select item from dbo.fnSplit(t.wValue,',') ) x
		where t.wQuestion = 'Q5'
	)
	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		5,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(ans.wCode, tqr.wValue) > 0 AND (@pQ5Ans = '' OR PATINDEX(q5Ans.wValue,tqr.wValue) > 0) THEN 1 END) AS wCount
	FROM
		cteQ5AnswerSplit tqr
	CROSS APPLY (
		SELECT wCode FROM mLookUp 
		WHERE 
			(@pVersion = 1 AND wType = 'ACCT_SATIS')
			OR (@pVersion = 2 AND wType = 'ACCT_COMMENT')
			) ans
	CROSS APPLY (Select wValue from @sQ5Ans) q5Ans
	Group by ans.wCode

	SELECT * FROM @sRtn

	IF OBJECT_ID('tempdb..#sTempQuestionnaireResult') IS NOT NULL
		DROP TABLE #sTempQuestionnaireResult;
END



GO
