SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptVwExpTran 0,'','','','201206'
CREATE PROCEDURE [dbo].[spqGetRptVwExpTran]
(
	@pCompNo		int, 
	@pLineGrp nvarchar(10), 
	@pAgentCodeIn varchar(14), 
	@pCardCode		varchar(50), 
	@pYearMth varchar(6)
)
AS
BEGIN
	SET @pCompNo = ISNULL(@pCompNo,0)
	SET @pLineGrp = ISNULL(@pLineGrp,'')
	SET @pCardCode = ISNULL(@pCardCode,'')
	-- SELECT COUNT(rOWID) FROM vwExpTran
	SELECT * FROM vwExpTran
	WHERE  (@pCompNo = 0 OR @pCompNo = wCompNo)
	AND (@pCardCode = '' OR CHARINDEX(@pCardCode,wMemberCardNo) > 0)
	AND @pYearMth = wYearMth
	AND 'UO' = wExpGroup
	-- AND (@pAgentCodeIn = '' AND  @pAgentCodeIn = wAgentCodeIn)
	ORDER BY wAgentCode ,wDate DESC,wCurDateTime DESC
END


GO
