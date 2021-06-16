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
	@pCustomerRID BIGINT,
	@pCompNo INT,
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
    SELECT 
		l.wTitle
		,c.MemberClubCode AS wMemberClubCode
		,cr.AgentCodeIn AS wAgentCodeIn
		,c.CustomerRID AS wCustomerRID
		,'' AS wMemberClubID
		,c.UpdBy AS wUpdBy
		,c.UpdDT AS wUpdDt FROM CustomerMemberClub c
	INNER JOIN CustomerRelate cr
	ON c.CustomerRID = cr.CustomerRID
	INNER JOIN RollsMary.dbo.mLookUp l
	ON l.wType = 'MEMBERSHIP_CLUB' AND c.MemberClubCode = l.wCode
	INNER JOIN RollsMary.dbo.mCompMemberClub comp
	ON comp.wCode = l.wCode
	
	WHERE c.CustomerRID = @pCustomerRID AND comp.wCompNo = @pCompNo AND c.MemberCodeID = @pAgentCodeIn;
END



GO
