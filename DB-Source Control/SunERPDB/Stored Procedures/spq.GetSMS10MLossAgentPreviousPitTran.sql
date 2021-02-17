SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMS10MLossAgentPreviousPitTran]
(
    @pRowID AS BIGINT,
	@pUUID AS  VARCHAR(30)--,
	--@pStartDateTime AS DATETIME2,
	--@pEndDateTime AS DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sAllCurrList TABLE
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	);

	INSERT INTO @sAllCurrList
    SELECT fgcla.wCurrCode,
           fgcla.wCName,
           fgcla.wEName,
           fgcla.wFxRate,
           fgcla.wFxRateDivide,
           fgcla.wFxRate_Mth,
           fgcla.wFxRateDivide_Mth,
           fgcla.wToCurrCode,
           fgcla.wCurrCodeAvailable
    FROM Rollsmary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

	;WITH cteBase AS (
		SELECT
			previousPT.RowID,
			MAX(ptSMS.UUID) AS UUID,
			previousPT.CurrCode,
			previousPT.CompNo,
			mclg.wLineGrpCompCName AS LineGrpCompCName,
			previousPT.CheckOutDT,
			currentPT.RollTranNo
			--CASE WHEN ptSMS.CrtTimestamp <= currPtSMS.CrtTimestamp THEN 1 ELSE 0 END AS IsCheckOut -- at that time, the pit tran has been checked out or not
		FROM
			dbo.PitTran currentPT WITH (NOLOCK)
		INNER JOIN
			dbo.PitTran previousPT WITH (NOLOCK)
		ON
			(
				ISNULL(currentPT.RollTranNo, '') <> '' 
				AND 
					currentPT.RollTranNo = previousPT.RollTranNo	
			)
		OR
			previousPT.RowID = currentPT.RowID
		LEFT JOIN
			dbo.PitTranSMS             AS currPtSMS WITH (NOLOCK)
		ON
			currPtSMS.PitTranRID = currentPT.RowID
		AND
			currPtSMS.UUID = @pUUID
		LEFT JOIN
			dbo.PitTranSMS             AS ptSMS WITH (NOLOCK)
		ON
			ptSMS.PitTranRID = previousPT.RowID
		AND
			ptSMS.CheckOutSMS = 'Y'
		AND
			ptSMS.UUID <= currPtSMS.UUID
		LEFT JOIN 
			Rollsmary.dbo.mAgent    AS ma
		ON 
			ma.RowID = previousPT.AgentCodeIn
		LEFT JOIN
			RollsMary.dbo.mCompanyLineGrp mclg WITH (NOLOCK)
		ON
			mclg.wExpireYearMth = ''
		AND
			previousPT.CompNo = mclg.wCompNo
		AND
			previousPT.CageCodeIn = mclg.wCageCodeIn
		AND
			mclg.wLineGrp = CASE ma.wLineGrp WHEN N'外OW' THEN ma.wLineGrp ELSE '' END 
		WHERE
			currentPT.RowID = @pRowID
		AND
			previousPT.RecStatus <> 'D'
		--AND (
		--		(@pStartDateTime IS NULL AND @pEndDateTime IS NULL)
		--	OR
		--		(@pStartDateTime IS NOT NULL AND (previousPT.CheckInDT >= @pStartDateTime OR previousPT.CheckOutDT >= @pStartDateTime) AND (@pEndDateTime IS NULL OR previousPT.CheckInDT <= @pEndDateTime))
		--	OR
		--		(@pEndDateTime IS NOT NULL AND (previousPT.CheckOutDT IS NULL OR previousPT.CheckOutDT <= @pEndDateTime OR previousPT.CheckInDT <= @pEndDateTime) AND (@pStartDateTime IS NULL OR previousPT.CheckOutDT >= @pStartDateTime))
		--)
		GROUP BY
			previousPT.RowID,
			previousPT.CurrCode,
			previousPT.CompNo,
			mclg.wLineGrpCompCName,
			previousPT.CheckOutDT,
			currentPT.RollTranNo
	),
	cteWithRolling AS (
		SELECT
			TOP 1
			ert.wRolling * ISNULL(ccp.wFxRate, 1) * sacl.wFxRate AS Rolling
		FROM
			RollsMary.dbo.eRollTran ert WITH (NOLOCK)
		INNER JOIN 
			@sAllCurrList                    AS sacl
		ON 
			sacl.wCurrCode = ert.wCurrCode
		LEFT JOIN RollsMary.dbo.mChipCurrencyPeriod AS ccp
				ON ert.wCurrCode = ccp.wToCurrCode
				   AND ert.wChipCode = ccp.wChipCode
				   AND ccp.wCageCodeIn = ert.wCageCodeIn
		WHERE
			EXISTS
				(
				SELECT
					1
				FROM
					cteBase b
				WHERE
					ert.wTranNo = b.RollTranNo
				)
	)
	SELECT   
		b.RowID,
		b.CompNo,
		b.LineGrpCompCName,
		r.Rolling,
        CASE WHEN b.UUID IS NOT NULL THEN SUM(CASE ptSMS.RecType WHEN 'LEAVE' THEN ptSMS.Amt ELSE -ptSMS.Amt END) ELSE 0 END AS Amt,
		CASE WHEN ISNULL(b.CurrCode, '') = '' THEN 'HKD' ELSE b.CurrCode END AS CurrCode,
		CASE WHEN b.UUID IS NOT NULL THEN SUM(CASE ptSMS.RecType WHEN 'LEAVE' THEN ptSMS.Amt * sacl.wFxRate ELSE -ptSMS.Amt * sacl.wFxRate END) ELSE 0 END AS AmtInHKD,
		CASE WHEN b.UUID IS NOT NULL THEN 1 ELSE 0 END IsCheckOut
    FROM 
		cteBase AS b	
	LEFT JOIN
		dbo.PitTranCapital             AS ptSMS WITH (NOLOCK)
	ON 
		ptSMS.PitTranRID = b.RowID
	AND
		ptSMS.RecType IN ('LEAVE', 'CAPITAL')
	AND
		(
			ptSMS.UUID = b.UUID
			OR
			(
				ptSMS.UUID < b.UUID
				AND ptSMS.RecStatus = 'A'
			)
			OR
			(
				ptSMS.VoidUUID > b.UUID
				AND ptSMS.RecStatus = 'T'
			)
		)
	AND
		(
			ptSMS.RecType = 'CAPITAL'
			AND ptSMS.IsAddCapital = 'Y'
			OR ptSMS.RecType = 'LEAVE'
		)
	LEFT JOIN 
		@sAllCurrList AS sacl
	ON
		sacl.wCurrCode = IIF(ISNULL(b.CurrCode, '') = '', 'HKD', b.CurrCode)
	LEFT JOIN
		cteWithRolling r
	ON
		1 = 1
    GROUP BY
		b.RowID,
		b.UUID,
		b.CompNo,
		b.LineGrpCompCName,
		r.Rolling,
		b.CurrCode,
		sacl.wFxRate,
		b.CheckOutDT
	ORDER BY
		b.CheckOutDT
END
GO
