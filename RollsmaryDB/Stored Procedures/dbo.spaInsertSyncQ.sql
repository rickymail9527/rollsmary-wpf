SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spaInsertSyncQ]
(
	@pCompNo AS int,
    @pTableName AS varchar(50),
    @pFilter as nvarchar(500),
    @pDel as smallint,
    @pUpdBy bigint,
    @pLastUpdDt datetime
)
AS
BEGIN
	SET NOCOUNT ON;	
	/*
	DECLARE @sTemp Table 
    (
		wJson nvarchar(max)
    );
    Declare @sPrcsType nvarchar(30)
    ---------------------------------------------------------------------	
	SET @sPrcsType = 'SYNC';	
	IF (@pDel = 1)
	BEGIN
		SET @sPrcsType = 'SYNC_DEL';
	END
	-- Try
	BEGIN TRY
		Insert into @sTemp
			exec spqGetJSON @pTableName, null, @pFilter
		--
		Insert into Rollex_Sync.dbo.ePrcsQ		
			(wCompNo, wPrcsType, wStatus, wOutPath, wResult, wReferNo, wParam, wJsonObj, wLastUpdDt, wCrtDt, wCrtBy, wUpdDt, wUpdBy)
		Select @pCompNo, @sPrcsType, 'NEW', null, null, null, @pTableName, wJson, @pLastUpdDt, getdate(), @pUpdBy, getdate(), @pUpdBy
			From @sTemp
	END TRY
	-- Catch
	BEGIN CATCH
		Insert into Rollex_Sync.dbo.ePrcsQ_Err
			(wCompNo, wPrcsType, wTable, wFilter, wErrNum, wErrMessage)
		Select @pCompNo, 'ADD_SYNC', @pTableName, @pFilter, ERROR_NUMBER(), ERROR_MESSAGE() From @sTemp
	END CATCH;
	*/
END


GO
