SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CheckAccountInfoApplication]
(
	-- Add the parameters for the function here
	@pRowID BIGINT,
	@pActionType CHAR(1), -- I/U/C
	@pIsReviewer BIT,
	@pIsApprover BIT,
	@pNewRecStatus CHAR(1),
	@pAgAAgentCodeIn VARCHAR(14), -- AgentApplication
	@pAIAAgentCodeIn VARCHAR(14), -- AccountInfoApplication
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
	RecordState CHAR(1) '$.RecordState');

	IF EXISTS
	(
		SELECT 1
		FROM dbo.AgentApplication AS aga
		INNER JOIN dbo.AccountInfoApplication AS aia
			ON aia.RowID = aga.AppRID
		WHERE RecType = 'ACCTINFO_APP'
			  AND RecStatus IN ( 'W', 'P', 'A', 'F' )
			  AND @pActionType = 'I'
			  AND aga.AgentCodeIn = @pAgAAgentCodeIn
			  AND aia.AgentCodeIn = @pAIAAgentCodeIn
	)
	BEGIN
		INSERT INTO @sResult
		VALUES
		(300, N'請先處理未完成的申請')
		RETURN
	END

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
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM AccountInfoApplicationDtl cad WHERE cad.RecStatus = 'A' AND cad.RowID = tmp.RowID))
				GROUP BY
					tmp.MainType,
					tmp.SubType
				UNION ALL
				SELECT
					cad.MainType,
					cad.SubType,
					COUNT(1) AS Total
				FROM
					AccountInfoApplicationDtl cad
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
					cad.MainType,
					cad.SubType
			) cad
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
			(216, 'The account info application has some duplicated main and sub type grouping.')
		RETURN
	END
	ELSE IF @pActionType <> 'I'
	BEGIN
		DECLARE @sIsNonChangableBasicFieldUpdate BIT = 0,
				@sIsNonChangableSpecificFieldUpdate BIT = 0
		DECLARE @sIsRowIDExist BIT = 0,
				@sCACreditExpiryDate DATE,
				@sCAAppliedAmt NUMERIC(18,4) = NULL,
				@sCACurrCode VARCHAR(3),
				@sRecStatus CHAR(1) = NULL,
				@sAppliedReason NVARCHAR(MAX)
	
		SELECT @sAppliedReason = AppliedReason, @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'ACCTINFO_APP'
		IF @sRecStatus IS NULL
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The application id does not exist.')
			RETURN
		END
		SELECT @sIsRowIDExist = 1 FROM [dbo].[AccountInfoApplication] WHERE RowID = @pRowID
		IF @sIsRowIDExist = 0
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The account info application id does not exist.')
			RETURN
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			--IF @pNewAppliedAmt IS NOT NULL AND (SELECT COUNT(1) FROM dbo.AccountInfoApplicationDtl WHERE RefRID = @pRowID AND RecStatus = 'A' AND MainType != 'EXTEND') = 0
			--BEGIN
			--	INSERT INTO
			--		@sResult
			--	VALUES
			--		(220, 'For only EXTEND mainType, please do not provide applied amount. Otherwise, please provide a positive applied amount.')
			--	RETURN
			--END
			--ELSE IF @pNewCreditExpiryDate IS NOT NULL AND (SELECT COUNT(1) FROM dbo.AccountInfoApplicationDtl WHERE RefRID = @pRowID AND RecStatus = 'A' AND MainType NOT IN ('INCREASE', 'REDUCE')) = 0
			--BEGIN
			--	INSERT INTO
			--		@sResult
			--	VALUES
			--		(221, 'For only INCREASE and REDUCE mainTypes, please do not provide credit expiry date. Otherwise, please provide a valid credit expiry date.')
			--	RETURN
			--END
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
					AccountInfoApplicationDtl cad
				ON
					tmp.RowID = cad.RowID
				AND
					tmp.RecordState IN ('U', 'D')
				WHERE
					tmp.RecordState = 'I'
				OR
					(tmp.RecordState = 'U' AND cad.RowID = tmp.RowID AND (cad.SubType <> tmp.SubType OR cad.RecStatus <> 'A'))
				OR
					(tmp.RecordState = 'D' AND cad.RowID = tmp.RowID AND cad.RecStatus = 'A')
			END

			--IF (@pNewCreditExpiryDate <> @sCACreditExpiryDate OR @pNewCurrCode <> @sCACurrCode) OR ((@pNewAppliedAmt <> @sCAAppliedAmt OR @pNewCurrCode <> @sCACurrCode) AND @pIsApprover <> 1)
			--BEGIN
			--	SET @sIsNonChangableSpecificFieldUpdate = 1
			--END
			--ELSE
			--BEGIN
			--	SET @sIsNonChangableSpecificFieldUpdate = 0
			--END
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
			--		(210, CASE @sRecStatus WHEN 'W' THEN 'Only reviewers can edit the expiry date, applied amount and current code.' ELSE 'Only approvers can edit the expiry date, applied amount and current code.' END)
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
					(tmp.RecordState = 'I' AND NOT EXISTS(SELECT 1 FROM AccountInfoApplicationDtl aad WHERE aad.RecStatus = 'A' AND aad.MainType = tmp.MainType))
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM AccountInfoApplicationDtl aad WHERE aad.RecStatus = 'A' AND aad.RowID = tmp.RowID AND aad.MainType <> tmp.MainType))
				OR
					(tmp.RecordState = 'D' AND 
						((SELECT COUNT(1) AS TOTAL FROM AccountInfoApplicationDtl currAad INNER JOIN AccountInfoApplicationDtl aad ON currAad.RefRID = aad.RefRID AND aad.RecStatus = 'A' AND currAad.MainType = aad.MainType WHERE currAad.RecStatus = 'A' AND currAad.RowID = tmp.RowID) + 
						 CASE (SELECT 1 FROM @sDtlTable otherTemp WHERE otherTemp.RecordState = 'I' AND otherTemp.MainType = tmp.MainType) WHEN 1 THEN 1 ELSE 0 END) = 1)
			) failCases
		END
	END
	RETURN
END
GO
