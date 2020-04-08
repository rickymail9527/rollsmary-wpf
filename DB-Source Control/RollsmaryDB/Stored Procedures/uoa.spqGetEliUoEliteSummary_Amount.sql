SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetEliUoEliteSummary_Amount]
(	
	/*
		exec uoa.spqGetEliUoEliteSummary_Amount '123'
	*/
	@pEliteCodeIn AS VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON
			    
    DECLARE
		@sEliteCardNo			NVARCHAR(64),
    	@sEliteCodeIn			NVARCHAR(20),
        @sIOUAmount				NUMERIC(18,4) = 0,
        @sCreditShareAmount			NUMERIC(18,4) = 0,
        @sCreditNonShareAmount		NUMERIC(18,4) = 0
   
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	


    --------------------------------------------------------------------------------------------------------------
    SELECT 
    	@sEliteCardNo as wEliteCardNo,
        @sEliteCodeIn as wEliteCodeIn,
        ISNULL(@sIOUAmount,0) AS wIOUAmount,
		ISNULL(@sCreditShareAmount,0) AS wCreditShareAmount,
        ISNULL(@sCreditNonShareAmount,0) AS wCreditNonShareAmount

END




GO
