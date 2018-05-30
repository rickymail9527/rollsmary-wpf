SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[spaRoleProgUpd]
	(
		@pAvailRoleRid bigint,
		@pRoleRid bigint,
	    @pCompNo int,
		@pCageCodeIn varchar(14),
		@wAvailRoleCd as varchar(15),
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
	
    BEGIN TRY
		BEGIN TRAN
			IF @wRoleCd = 'Default' 
			BEGIN
				DELETE FROM mRoleProg
					WHERE wRoleRid = @pAvailRoleRid And wRoleCd = @wAvailRoleCd AND wProgCd = @wProgCd
				-- Add SyncQ, not in used anymore
				--Set @sSyncQ_Filter = 'wCompNo=' + CAST(@pCompNo as nvarchar(5)) + ' And wCageCodeIn=' + '''' + @pCageCodeIn + '''' +
				--	+ ' And wRoleCd=' + '''' + @wAvailRoleCd + '''' + ' And wProgCd=' + '''' + @wProgCd + '''' ;
				--Set @sSyncQ_LastUpdDt = getdate();
				--exec spaInsertSyncQ @pCompNo, 'mRoleProg', @sSyncQ_Filter , 1, 0, @sSyncQ_LastUpdDt;
				----------------------------------------------------------------------------------------------------------
				-- need to clear the parent route if this is the only child
				SELECT @wParentCd = wParentCd FROM mProg WHERE wProgCd = @wProgCd
				IF @wParentCd IS NOT NULL AND @wParentCd <> 'Root'
				BEGIN
					SELECT @rowExist = COUNT(wRoleCd) 
						FROM mRoleProg R, mProg P 
						WHERE R.wProgCd = P.wProgCd AND 
							  R.wCompNo = @pCompNo AND
							  R.wCageCodeIn = @pCageCodeIn AND
							  P.wParentCd = @wParentCd AND 
							  R.wRoleRid = @pAvailRoleRid AND
							  R.wRoleCd = @wAvailRoleCd AND 
							  R.wProgCd <> @wProgCd

					IF @rowExist = 0
					BEGIN
						EXEC spaRoleProgUpd @pAvailRoleRid, @pRoleRid, @pCompNo, @pCageCodeIn, @wAvailRoleCd, @wRoleCd, @wParentCd, @wUpdBy, 'N','N','N','N','N'
					END
				END
			END
			ELSE
			BEGIN
				SELECT @rowExist = COUNT(wRoleCd) FROM mRoleProg 
					WHERE wRoleRid = @pAvailRoleRid And wRoleCd = @wRoleCd AND wProgCd = @wProgCd
				IF @rowExist > 0 
				BEGIN
					UPDATE mRoleProg 
						SET wUpdBy = @wUpdBy, 
							wUpdDt = getdate(), 
							wAdd = @wAdd, 
							wUpd = @wUpd, 
							wDel = @wDel, 
							wExp = @wExp, 
							wPnt = @wPnt
					WHERE wRoleRid = @pAvailRoleRid And wRoleCd = @wRoleCd AND wProgCd = @wProgCd
					-- Add SyncQ, not in used anymore
					--Set @sSyncQ_Filter = 'wCompNo=' + CAST(@pCompNo as nvarchar(5)) + ' And wCageCodeIn=' + '''' + @pCageCodeIn + '''' +
					--	+ ' And wRoleCd=' + '''' + @wRoleCd + '''' + ' And wProgCd=' + '''' + @wProgCd + '''' ;
					--Set @sSyncQ_LastUpdDt = getdate();
					--exec spaInsertSyncQ @pCompNo, 'mRoleProg', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
					----------------------------------------------------------------------------------------------------------
				END
				ELSE
				BEGIN
					INSERT INTO mRoleProg (wRoleRid, wCompNo, wCageCodeIn, wRoleCd, wProgCd, wAdd, wUpd, wDel, wExp, wPnt, wUpdBy, wUpdDt )
						VALUES (@pAvailRoleRid, @pCompNo, @pCageCodeIn, @wRoleCd, @wProgCd, @wAdd, @wUpd, @wDel, @wExp, @wPnt, @wUpdBy, getdate())
					-- Add SyncQ, not in used anymore
					--Set @sSyncQ_Filter = 'wCompNo=' + CAST(@pCompNo as nvarchar(5)) + ' And wCageCodeIn=' + '''' + @pCageCodeIn + '''' +
					--	+ ' And wRoleCd=' + '''' + @wRoleCd + '''' + ' And wProgCd=' + '''' + @wProgCd + '''' ;
					--Set @sSyncQ_LastUpdDt = getdate();
					--exec spaInsertSyncQ @pCompNo, 'mRoleProg', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
					----------------------------------------------------------------------------------------------------------
				END
				
				-- See if my Parent Record exists
				SELECT @wParentCd = wParentCd FROM mProg WHERE wProgCd = @wProgCd
				IF @wParentCd IS NOT NULL AND @wParentCd <> 'Root'
				BEGIN
					SELECT @rowExist = COUNT(wRoleCd) FROM mRoleProg 
						WHERE wRoleRid = @pRoleRid And wRoleCd = @wRoleCd AND wProgCd = @wParentCd
					IF @rowExist = 0
					BEGIN
						EXEC spaRoleProgUpd @pAvailRoleRid, @pRoleRid, @pCompNo, @pCageCodeIn, @wAvailRoleCd, @wRoleCd, @wParentCd, @wUpdBy, 'N','N','N','N','N'
					END
				END
			END
		COMMIT;
	END TRY

	BEGIN CATCH
		if @@TRANCOUNT <> 0 ROLLBACK
	END CATCH

	RETURN 0

	errHdl:
	ROLLBACK TRAN
	RETURN @@error
END



GO
