SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[CheckInstantRebateApplication]
(
	-- Add the parameters for the function here
	@pRowID BIGINT,
	@pActionType CHAR(1), -- I/U/C
	@pIsApprover BIT,
	@pNewRecStatus CHAR(1),
	@pNewCompNo INT,
	@pNewCustomerRID BIGINT,
	@pNewAppliedAmt NUMERIC(18,4),
	@pNewCurrCode VARCHAR(3),
	@pNewReferRID BIGINT,
	@pNewCustType VARCHAR(10),
	@pNewAppliedReason NVARCHAR(MAX),
	@pDtlJson	NVARCHAR(MAX)
)
RETURNS @sResult TABLE (
	ErrCode INT,
	ErrMsg	NVARCHAR(200)
)
AS
BEGIN

	DECLARE @sAuthAccess TABLE(
		AgentCodeIn		VARCHAR(14),
		wAuComm			CHAR(1), -- 取佣
		wAuStore		CHAR(1), -- 取存碼
		wAuIOU			CHAR(1) -- 簽貸款
	)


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

	-- Check InstantRebateApplicationAgent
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
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM InstantRebateApplicationDtl irad WHERE irad.RecStatus = 'A' AND irad.RowID = tmp.RowID))
				GROUP BY
					tmp.MainType
				UNION ALL
				SELECT
					irad.MainType,
					COUNT(1) AS Total
				FROM
					InstantRebateApplicationDtl irad
				LEFT JOIN
					@sDtlTable tmp
				ON
					irad.RowID = tmp.RowID
				WHERE
					irad.RefRID = @pRowID
				AND
					irad.RecStatus = 'A'
				AND
					tmp.RowID IS NULL
				GROUP BY
					irad.MainType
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
			(216, 'The instant rebate application has some duplicated main type.')
		RETURN
	END
	ELSE IF @pActionType <> 'I'
	BEGIN
		DECLARE @sIsNonChangableBasicFieldUpdate BIT = 0,
				@sIsNonChangableSpecificFieldUpdate BIT = 0;
		DECLARE @sIsRowIDExist BIT = 0,
				@sIRACompNo INT,
				@sIRAAppliedAmt NUMERIC(18,4) = NULL,
				@sIRACurrCode VARCHAR(3),
				@sIRACustomerRID BIGINT,
				@sRecStatus CHAR(1) = NULL,
				 -- OP#44522
				@sIRAReferRID BIGINT,
				@sAppliedReason NVARCHAR(MAX);
	
		SELECT @sAppliedReason = AppliedReason, @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'INSREBATE_APP';
		IF @sRecStatus IS NULL
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The application id does not exist.');
			RETURN;
		END;

		SELECT @sIsRowIDExist    = 1,
			   @sIRACompNo       = CompNo,
			   @sIRAAppliedAmt   = AppliedAmt,
			   @sIRACurrCode     = CurrCode,
			   @sIRACustomerRID  = CustomerRID,
			    -- OP#44522
			   @sIRAReferRID  = ReferRID

		FROM dbo.InstantRebateApplication
		WHERE RowID = @pRowID;

		IF @sIsRowIDExist = 0
		BEGIN
			INSERT INTO
				@sResult
			VALUES
				(202, 'The instant rebate application id does not exist.');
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
				   FROM dbo.InstantRebateApplicationDtl
				   WHERE RefRID = @pRowID
						 AND RecStatus = 'A'
						 AND MainType NOT IN ( 'QUICK_IOU' )
			   ) = 1
			BEGIN
				INSERT INTO @sResult
				VALUES
				(220, 'Please do not provide applied amount and currCode.');
				RETURN;
			END;

			IF (@pNewReferRID <> @sIRAReferRID) -- OP#44522 (客人的option list要join 授權人list)
			BEGIN
					INSERT INTO
						@sResult
					VALUES
						(223, 'The customer can not be changed.');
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
				       @pNewCompNo <> @sIRACompNo OR
					   @pNewAppliedAmt <> @sIRAAppliedAmt OR
					   @pNewCurrCode <> @sIRACurrCode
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
								 'Only reviewers can edit the applied amount, curr code, compNo.'
							 ELSE
								 'Only approvers can edit the applied amount, curr code, compNo.'
						 END);
				RETURN;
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
					(tmp.RecordState = 'I' AND NOT EXISTS(SELECT 1 FROM InstantRebateApplicationDtl irad WHERE irad.RecStatus = 'A' AND irad.MainType = tmp.MainType))
				OR
					(tmp.RecordState = 'U' AND EXISTS(SELECT 1 FROM InstantRebateApplicationDtl irad WHERE irad.RecStatus = 'A' AND irad.RowID = tmp.RowID AND irad.MainType <> tmp.MainType))
				OR
					(tmp.RecordState = 'D' AND 
						((SELECT COUNT(1) AS TOTAL FROM InstantRebateApplicationDtl currIrad INNER JOIN InstantRebateApplicationDtl aad ON currIrad.RefRID = aad.RefRID AND aad.RecStatus = 'A' AND currIrad.MainType = aad.MainType WHERE currIrad.RecStatus = 'A' AND currIrad.RowID = tmp.RowID) + 
						 CASE (SELECT 1 FROM @sDtlTable otherTemp WHERE otherTemp.RecordState = 'I' AND otherTemp.MainType = tmp.MainType) WHEN 1 THEN 1 ELSE 0 END) = 1)
			) failCases;
		END;
	END;
	ELSE IF @pActionType = 'I'
	BEGIN
		IF (
		(NOT EXISTS(SELECT 1 FROM dbo.Customer WHERE RowID = @pNewReferRID) AND @pNewCustType = 'CUST') 
		OR 
		(NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mAgent ma WHERE ma.RowID = @pNewReferRID) AND @pNewCustType IN ('BOSS','OWNER','AUTH') )
		) 
		BEGIN
				INSERT INTO
					@sResult
				VALUES
					(222, 'The customer does not exists.');
				RETURN;
		END;

		-- new checking OP# 44544
		-- if @pNewCustType = 'AUTH'  CHECK if = 全授權人
		IF @pNewCustType = 'AUTH' 
		BEGIN
			INSERT INTO @sAuthAccess
			(
			    AgentCodeIn,
			    wAuComm,
			    wAuStore,
			    wAuIOU
			)
			SELECT
			maaa.wAgentCodeIn AS AgentCodeIn,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU
			FROM RollsMary.dbo.mLookUp mlu
			LEFT JOIN RollsMary.dbo.mAgentAuthAccess maaa
				ON maaa.wAuTypeCode = mlu.wCode
			WHERE 
			mlu.wType = 'AG_AUTH_ACCESS'
			AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_STORE')
			AND maaa.wAgentCodeIn = CAST( @pNewReferRID AS VARCHAR(14))
			GROUP BY maaa.wAgentCodeIn

			IF 
			(SELECT COUNT(1) FROM @sAuthAccess AS saa WHERE (saa.wAuComm = 'N' OR saa.wAuStore = 'N' OR saa.wAuIOU = 'N') ) > 0 
			OR 
			(SELECT COUNT(1) FROM @sAuthAccess AS saa) = 0
			BEGIN
				INSERT INTO
					@sResult
				VALUES
					(223, 'The customer(auth) does not have enough permission.');
				RETURN;
			END

		END


	-- return 



	END
	RETURN
END
GO
