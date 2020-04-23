SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptvwBonusGift '2014-05-26','2015-05-26','',0,''
CREATE PROCEDURE [dbo].[spqGetRptvwBonusGift]
(	
	@pFDate			as DATE,
	@pTDate			as DATE,
	@pActionCodeIn	as varchar(14),
	@pCompNo		as int,
	@pType			as varchar(20)
)
AS
BEGIN
	-- select * from vwBonusGift
	SET @pActionCodeIn = ISNULL(@pActionCodeIn,'');
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pType = ISNULL(@pType,'')

	SELECT * FROM vwBonusGift
	WHERE (@pCompNo = 0 OR @pCompNo = wCompNo)
	AND (@pActionCodeIn = '' OR @pActionCodeIn = wAgentCodeIn)
	AND (@pType = '' OR @pType = wType)
	AND (wDate BETWEEN @pFDate AND @pTDate)	
END


GO
