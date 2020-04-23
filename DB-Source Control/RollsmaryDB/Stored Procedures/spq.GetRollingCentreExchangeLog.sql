SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreExchangeLog]
(
	@pGuid varchar(30)
)
AS
BEGIN
	SELECT el.RowID,
           el.wSeqNo,
           el.wTranType,
           el.wAgentCodeIn,
		   ag.wAgentCode,
           el.wCurrCode,
           el.wCashChip,
           el.wRemark,
           el.wAgentCode,
           el.wCName,
           el.wGuidGen AS wGuid,
           el.wGuidVoid 
	FROM dbo.eRollingCentreExchangeLog el
	INNER JOIN dbo.mAgent ag
	ON el.wAgentCodeIn = ag.wAgentCodeIn
	WHERE wGuidGen = @pGuid
END

GO
