SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [apiSet].[SUNVIP_SetSunPeopleIMMessage]
    @pXML XML
AS
    BEGIN
        SET NOCOUNT ON;

        EXEC CRM.spa.SetDeptRoomSunPeopleIMMessage @pXML;
    END
GO
