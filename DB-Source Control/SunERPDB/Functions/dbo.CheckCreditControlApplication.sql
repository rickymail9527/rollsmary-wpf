SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CheckCreditControlApplication]
(
	-- Add the parameters for the function here
	@pRowID BIGINT,
	@pActionType CHAR(1), -- I/U/C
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
		SubType VARCHAR(30),
		RecordState CHAR(1)
	)
	INSERT INTO
		@sDtlTable
	SELECT
		RowID,
		MainType,
		SubType,
		RecordState
	FROM OPENJSON(@pDtlJson) WITH (
	RowID BIGINT '$.RowID', 
	MainType VARCHAR(30) '$.MainType',
	SubType VARCHAR(30) '$.SubType',
	RecordState CHAR(1) '$.RecordState')
	IF EXISTS(
		SELECT
			MainType,
			SubType,
			SUM(Total)
			FROM(
				SELECT
					MainType,
					SubType,
					COUNT(1) AS Total
				FROM
					@sDtlTable tmp
				WHERE
					(@pActionType = 'I' OR tmp.RecordState = 'I')
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM CreditControlApplicationDtl ccad WHERE ccad.RecStatus = 'A' AND ccad.RowID = tmp.RowID))
				GROUP BY
					tmp.MainType,
					tmp.SubType
				UNION ALL
				SELECT
					ccad.MainType,
					ccad.SubType,
					COUNT(1) AS Total
				FROM
					CreditControlApplicationDtl ccad
				LEFT JOIN
					@sDtlTable tmp
				ON
					ccad.RowID = tmp.RowID
				WHERE
					ccad.RefRID = @pRowID
				AND
					ccad.RecStatus = 'A'
				AND
					tmp.RowID IS NULL
				GROUP BY
					ccad.MainType,
					ccad.SubType
			) ccad
			GROUP BY
				MainType,
				SubType
			HAVING
				SUM(Total) > 1
		)
	BEGIN
		INSERT INTO
			@sResult
		VALUES
			(216, 'The credit control application has some duplicated main and sub type grouping.')
		RETURN
	END
	ELSE IF @pActionType <> 'I'
	BEGIN
		DECLARE @sIsNonChangableBasicFieldUpdate BIT = 0
		DECLARE 
				@sRecStatus CHAR(1) = NULL,
				@sAppliedReason NVARCHAR(MAX)

		SELECT @sAppliedReason = AppliedReason, @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'CREDITCONTROL_APP'
		IF @sRecStatus IS NULL
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The application id does not exist.')
			RETURN
		END
	
		IF NOT EXISTS(SELECT 1 FROM [dbo].[CreditControlApplication] WHERE RowID = @pRowID)
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The credit control application id does not exist.')
			RETURN
		END
		IF @pActionType = 'U'
		BEGIN
			IF @pNewAppliedReason <> @sAppliedReason
			BEGIN
				SET @sIsNonChangableBasicFieldUpdate = 1
			END

			IF @sIsNonChangableBasicFieldUpdate = 0 OR @sIsNonChangableBasicFieldUpdate IS NULL
			BEGIN
				SELECT
					TOP 1 @sIsNonChangableBasicFieldUpdate = 1
				FROM
					@sDtlTable tmp
				LEFT JOIN
					CreditControlApplicationDtl ccad
				ON
					tmp.RowID = ccad.RowID
				AND
					tmp.RecordState IN ('U', 'D')
				WHERE
					tmp.RecordState = 'I'
				OR
					(tmp.RecordState = 'U' AND ccad.RowID = tmp.RowID AND (ccad.MainType <> tmp.MainType OR ccad.SubType <> tmp.SubType OR ccad.RecStatus <> 'A'))
				OR
					(tmp.RecordState = 'D' AND ccad.RowID = tmp.RowID AND ccad.RecStatus = 'A')
			END
			

			IF((@pNewRecStatus NOT IN ('W', 'P', 'A') OR @sRecStatus NOT IN ('T', 'W', 'P', 'A', 'R')) AND @sIsNonChangableBasicFieldUpdate = 1)
			BEGIN
				INSERT INTO
					@sResult
				VALUES
					(209, 'The application cannot be edited.')
				RETURN
			END
			ELSE
			BEGIN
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
						(tmp.RecordState = 'I' AND NOT EXISTS(SELECT 1 FROM CreditControlApplicationDtl ccad WHERE ccad.RecStatus = 'A' AND ccad.MainType = tmp.MainType))
					OR
						(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM CreditControlApplicationDtl ccad WHERE ccad.RecStatus = 'A' AND ccad.RowID = tmp.RowID AND ccad.MainType <> tmp.MainType))
					OR
						(tmp.RecordState = 'D' AND 
							((SELECT COUNT(1) AS TOTAL FROM CreditControlApplicationDtl currCcad INNER JOIN CreditControlApplicationDtl ccad ON currCcad.RefRID = ccad.RefRID AND ccad.RecStatus = 'A' AND currCcad.MainType = ccad.MainType WHERE currCcad.RecStatus = 'A' AND currCcad.RowID = tmp.RowID) + 
							 CASE (SELECT 1 FROM @sDtlTable otherTemp WHERE otherTemp.RecordState = 'I' AND otherTemp.MainType = tmp.MainType) WHEN 1 THEN 1 ELSE 0 END) = 1)
				) failCases
			END
		END
	END
	RETURN
END
GO
