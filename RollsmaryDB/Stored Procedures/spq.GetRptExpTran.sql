SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptExpTran]
	@pCompNo int , @pLineGrp nvarchar(10), @pAgentCodeIn varchar(14), @pCardCode varchar(30),  @pYearMth varchar(6)
AS
BEGIN
	SELECT * FROM vwExpTran
	WHERE  (@pCompNo = 0 OR wCompNo = @pCompNo) AND
            (@pLineGrp = '' OR wLineGrp = @pLineGrp) AND
            (@pCardCode = '' OR wMemberCardNo LIKE ('%' + @pCardCode + '%')) AND
            wYearMth = @pYearMth AND
            wExpGroup = 'UO'
END
GO
