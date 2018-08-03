SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrSMSGroupBySMSType]
	@pType varchar(10) = '',
	@pCompNo int = 0, 
	@pSMSType varchar(50) = ''
AS
BEGIN
	SET NOCOUNT ON;

	SELECT mus.wCompNo, mus.wSMSGrp , mus.wDesc, mus.wType FROM dbo.mUsrSMSGroup mus 
	WHERE 
		@pType = mus.wType 
	AND @pSMSType = mus.wSMSType 
	AND (@pCompNo = mus.wCompNo OR @pCompNo = 0)

END

GO
