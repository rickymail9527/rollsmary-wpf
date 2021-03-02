SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptMAgent '','A',''
CREATE PROCEDURE [dbo].[spqGetRptMAgent]
(
	@pAgentCodeIn 	as varchar(14),
	@pLineGrp 		as nvarchar(10),
	@pType			as varchar(10)
)
AS
BEGIN
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn ,'')
	SET @pLineGrp = ISNULL(@pLineGrp ,'')
	SELECT * FROM mAgent
	WHERE  (@pAgentCodeIn = '' OR @pAgentCodeIn = wAgentCodeIn)
	AND (@pLineGrp = '' OR @pLineGrp = wLineGrp)
	AND (@pType = '' OR @pType = wType)
END


GO
