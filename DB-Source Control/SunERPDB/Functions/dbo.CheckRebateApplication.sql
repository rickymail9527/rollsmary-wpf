SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CheckRebateApplication]
(
	-- Add the parameters for the function here
	@pRowID BIGINT,
	@pActionType CHAR(1), -- I/U/C
	@pIsReviewer BIT,
	@pIsApprover BIT,
	@pJsonContent NVARCHAR(MAX),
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

	IF (@pActionType = 'I' AND ISNULL(@pJsonContent, '') = '')
	BEGIN
	    INSERT INTO
			@sResult
		VALUES
			(301, N'沒有保留回贈記錄')
		RETURN
	END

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
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM RebateApplicationDtl rad WHERE rad.RecStatus = 'A' AND rad.RowID = tmp.RowID))
				GROUP BY
					tmp.MainType
				UNION ALL
				SELECT
					rad.MainType,
					COUNT(1) AS Total
				FROM
					RebateApplicationDtl rad
				LEFT JOIN
					@sDtlTable tmp
				ON
					rad.RowID = tmp.RowID
				WHERE
					rad.RefRID = @pRowID
				AND
					rad.RecStatus = 'A'
				AND
					tmp.RowID IS NULL
				GROUP BY
					rad.MainType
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
			(216, 'The rebate application has some duplicated main type.')
		RETURN
	END
	ELSE IF @pActionType <> 'I'
	BEGIN
		DECLARE @sIsNonChangableBasicFieldUpdate BIT = 0,
				@sIsNonChangableSpecificFieldUpdate BIT = 0
		DECLARE 
				@sRecStatus CHAR(1) = NULL,
				@sAppliedReason NVARCHAR(MAX)

		SELECT @sAppliedReason = AppliedReason, @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'REBATE_APP'
		IF @sRecStatus IS NULL
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The application id does not exist.')
			RETURN
		END
	
		IF NOT EXISTS(SELECT 1 FROM [dbo].[RebateApplication] WHERE RowID = @pRowID)
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The rebate application id does not exist.')
			RETURN
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			--SELECT
			--	@sIsNonChangableSpecificFieldUpdate = 1
			--FROM
			--	@sDtlTable tmp
			--LEFT JOIN
			--	RebateApplicationDtl rad
			--ON
			--	tmp.RowID = rad.RowID
			--AND
			--	tmp.RecordState IN ('U', 'D')
			--WHERE
			--	tmp.RecordState = 'I'
			--OR
			--	(tmp.RecordState = 'U' AND rad.RowID = tmp.RowID AND (rad.AppliedAmt <> tmp.AppliedAmt OR rad.CurrCode <> tmp.CurrCode OR rad.RecStatus <> 'A'))
			--OR
			--	(tmp.RecordState = 'D' AND rad.RowID = tmp.RowID AND rad.RecStatus = 'A')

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
					(tmp.RecordState = 'I' AND NOT EXISTS(SELECT 1 FROM RebateApplicationDtl rad WHERE rad.RecStatus = 'A' AND rad.MainType = tmp.MainType))
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM RebateApplicationDtl rad WHERE rad.RecStatus = 'A' AND rad.RowID = tmp.RowID AND rad.MainType <> tmp.MainType))
				OR
					(tmp.RecordState = 'D' AND 
						((SELECT COUNT(1) AS TOTAL FROM RebateApplicationDtl currRad INNER JOIN RebateApplicationDtl rad ON currRad.RefRID = rad.RefRID AND rad.RecStatus = 'A' AND currRad.MainType = rad.MainType WHERE currRad.RecStatus = 'A' AND currRad.RowID = tmp.RowID) + 
						 CASE (SELECT 1 FROM @sDtlTable otherTemp WHERE otherTemp.RecordState = 'I' AND otherTemp.MainType = tmp.MainType) WHEN 1 THEN 1 ELSE 0 END) = 1)
			) failCases
		END
	END
	RETURN
END
GO
