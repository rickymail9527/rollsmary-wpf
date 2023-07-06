SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[spqGetCounterRollingPrincipalDtl]
(
	@pTranNo AS 	VARCHAR(14)
)
AS
BEGIN
--EXEC	[dbo].[spqGetCounterRollingPrincipalDtl] @pTranNo = N'1000280380'
SET NOCOUNT ON
	SELECT 
		erd.RowID,
		erd.wRolling/10000 as wRolling,
		ISNULL(eit.wTranType,'CASH') as wTranType,
		eit.wRefNo,
		eit.wAmount/10000 as wAmount,
		eit.wTotSetAmt/10000 as wTotSetAmt,
		erd.wrollDateTime,
		erd.wRemark,
		erd.wIsMthInterestRoll,
		erd.wIsLocalCapital 
	FROM 
		eRollTranDtl as erd 
	LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID = erd.RowID
	LEFT JOIN 
		eIOUTran as eit on  ertdi.wIOURefNo=eit.wRefNo
	LEFT JOIN
		eRollTran rt ON rt.wTranNo = ertdi.wTranNo
	WHERE
			ertdi.wTranNo=@pTranNo
		AND
			(eit.wTranType  IN ('SO','IO','CIO','PO') or ISNULL(eit.wTranType,'CASH')='CASH')
		AND
			erd.wSetType='KEY'



END









GO
