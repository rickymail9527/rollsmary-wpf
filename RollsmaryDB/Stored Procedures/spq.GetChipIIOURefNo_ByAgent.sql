SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetChipIIOURefNo_ByAgent]

	@pAgentCodeIn			varchar(18),
	@pCurrCode				CHAR(3),
	@pLocationGrp			VARCHAR(15) = 'mac01'

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	
	-- 2015-11-09 User 要求冇限制綁定


	--WITH cteAgentChipIData
	--AS (
	--	SELECT wIOURefNo
	--		,SUM(wCashChip) AS wTtlCashChip
	--	FROM eChipTran Chip
	--	WHERE isnull(wIOURefNo, '') != ''
	--		AND Chip.wStatus = 'O'
	--		AND Chip.wAgentCodeIn = @pAgentCodeIn
	--		AND Chip.wCurrCode = @pCurrCode
	--	GROUP BY wIOURefNo
	--	)
	WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wAmount, wTotSetAmt, wCurDateTime, wTranType, wCurrCode, wCompNo, wAgentCodeIn, wIOUType, wStatus, wIsVoid 
		  FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wRefNo, wAmount, wTotSetAmt, wCurDateTime, wTranType, wCurrCode, wCompNo, wAgentCodeIn, wIOUType, wStatus, wIsVoid  
		  FROM arch.vwIOUTran AS vit WITH (nolock)
	)
	SELECT IOU.RowID
	,IOU.wRefNo
	,IOU.wAmount
	,IOU.wAmount - IOU.wTotSetAmt AS wOutstanding
	,IOU.wCurDateTime
	,IOU.wTranType
	,IOU.wCurrCode
	FROM cteAllIOUTran IOU
	--LEFT JOIN cteAgentChipIData Chip
	--ON IOU.wRefNo = Chip.wIOURefNo
	INNER JOIN dbo.mCompany AS mc
	ON mc.wCompNo = IOU.wCompNo
	WHERE IOU.wAgentCodeIn = @pAgentCodeIn
		AND IOU.wCurrCode = @pCurrCode
		AND IOU.wIOUType = 'IOU'
		AND IOU.wStatus = 'O'
		AND IOU.wIsVoid = 'N'
		AND IOU.wTranType in ('IO','SO','CIO','PO')
		AND (@pLocationGrp = '' OR mc.wLocationGrp = @pLocationGrp)
		--AND ISNULL(chip.wTtlCashChip,0) < iou.wAmount - IOU.wTotSetAmt 
	ORDER BY IOU.wCurDateTime DESC
END




GO
