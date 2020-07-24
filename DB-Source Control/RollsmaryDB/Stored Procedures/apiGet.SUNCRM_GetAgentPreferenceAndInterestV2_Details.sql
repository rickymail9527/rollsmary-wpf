SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentPreferenceAndInterestV2_Details]
	-- Add the parameters for the stored procedure here
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        IF @@TRANCOUNT = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE @sAgentCodeIn AS BIGINT;

        IF EXISTS ( SELECT  1
                    FROM    dbo.mAgent ma
                    WHERE   ma.wUpLvlAgentCodeIn = @pAgentCodeIn
                            AND wType = 'AUTH'
                            AND ma.wAuthIdentity = 'OWNER' )
            BEGIN
                SET @pAgentCodeIn = ( SELECT    TOP 1 wAgentCodeIn
                                      FROM      dbo.mAgent ma
                                      WHERE     ma.wUpLvlAgentCodeIn = @pAgentCodeIn
                                                AND wType = 'AUTH'
                                                AND ma.wAuthIdentity = 'OWNER'
							   ORDER BY ma.wCreateDate
                                    );
            END;
			        
        SET @sAgentCodeIn = CAST(ISNULL(@pAgentCodeIn, '0') AS BIGINT);		
		

    -- Insert statements for procedure here
        SELECT  wPreferenceCd ,
                wValue
        FROM    dbo.mAgentPreference
        WHERE   wRefRid = @sAgentCodeIn
		AND wStatus = 'A' 
		AND wValue != ''
        ORDER BY wPreferenceCd;
    END;
GO
