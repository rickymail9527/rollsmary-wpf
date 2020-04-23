SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCustomerMemberClub_Company]
(	
	@pCustomerRID bigint,
	@pCompNo int,
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	select 
		l.wTitle,
		c.wMemberClubRID
		,c.wAgentCodeIn
		,c.wCustomerRID
		,c.wMemberClubID
		,c.wUpdBy
		,c.wUpdDt from mCustomerMemberClub c
		inner join mLookUp l
	on l.wType = 'MEMBERSHIP_CLUB' and c.wMemberClubRID = l.wSeqNo
	inner join mCompMemberClub comp
	on comp.wCode = l.wCode
	where c.wCustomerRID = @pCustomerRID and comp.wCompNo = @pCompNo and c.wAgentCodeIn = @pAgentCodeIn;
END
GO
