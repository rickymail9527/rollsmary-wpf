SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentExpTranList]
(
	@pCompNo int,
	@pCageCodeIn varchar(14)=null,
	@pAgentCodeIn varchar(14),
	@pExpTypeCode nvarchar(30)=null,
	@pFmDate datetime=null,
	@pToDate datetime=null,
	@pPageNum int,
	@pPageSize int
)
AS
BEGIN

	DECLARE @tCageCodeIn varchar(14),@tExpTypeCode varchar(30)
	IF(LEN(@pCageCodeIn)>1) SET @tCageCodeIn = @pCageCodeIn
	IF(LEN(@pExpTypeCode)>1) SET @tExpTypeCode = @pExpTypeCode
    
	SELECT *, CONVERT(VARCHAR(20),wCurDateTime, 20) AS wCurDateTimeStr FROM vwExpTran
	WHERE wCompNo = @pCompNo  AND wAgentCodeIn = @pAgentCodeIn AND wCageCodeIn = ISNULL(@tCageCodeIn,wCageCodeIn)  AND wExpTypeCode=ISNULL(@tExpTypeCode,wExpTypeCode) AND wFmDate>=ISNULL(@pFmDate,wFmDate) AND wToDate<=ISNULL(@pToDate,wToDate)
END



GO
