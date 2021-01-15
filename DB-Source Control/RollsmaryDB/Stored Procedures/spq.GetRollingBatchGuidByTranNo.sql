SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



Create PROCEDURE [spq].[GetRollingBatchGuidByTranNo]
	/*
		版面:一條龍管理修改
	*/
	@pTranNo AS VARCHAR(14) = NULL,
	@pType  AS VARCHAR(10) = NULL
	
AS
	SET NOCOUNT ON;
	BEGIN

		SELECT * FROM eRollingCentreDtl 
		WHERE wRefNo = @pTranNo
		AND wType = @pType
	END

	
GO
