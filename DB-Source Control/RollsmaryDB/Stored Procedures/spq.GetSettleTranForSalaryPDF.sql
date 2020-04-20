SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranForSalaryPDF]
(
    @pYearMth VARCHAR(6),
    @pLocationGrp VARCHAR(30)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

	;WITH cteAllSettleTran AS (
		 SELECT wAgentCodeIn, wSettleLineGrp, wStatus, wYearMth, wLocationGrp FROM dbo.eSettleTran AS est
		 UNION ALL
		 SELECT wAgentCodeIn, wSettleLineGrp, wStatus, wYearMth, wLocationGrp FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	)
	SELECT DISTINCT est.wAgentCodeIn FROM cteAllSettleTran AS est
	WHERE ISNULL(est.wSettleLineGrp, '') = ''
	AND est.wStatus = 'O'
	AND est.wYearMth = @pYearMth
	AND (ISNULL(@pLocationGrp, '') = '' OR est.wLocationGrp = @pLocationGrp)
END

GO
