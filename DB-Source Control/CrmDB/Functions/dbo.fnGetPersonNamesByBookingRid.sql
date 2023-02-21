SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetPersonNamesByBookingRid]
(
    @pBookingRid BIGINT,
	@pLangCd VARCHAR(10) = 'en-GB'	
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
DECLARE @pwPersonNames NVARCHAR(MAX);

SELECT @pwPersonNames =
   CAST(COALESCE((CASE WHEN @pwPersonNames IS NULL OR @pwPersonNames!='' OR @pwPersonNames!=' ' THEN  @pwPersonNames + ', ' ELSE '' END), '') + CAST(
	CASE WHEN @pLangCd='en-GB'	 THEN wEName
		 ELSE wCName 
		 END AS NVARCHAR(MAX)) AS NVARCHAR(MAX))
FROM mPerson p
INNER JOIN ePassengerDetails bcd ON bcd.wPersonRid = p.RowID
WHERE bcd.wBookingRid = @pBookingRid

RETURN 
(
    SELECT @pwPersonNames
)
END


GO
