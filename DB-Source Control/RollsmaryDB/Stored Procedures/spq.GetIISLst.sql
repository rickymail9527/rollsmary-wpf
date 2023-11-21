SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetIISLst]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
        SELECT  mi.RowID ,
                mi.wAddress ,
                mi.wHQ ,
                mi.wMaster ,
                mi.wSlave ,
                mi.wStatus ,
                mi.wIsOnline ,
                mi.wLastCheckDateTime ,
                mi.wLastOfflineDateTime ,
                mi.wSignalRURL ,
                mic.wCompNo ,
                mic.wCageCodeIn
        FROM    dbo.mIIS mi
                INNER JOIN dbo.mIISComp mic ON ( mic.wRefRID = mi.RowID
                                                 AND mic.wStatus = 'A'
                                               )
        WHERE   mi.wStatus = 'A';
END
GO
