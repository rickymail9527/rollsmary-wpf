SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossTranOnBoard]
	@pCageCodeIn VARCHAR(14),
	@pAgentCodeIn varchar(14),
	@pLineGrp NVARCHAR(10),
	@pRecordCount	INT				OUTPUT,
	@pMsg			NVARCHAR(100)	OUTPUT
AS
BEGIN TRY
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pMsg = 'OK';

	;With cteAllRollTran AS
	(
		Select wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
	)
	SELECT @pRecordCount = COUNT(*) 
		FROM [dbo].[eCustWinLossTran] AS q,cteAllRollTran AS r,[dbo].[mAgent] AS m
		WHERE (q.wRollTranNo=r.wTranNo) AND r.wAgentCodeIn = @pAgentCodeIn
		      AND m.wAgentCodeIn=r.wAgentCodeIn AND (@pLineGrp='' OR m.wLineGrp=@pLineGrp)
			  AND q.wCageCodeIn=@pCageCodeIn AND q.wStatus='O'

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH


GO
