SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptvwRemittanceTran 0,NULL,NULL,'CS',''
CREATE PROCEDURE [dbo].[spqGetRptvwRemittanceTran]
(
	@pCompNo			as int,
	@pFDate				as DATE,
	@pTDate				as DATE,
	@pType				as varchar(5),
	@pAgentCodeIn 		as varchar(14)
)
AS
BEGIN
	SET @pCompNo = ISNULL(@pCompNo,'')
	SET @pType = ISNULL(@pType,'')
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'')
	
	SELECT * FROM vwRemittanceTran 
	WHERE (@pCompNo = wCompNo OR @pCompNo = 0)
	AND (@pType = wTranType OR @pType = '')
	AND (@pAgentCodeIn = wAgentCodeIn OR @pAgentCodeIn = '')
	AND (@pFDate <= wInputDate OR @pFDate IS NULL)
	AND (@pTDate >= wInputDate OR @pTDate IS NULL)
END


GO
