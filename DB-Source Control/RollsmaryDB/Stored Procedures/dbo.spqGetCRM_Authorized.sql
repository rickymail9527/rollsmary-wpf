SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCRM_Authorized]
(
	/*		
		exec spqGetCRM_Authorized '1000010016'
		exec spqGetCRM_Authorized '1000010180'
	*/
	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
    SELECT 
		ml.wTitle as wAuthType,
		ma.wCName as wAuthName 
	FROM 
		mAgent ma
	inner join 
		mLookUp as ml on ma.wAuthIdentity = ml.wCode
	WHERE 
		ml.wType = 'ACCT_AUTHTYPE' 
	and
		ml.wActive ='Y'	
	and 
		ma.wType ='AUTH'
	and
		ma.wStatus ='A'
	and 
		ma.wUpLvlAgentCodeIn = @pAgentCodeIn
  
END

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spqGetAgentSummary_IOUStatus]    Script Date: 10/23/2012 23:05:59 ******/
SET ANSI_NULLS ON





GO
