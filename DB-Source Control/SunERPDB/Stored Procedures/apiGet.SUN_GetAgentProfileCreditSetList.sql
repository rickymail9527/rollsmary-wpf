SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [apiGet].[SUN_GetAgentProfileCreditSetList]
(
   /*
	  API>SUNV2  18.6.4 Get Agent Profile CreditSet  List  下線獨立戶口設置 - >批額設定
	  2019-07-29 10:36:55 OP#31878  批額修改爲多貨幣
	  2019-08-07 17:45:22 加上NULL的加上Default Value
		 Rename: [apiGet].[SUN_GetAgentProfileCreditSet]-->[apiGet].[SUN_GetAgentProfileCreditSetList]

	  exec [apiGet].[SUN_GetAgentProfileCreditSetList] '1000010180'

	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON

		
	/*
	 --dbml
	 DECLARE @RtnDataSet_SUNAgentProfileCreditSetList AS TABLE
	   (   RowNum INT IDENTITY(1,1),
	       RowID BIGINT, 
		   JsonType VARCHAR(10),  ---AGENT/LIST 
		   AgentCodeIn VARCHAR(14) , 
		   CurrCode VARCHAR(3) ,
		   HighestCreditAmt  NUMERIC(18,4),
		   CreditAmtTemp NUMERIC(18,4),
		   CreditStatus VARCHAR(1)
		); 
	 SELECT *  FROM @RtnDataSet_SUNAgentProfileCreditSetList
	 return;
	*/
	
	------Create Table--------------
    BEGIN
    CREATE TABLE #RtnDataSet_SUNAgentProfileCreditSetList
	   (   RowNum INT IDENTITY(1,1),
	       RowID BIGINT, 
		   JsonType VARCHAR(10),  ---AGENT/LIST  Agent:JSON主要的信息e.g.AgentCodeIn, LIST: CreditList
		   AgentCodeIn VARCHAR(14) , 
		   CurrCode VARCHAR(3) ,
		   HighestCreditAmt  NUMERIC(18,4),
		   CreditAmtTemp NUMERIC(18,4),
		   CreditStatus VARCHAR(1)
		   );
    END

	--Insert data agent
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

    ;WITH cteCurrCodeGroup AS
		(
			SELECT item AS CurrCode FROM dbo.fnSplit((SELECT ',' + wCurrCodeAvailable FROM RollsMary.dbo.mCompany mc WITH(NoLock) 
                                                              GROUP BY wCurrCodeAvailable   FOR XML PATH('') 	), ',')
							                                  WHERE item != '' GROUP BY item
		),
		cteCreditSetList AS (
		SELECT 
			apcs.RowID,
			JsonType = 'LIST',
			apcs.AgentCodeIn,
			ct.CurrCode,
			HighestCreditAmt = ISNULL(apcs.CreditAmt,0), --已經審批
			CreditAmtTemp = ISNULL((CASE apcs.CreditStatus WHEN 'C' THEN NULL ELSE apcs.CreditAmtTemp END),0),
			CreditStatus = ISNULL(apcs.CreditStatus,'O')
			FROM cteCurrCodeGroup ct
			LEFT JOIN   dbo.AgentProfileCreditSet apcs WITH (NOLOCK)  ON ct.CurrCode=apcs.CurrCode
			            AND   apcs.AgentCodeIn = @pAgentCodeIn  AND  apcs.RecStatus = 'A' 
	    )

		--Insert  data COMMLIST
	INSERT INTO #RtnDataSet_SUNAgentProfileCreditSetList
	(
		RowID,
		JsonType,
		AgentCodeIn,
		CurrCode,
		HighestCreditAmt,
		CreditAmtTemp,
		CreditStatus
	)SELECT *
	FROM cteCreditSetList

	 SELECT  * FROM  #RtnDataSet_SUNAgentProfileCreditSetList

	IF OBJECT_ID('tempdb..#RtnDataSet_SUNAgentProfileCreditSetList') IS NOT NULL
			DROP TABLE #RtnDataSet_SUNAgentProfileCreditSetList;
END
GO
