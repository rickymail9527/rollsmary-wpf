CREATE PROCEDURE [spq].[GetCompShift_ByRowID_Queue]
(
/* Get所有Field , 等於 Select * from eCompShift Where RowID = @pRowID
	用于Sync to cali*/
	@pRowID Bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT  RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, 
		 wUpdBy, wUpdDt, wLineGrp 
		FROM  [dbo]. [eCompShift]
		WHERE RowID = @pRowID;
END
