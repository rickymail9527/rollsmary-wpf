SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompShift_ByRowID_Queue]
(
/* Get所有Field , 等於 Select * from eCompShift Where RowID = @pRowID
	用于Sync to cali*/
	@pRowID Bigint
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllCompShift
	AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM dbo.eCompShift AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM arch.vwCompShift AS vct WITH (nolock) 
	)
	SELECT  RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, 
		 wUpdBy, wUpdDt, wLineGrp 
		FROM  cteAllCompShift
		WHERE RowID = @pRowID;
END
GO
