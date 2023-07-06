SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitDateListByPitTranRID]
/*
	Description:
	************
	PitSupport -- edit 本金 -> 拎 PitDate   (OP 32775)

	Remarks: 
	********
	
	Example Execution:
	******************
	exec spq.GetPitDateListByPitTranRID 80000000011236
	exec spq.GetPitDateListByPitTranRID 18000000010012 -- 有下更離場PITDATE
	exec spq.GetPitDateListByPitTranRID 10000000010337
	exec spq.GetPitDateListByPitTranRID 95000000010029
	exec spq.GetPitDateListByPitTranRID 10000000010208 -- 有下更入場PITDATE
	*/
    @pPitTranRID				BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		PitDate  DATE
	)
	*/

	DECLARE
	@sPitTranRID BIGINT = @pPitTranRID;
	
	;WITH
	ctePitDates AS (
		SELECT
		pt.CompNo,
		pt.CageCodeIn,
		pt.PitDate,
		pt.CheckOutPitDate
		FROM dbo.PitTran pt
		WHERE pt.RowID = @pPitTranRID
	),
	cteTempResult AS (
		SELECT
		ps.PitDate
		FROM dbo.PitShift AS ps
		INNER JOIN ctePitDates cpt
			ON cpt.CompNo = ps.CompNo
			AND cpt.CageCodeIn = ps.CageCodeIn
		WHERE
			ps.PitDate >= cpt.PitDate
			AND 
			(cpt.CheckOutPitDate IS NULL OR ps.PitDate <= cpt.CheckOutPitDate)
		UNION ALL
		-- 如果PITSHIFT 未有下更, 出埋下更入場/離場的PITDATE
		SELECT 
		PitDate
		FROM ctePitDates cpt
		UNION ALL 
		SELECT 
		CheckOutPitDate
		FROM ctePitDates cpt
		WHERE cpt.CheckOutPitDate IS NOT NULL
	)
	SELECT DISTINCT 
	ctr.PitDate
	FROM cteTempResult ctr
	

	

END
GO
