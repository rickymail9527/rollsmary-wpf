SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetQuestionnaire]
/*
	Description:
	************
	This SP is used to Get Questions and options of the rolipad Questionnaire (V2)

	Remarks: 
	********
	

	Example Execution:
	******************
	EXEC [roli].[GetQuestionnaire] 'zh-TW'
	*/
	@pLangCode VARCHAR(5) = 'zh-TW'  -- default use Chinese
AS
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		QuestVersion		INT,
		QuestionNo          INT,
		ListCode			VARCHAR(30), 
		Title				NVARCHAR(1000),
		IsMultiple			CHAR(1),
		IsOthers			CHAR(1),
		OthersTitle         NVARCHAR(1000),
		RecType				VARCHAR(10), 
		SeqNo				INT
	);

	*/

	DECLARE 
	@sLangCode VARCHAR(5) = @pLangCode;

	CREATE TABLE #sResultList (
		QuestVersion		INT,
		QuestionNo          INT,
		ListCode			VARCHAR(30), 
		Title				NVARCHAR(1000),
		IsMultiple			CHAR(1),
		IsOthers			CHAR(1),
		OthersTitle         NVARCHAR(1000),
		RecType				VARCHAR(10), 
		SeqNo				INT
	)


    DECLARE
	@sVersion VARCHAR(6)  = 1

	
	-- Get Current version of Questionnaire
	SELECT 
	@sVersion =  mst.wValue
	FROM RollsMary.dbo.mSysTable mst
	WHERE mst.wItemCode = 'ROLIPAD_QUEST_VER'



	INSERT INTO	#sResultList
	(
		QuestVersion,
		QuestionNo,
	    ListCode,
	    Title,
		IsMultiple,
		IsOthers,
		OthersTitle,
	    RecType,
	    SeqNo
	)
	SELECT
	q.QuestionVersion AS QuestVersion,
	q.QuestionNo,
	q.QuestionCode AS ListCode,
	ql.Title AS Title,
	q.IsMultiple,
	'' AS IsOthers,
	'' AS OthersTitle,
	'QUESTION' AS RecType,
	q.SeqNo AS SeqNo
	FROM dbo.Questionnaire q 
	INNER JOIN QuestionnaireLang ql
		ON q.QuestionCode = ql.ItemCode and q.QuestionVersion = ql.[Version]
	WHERE 
	q.QuestionVersion = @sVersion
	AND
	ql.LangCode = @sLangCode
	AND q.RecStatus = 'A'



	-- Insert answers list 
	INSERT INTO	#sResultList
	(
		QuestVersion,
		QuestionNo,
	    ListCode,
	    Title,
		IsMultiple,
		IsOthers,
		OthersTitle,
	    RecType,
	    SeqNo
	)
	SELECT
	qa.QuestionVersion AS QuestVersion,
	q.QuestionNo AS QuestionNo,
	qa.AnswerCode AS ListCode,
	ql1.Title AS Title,
	'' AS IsMultiple,
	qa.IsOthers AS IsOthers,
	ISNULL(ql2.Title, N'') AS OthersTitle,
	'ANSWER' AS RecType,
	qa.SeqNo AS SeqNo
	FROM dbo.QuestionnaireAnswer qa
	INNER JOIN dbo.Questionnaire q 
		ON q.QuestionCode = qa.QuestionCode AND q.QuestionVersion = qa.QuestionVersion AND qa.QuestionVersion = @sVersion
	INNER JOIN dbo.QuestionnaireLang ql1
		ON qa.AnswerCode = ql1.ItemCode 
	LEFT JOIN dbo.QuestionnaireLang ql2 
		ON qa.OthersTitleCode = ql2.ItemCode AND ql2.LangCode = @sLangCode
	WHERE
	ql1.LangCode = @sLangCode
	AND qa.RecStatus = 'A'
	AND q.RecStatus = 'A'



	-- Last Step, RETURN RESULT SETS
	SELECT	
		QuestVersion,
		QuestionNo,
	    ListCode,
	    Title,
		IsMultiple,
		IsOthers,
		OthersTitle,
	    RecType,
	    SeqNo
	FROM #sResultList


	IF OBJECT_ID('tempdb..#sResultList') IS NOT NULL 
		DROP TABLE #sResultList

END
GO
