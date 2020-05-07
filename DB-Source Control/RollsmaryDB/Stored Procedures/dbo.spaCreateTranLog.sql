SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spaCreateTranLog]
(
@pCompNo		INT,
@pCageCodeIn	VARCHAR(14),
@pAgentCodeIn	VARCHAR(14),
@pDataCode		VARCHAR(50),
@pLogDesc		NVARCHAR(MAX)
)
AS
BEGIN
	DECLARE @sRowID BIGINT
	DECLARE @sSyncQ_Filter		NVARCHAR(MAX)
	DECLARE @sSyncQ_LastUpdDt	DATETIME
	EXEC [spaGetRowID] @pCompNo,'eTranLog',0,@sRowID OUTPUT

	-- Add SyncQ, not in used anymore
	--SET @sSyncQ_Filter = 'wCompNo=' + CONVERT(NVARCHAR,@pCompNo) + ' And ' +
	--	+ ' RowID=' + CONVERT(NVARCHAR,@sRowID) 
	--SET @sSyncQ_LastUpdDt = getdate();
	--EXEC spaInsertSyncQ @pCompNo, 'eTranLog', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;

	INSERT INTO eTranLog(RowID, wCurDateTime, wCompNo, wCageCodeIn, wAgentCodeIn, wDataCode, wLogDesc, wOperation, wStatus, wUpdBy, wUpdDt)
	VALUES (@sRowID,GETDATE(),@pCompNo,@pCageCodeIn,@pAgentCodeIn,@pDataCode,@pLogDesc,3,'','',NULL)
END



GO
