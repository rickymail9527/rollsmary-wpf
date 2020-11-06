SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetDeviceIdentityMapping] ( @pDeviceIdentity NVARCHAR(200) )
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


GO
