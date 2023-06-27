SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CheckSpecificCommissionApplication]
(
	-- Add the parameters for the function here
	@pRowID BIGINT,
	@pActionType CHAR(1), -- I/U/C
	@pIsReviewer BIT,
	@pIsApprover BIT,
	@pNewRecStatus CHAR(1),
	@pRollSourceTypeList NVARCHAR(MAX),
	@pNewAppliedReason NVARCHAR(MAX),
	@pDtlJson	NVARCHAR(MAX)
)
RETURNS @sResult TABLE (
	ErrCode INT,
	ErrMsg	NVARCHAR(200)
)
AS
BEGIN
	DECLARE @sDtlTable TABLE(
		RowID BIGINT,
		MainType VARCHAR(30),
		SubType VARCHAR(30),
		AppliedAmt NUMERIC(18, 4),
		CurrCode VARCHAR(3),
		ExtraPoint NUMERIC(18, 4),
		RecordState CHAR(1)
	)
	INSERT INTO
		@sDtlTable
	SELECT
		RowID,
		MainType,
		SubType,
		AppliedAmt,
		CurrCode,
		ExtraPoint,
		RecordState
	FROM OPENJSON(@pDtlJson) WITH (
	RowID BIGINT '$.RowID', 
	MainType VARCHAR(30) '$.MainType',
	SubType VARCHAR(30) '$.SubType',
	AppliedAmt NUMERIC(18, 4) '$.AppliedAmt',
	CurrCode VARCHAR(3) '$.CurrCode',
	ExtraPoint NUMERIC(18, 4) '$.ExtraPoint',
	RecordState CHAR(1) '$.RecordState')
	DECLARE @sRollSourceTypeTable TABLE(
		RowID BIGINT,
		RollSourceType VARCHAR(10),
		RecordState CHAR(1)
	)

	IF EXISTS(
		SELECT
			MainType,
			SubType,
			CurrCode,
			SUM(Total)
			FROM(
				SELECT
					MainType,
					SubType,
					CurrCode,
					COUNT(1) AS Total
				FROM
					@sDtlTable tmp
				WHERE
					(@pActionType = 'I' OR tmp.RecordState = 'I')
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM SpecificCommissionApplicationDtl scad WHERE scad.RecStatus = 'A' AND scad.RowID = tmp.RowID))
				GROUP BY
					tmp.MainType,
					tmp.SubType,
					tmp.CurrCode
				UNION ALL
				SELECT
					scad.MainType,
					scad.SubType,
					scad.CurrCode,
					COUNT(1) AS Total
				FROM
					SpecificCommissionApplicationDtl scad
				LEFT JOIN
					@sDtlTable tmp
				ON
					scad.RowID = tmp.RowID
				WHERE
					scad.RefRID = @pRowID
				AND
					scad.RecStatus = 'A'
				AND
					tmp.RowID IS NULL
				GROUP BY
					scad.MainType,
					scad.SubType,
					scad.CurrCode
			) scad
			GROUP BY
				MainType,
				SubType,
				CurrCode
			HAVING
				SUM(Total) > 1
		)
	BEGIN
		INSERT INTO
			@sResult
		VALUES
			(216, 'The specific commission application has some duplicated main type and subType and currCode grouping.')
		RETURN
	END
	ELSE IF @pActionType <> 'I'
	BEGIN
		DECLARE @sIsNonChangableBasicFieldUpdate BIT = 0,
				@sIsNonChangableSpecificFieldUpdate BIT = 0
		DECLARE 
				@sRecStatus CHAR(1) = NULL,
				@sAppliedReason NVARCHAR(MAX)

		SELECT @sAppliedReason = AppliedReason, @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'SPECIFICCOMM_APP'
		IF @sRecStatus IS NULL
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The application id does not exist.')
			RETURN
		END
	
		IF NOT EXISTS(SELECT 1 FROM [dbo].[SpecificCommissionApplication] WHERE RowID = @pRowID)
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The specific commission application id does not exist.')
			RETURN
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			SELECT
				TOP 1 @sIsNonChangableSpecificFieldUpdate = 1
			FROM
				@sDtlTable tmp
			LEFT JOIN
				SpecificCommissionApplicationDtl scad
			ON
				tmp.RowID = scad.RowID
			AND
				tmp.RecordState IN ('U', 'D')
			WHERE
				tmp.RecordState = 'I'
			OR
				(tmp.RecordState = 'U' AND scad.RowID = tmp.RowID AND (scad.AppliedAmt <> tmp.AppliedAmt OR scad.CurrCode <> tmp.CurrCode OR scad.ExtraPoint <> tmp.ExtraPoint OR scad.RecStatus <> 'A'))
			OR
				(tmp.RecordState = 'D' AND scad.RowID = tmp.RowID AND scad.RecStatus = 'A')

			IF @pNewAppliedReason <> @sAppliedReason
			BEGIN
				SET @sIsNonChangableBasicFieldUpdate = 1
			END

			IF(@pNewRecStatus NOT IN ('W', 'P', 'A') AND @sRecStatus NOT IN ('T', 'W', 'P', 'A', 'R') AND (@sIsNonChangableBasicFieldUpdate = 1 OR @sIsNonChangableSpecificFieldUpdate = 1))
			BEGIN
				INSERT INTO
					@sResult
				VALUES
					(209, 'The application cannot be edited.')
				RETURN
			END
			ELSE IF(@sIsNonChangableSpecificFieldUpdate = 1 AND ((@pNewRecStatus IN ('W', 'P') AND @sRecStatus = 'W' AND @pIsReviewer <> 1) OR (@pNewRecStatus IN ('A') AND @sRecStatus = 'P' AND @pIsApprover <> 1)))
			BEGIN
				INSERT INTO
					@sResult
				VALUES
					(210, CASE @sRecStatus WHEN 'W' THEN 'Only reviewers can edit the applied amount, currency code and extra point.' ELSE 'Only approvers can edit the applied amount, currency code and extra point.' END)
				RETURN
			END
			INSERT INTO
				@sResult
			SELECT
				CASE RecordState WHEN 'I' THEN 217 WHEN 'U' THEN 218 ELSE 219 END AS ErrCode,
				CASE RecordState WHEN 'I' THEN 'A new main type is not allowed after creation.' WHEN 'U' THEN 'The main type cannot be updated.' ELSE 'For each existing main type, there must be at least one active record.' END AS ErrMsg
			FROM (
				SELECT
					DISTINCT tmp.RecordState
				FROM
					@sDtlTable tmp
				WHERE
					(tmp.RecordState = 'I' AND NOT EXISTS(SELECT 1 FROM SpecificCommissionApplicationDtl aad WHERE aad.RecStatus = 'A' AND aad.MainType = tmp.MainType))
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM SpecificCommissionApplicationDtl aad WHERE aad.RecStatus = 'A' AND aad.RowID = tmp.RowID AND aad.MainType <> tmp.MainType))
				OR
					(tmp.RecordState = 'D' AND 
						((SELECT COUNT(1) AS TOTAL FROM SpecificCommissionApplicationDtl currAad INNER JOIN SpecificCommissionApplicationDtl aad ON currAad.RefRID = aad.RefRID AND aad.RecStatus = 'A' AND currAad.MainType = aad.MainType WHERE currAad.RecStatus = 'A' AND currAad.RowID = tmp.RowID) + 
						 CASE (SELECT 1 FROM @sDtlTable otherTemp WHERE otherTemp.RecordState = 'I' AND otherTemp.MainType = tmp.MainType) WHEN 1 THEN 1 ELSE 0 END) = 1)
			) failCases
		END
	END

	INSERT INTO
		@sRollSourceTypeTable
	SELECT
		RowID,
		RollSourceType,
		RecordState
	FROM OPENJSON(@pRollSourceTypeList) WITH (
		RowID BIGINT '$.RowID',
		RollSourceType VARCHAR(10) '$.RollSourceType',
		RecordState CHAR(1) '$.RecordState')

	IF EXISTS(SELECT 1 FROM @sDtlTable WHERE MainType IN ('CASH_COND', 'SHARE_COND')) BEGIN
		IF NOT EXISTS(SELECT 1 FROM @sRollSourceTypeTable) BEGIN
			INSERT INTO
				@sResult
			VALUES
				(230, 'RollSourceType should exist in this main type.')
			RETURN
		END
	END
	ELSE IF EXISTS(SELECT 1 FROM @sRollSourceTypeTable) BEGIN
		INSERT INTO
			@sResult
		VALUES
			(231, 'RollSourceType should not exist in this main type.')
		RETURN
	END

	RETURN
END
GO
