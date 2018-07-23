SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthEndRecCount]
	/*
		exec spq.GetMthEndRecCount '', '201512', ''
	*/
	@pLocationGrp	VARCHAR(15),
	@pYearMth		VARCHAR(6),
	@pLineGrp		NVARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	DECLARE @sRowNum INT,
			@sCurrCode VARCHAR(3);

     WITH cteAllSettleTran AS (
	  SELECT RowId, wLocationGrp, wYearMth,  wSettleLineGrp FROM dbo.eSettleTran AS est
	  UNION ALL
	  SELECT RowId, wLocationGrp, wYearMth,  wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
     )
	SELECT @sRowNum = COUNT(RowId)
		FROM cteAllSettleTran
	WHERE (wLocationGrp In (Select wLocationGrp From mCompany Where wLocationGrp = @pLocationGrp Or @pLocationGrp = '')) AND
		  (wYearMth = @pYearMth) AND
		  (wSettleLineGrp = @pLineGrp)

	SELECT TOP 1 @sCurrCode = wCurrCode
	FROM [dbo].[mCompany]
	WHERE (wStatus = 'A') AND
		  (wLocationGrp = @pLocationGrp)
		
	SELECT @sRowNum AS RowNum,@sCurrCode AS wCurrCode
END
GO
