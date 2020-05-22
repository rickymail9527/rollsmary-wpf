SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAppRegisterList]
/*
	Description:
	************
	APP註冊管理 LIST 
	This SP gets list from AppRegister

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC spq.GetAppRegisterList @pAppType = 'ROLIPAD',     -- varchar(30)
			                            @pCompNo = 0,       -- int
			                            @pCageCodeIn = '',  -- varchar(14)
			                            @pMachineName = N'' -- nvarchar(100)

	*/
	@pAppType		VARCHAR(30),
    @pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pMachineName	NVARCHAR(100) = ''   -- ALL / 有pass野
AS
BEGIN
    SET NOCOUNT ON;


	DECLARE
	@sAppType		VARCHAR(30) = @pAppType,
	@sCompNo		INT = @pCompNo,
	@sCageCodeIn	VARCHAR(14) = @pCageCodeIn,
	@sMachineName	NVARCHAR(100) = @pMachineName

	/*
	DECLARE @sResult TABLE
	(
		RowID		BIGINT, 
		AppType		VARCHAR(30),
		MacAddress	VARCHAR(100), 
		MachineName NVARCHAR(100), 
		CompNo		INT, 
		CageCodeIn	VARCHAR(14), 
		UpdBy		BIGINT, 
		UpdByName	NVARCHAR(30),
		UpdDT		DATETIME2(7)
	)
	*/

		SELECT 
		ar.RowID,
		ar.AppType,
        ar.MacAddress,
        ar.MachineName,
        ar.CompNo,
        ar.CageCodeIn,
        ar.UpdBy,
		ISNULL(mu.wCName, '') AS UpdByName,
        ar.UpdDT
	FROM dbo.AppRegister ar
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = ar.UpdBy
	WHERE 
		(@sAppType = '' OR @sAppType = ar.AppType)
		AND (@sCompNo = 0 OR @sCompNo = ar.CompNo)
		AND (@sCageCodeIn = '' OR @sCageCodeIn = ar.CageCodeIn)
		AND (@sMachineName = '' OR ar.MachineName LIKE '%' + @sMachineName + '%')	

END
GO
