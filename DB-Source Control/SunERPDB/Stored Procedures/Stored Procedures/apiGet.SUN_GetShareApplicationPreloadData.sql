SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetShareApplicationPreloadData]
(   
	@pUserRID BIGINT,
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3)
)
AS
BEGIN
SET NOCOUNT ON
	DECLARE @sLocationGrp VARCHAR(15)
	DECLARE @sCapitalTranResult TABLE(
		wCompNo INT,
		wCompCName NVARCHAR(30),
		wAmount NUMERIC(18, 6),
		wCurrCode VARCHAR(3),
		wCageCName NVARCHAR(30),
		wCageCodeIn VARCHAR(14),
		wCounter VARCHAR(2)
	)
	SELECT 
		@sLocationGrp = c.wLocationGrp 
	FROM 
		RollsMary.dbo.mUsr u WITH(NOLOCK)
	INNER JOIN 
		RollsMary.dbo.mCompany c WITH(NOLOCK)
	ON
		u.wCompNo = c.wCompNo
	WHERE 
		u.RowID = @pUserRID

	INSERT INTO @sCapitalTranResult
	EXEC [RollsMary].[spq].[GetCapitalTran_ByAgent_Store] @pAgentCodeIn = @pAgentCodeIn, -- varchar(14)
	                                                      @pLocationGrp = @sLocationGrp, -- varchar(15)
	                                                      @pCurrCode = @pCurrCode     -- char(3)
	
	
	SELECT
		SUM(wAmount) AS ShareAmt
	FROM 
		@sCapitalTranResult

END
GO
