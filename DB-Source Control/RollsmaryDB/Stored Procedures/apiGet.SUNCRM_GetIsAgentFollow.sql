SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetIsAgentFollow]
	-- Add the parameters for the stored procedure here
    @pADAccount VARCHAR(40) ,
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SET @pADAccount = ISNULL(@pADAccount, '');
        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');

    -- Insert statements for procedure here
        SELECT  MAX(mafd.wIsMainInCharge) AS wMainInCharge --Max() is used for finding wIsMainInCharge = 'Y' 
        FROM    dbo.mUsr mu
                INNER JOIN dbo.mAgentFollowDtl mafd WITH ( NOLOCK ) ON ( mafd.wUsrRid = mu.RowID
                                                              AND mafd.wStatus = 'A'
                                                              AND mafd.wYearMth = ''
                                                              )
                INNER JOIN dbo.mAgentFollow maf WITH ( NOLOCK ) ON ( maf.wOrgRID = mafd.wAgentFollowRid
                                                              AND maf.wStatus = 'A'
                                                              AND maf.wYearMth = ''
                                                              )
        WHERE   mu.wADAccount = @pADAccount
                AND maf.wAgentCodeIn = @pAgentCodeIn;
    END;

GO
