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
		ERD.RowID,
		ERD.wRolling/10000 as wRolling,
		ISNULL(EIT.wTranType,'CASH') as wTranType,
		EIT.wRefNo,
		EIT.wAmount/10000 as wAmount,
		EIT.wTotSetAmt/10000 as wTotSetAmt,
		ERD.wrollDateTime,
		ERD.wRemark,
		ERD.wIsMthInterestRoll,
		ERD.wIsLocalCapital 
	FROM 
		eRollTranDtl as ERD 
	LEFT JOIN 
		eIOUTran as EIT on  ERD.wIOURefNo=EIT.wRefNo
	LEFT JOIN
		eRollTran rt ON rt.wTranNo = ERD.wTranNo
	WHERE
			ERD.wTranNo=@pTranNo
		AND
			(EIT.wTranType  IN ('SO','IO','CIO') or ISNULL(EIT.wTranType,'CASH')='CASH')
		AND
			ERD.wSetType='KEY'



END






GO
