SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CheckRollingApplication]
(
	-- Add the parameters for the function here
	@pRowID BIGINT,
	@pActionType CHAR(1), -- I/U/C
	@pIsReviewer BIT,
	@pIsApprover BIT,
	@pNewRecStatus CHAR(1),
	@pNewCompNo INT,
	@pNewStartDateTime DATETIME2(7),
	@pNewEndDateTime DATETIME2(7),
	@pNewAppliedAmt NUMERIC(18,4),
	@pNewCurrCode VARCHAR(3),
	@pNewAppliedReason NVARCHAR(MAX),
	@pDtlJson	NVARCHAR(MAX),
	@pAgentLst NVARCHAR(MAX) = NULL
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

	DECLARE @sAgentTable TABLE(
		RowNum INT,
		RowID BIGINT,
		AgentCodeIn VARCHAR(14),
		RecordState CHAR(1)
	)
	INSERT INTO
		@sAgentTable
	SELECT 
		RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		RowID,
		AgentCodeIn,
		RecordState
	FROM OPENJSON(@pAgentLst) WITH (
	RowID BIGINT '$.RowID', 
	AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
	RecordState CHAR(1) '$.RecordState');

	-- Check RollingApplicationAgent
	IF EXISTS (SELECT 1 FROM @sAgentTable AS sat INNER JOIN dbo.RollingApplicationAgent AS raa ON raa.AgentCodeIn = sat.AgentCodeIn AND raa.RecStatus = 'A' WHERE sat.RecordState = 'I' AND raa.RefRID = @pRowID)
	BEGIN
	    INSERT INTO @sResult
		VALUES
		(300, 'Agent duplicated.');
		RETURN;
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
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM RollingApplicationDtl cad WHERE cad.RecStatus = 'A' AND cad.RowID = tmp.RowID))
				GROUP BY
					tmp.MainType
				UNION ALL
				SELECT
					cad.MainType,
					COUNT(1) AS Total
				FROM
					RollingApplicationDtl cad
				LEFT JOIN
					@sDtlTable tmp
				ON
					cad.RowID = tmp.RowID
				WHERE
					cad.RefRID = @pRowID
				AND
					cad.RecStatus = 'A'
				AND
					tmp.RowID IS NULL
				GROUP BY
					cad.MainType
			) cad
			GROUP BY
				MainType
			HAVING
				SUM(Total) > 1
		)
	BEGIN
		INSERT INTO
			@sResult
		VALUES
			(216, 'The rolling application has some duplicated main type.')
		RETURN
	END
	ELSE IF @pActionType <> 'I'
	BEGIN
		DECLARE @sIsNonChangableBasicFieldUpdate BIT = 0,
				@sIsNonChangableSpecificFieldUpdate BIT = 0;
		DECLARE @sIsRowIDExist BIT = 0,
				@sRACompNo INT,
				@sRAStartDateTime DATETIME2(7),
				@sRAEndDateTime DATETIME2(7),
				@sRAAppliedAmt NUMERIC(18,4) = NULL,
				@sRACurrCode VARCHAR(3),
				@sRecStatus CHAR(1) = NULL,
				@sAppliedReason NVARCHAR(MAX);
	
		SELECT @sAppliedReason = AppliedReason, @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'ROLLING_APP';
		IF @sRecStatus IS NULL
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The application id does not exist.');
			RETURN;
		END;

		SELECT @sIsRowIDExist    = 1,
			   @sRACompNo        = CompNo,
			   @sRAStartDateTime = StartDateTime,
			   @sRAEndDateTime   = EndDateTime,
			   @sRAAppliedAmt    = AppliedAmt,
			   @sRACurrCode      = CurrCode
		FROM dbo.RollingApplication
		WHERE RowID = @pRowID;

		IF @sIsRowIDExist = 0
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The rolling application id does not exist.');
			RETURN;
		END;
		ELSE IF @pActionType = 'U'
		BEGIN
			IF (
				   @pNewAppliedAmt IS NOT NULL
				   OR @pNewCurrCode IS NOT NULL
			   )
			   AND
			   (
				   SELECT COUNT(1)
				   FROM dbo.RollingApplicationDtl
				   WHERE RefRID = @pRowID
						 AND RecStatus = 'A'
						 AND MainType NOT IN ( 'ONETIME_ROLLING', 'ONETIME_WITHDRAW', 'ONETIME_TRANSFER', 'ONETIME_RTN_OTHERS_IOU', 'ONETOONE_CH_PROGRAM' )
			   ) = 1
			BEGIN
				INSERT INTO @sResult
				VALUES
				(220, 'Please do not provide applied amount and currCode.');
				RETURN;
			END;
			ELSE IF (@pNewStartDateTime IS NOT NULL OR @pNewStartDateTime IS NOT NULL) AND (SELECT COUNT(1) FROM dbo.RollingApplicationDtl WHERE RefRID = @pRowID AND RecStatus = 'A' AND MainType != 'PERIOD_ROLLING') = 1
			BEGIN
				INSERT INTO
					@sResult
				VALUES
					(221, 'Please do not provide start date time and end date time.');
				RETURN;
			END;		

			IF @pNewAppliedReason <> @sAppliedReason
			BEGIN
				SET @sIsNonChangableBasicFieldUpdate = 1;
			END;

			--IF @sIsNonChangableBasicFieldUpdate = 0 OR @sIsNonChangableBasicFieldUpdate IS NULL
			--BEGIN
			--	SELECT
			--		TOP 1 @sIsNonChangableBasicFieldUpdate = 1
			--	FROM
			--		@sDtlTable tmp
			--	LEFT JOIN
			--		RollingApplicationDtl cad
			--	ON
			--		tmp.RowID = cad.RowID
			--	AND
			--		tmp.RecordState IN ('U', 'D')
			--	WHERE
			--		tmp.RecordState = 'I'
			--	OR
			--		(tmp.RecordState = 'U' AND cad.RowID = tmp.RowID AND (cad.SubType <> tmp.SubType OR cad.RecStatus <> 'A'))
			--	OR
			--		(tmp.RecordState = 'D' AND cad.RowID = tmp.RowID AND cad.RecStatus = 'A');
			--END;
			IF (
				   (
					   @pNewCompNo <> @sRACompNo OR
					   @pNewStartDateTime <> @sRAStartDateTime OR
					   (@pNewStartDateTime IS NOT NULL AND ISNULL(@pNewEndDateTime, '') <> ISNULL(@sRAEndDateTime, '')) OR
					   @pNewAppliedAmt <> @sRAAppliedAmt OR
					   @pNewCurrCode <>@sRACurrCode
				   )
				   OR EXISTS
			(
				SELECT 1
				FROM @sAgentTable                     AS sat
				LEFT JOIN dbo.RollingApplicationAgent AS raa
					ON raa.RowID = sat.RowID
					   AND sat.RecordState IN ( 'U', 'D' )
				WHERE sat.RecordState = 'I'
					  OR
					  (
						  sat.RecordState = 'U'
						  AND sat.RowID = raa.RowID
						  AND (sat.AgentCodeIn <> raa.AgentCodeIn)
					  )
					  OR
					  (
						  sat.RecordState = 'D'
						  AND sat.RowID = raa.RowID
						  AND raa.RecStatus = 'A'
					  )
			)
			   )
			BEGIN
				SET @sIsNonChangableSpecificFieldUpdate = 1;
			END;
			ELSE
			BEGIN
				SET @sIsNonChangableSpecificFieldUpdate = 0;
			END;

			IF(@pNewRecStatus NOT IN ('W', 'P', 'A') AND @sRecStatus NOT IN ('T', 'W', 'P', 'A', 'R') AND (@sIsNonChangableBasicFieldUpdate = 1 OR @sIsNonChangableSpecificFieldUpdate = 1))
			BEGIN
				INSERT INTO
					@sResult
				VALUES
					(209, 'The application cannot be edited.');
				RETURN;
			END;
			ELSE IF(@sIsNonChangableSpecificFieldUpdate = 1 AND ((@pNewRecStatus IN ('P', 'A') AND @sRecStatus = 'P' AND @pIsApprover <> 1)))
			BEGIN
				INSERT INTO @sResult
				VALUES
				(   210, CASE @sRecStatus
							 WHEN 'W' THEN
								 'Only reviewers can edit the comp no, start datetime, end datetime, applied amount, curr code and agent.'
							 ELSE
								 'Only approvers can edit the comp no, start datetime, end datetime, applied amount, curr code and agent.'
						 END);
				RETURN;
			END;

			-- Check RollingApplicationAgent
			BEGIN
				DECLARE @sTtlExistingAgent   INT = 0,
						@sToDelAgent         INT = 0,
						@sToAddAgent         INT = 0,
						@sFinalExistingAgent INT = 0;

				SELECT @sTtlExistingAgent = COUNT(DISTINCT raa.RowID),
					   @sToDelAgent       = COUNT(IIF(sat.RecordState = 'D', 1, NULL))
				FROM dbo.RollingApplicationAgent AS raa
				LEFT JOIN @sAgentTable           AS sat
					ON raa.RowID = sat.RowID
				WHERE raa.RefRID = @pRowID;

				SELECT @sToAddAgent = COUNT(1)
				FROM @sAgentTable AS sat
				WHERE sat.RecordState = 'I'
					  AND sat.RowID = 0;

				SET @sFinalExistingAgent = @sTtlExistingAgent - @sToDelAgent + @sToAddAgent;

				IF
				(
					SELECT COUNT(1)
					FROM dbo.RollingApplicationDtl
					WHERE RefRID = @pRowID
						  AND RecStatus = 'A'
						  AND MainType = 'ONETIME_TRANSFER'
				) > 0
				AND @sFinalExistingAgent < 1
				BEGIN
					INSERT INTO @sResult
					VALUES
					(301, 'Please provide at least one agent.');
					RETURN;
				END;
				ELSE
				IF
				(
					SELECT COUNT(1)
					FROM dbo.RollingApplicationDtl
					WHERE RefRID = @pRowID
						  AND RecStatus = 'A'
						  AND MainType = 'ONETIME_RTN_OTHERS_IOU'
				) > 0
				AND @sFinalExistingAgent <> 1
				BEGIN
					INSERT INTO @sResult
					VALUES
					(302, 'Please provide one agent only.');
					RETURN;
				END;
				ELSE				IF
				(
					SELECT COUNT(1)
					FROM dbo.RollingApplicationDtl
					WHERE RefRID = @pRowID
						  AND RecStatus = 'A'
						  AND MainType IN ( 'ONETIME_TRANSFER', 'ONETIME_RTN_OTHERS_IOU' )
				) = 0
				AND @sFinalExistingAgent > 0
				BEGIN
					INSERT INTO @sResult
					VALUES
					(303, 'Please do not provide any agent.');
					RETURN;
				END;
			END;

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
					(tmp.RecordState = 'I' AND NOT EXISTS(SELECT 1 FROM RollingApplicationDtl aad WHERE aad.RecStatus = 'A' AND aad.MainType = tmp.MainType))
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM RollingApplicationDtl aad WHERE aad.RecStatus = 'A' AND aad.RowID = tmp.RowID AND aad.MainType <> tmp.MainType))
				OR
					(tmp.RecordState = 'D' AND 
						((SELECT COUNT(1) AS TOTAL FROM RollingApplicationDtl currAad INNER JOIN RollingApplicationDtl aad ON currAad.RefRID = aad.RefRID AND aad.RecStatus = 'A' AND currAad.MainType = aad.MainType WHERE currAad.RecStatus = 'A' AND currAad.RowID = tmp.RowID) + 
						 CASE (SELECT 1 FROM @sDtlTable otherTemp WHERE otherTemp.RecordState = 'I' AND otherTemp.MainType = tmp.MainType) WHEN 1 THEN 1 ELSE 0 END) = 1)
			) failCases;
		END;
	END;
	RETURN
END
GO
