SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrCheck_ADAccount] 
( 
	@pADAccount VARCHAR(40)
)
AS
	BEGIN

		SELECT
			u.RowID,
			u.wUsrId,
			u.wADAccount,
			u.wIsLDAP
		FROM dbo.mUsr AS u
		WHERE u.wStatus = 'ACTIVE' AND u.wADAccount = @pADAccount;
	END;

GO
