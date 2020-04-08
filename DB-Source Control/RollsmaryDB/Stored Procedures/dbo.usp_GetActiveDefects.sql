SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[usp_GetActiveDefects] 
	
AS
BEGIN
	
	SELECT  RowID, wDBName, wTableName, wStatus, wType, wQueryName, wObserveCmd, wAnalyseCmd, wLastRowID, wNoticeID, wExtraCondition
	FROM [dbo].[mQueryNotification]
    -- Insert statements for procedure here
	--SELECT bug.BugId, bug.Header, bug.Created, own.Name, sts.Name 
	--From dbo.Bugs bug, dbo.Owners own, dbo.Status sts
	--Where Bug.Archived != 1
	--And bug.OwnerID = own.OwnerID
	--And bug.StatusID = sts.StatusID
END


--details.BugId = reader.GetInt32(0);
--                            details.Header = reader.GetString(1);
--                            details.Created = reader.GetDateTime(2);
--                            details.Assignee = reader.GetString(3);                            
--                            details.CurrentStatus = reader.GetString(4);  


GO
