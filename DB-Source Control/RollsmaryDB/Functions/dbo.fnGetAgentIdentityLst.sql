SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetAgentIdentityLst] (@pAgentCodeIn VARCHAR(14))
RETURNS @sIdentityList TABLE (
    wAgentCodeIn   VARCHAR(14),
    wShareLevel    INT,
    wAgentLevel    INT,
    wIsCapital	    CHAR(1),
    wDirectCredit  CHAR(1),
    wIsCredit	    CHAR(1),
    wAgentType	    VARCHAR(15),
    wIsDownLevel   CHAR(1),
    wAgentIdentity VARCHAR(20)
)
AS
BEGIN

    /*
    SHARE					= 股東
    SEC_SHARE				= 二線股東
    GAMBLERS				= 玩家
    AGENT					= 代理
    CREDIT_GAMBLERS			= 批額玩家
    CREDIT_AGENT			= 批額代理
    SEC_GAMBLERS			= 二線玩家
    SEC_AGENT				= 二線代理
    SEC_CREDIT_GAMBLERS		= 二線批額玩家 << cancel 批額
    SEC_CREDIT_AGENT		= 二線批額代理 << cancel 批額
*/

    WITH cteData AS
    (
	   SELECT
		  ma.wAgentCodeIn,
		  ma.wShareLevel,
		  ma.wAgentLevel,
		  ma.wAgentType,
		  wIsDownLevel = CASE
						  WHEN (	 ma2.wIsShareGrp = 'Y'
								 AND ma.wShareLevel = 1
							  )
							  OR ma.wUpLvlAgentCodeIn IN ('1000010580', '1000010583', '1000032471', '1000046954', '1000048583', '1000049251', '1000053090', '1000056218', '2100010586',
													'2300010585', '2500010584', '3000010603', '5000010578', '5000010579', '7000010604', '9500026109', '9500026147', '9500026162',
													'9500026193', '9500026194', '9500026250', '9500027060'
												    ) THEN 'N'
						  ELSE 'Y'
					  END,
		  wDirectCredit = ma.wIsDirectCreditAcc,
		  wIsCapital = (CASE WHEN SUM(ect.wCapitalAmt + ect.wForeignCapitalAmt) > 0 THEN 'Y' ELSE 'N' END),
		  wIsCredit = CASE
					    WHEN ma.wAgentLevel <> 3 THEN 'N'
					    ELSE (CASE WHEN SUM(ect.wCreditAmt + ect.wCreditCapitalAmt + ect.wCreditAmtYellow + ect.wCreditAmtForeign) > 0 THEN 'Y' ELSE 'N' END)
				    END
	   FROM dbo.mAgent ma
	   LEFT JOIN dbo.mAgent ma2 ON ma2.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	   LEFT JOIN dbo.eCreditTran ect ON ect.wAgentCodeIn = ma.wAgentCodeIn
								 AND ect.wStatus = 'O'
	   WHERE (   ISNULL(@pAgentCodeIn, '') = ''
			   OR @pAgentCodeIn = ma.wAgentCodeIn
		    )
	   GROUP BY CASE
				  WHEN (	 ma2.wIsShareGrp = 'Y'
						 AND ma.wShareLevel = 1
					  )
					  OR ma.wUpLvlAgentCodeIn IN ('1000010580', '1000010583', '1000032471', '1000046954', '1000048583', '1000049251', '1000053090', '1000056218', '2100010586', '2300010585',
											'2500010584', '3000010603', '5000010578', '5000010579', '7000010604', '9500026109', '9500026147', '9500026162', '9500026193', '9500026194',
											'9500026250', '9500027060'
										    ) THEN 'N'
				  ELSE 'Y'
			  END,
			  ma.wAgentCodeIn,
			  ma.wShareLevel,
			  ma.wAgentLevel,
			  ma.wAgentType,
			  ma.wIsDirectCreditAcc
    )
    INSERT INTO @sIdentityList (	wAgentCodeIn,
							wShareLevel,
							wAgentLevel,
							wIsCapital,
							wDirectCredit,
							wIsCredit,
							wAgentType,
							wIsDownLevel,
							wAgentIdentity
						 )
    SELECT
	   d.wAgentCodeIn,
	   d.wShareLevel,
	   d.wAgentLevel,
	   d.wIsCapital,
	   d.wDirectCredit,
	   d.wIsCredit,
	   d.wAgentType,
	   d.wIsDownLevel,
	   wAgentIdentity = CASE
						WHEN wIsCapital = 'Y'
							AND wShareLevel = 1 THEN 'SHARE'
						WHEN wIsCapital = 'Y'
							AND wShareLevel = 2 THEN 'SEC_SHARE'
						WHEN wDirectCredit = 'Y' THEN (CASE WHEN wAgentType = 'GAMBLERS' THEN 'CREDIT_GAMBLERS' ELSE 'CREDIT_AGENT' END)
						WHEN wIsCredit = 'Y' THEN (CASE
												  WHEN wAgentLevel = 3 THEN (CASE WHEN wAgentType = 'GAMBLERS' THEN 'CREDIT_GAMBLERS' ELSE 'CREDIT_AGENT' END)
												  ELSE (CASE WHEN wAgentType = 'GAMBLERS' THEN 'SEC_CREDIT_GAMBLERS' ELSE 'SEC_CREDIT_AGENT' END)
											  END
											 )
						WHEN wIsDownLevel = 'N' THEN (CASE WHEN wAgentType = 'GAMBLERS' THEN 'GAMBLERS' ELSE 'AGENT' END)
						ELSE (CASE WHEN wAgentType = 'GAMBLERS' THEN 'SEC_GAMBLERS' ELSE 'SEC_AGENT' END)
					END
    FROM cteData AS d;

    RETURN;
END;





GO
