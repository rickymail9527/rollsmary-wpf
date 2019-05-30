create PROCEDURE [spq].[GetDeviceIdentityMapping] ( @pDeviceIdentity NVARCHAR(200) )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  RowID,
                wType,
                wDeviceID,
                wIdentity,
                wUpdDt
        FROM    dbo.mDeviceIdentityMapping
        WHERE   wDeviceID = @pDeviceIdentity;	
    END;