SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCustWinLossTranOnBoard]
	@pCageCodeIn VARCHAR(14),
	@pAgentCodeIn VARCHAR(14),
	@pLineGrp NVARCHAR(10),
	@pRecordCount	INT				OUTPUT,
	@pMsg			NVARCHAR(100)	OUTPUT
AS
BEGIN TRY
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pMsg = 'OK';

	;WITH cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
		UNION ALL
		SELECT wAgentCodeIn, wTranNo FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
	)
	SELECT @pRecordCount = COUNT(*) 
		FROM dbo.PitTran  AS pt,
		cteAllRollTran AS r,
		RollsMary.[dbo].[mAgent] AS m
		WHERE (pt.RollTranNo=r.wTranNo) AND r.wAgentCodeIn = @pAgentCodeIn
		      AND m.wAgentCodeIn=r.wAgentCodeIn AND (@pLineGrp='' OR m.wLineGrp=@pLineGrp)
			  AND pt.CageCodeIn=@pCageCodeIn AND pt.RecStatus='O'

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS NVARCHAR(4000), @ErrSeverity AS INT, @dRtnCode AS INT;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH



GO
