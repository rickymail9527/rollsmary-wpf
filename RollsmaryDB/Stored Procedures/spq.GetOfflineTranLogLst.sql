SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetOfflineTranLogLst]
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

    -- Insert statements for procedure here
        WITH    cteData
                  AS ( SELECT   RowID ,
                                wTranRID ,
                                wStatus ,
                                wStartDateTime ,
                                wEndDateTime ,
                                wRemark
                       FROM     dbo.eOfflineTranLog
				   WHERE	  wStatus = 'O'
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.RowID;
    END;
GO
