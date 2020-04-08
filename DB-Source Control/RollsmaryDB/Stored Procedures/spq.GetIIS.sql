SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetIIS] ( @pRowID BIGINT )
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
                mi.wSignalRURL
        FROM    dbo.mIIS mi
        WHERE   mi.wStatus = 'A'
		AND		mi.RowID = @pRowID;
    END;



GO
