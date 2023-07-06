SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetPitTranRollingAndWinLoss] 
(
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
	@pRowIDs			VARCHAR(MAX)
)
AS
BEGIN
    SET NOCOUNT ON;

	;WITH cteBase AS (
		SELECT
			currentPT.RowID,
			MAX(ptc.UUID) AS UUID,
			currentPT.CurrCode,
			c.wCName AS CompName
		FROM dbo.fnSplit(@pRowIDs,'|') AS req 
		INNER JOIN
			dbo.PitTran currentPT WITH (NOLOCK)
		ON
			CAST(req.item AS BIGINT) = currentPT.RowID
		INNER JOIN
			dbo.PitTranCapital             AS ptc WITH (NOLOCK)
		ON
			ptc.PitTranRID = currentPT.RowID
		INNER JOIN
			RollsMary.dbo.mCompany c WITH (NOLOCK)
		ON
			currentPT.CompNo = c.wCompNo
		WHERE 
			req.item <> ''
		GROUP BY
			currentPT.RowID,
			currentPT.CurrCode,
			c.wCName
	),
	cteWithRolling AS (
		SELECT
			b.RowID,
			b.UUID,
			SUM(ptr.Rolling) AS Rolling,
			b.CurrCode,
			b.CompName
		FROM
			cteBase AS b
		LEFT JOIN
			dbo.PitTranRoll ptr WITH (NOLOCK)
		ON
			ptr.PitTranRID = b.RowID
		AND
			ptr.UUID <= b.UUID
		GROUP BY
			b.RowID,
			b.UUID,
			b.CurrCode,
			b.CompName
	)
	SELECT   
		b.CompName,
		b.Rolling,
        SUM(CASE ptc.RecType WHEN 'LEAVE' THEN ptc.Amt ELSE -ptc.Amt END) AS Amt,
		b.CurrCode
    FROM 
		dbo.PitTranCapital             AS ptc WITH (NOLOCK)
	INNER JOIN
		cteWithRolling AS b
	ON 
		ptc.PitTranRID = b.RowID
	AND
		(
			ptc.UUID = b.UUID
			OR
			(
				ptc.UUID < b.UUID
				AND ptc.RecStatus = 'A'
			)
			OR
			(
				ptc.VoidUUID > b.UUID
				AND ptc.RecStatus = 'T'
			)
		)
	AND
		(
			ptc.RecType = 'CAPITAL'
			AND ptc.IsAddCapital = 'Y'
			OR ptc.RecType = 'LEAVE'
		)
	WHERE
		ptc.RecType IN ('LEAVE', 'CAPITAL')
    GROUP BY
		b.RowID,
		b.CompName,
		b.Rolling,
		b.CurrCode
	ORDER BY
		b.RowID
END
GO
