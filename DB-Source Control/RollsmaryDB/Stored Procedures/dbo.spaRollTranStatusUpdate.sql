SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaRollTranStatusUpdate]
	@pRollTranNo           VARCHAR(18),
	@pRollCheckIn		   nvarchar(2),
	@pPlaceCheckIn		   nvarchar(2)
AS
BEGIN
	SET NOCOUNT ON;

	UPDATE 
				eRollTran 
			SET 
				wStatus_Place = @pPlaceCheckIn, wStatus= @pRollCheckIn, wUpdDt = GETDATE()
			WHERE
				wTranNo = @pRollTranNo
END



GO
