SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetSMSOperateTableHis]
(
	/*
		版面：OP#19876,營運 (OP#19876, [OpsMAN] 營運管理層報數群訊息)

		exec [spq].[GetSMSOperateCustStatus] 'YTA100233'
	*/
	@pRefNo VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT otd.wAgentCodeIn, otd.wGameSite, otd.wPlayType, otd.wCapitalCurrCode, otd.wSettleCurrCode, otd.wIntroducer
	FROM dbo.eOperateTranDtl otd
	INNER JOIN dbo.eOperateTran ot ON ot.RowID = otd.wOperateTranRID AND otd.wSeqNo = ot.wLastSeqNo
	WHERE ot.wRefNo = @pRefNo
END
GO
