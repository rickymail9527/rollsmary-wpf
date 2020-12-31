SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptERollTran 0,'','1000011649','C',null
CREATE PROCEDURE [dbo].[spqGetRptERollTran]
(
	@pRowID			as bigint,
	@pTranNo varchar(14),
	@pAgentCodeIn varchar(14),
	@pStatus		as nvarchar(2)
)
AS
BEGIN
	SET @pRowID = ISNULL(@pRowID ,0)
	SET @pTranNo = ISNULL(@pTranNo ,'')
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn ,'')
	SET @pStatus = ISNULL(@pStatus ,'')
	-- SET @pRolling = ISNULL(@pRolling ,0)
	-- SELECT count( rowid) FROM eRollTran where wRolling <=0
	-- SELECT count( rowid) FROM eRollTran where wRolling >0
	SELECT * FROM eRollTran
	WHERE  (@pRowID = 0 OR @pRowID = RowID)
	AND (@pTranNo = '' OR @pTranNo = wTranNo)
	AND (@pAgentCodeIn = '' OR @pAgentCodeIn = wAgentCodeIn)
	AND (@pStatus = '' OR @pStatus = wStatus)
END


GO
