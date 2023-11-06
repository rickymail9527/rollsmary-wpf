SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranCapital_ByPitTranRID]
	@pPitTranRID	BIGINT = 0,
	@pRecType		VARCHAR(10) = ''	-- CAPITAL / LEAVE

	/*
	OP 32775 PitSupport-- 改本金功能 edit 本金popup頁面
	exec [spq].[GetPitTranCapital_ByPitTranRID] 10000000010312, 'CAPITAL'
	*/

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


DECLARE @sPitTranRID	BIGINT = @pPitTranRID,
		@sRecType		VARCHAR(10) = @pRecType	-- CAPITAL / LEAVE



/*
	DECLARE @RtnResult TABLE  (
		PitTranRID		BIGINT,
		RowID			BIGINT,
		PitDate			Date,
		CurrCode		VARCHAR(3),
		Amt				NUMERIC(18,4),
		AmtType			VARCHAR(10),
		LeaveAction		VARCHAR(10),
		AmtTypeDisplay	NVARCHAR(100),
		TotalAmt		NUMERIC(22,4)	,
		SeqNo			INT
	)
*/


	;WITH ctetmpResult AS (
	SELECT 
	ptc.PitTranRID, 
	ptc.RowID, 
	ptc.PitDate, 
	pt.CurrCode, 
	ptc.Amt, 
	ptc.AmtType, 
	ptc.LeaveAction,
	CASE WHEN ptc.RecType = 'CAPITAL' THEN CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '') 
		ELSE ISNULL(lui2.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui3.Title, '') 
	END AS AmtTypeDisplay, 
	ptc.SeqNo 
	FROM dbo.PitTranCapital AS ptc
	LEFT JOIN dbo.PitTran AS pt
		ON pt.RowID = ptc.PitTranRID
	LEFT JOIN  dbo.LookUpItem AS lui
		ON lui.RecCode = ptc.AmtType
		AND lui.RecType = 'PIT_CAPITAL_TYPE'
		AND lui.RecStatus = 'A'
	LEFT JOIN dbo.LookUpItem lui2
		ON lui2.RecCode = ptc.LeaveAction
		AND lui2.RecType = 'PIT_LEAVE_ACTION'
		AND lui2.RecStatus = 'A'
	LEFT JOIN dbo.LookUpItem lui3
		ON lui3.RecCode = ptc.AmtType
		AND lui3.RecType = 'PIT_LEAVE_TYPE'
		AND lui3.RecStatus = 'A'
	WHERE ptc.PitTranRID = @sPitTranRID
	AND ptc.RecType = @sRecType
	AND ptc.RecStatus = 'A'
	)
	,
	cteTotalAmt AS (
	SELECT PitTranRID, SUM(ctr.Amt) AS TotalAmt FROM ctetmpResult ctr
	GROUP BY ctr.PitTranRID
	)
	SELECT ctr.PitTranRID,
		   ctr.RowID,
		   ctr.PitDate,
		   ctr.CurrCode,
		   ctr.Amt,
		   ctr.AmtType,
		   ctr.LeaveAction,
		   ctr.AmtTypeDisplay,		   
		   cta.TotalAmt,
		   ctr.SeqNo
		   FROM ctetmpResult ctr
	LEFT JOIN cteTotalAmt cta
	ON cta.PitTranRID = ctr.PitTranRID
	ORDER BY ctr.PitDate, ctr.SeqNo

END
GO
