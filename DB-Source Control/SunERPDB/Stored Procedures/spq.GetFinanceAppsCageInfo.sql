SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetFinanceAppsCageInfo]
	@pRowID	        BIGINT = 0,
	@pCompNo		    INT, 
	@pCageCodeIn VARCHAR(14) = '',
	@pCageName VARCHAR(30) = '',
	@pSysStatus     VARCHAR(1) = '',
	@pLang   VARCHAR(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sRowID        BIGINT      = @pRowID,
        @sCompNo	INT = @pCompNo,
		@sCageCodeIn		VARCHAR(14) = ISNULL(@pCageCodeIn,''),
		@sCageName		VARCHAR(30) = ISNULL(@pCageName, ''),
		@sSysStatus    VARCHAR(1)     = ISNULL(@pSysStatus,''),
		@sLang  VARCHAR(10) =	ISNULL(@pLang, '')
		;

    SELECT faci.RowID,
		faci.CompNo,
		faci.CageCodeIn,
		faci.CageName,
		faci.CageAddress,
		faci.CageDesc,
		faci.Lang,
		faci.SysStatus,
		faci.UpdBy,
		UpdByName = (SELECT u.wCName FROM RollsMary.dbo.mUsr u WHERE u.RowID=faci.UpdBy),
		faci.UpdDt
	FROM dbo.FinanceAppsCageInfo faci
	WHERE 
		(@sRowID = 0 OR faci.RowID = @sRowID)
		AND (@sCompNo = '' OR faci.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR faci.CageCodeIn = @sCageCodeIn)
		AND (@sCageName = '' OR faci.CageName = @sCageName)
		AND (@sSysStatus='' OR SysStatus = @sSysStatus)
		AND (@sLang= '' OR faci.Lang = @sLang)
END
GO
