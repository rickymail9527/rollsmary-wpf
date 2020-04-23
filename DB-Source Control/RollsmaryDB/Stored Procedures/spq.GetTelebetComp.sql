SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetComp]
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT mtc.RowID ,
           mtc.wType ,
           mtc.wStatus ,
           mtc.wAgentCodeIn ,
           mtc.wCompanyCode ,
           mtc.wCompanyName ,
           mtc.wCompCurrCode ,
           mtc.wCompTel,
		   mtc.wIsUnlimit,
		   mtc.wGameOpUserIdPreFix
	FROM dbo.mTelebetComp mtc
END
GO
