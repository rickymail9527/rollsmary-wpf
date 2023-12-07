SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CheckAgentLabelApplication]
(
	-- Add the parameters for the function here
	@pRowID BIGINT,
	@pActionType CHAR(1), -- I/U/C
	@pIsReviewer BIT,
	@pIsApprover BIT,
	@pNewRecStatus CHAR(1),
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
		RecordState CHAR(1)
	)
	INSERT INTO
		@sDtlTable
	SELECT
		RowID,
		MainType,
		RecordState
	FROM OPENJSON(@pDtlJson) WITH (
	RowID BIGINT '$.RowID', 
	MainType VARCHAR(30) '$.MainType',
	RecordState CHAR(1) '$.RecordState');

	IF EXISTS(
		SELECT
			MainType,
			SUM(Total)
			FROM(
				SELECT
					MainType,
					COUNT(1) AS Total
				FROM
					@sDtlTable tmp
				WHERE
					(@pActionType = 'I' OR tmp.RecordState = 'I')
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM AgentLabelApplicationDtl pad WHERE pad.RecStatus = 'A' AND pad.RowID = tmp.RowID))
				GROUP BY
					tmp.MainType
				UNION ALL
				SELECT
					pad.MainType,
					COUNT(1) AS Total
				FROM
					AgentLabelApplicationDtl pad
				LEFT JOIN
					@sDtlTable tmp
				ON
					pad.RowID = tmp.RowID
				WHERE
					pad.RefRID = @pRowID
				AND
					pad.RecStatus = 'A'
				AND
					tmp.RowID IS NULL
				GROUP BY
					pad.MainType
			) pad
			GROUP BY
				MainType
			HAVING
				SUM(Total) > 1
		)
	BEGIN
		INSERT INTO
			@sResult
		VALUES
			(216, 'The agent label application has some duplicated main type.')
		RETURN
	END
	ELSE IF @pActionType <> 'I'
	BEGIN
		DECLARE @sIsNonChangableBasicFieldUpdate BIT = 0,
				@sIsNonChangableSpecificFieldUpdate BIT = 0
		DECLARE 
				@sRecStatus CHAR(1) = NULL,
				@sAppliedReason NVARCHAR(MAX)

		SELECT @sAppliedReason = AppliedReason, @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'AGLABEL_APP'
		IF @sRecStatus IS NULL
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The application id does not exist.')
			RETURN
		END
	
		IF NOT EXISTS(SELECT 1 FROM [dbo].[AgentLabelApplication] WHERE RowID = @pRowID)
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The agent label application id does not exist.')
			RETURN
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			--SELECT
			--	@sIsNonChangableSpecificFieldUpdate = 1
			--FROM
			--	@sDtlTable tmp
			--LEFT JOIN
			--	AgentLabelApplicationDtl pad
			--ON
			--	tmp.RowID = pad.RowID
			--AND
			--	tmp.RecordState IN ('U', 'D')
			--WHERE
			--	tmp.RecordState = 'I'
			--OR
			--	(tmp.RecordState = 'U' AND pad.RowID = tmp.RowID AND (pad.AppliedAmt <> tmp.AppliedAmt OR pad.CurrCode <> tmp.CurrCode OR pad.RecStatus <> 'A'))
			--OR
			--	(tmp.RecordState = 'D' AND pad.RowID = tmp.RowID AND pad.RecStatus = 'A')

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
			--ELSE IF(@sIsNonChangableSpecificFieldUpdate = 1 AND ((@pNewRecStatus IN ('W', 'P') AND @sRecStatus = 'W' AND @pIsReviewer <> 1) OR (@pNewRecStatus IN ('A') AND @sRecStatus = 'P' AND @pIsApprover <> 1)))
			--BEGIN
			--	INSERT INTO
			--		@sResult
			--	VALUES
			--		(210, CASE @sRecStatus WHEN 'W' THEN 'Only reviewers can edit the applied amount and current code.' ELSE 'Only approvers can edit the applied amount and current code.' END)
			--	RETURN
			--END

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
					(tmp.RecordState = 'I' AND NOT EXISTS(SELECT 1 FROM AgentLabelApplicationDtl aad WHERE aad.RecStatus = 'A' AND aad.MainType = tmp.MainType))
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM AgentLabelApplicationDtl aad WHERE aad.RecStatus = 'A' AND aad.RowID = tmp.RowID AND aad.MainType <> tmp.MainType))
				OR
					(tmp.RecordState = 'D' AND 
						((SELECT COUNT(1) AS TOTAL FROM AgentLabelApplicationDtl currAad INNER JOIN AgentLabelApplicationDtl aad ON currAad.RefRID = aad.RefRID AND aad.RecStatus = 'A' AND currAad.MainType = aad.MainType WHERE currAad.RecStatus = 'A' AND currAad.RowID = tmp.RowID) + 
						 CASE (SELECT 1 FROM @sDtlTable otherTemp WHERE otherTemp.RecordState = 'I' AND otherTemp.MainType = tmp.MainType) WHEN 1 THEN 1 ELSE 0 END) = 1)
			) failCases
		END
	END
	RETURN
END
GO
