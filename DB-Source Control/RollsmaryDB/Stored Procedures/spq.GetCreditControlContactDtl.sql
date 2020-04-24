SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlContactDtl]
(
	@pContactRID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	;WITH cteAllCreditControlContactDtl AS (
		SELECT wContactRID, wSeqNo, wLabel, wRefNo, wCount, wContCount, wUpdBy, wUpdDt 
		FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
		UNION ALL
		SELECT wContactRID, wSeqNo, wLabel, wRefNo, wCount, wContCount, wUpdBy, wUpdDt 
		FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
	)
	SELECT
		*
	FROM
		cteAllCreditControlContactDtl
    WHERE
    	wContactRID = @pContactRID
END



GO
