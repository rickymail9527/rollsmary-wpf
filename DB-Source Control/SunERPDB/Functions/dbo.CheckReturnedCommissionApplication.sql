SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CheckReturnedCommissionApplication]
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
		AppliedAmt NUMERIC(18, 4),
		CurrCode VARCHAR(3),
		RecordState CHAR(1)
	)
	INSERT INTO
		@sDtlTable
	SELECT
		RowID,
		AppliedAmt,
		CurrCode,
		RecordState
	FROM OPENJSON(@pDtlJson) WITH (
	RowID BIGINT '$.RowID', 
	AppliedAmt NUMERIC(18, 4) '$.AppliedAmt',
	CurrCode VARCHAR(3) '$.CurrCode',
	RecordState CHAR(1) '$.RecordState')
	IF EXISTS(
		SELECT
			CurrCode,
			SUM(Total)
			FROM(
				SELECT
					CurrCode,
					COUNT(1) AS Total
				FROM
					@sDtlTable tmp
				WHERE
					(@pActionType = 'I' OR tmp.RecordState = 'I')
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM ReturnedCommissionApplicationDtl pad WHERE pad.RecStatus = 'A' AND pad.RowID = tmp.RowID))
				GROUP BY
					tmp.CurrCode
				UNION ALL
				SELECT
					rcad.CurrCode,
					COUNT(1) AS Total
				FROM
					ReturnedCommissionApplicationDtl rcad
				LEFT JOIN
					@sDtlTable tmp
				ON
					rcad.RowID = tmp.RowID
				WHERE
					rcad.RefRID = @pRowID
				AND
					rcad.RecStatus = 'A'
				AND
					tmp.RowID IS NULL
				GROUP BY
					rcad.CurrCode
			) pad
			GROUP BY
				CurrCode
			HAVING
				SUM(Total) > 1
		)
	BEGIN
		INSERT INTO
			@sResult
		VALUES
			(216, 'The ReturnedCommission application has some duplicated currCode grouping.')
		RETURN
	END
	ELSE IF @pActionType <> 'I'
	BEGIN
		DECLARE @sIsNonChangableBasicFieldUpdate BIT = 0,
				@sIsNonChangableSpecificFieldUpdate BIT = 0
		DECLARE 
				@sRecStatus CHAR(1) = NULL,
				@sAppliedReason NVARCHAR(MAX)


		SELECT @sAppliedReason = AppliedReason, @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'RETURNCOMM_APP'
		IF @sRecStatus IS NULL
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The application id does not exist.')
			RETURN
		END
	
		IF NOT EXISTS(SELECT 1 FROM [dbo].[ReturnedCommissionApplication] WHERE RowID = @pRowID)
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The ReturnedCommission application id does not exist.')
			RETURN
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			SELECT
				TOP 1 @sIsNonChangableSpecificFieldUpdate = 1
			FROM
				@sDtlTable tmp
			LEFT JOIN
				ReturnedCommissionApplicationDtl pad
			ON
				tmp.RowID = pad.RowID
			AND
				tmp.RecordState IN ('U', 'D')
			WHERE
				tmp.RecordState = 'I'
			OR
				(tmp.RecordState = 'U' AND pad.RowID = tmp.RowID AND (pad.AppliedAmt <> tmp.AppliedAmt OR pad.CurrCode <> tmp.CurrCode OR pad.RecStatus <> 'A'))
			OR
				(tmp.RecordState = 'D' AND pad.RowID = tmp.RowID AND pad.RecStatus = 'A')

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
			END
			ELSE IF(@sIsNonChangableSpecificFieldUpdate = 1 AND ((@pNewRecStatus IN ('W', 'P') AND @sRecStatus = 'W' AND @pIsReviewer <> 1) OR (@pNewRecStatus IN ('A') AND @sRecStatus = 'P' AND @pIsApprover <> 1)))
			BEGIN
				INSERT INTO
					@sResult
				VALUES
					(210, CASE @sRecStatus WHEN 'W' THEN 'Only reviewers can edit the applied amount and current code.' ELSE 'Only approvers can edit the applied amount and current code.' END)
			END
		END
	END
	RETURN
END
GO
