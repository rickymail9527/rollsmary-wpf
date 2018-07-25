SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptvwAgentLock 0,'2014-10-17','2015-12-18',''
CREATE PROCEDURE [dbo].[spqGetRptvwAgentLock]
(
	-- normal
	@pCompNo	 as int,
	@pFDate		 as datetime,
	@pTDate		 as datetime,
	@pActionCode as  varchar(30)
)
AS
BEGIN
	SET @pCompNo = ISNULL(@pCompNo, 0);
	SET @pActionCode = ISNULL(@pActionCode, '');

	SELECT * FROM vwAgentLock
	WHERE (@pCompNo = 0 OR @pCompNo = wCompNo)
	AND (@pActionCode = '' OR @pActionCode = wActionCode)
	AND (wUpdDt BETWEEN @pFDate AND @pTDate)
END

GO
