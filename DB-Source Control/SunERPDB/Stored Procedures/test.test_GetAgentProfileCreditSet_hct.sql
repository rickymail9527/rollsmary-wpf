SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[test_GetAgentProfileCreditSet_hct]
(
   /*
	  API>SUNV2  18.6.4 Get Agent Profile CreditSet    下線獨立戶口設置 （批額設定）
	  exec [apiGet].[SUN_GetAgentProfileCreditSet] '1000010180'

	  exec [test].[test_GetAgentProfileCreditSet_hct] '1000010180'

	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sNow						DATETIME2 = dbo.fnUTC8Now();
	DECLARE @sCageYear					VARCHAR(4) = DATEPART(YEAR,@sNow),
			@sCageMonth					VARCHAR(2) = RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2),
			@sHighestCreditAmtCurrMth   NUMERIC(18,4) = 0

	SELECT @sCageYear =  msp.wYear, @sCageMonth= msp.wMonth
	FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
	WHERE msp.wCompNo = 95 AND 
		  @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;
	------Create Table--------------
    BEGIN
    CREATE TABLE #RtnDataSet_SUNAgentProfileCreditSetList
	   (   RowNum INT IDENTITY(1,1),
	       RowID BIGINT, 
		   JsonType VARCHAR(10),  ---AGENT/COMMLIST  Agent:JSON主要的信息e.g.AgentCodeIn/ProfileTranType, COMMLIST: CommList
		   AgentCodeIn VARCHAR(14) , 
		   CurrCode VARCHAR(3) ,
		   HighestCreditAmtCurrMonth  NUMERIC(18,4),
		   CreditAmt NUMERIC(18,4),
		   CreditStatus VARCHAR(1)
		   );
    END

	--insert data agent
	INSERT INTO #RtnDataSet_SUNAgentProfileCreditSetList
	(
	    RowID,
	    JsonType,
	    AgentCodeIn
	)
	SELECT   
	    RowID =0,
	    'AGENT',
	    @pAgentCodeIn 
     --inert  data COMMLIST
    INSERT INTO #RtnDataSet_SUNAgentProfileCreditSetList
    (
        RowID,
        JsonType,
        AgentCodeIn,
        CurrCode,
        HighestCreditAmtCurrMonth,
        CreditAmt,
        CreditStatus
    )
    SELECT 
	 ISNULL(apcs.RowID,0),
	 JsonType = 'COMMLIST',
	 AgentCodeIn = @pAgentCodeIn,
	 apcs.CurrCode,
	 HighestCreditAmtCurrMonth = ISNULL(CASE apcs.CreditStatus WHEN 'C' THEN apcs.CreditAmt ELSE apcs.CreditAmtTemp END ,0)   ,
	 CreditAmt = CASE apcs.CreditStatus WHEN 'C' THEN NULL ELSE apcs.CreditAmtTemp END  ,
	 apcs.CreditStatus
	 FROM    AgentProfileCreditSet apcs WITH (NOLOCK) 
	 INNER  JOIN [dbo].[AgentProfileConditionSet] ap   WITH (NOLOCK) ON apcs.AgentCodeIn =ap.AgentCodeIn AND   ap.RecStatus = 'A'  AND ap.ProfileTranType = 'I' 
	 WHERE   apcs.AgentCodeIn = @pAgentCodeIn  AND  apcs.RecStatus = 'A' 

	 SELECT  * FROM  #RtnDataSet_SUNAgentProfileCreditSetList
	IF OBJECT_ID('tempdb..#RtnDataSet_SUNAgentProfileCreditSetList') IS NOT NULL
			DROP TABLE #RtnDataSet_SUNAgentProfileCreditSetList;
END
GO
