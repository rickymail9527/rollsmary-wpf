SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtlList]
	/*
		轉碼明細 (PitPad用)
		exec [spq].[GetRollTranDtlList] '80000000010050', 'N'
	*/
	@pRollTranNo		VARCHAR(14) = '80000000010050',
	@pShowAll			VARCHAR(1) = 'N'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sRollTranNo	VARCHAR(14) = @pRollTranNo,
			@sShowAll		VARCHAR(1) = @pShowAll

	/*
	DECLARE @sResult TABLE (
		wAgentCodeIn		VARCHAR(14), 
		wCurrCode			VARCHAR(3),
		wSettleCurrCode		VARCHAR(3),
		wReferRID			BIGINT,
		wRolling			NUMERIC(18,4),
		wRoll_C				NUMERIC(18,4),
		wRoll_S				NUMERIC(18,4),
		wRoll_I				NUMERIC(18,4),
		wRoll_CI			NUMERIC(18,4),
		wRoll_MI			NUMERIC(18,4),
		wRollDateTime		DATETIME2(7),
		wRemark				NVARCHAR(100)
	)
	--*/


	SELECT 
		ertd.RowID,
		ertd.wTranNo,
		ertd.wSetType,
		ertd.wAgentCodeIn,
		ertd.wCurrCode,
		ertd.wSettleCurrCode,
		ertd.wRollDateTime,
		ertd.wRemark
	INTO #sRollTranDtl
	FROM eRollTranDtl ertd 
	WHERE ertd.wTranNo = @sRollTranNo

	SELECT
		ertd.wAgentCodeIn,
		ertd.wCurrCode,
		ertd.wSettleCurrCode,
		ertdr.wReferRID,
		SUM(ertdr.wRollRatio) AS wRolling, 
		SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_C,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_S,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_I,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_CI,
		SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_MI,
		ertd.wRollDateTime,
		ertd.wRemark
	FROM #sRollTranDtl ertd
	INNER JOIN dbo.eRollTranDtlRatio ertdr
		ON ertdr.wReferRID = ertd.RowID
	WHERE 
		ertd.wTranNo = @sRollTranNo
		AND (@sShowAll = 'Y' OR ertd.wSetType = 'KEY')
	GROUP BY 
		ertd.wAgentCodeIn,
        ertd.wCurrCode,
        ertd.wSettleCurrCode,
        ertdr.wReferRID,
        ertd.wRollDateTime,
        ertd.wRemark
	ORDER BY 
		ertd.wRollDateTime DESC 

	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
		DROP TABLE #sRollTranDtl

END
GO
