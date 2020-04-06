SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAccQueFormDataV2]
	/* 太陽城貴賓會客人滿意度及問卷調查 */
	@pAgentCodeIn varchar(14),
	@pVersion INT = 2,
	@pQ1Ans VARCHAR(100) = '',
    @pQ2Ans VARCHAR(100) = '',
    @pQ3Ans VARCHAR(100) = '',
    @pQ4Ans VARCHAR(100) = '',
    @pQ5Ans VARCHAR(100) = ''
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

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

	DECLARE @sRtn TABLE (
		wVersion INT,		
		wAgentCode_Display nvarchar(20),
		wCName NVARCHAR(50),				
		wCompCName nvarchar(30),
		wCreateDate datetime2(7),

		wQ1_Friend VARCHAR(1),
		wQ1_Advertisement VARCHAR(1),
		wQ1_TravelGuideline VARCHAR(1),
		wQ1_Others VARCHAR(1),
		wQ1_OtherStr NVARCHAR(300),

		wQ2_Food VARCHAR(1),
		wQ2_Accommodation VARCHAR(1),
		wQ2_Transportation VARCHAR(1),
		wQ2_Shopping VARCHAR(1),
		wQ2_Entertainment VARCHAR(1),
		wQ2_Others VARCHAR(1),
		wQ2_OtherStr NVARCHAR(300),

		wQ3_HighlySatisfied VARCHAR(1),		
		wQ3_Satisfied VARCHAR(1),
		wQ3_Dissatisfied VARCHAR(1),
		wQ3_HighlyDissatisfied VARCHAR(1),
		wQ3_OtherStr NVARCHAR(300),

		wQ4_Dignity VARCHAR(1),
		wQ4_Diversity VARCHAR(1),
		wQ4_Innovation VARCHAR(1),
		wQ4_Others VARCHAR(1),
		wQ4_OtherStr NVARCHAR(300),

		wQ5_NoComment VARCHAR(1),
		

		wHandledByName NVARCHAR(200),
		wApprovedByName NVARCHAR(200),
		wQuestDate DATETIME2(7)
	)
	--select * from @sRtn return


	;WITH cteQuestData AS (		
		SELECT 
			eqr.wAgentCodeIn,
			eqr.wCompNo,
			eqr.wValue AS wQuestion1_Value,
			eqr.wOtherValue AS wQuestion1_OtherValue,
			null AS wQuestion2_Value,
			null AS wQuestion2_OtherValue,
			NULL AS wQuestion3_Value,
			null AS wQuestion3_OtherValue,
			null AS wQuestion4_Value,
			null AS wQuestion4_OtherValue,
			null AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy,
			eqr.wUpdDt AS wQuestDate
		from dbo.eQuestionnaireResult eqr 
		CROSS APPLY (Select wValue from @sQ1Ans) q1Ans
		WHERE 
			eqr.wAgentCodeIn = @pAgentCodeIn
			AND eqr.wVersion = @pVersion
			AND eqr.wQuestion = 'Q1'
			AND (@pQ1Ans = '' OR CHARINDEX(q1Ans.wValue,eqr.wValue) > 0)

		UNION

		SELECT 
			eqr.wAgentCodeIn,
			eqr.wCompNo,
			null AS wQuestion1_Value,
			null AS wQuestion1_OtherValue,
			eqr.wValue AS wQuestion2_Value,
			eqr.wOtherValue AS wQuestion2_OtherValue,
			null AS wQuestion3_Value,
			null AS wQuestion3_OtherValue,
			null AS wQuestion4_Value,
			null AS wQuestion4_OtherValue,
			null AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy,
			eqr.wUpdDt AS wQuestDate
		from dbo.eQuestionnaireResult eqr
		CROSS APPLY (Select wValue from @sQ2Ans) q2Ans
		WHERE 
			eqr.wAgentCodeIn = @pAgentCodeIn
			AND eqr.wVersion = @pVersion
			AND eqr.wQuestion = 'Q2'
			AND (@pQ2Ans = '' OR CHARINDEX(q2Ans.wValue,eqr.wValue) > 0)

		UNION

		SELECT 
			eqr.wAgentCodeIn,
			eqr.wCompNo,
			null AS wQuestion1_Value,
			null AS wQuestion1_OtherValue,
			null AS wQuestion2_Value,
			null AS wQuestion2_OtherValue,
			eqr.wValue AS wQuestion3_Value,
			eqr.wOtherValue AS wQuestion3_OtherValue,
			null AS wQuestion4_Value,
			null AS wQuestion4_OtherValue,
			null AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy,
			eqr.wUpdDt AS wQuestDate
		from dbo.eQuestionnaireResult eqr 
		CROSS APPLY (Select wValue from @sQ3Ans) q3Ans
		WHERE 
			eqr.wAgentCodeIn = @pAgentCodeIn
			AND eqr.wVersion = @pVersion
			AND eqr.wQuestion = 'Q3'
			AND (@pQ3Ans = '' OR CHARINDEX(q3Ans.wValue,eqr.wValue) > 0)

		UNION

		SELECT 
			eqr.wAgentCodeIn,
			eqr.wCompNo,
			null AS wQuestion1_Value,
			null AS wQuestion1_OtherValue,
			null AS wQuestion2_Value,
			null AS wQuestion2_OtherValue,
			null AS wQuestion3_Value,
			null AS wQuestion3_OtherValue,
			eqr.wValue AS wQuestion4_Value,
			eqr.wOtherValue AS wQuestion4_OtherValue,
			null AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy,
			eqr.wUpdDt AS wQuestDate
		from dbo.eQuestionnaireResult eqr 
		CROSS APPLY (Select wValue from @sQ4Ans) q4Ans
		WHERE 
			eqr.wAgentCodeIn = @pAgentCodeIn
			AND eqr.wVersion = @pVersion
			AND eqr.wQuestion = 'Q4'
			AND (@pQ4Ans = '' OR CHARINDEX(q4Ans.wValue,eqr.wValue) > 0)

		UNION

		SELECT 
			eqr.wAgentCodeIn,
			eqr.wCompNo,
			null AS wQuestion1_Value,
			null AS wQuestion1_OtherValue,
			null AS wQuestion2_Value,
			null AS wQuestion2_OtherValue,
			null AS wQuestion3_Value,
			null AS wQuestion3_OtherValue,
			null AS wQuestion4_Value,
			null AS wQuestion4_OtherValue,
			eqr.wValue AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy,
			eqr.wUpdDt AS wQuestDate
		from dbo.eQuestionnaireResult eqr 
		CROSS APPLY (Select wValue from @sQ5Ans) q5Ans
		WHERE 
			eqr.wAgentCodeIn = @pAgentCodeIn
			AND eqr.wVersion = @pVersion
			AND eqr.wQuestion = 'Q5'
			AND (@pQ5Ans = '' OR CHARINDEX(q5Ans.wValue,eqr.wValue) > 0)
	),
	cteQuestDataLst AS (
		SELECT 
			cq.wAgentCodeIn,
            cq.wCompNo,
            MAX(cq.wQuestion1_Value) AS wQuestion1_Value,
            MAX(cq.wQuestion1_OtherValue) AS wQuestion1_OtherValue,
            MAX(cq.wQuestion2_Value) AS wQuestion2_Value,
			MAX(cq.wQuestion2_OtherValue) AS wQuestion2_OtherValue,
            MAX(cq.wQuestion3_Value) AS wQuestion3_Value,
			MAX(cq.wQuestion3_OtherValue) AS wQuestion3_OtherValue,
            MAX(cq.wQuestion4_Value) AS wQuestion4_Value,
            MAX(cq.wQuestion4_OtherValue) AS wQuestion4_OtherValue,
            MAX(cq.wQuestion5_Value) AS wQuestion5_Value,
            cq.wHandledBy,
            cq.wApprovedBy,
			MAX(cq.wQuestDate) AS wQuestDate
		FROM cteQuestData cq
		GROUP BY 
			cq.wAgentCodeIn, 
			cq.wCompNo, 
			cq.wHandledBy, 
			cq.wApprovedBy
		HAVING
			MAX(cq.wQuestion1_Value) IS NOT NULL AND
            MAX(cq.wQuestion2_Value) IS NOT NULL AND
            MAX(cq.wQuestion3_Value) IS NOT NULL AND
            MAX(cq.wQuestion4_Value) IS NOT NULL AND
            MAX(cq.wQuestion5_Value) IS NOT NULL
	)
	select 
		@pVersion AS wVersion,
		ma.wAgentCode_Display, 
		ma.wCName,
		mc.wCName AS wCompCName,
		ma.wCreateDate,

		CASE WHEN CHARINDEX('FRIEND',		cqdl.wQuestion1_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ1_Friend,
		CASE WHEN CHARINDEX('DVERTISEMENT',	cqdl.wQuestion1_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ1_Advertisement,
		CASE WHEN CHARINDEX('TRAVELGUIDE',	cqdl.wQuestion1_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ1_TravelGuideline,
		CASE WHEN CHARINDEX('OTHER',		cqdl.wQuestion1_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ1_Others,
		cqdl.wQuestion1_OtherValue AS wQ1_OtherStr,

		CASE WHEN CHARINDEX('FOOD',	cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Food,
		CASE WHEN CHARINDEX('ACCOMMODATION',		cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Accommodation,
		CASE WHEN CHARINDEX('TRANSPORT',	cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Transportation,
		CASE WHEN CHARINDEX('SHOPPING',	cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Shopping,
		CASE WHEN CHARINDEX('ENTERTAINMENT',	cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Entertainment,
		CASE WHEN CHARINDEX('OTHERS',	cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Others,
		cqdl.wQuestion2_OtherValue AS wQ2_OtherStr,

		CASE WHEN PATINDEX('HIGHLYSATISFIED',	cqdl.wQuestion3_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ3_HighlySatisfied,
		CASE WHEN PATINDEX('SATISFIED',		cqdl.wQuestion3_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ3_Satisfied,
		CASE WHEN PATINDEX('DISSATISFIED',	cqdl.wQuestion3_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ3_Dissatisfied,
		CASE WHEN PATINDEX('HIGHLYDISSATISFIED',	cqdl.wQuestion3_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ3_HighlyDissatisfied,
		cqdl.wQuestion3_OtherValue AS wQ3_OtherStr,

		CASE WHEN CHARINDEX('DIGNITY',			cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_Dignity,
		CASE WHEN CHARINDEX('DIVERSITY',	cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_Diversity,
		CASE WHEN CHARINDEX('INNOVATION',		cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_Innovation,
		CASE WHEN CHARINDEX('OTHERS',	cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_Others,
		cqdl.wQuestion4_OtherValue AS wQ4_OtherStr,

		CASE WHEN PATINDEX('YES',	cqdl.wQuestion5_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ5_NoComment,

		hu.wCName + ' ' + CAST(hu.RowID AS VARCHAR(14)) AS wHandledByName,
		au.wCName + ' ' + CAST(au.RowID AS VARCHAR(14)) AS wApprovedByName,
		cqdl.wQuestDate

		
	from mAgent ma
	inner join cteQuestDataLst cqdl
		on cqdl.wAgentCodeIn = ma.wAgentCodeIn
	inner join mCompany mc
		on mc.wCompNo = cqdl.wCompNo
	LEFT JOIN dbo.mUsr hu
		ON hu.RowID = cqdl.wHandledBy
	LEFT JOIN dbo.mUsr au
		ON au.RowID = cqdl.wApprovedby
	where 
		ma.wAgentCodeIn = @pAgentCodeIn


END
GO
