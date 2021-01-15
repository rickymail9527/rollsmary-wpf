SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptVwUserEnquiryLog 0,'2013-08-06','2014-08-06','','黃春萍'
CREATE PROCEDURE [dbo].[spqGetRptVwUserEnquiryLog]
(
	@pAgentCodeIn 	as varchar(14),
	@pFDate			as datetime,
	@pTDate			as datetime,
	@pUsrId			as varchar(15),
	@pUsrName		as nvarchar(30)
)
AS
BEGIN
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pUsrId = ISNULL(@pUsrId, '');
	SET @pUsrName = ISNULL(@pUsrName, '');
	-- SELECT COUNT(ROWID) AS ROW_COUNT FROM vwUserEnquiryLog
	-- SELECT  top 1000 * FROM vwUserEnquiryLog
	SELECT * FROM vwUserEnquiryLog
	WHERE (@pAgentCodeIn = '' OR @pAgentCodeIn = wAgentCodeIn OR wAgentCodeIn='')
	AND (wDateTime BETWEEN @pFDate AND @pTDate)
	AND (@pUsrId ='' OR @pUsrId = wUsrId)
	AND (@pUsrName = '' OR CHARINDEX(@pUsrName,wUsrName)>0)
	ORDER BY wDateTime
END


GO
