SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCapitalTran_ByAgent_Hold] 
	@pAgentCodeIn		VARCHAR(14),
	@pLocationGrp		VARCHAR(15),
	@pCurrCode			CHAR(3)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wRefNo, wAmount, wCurrCode, wCompNo,wCageCodeIn, wCounter, wType, wTranType, wStatus, wAgentCodeIn, wIOURefNo
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo, wAmount, wCurrCode, wCompNo,wCageCodeIn, wCounter, wType, wTranType, wStatus, wAgentCodeIn, wIOURefNo
		FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT ct.wRefNo
		,ct.wAmount
		,ct.wCurrCode
		,ct.wCompNo
		,mc2.wCName AS wCageCName
		,ct.wCageCodeIn
		,ct.wCounter
	FROM cteAllCapitalTran ct INNER JOIN 
	dbo.mCompany mc ON ct.wCompNo = mc.wCompNo 
	INNER JOIN dbo.mCage AS mc2 ON mc2.wCageCodeIn = ct.wCageCodeIn
	WHERE ct.wType = 'H'
		AND ct.wTranType = 'CS'
		AND ct.wStatus = 'O'
		AND ct.wAgentCodeIn = @pAgentCodeIn
		AND ct.wCurrCode = @pCurrCode
		AND ISNULL(ct.wIOURefNo,'') = '' --已綁M單, 回M 會直接解凍
		--AND mc.wLocationGrp = @pLocationGrp

		
END

GO
