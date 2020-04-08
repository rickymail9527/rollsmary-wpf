SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetRptAccQueFormDataSum]
	/* 開戶問卷調查結果數據報表 
		declare @sCompNoXML xml
		set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
		EXEC [test].[GetRptAccQueFormDataSum] @sCompNoXML, '2017-11-01', null, 1, 'FRIEND','NORMAL','','',''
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

	IF NOT EXISTS (SELECT 1 from @sQ1Ans where wValue != '') 
	BEGIN
		INSERT INTO @sQ1Ans
		(
			wValue
		)
		Select wCode FROM mLookUp where wType = 'ACCT_RECOMTYPE'
	END 

	IF NOT EXISTS (SELECT 1 from @sQ2Ans where wValue != '') 
	BEGIN
		INSERT INTO @sQ2Ans
		(
			wValue
		)
		Select wCode FROM mLookUp where wType = 'ACCT_SATIS'
	END 

	IF NOT EXISTS (SELECT 1 from @sQ3Ans where wValue != '') 
	BEGIN
		INSERT INTO @sQ3Ans
		(
			wValue
		)
		Select wCode FROM mLookUp where wType = 'ACCT_SATIS'
	END 

	IF NOT EXISTS (SELECT 1 from @sQ4Ans where wValue != '') 
	BEGIN
		INSERT INTO @sQ4Ans
		(
			wValue
		)
		Select wCode FROM mLookUp where wType = 'ACCT_EXP'
	END 

	IF NOT EXISTS (SELECT 1 from @sQ5Ans where wValue != '') 
	BEGIN
		INSERT INTO @sQ5Ans
		(
			wValue
		)
		Select wCode FROM mLookUp where wType = 'ACCT_SATIS'
	END 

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

	;WITH cteAllQuestionnaireResult AS (
	   SELECT eqr.wAgentCodeIn,
			eqr.wCompNo,
			eqr.wVersion,
			eqr.wQuestion,
			eqr.wValue,
			eqr.wOtherValue,
			eqr.wHandledBy,
			eqr.wApprovedBy,
			eqr.wUpdDt
	   FROM dbo.eQuestionnaireResult AS eqr
	   UNION ALL
	   SELECT vqr.wAgentCodeIn,
			vqr.wCompNo,
			vqr.wVersion,
			vqr.wQuestion,
			vqr.wValue,
			vqr.wOtherValue,
			vqr.wHandledBy,
			vqr.wApprovedBy,
			vqr.wUpdDt
	   FROM arch.vwQuestionnaireResult AS vqr
	)
	SELECT eqr.* INTO #sTempQuestionnaireResult
	FROM cteAllQuestionnaireResult eqr
	INNER JOIN @sCompList c 
		ON c.wCompNo = eqr.wCompNo
	WHERE 
		eqr.wVersion = @pVersion
		AND ( eqr.wUpdDt >= @pFmDate
		OR @pFmDate IS NULL )
		AND ( eqr.wUpdDt <= @pToDate
		OR @pToDate IS NULL )

	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		1,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(q1Ans.wValue, tqr.wValue) > 0 THEN 1 END) AS wCount
	FROM
		#sTempQuestionnaireResult tqr
	CROSS APPLY (Select wCode FROM mLookUp where wType = 'ACCT_RECOMTYPE') ans
	CROSS APPLY (Select wValue from @sQ1Ans) q1Ans
	WHERE 
		tqr.wQuestion = 'Q1'
	Group by ans.wCode

	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		2,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(q2Ans.wValue, tqr.wValue) > 0 THEN 1 END) AS wCount
	FROM
		#sTempQuestionnaireResult tqr
	CROSS APPLY (Select wCode FROM mLookUp where wType = 'ACCT_SATIS') ans
	CROSS APPLY (Select wValue from @sQ2Ans) q2Ans
	WHERE 
		tqr.wQuestion = 'Q2'
	Group by ans.wCode

	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		3,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(q3Ans.wValue, tqr.wValue) > 0 THEN 1 END) AS wCount
	FROM
		#sTempQuestionnaireResult tqr
	CROSS APPLY (Select wCode FROM mLookUp where wType = 'ACCT_SATIS') ans
	CROSS APPLY (Select wValue from @sQ3Ans) q3Ans
	WHERE 
		tqr.wQuestion = 'Q3'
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
		COUNT(CASE WHEN PATINDEX(q4Ans.wValue, tqr.wValue) > 0 THEN 1 END) AS wCount
	FROM
		cteQ4AnswerSplit tqr
	CROSS APPLY (Select wCode FROM mLookUp where wType = 'ACCT_EXP') ans
	CROSS APPLY (Select wValue from @sQ4Ans) q4Ans
	Group by ans.wCode

	INSERT INTO @sRtn
	(
		wQuestionNo,
		wAnswerType,
		wCount
	)
	SELECT
		5,
		ans.wCode,
		COUNT(CASE WHEN PATINDEX(q5Ans.wValue, tqr.wValue) > 0 THEN 1 END) AS wCount
	FROM
		#sTempQuestionnaireResult tqr
	CROSS APPLY (Select wCode FROM mLookUp where wType = 'ACCT_SATIS') ans
	CROSS APPLY (Select wValue from @sQ5Ans) q5Ans
	WHERE 
		tqr.wQuestion = 'Q5'
	Group by ans.wCode

	SELECT * FROM @sRtn
END



GO
