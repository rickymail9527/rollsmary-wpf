SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- ================================================
-- Template generated from Template Explorer using:

CREATE FUNCTION [dbo].[fnGetIsEnableSCMv3]
(
-- 2019-03-20 想做一個test mode 去live 測試，只有特定的User(Admin 01權限)才會開啓
	@pUpdBy				BIGINT
)
RETURNS VARCHAR(1)
AS
BEGIN
	DECLARE @sIsEnableSCMv3 VARCHAR(1) = 'N', --SCMV3是否Call新的場面記錄PitTran
			@sIsTestMode VARCHAR(1) = 'Y', --Test mode 去live試(只有Admin 01權限才開啓)
			@sRoleCd VARCHAR(15) = '';

	SELECT @sIsEnableSCMv3 = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3';
	SELECT @sIsTestMode = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_IN_TEST_MODE';

	--不是Test mode，直接根據原本的ON/OFF
	IF @sIsTestMode <> 'Y'
	BEGIN
		RETURN  @sIsEnableSCMv3;
	END

	--Test mode 並且 ON要再Check Role
	IF @sIsEnableSCMv3 = 'Y' 
	BEGIN
		SELECT @sRoleCd = wRoleCd FROM RollsMary.dbo.mUsr WHERE RowID = @pUpdBy;


		IF @sRoleCd <> 'Administrator' --Admin 01權限才開啓
		BEGIN
			SET @sIsEnableSCMv3 = 'N'
		END
	END	

	RETURN @sIsEnableSCMv3;

END
GO
