SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCustomerMemberClub]
(	
	@pCustomerRID bigint	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT c.RowID
      ,c.wMemberClubRID     
	  ,c.wAgentCodeIn
      ,c.wCustomerRID
      ,c.wMemberClubID
      ,c.wUpdBy
      ,c.wUpdDt
	  ,u.wCName
	from mCustomerMemberClub c
	left join mUsr u
	on c.wUpdBy = u.RowID
	where wCustomerRID = @pCustomerRID;
END
GO
