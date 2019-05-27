SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAccQueFormData]
	/* 太陽城貴賓會客人滿意度及問卷調查 */
	@pAgentCodeIn varchar(14),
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
		wVersion VARCHAR(5),
		wAgentCodeIn varchar(14),
		wAgentCode_Display nvarchar(20),
		wCName NVARCHAR(30),
		wCreateDate datetime,
		wCompNo int,
		wCompCName nvarchar(30),

		wQ1_Friend VARCHAR(1),
		wQ1_Dvertisement VARCHAR(1),
		wQ1_TravelGuideline VARCHAR(1),
		wQ1_Other VARCHAR(1),

		wQ1_OtherStr NVARCHAR(300),

		wQ2_Unsatisfied VARCHAR(1),
		wQ2_Normal VARCHAR(1),
		wQ2_Satisfied VARCHAR(1),
		wQ2_Excellent VARCHAR(1),

		wQ3_Unsatisfied VARCHAR(1),
		wQ3_Normal VARCHAR(1),
		wQ3_Satisfied VARCHAR(1),
		wQ3_Excellent VARCHAR(1),

		wQ4_RoomRes VARCHAR(1),
		wQ4_AirticketBook VARCHAR(1),
		wQ4_FerryBook VARCHAR(1),
		wQ4_HelicopterBook VARCHAR(1),
		wQ4_ConcertBook VARCHAR(1),
		wQ4_MealRes VARCHAR(1),
		wQ4_Other VARCHAR(1),

		wQ4_OtherStr NVARCHAR(300),

		wQ5_Unsatisfied VARCHAR(1),
		wQ5_Normal VARCHAR(1),
		wQ5_Satisfied VARCHAR(1),
		wQ5_Excellent VARCHAR(1),

		wHandledByName NVARCHAR(200),
		wApprovedByName NVARCHAR(200)

	)
	--select * from @sRtn return


	;WITH cteAllQuestionnaireResult AS (
	   SELECT eqr.wAgentCodeIn,
			eqr.wCompNo,
			eqr.wVersion,
			eqr.wQuestion,
			eqr.wValue,
			eqr.wOtherValue,
			eqr.wHandledBy,
			eqr.wApprovedBy 
	   FROM dbo.eQuestionnaireResult AS eqr
	  -- UNION ALL
	  -- SELECT vqr.wAgentCodeIn,
			--vqr.wCompNo,
			--vqr.wVersion,
			--vqr.wQuestion,
			--vqr.wValue,
			--vqr.wOtherValue,
			--vqr.wHandledBy,
			--vqr.wApprovedBy 
	  -- FROM arch.vwQuestionnaireResult AS vqr
	),
	cteQuestData AS (		
		SELECT 
			eqr.wAgentCodeIn,
			eqr.wCompNo,
			eqr.wValue AS wQuestion1_Value,
			eqr.wOtherValue AS wQuestion1_OtherValue,
			null AS wQuestion2_Value,
			null AS wQuestion3_Value,
			null AS wQuestion4_Value,
			null AS wQuestion4_OtherValue,
			null AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy
		from cteAllQuestionnaireResult eqr 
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
			null AS wQuestion3_Value,
			null AS wQuestion4_Value,
			null AS wQuestion4_OtherValue,
			null AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy
		from cteAllQuestionnaireResult eqr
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
			eqr.wValue AS wQuestion3_Value,
			null AS wQuestion4_Value,
			null AS wQuestion4_OtherValue,
			null AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy
		from cteAllQuestionnaireResult eqr 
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
			null AS wQuestion3_Value,
			eqr.wValue AS wQuestion4_Value,
			eqr.wOtherValue AS wQuestion4_OtherValue,
			null AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy
		from cteAllQuestionnaireResult eqr 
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
			null AS wQuestion3_Value,
			null AS wQuestion4_Value,
			null AS wQuestion4_OtherValue,
			eqr.wValue AS wQuestion5_Value,
			eqr.wHandledBy,
			eqr.wApprovedBy
		from cteAllQuestionnaireResult eqr 
		CROSS APPLY (Select wValue from @sQ5Ans) q5Ans
		WHERE 
			eqr.wAgentCodeIn = @pAgentCodeIn
			AND eqr.wVersion = @pVersion
			AND eqr.wQuestion = 'Q5'
			AND (@pQ5Ans = '' OR CHARINDEX(q5Ans.wValue,eqr.wValue) > 0)
	),
	cteQuestDataLst AS (
		SELECT 
			cteQuestData.wAgentCodeIn,
            cteQuestData.wCompNo,
            MAX(cteQuestData.wQuestion1_Value) AS wQuestion1_Value,
            MAX(cteQuestData.wQuestion1_OtherValue) AS wQuestion1_OtherValue,
            MAX(cteQuestData.wQuestion2_Value) AS wQuestion2_Value,
            MAX(cteQuestData.wQuestion3_Value) AS wQuestion3_Value,
            MAX(cteQuestData.wQuestion4_Value) AS wQuestion4_Value,
            MAX(cteQuestData.wQuestion4_OtherValue) AS wQuestion4_OtherValue,
            MAX(cteQuestData.wQuestion5_Value) AS wQuestion5_Value,
            cteQuestData.wHandledBy,
            cteQuestData.wApprovedBy 
		FROM cteQuestData
		GROUP BY 
			wAgentCodeIn, 
			wCompNo, 
			wHandledBy, 
			wApprovedBy
		HAVING
			MAX(cteQuestData.wQuestion1_Value) IS NOT NULL AND
            MAX(cteQuestData.wQuestion2_Value) IS NOT NULL AND
            MAX(cteQuestData.wQuestion3_Value) IS NOT NULL AND
            MAX(cteQuestData.wQuestion4_Value) IS NOT NULL AND
            MAX(cteQuestData.wQuestion5_Value) IS NOT NULL
	)
	select 
		@pVersion AS wVersion,
		ma.wAgentCode_Display, 
		ma.wCName,
		mc.wCName AS wCompCName,
		ma.wCreateDate,

		CASE WHEN PATINDEX('FRIEND',		cqdl.wQuestion1_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ1_Friend,
		CASE WHEN PATINDEX('DVERTISEMENT',	cqdl.wQuestion1_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ1_Dvertisement,
		CASE WHEN PATINDEX('TRAVELGUIDE',	cqdl.wQuestion1_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ1_TravelGuideline,
		CASE WHEN PATINDEX('OTHER',		cqdl.wQuestion1_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ1_Other,
		cqdl.wQuestion1_OtherValue AS wQ1_OtherStr,

		CASE WHEN PATINDEX('UNSATISFIED',	cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Unsatisfied,
		CASE WHEN PATINDEX('NORMAL',		cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Normal,
		CASE WHEN PATINDEX('SATISFIED',	cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Satisfied,
		CASE WHEN PATINDEX('EXCELLENT',	cqdl.wQuestion2_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ2_Excellent,

		CASE WHEN PATINDEX('UNSATISFIED',	cqdl.wQuestion3_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ3_Unsatisfied,
		CASE WHEN PATINDEX('NORMAL',		cqdl.wQuestion3_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ3_Normal,
		CASE WHEN PATINDEX('SATISFIED',	cqdl.wQuestion3_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ3_Satisfied,
		CASE WHEN PATINDEX('EXCELLENT',	cqdl.wQuestion3_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ3_Excellent,

		CASE WHEN CHARINDEX('ROOM_RES',			cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_RoomRes,
		CASE WHEN CHARINDEX('BOOK_AIRTICKET',	cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_AirticketBook,
		CASE WHEN CHARINDEX('BOOK_FERRY',		cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_FerryBook,
		CASE WHEN CHARINDEX('BOOK_HELICOPTER',	cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_HelicopterBook,
		CASE WHEN CHARINDEX('BOOK_CONCERT',		cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_ConcertBook,
		CASE WHEN CHARINDEX('MEAL_RES',			cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_MealRes,
		CASE WHEN CHARINDEX('OTHER',			cqdl.wQuestion4_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ4_Other,
		cqdl.wQuestion4_OtherValue AS wQ4_OtherStr,

		CASE WHEN PATINDEX('UNSATISFIED',	cqdl.wQuestion5_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ5_Unsatisfied,
		CASE WHEN PATINDEX('NORMAL',		cqdl.wQuestion5_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ5_Normal,
		CASE WHEN PATINDEX('SATISFIED',	cqdl.wQuestion5_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ5_Satisfied,
		CASE WHEN PATINDEX('EXCELLENT',	cqdl.wQuestion5_Value) > 0 THEN 'Y' ELSE 'N' END AS wQ5_Excellent,

		hu.wCName + ' ' + CAST(hu.RowID AS VARCHAR(14)) AS wHandledByName,
		au.wCName + ' ' + CAST(au.RowID AS VARCHAR(14)) AS wApprovedByName

		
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
