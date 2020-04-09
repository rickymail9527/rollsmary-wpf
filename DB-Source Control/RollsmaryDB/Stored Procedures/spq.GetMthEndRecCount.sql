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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran VARCHAR(1);

	SET @sTable = 'eSettleTran';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;

	DECLARE @sRowNum INT,
			@sCurrCode VARCHAR(3);

     WITH cteAllSettleTran AS (
	  SELECT RowId, wLocationGrp, wYearMth,  wSettleLineGrp FROM dbo.eSettleTran AS est
	  UNION ALL
	  SELECT RowId, wLocationGrp, wYearMth,  wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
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
