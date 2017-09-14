
CREATE PROCEDURE [spq].[GetAgentListForHotelRequest]
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	-- Top to be removed once Agent list size is reduced 
	SELECT TOP 100
		RowID,
		wAgentCodeIn wCode,
		wCName wTitle
	FROM
		RollsMary.dbo.mAgent 
	WHERE 
		wType='AGENT'
	
    END;