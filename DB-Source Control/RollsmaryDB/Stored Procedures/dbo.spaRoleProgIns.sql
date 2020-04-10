SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[spaRoleProgIns]
	(
		@pRoleRid bigint,
	    @pCompNo int,
		@pCageCodeIn varchar(14),	
		@wRoleCd as varchar(15),
		@wProgCd as varchar(30),
		@wUpdBy as bigint,
		@wAdd as varchar(2),
		@wUpd as varchar(2),
		@wDel as varchar(2),
		@wPnt as varchar(2),
		@wExp as varchar(2)
	)
AS
BEGIN

	SET NOCOUNT ON;
	DECLARE @rowExist as int
	DECLARE @wParentCd as varchar(30)
	Declare @sSyncQ_Filter nvarchar(500), @sSyncQ_LastUpdDt datetime

	IF @wRoleCd = 'Default' RETURN 0;
	
	SELECT @rowExist = COUNT(wRoleCd) FROM mRoleProg WHERE wRoleRid = @pRoleRid AND wProgCd = @wProgCd
			
    BEGIN TRY
		IF @rowExist > 0 RETURN 0
		ELSE 
		BEGIN
			BEGIN TRAN
		
			INSERT INTO mRoleProg (wRoleRid, wCompNo, wCageCodeIn ,wRoleCd, wProgCd, wAdd, wUpd, wDel, wExp, wPnt, wUpdBy, wUpdDt )
				VALUES (@pRoleRid, @pCompNo, @pCageCodeIn, @wRoleCd, @wProgCd, @wAdd, @wUpd, @wDel, @wExp, @wPnt, @wUpdBy, getdate())
			-- Add SyncQ, not in used anymore
			--Set @sSyncQ_Filter = 'wCompNo=' + CAST(@pCompNo as nvarchar(5)) + ' And wCageCodeIn=' + '''' + @pCageCodeIn + '''' +
			--	+ ' And wRoleCd=' + '''' + @wRoleCd + '''' + ' And wProgCd=' + '''' + @wProgCd + '''' ;
			--Set @sSyncQ_LastUpdDt = getdate();
			--exec spaInsertSyncQ @pCompNo, 'mRoleProg', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
			----------------------------------------------------------------------------------------------------------
			COMMIT;
			
			-- See if my Parent Record exists
			SELECT @wParentCd = wParentCd FROM mProg WHERE wProgCd = @wProgCd
			IF @wParentCd IS NOT NULL AND @wParentCd <> 'Root'
			BEGIN
				SELECT @rowExist = COUNT(wRoleCd) FROM mRoleProg WHERE wRoleRid = @pRoleRid AND wProgCd = @wParentCd
				IF @rowExist = 0
				BEGIN
					EXEC spaRoleProgIns @pRoleRid, @pCompNo, @pCageCodeIn, @wRoleCd, @wParentCd, @wUpdBy, 'N','N','N','N','N'
				END
			END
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
