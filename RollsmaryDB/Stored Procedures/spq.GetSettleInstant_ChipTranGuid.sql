SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleInstant_ChipTranGuid] (
	/*
		版面: 代理跟進管理, 代理跟進記錄

	*/
	
	@pSettleTranNo VARCHAR(30)

	/*
		exec [spq].[GetAgentFollow] '1000049270',10,'','A',1,20
		
	*/
	)
AS
BEGIN
	
	SELECT ect.wGuid FROM eChipTran ect 
	WHERE ect.wSettleInstantTranNo LIKE '%'+ @pSettleTranNo +'%'
	AND 1 <> 1
	GROUP BY ect.wGuid

END
GO
