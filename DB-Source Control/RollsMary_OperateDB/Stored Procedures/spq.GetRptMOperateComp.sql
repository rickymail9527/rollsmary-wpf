SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMOperateComp]
(
/*
	版面:	報表->營運系統-->上/下數報表
	Remark:  		@ExportExcelReport  @ExportPDFReport function
			exec [spq].[GetRptMOperateComp] 3,'','',''
*/

	@pRowId  AS BIGINT,
	@pCompGroup  AS VARCHAR(15),
	@pStatus  AS CHAR(1),
	@IsOutSide  AS CHAR(1)
)
AS
	SET NOCOUNT ON;
	SET @pCompGroup = ISNULL(@pCompGroup,'');
	SET @pStatus = ISNULL(@pStatus,'');
	SET @IsOutSide = ISNULL(@IsOutSide,'');

	SELECT RowID
		,wCName
		,wStatus
		,wCompGrp
		,wIsOutside
	FROM mOperateComp
	WHERE RowID = @pRowId AND 
	      (@pCompGroup='' OR wCompGroup=@pCompGroup) AND
		  (@pStatus='' OR wStatus=@pStatus) AND
		  (@IsOutSide='' OR wIsOutside=@IsOutSide)

RETURN 0
GO
