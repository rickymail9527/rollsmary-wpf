SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUpperShareHolderWithAssistant]
(
	/*
	 copy from [dbo].[spqGetUpperShareHolderWithAssistant]

		exec spqGetUpperShareHolderWithAssistant '1000031702'
	*/
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	Select 
		ROW_NUMBER() OVER (ORDER BY v.wAgentLevel) AS RowID,
		v.wLvlAgentCodeIn	 
	FROM mAgentLevel v
	LEFT JOIN 
		cteAllCreditTran ct ON v.wLvlAgentCodeIn=ct.wAgentCodeIn AND ct.wStatus='O'
	WHERE 
		v.wExpireYearMth='' And v.wAgentCodeIn<>v.wLvlAgentCodeIn 
	And 
		ISNULL(ct.wCapitalAmt,0) > 0
	And 
		v.wLvlAgentCodeIn In (Select wAgentCodeIn from mAgentAssistance)	
	And 
		v.wAgentCodeIn=@pAgentCodeIn
END
GO
