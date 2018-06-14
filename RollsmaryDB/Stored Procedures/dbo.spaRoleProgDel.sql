SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[spaRoleProgDel]
	(
		@pRoleRid bigint,
	    @pCompNo int,
		@pCageCodeIn varchar(14),
		@wRoleCd as varchar(15),
		@wProgCd as varchar(30)
	)
AS
BEGIN

	SET NOCOUNT ON;
	DECLARE @rowExist as int, @operation as varchar(5)
	Declare @sSyncQ_Filter nvarchar(500), @sSyncQ_LastUpdDt datetime

	IF @wRoleCd = 'Default' RETURN 0;
	
	SELECT @rowExist = COUNT(wRoleCd) FROM mRoleProg WHERE wRoleRid = @pRoleRid AND wProgCd = @wProgCd
			
    BEGIN TRY
		IF @rowExist > 0 
		BEGIN
			BEGIN TRAN

			-- Add SyncQ, not in used anymore
			--Set @sSyncQ_Filter = 'wCompNo=' + CAST(@pCompNo as nvarchar(5)) + ' And wCageCodeIn=' + '''' + @pCageCodeIn + '''' +
			--	+ ' And wRoleCd=' + '''' + @wRoleCd + '''' + ' And wProgCd=' + '''' + @wProgCd + '''' ;
			--Set @sSyncQ_LastUpdDt = getdate();
			--exec spaInsertSyncQ @pCompNo, 'mRoleProg', @sSyncQ_Filter , 1, 0, @sSyncQ_LastUpdDt;
			----------------------------------------------------------------------------------------------------------
			DELETE FROM mRoleProg
				WHERE wRoleRid = @pRoleRid AND wProgCd = @wProgCd
				
			COMMIT;

		END
	END TRY

	BEGIN CATCH
		if @@TRANCOUNT <> 0 ROLLBACK
--			exec spuWriteLog 
	END CATCH

	RETURN 0

	errHdl:
	ROLLBACK TRAN
	RETURN @@error
END



GO
