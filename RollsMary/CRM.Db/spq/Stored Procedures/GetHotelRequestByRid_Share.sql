CREATE PROCEDURE [spq].[GetHotelRequestByRid_Share]
		@pRowID BIGINT
AS
	BEGIN
		SET NOCOUNT ON;
	  	SET @pRowID = ISNULL(@pRowID, 0);

		IF @@trancount = 0
			SET TRANSACTION ISOLATION LEVEL SNAPSHOT;


		SELECT
			RowID
		   ,wRequestNo
		FROM dbo.eHotelRequest
		WHERE RowID = @pRowID
END;