SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetMultiAgentIdentity] (
    @pXML   XML
)
RETURNS @vAgentIdentityResult TABLE (
    wAgentCodeIn    VARCHAR(14) PRIMARY KEY,
    wShareLevel     INT,
    wAgentLevel     INT,
    wAgentType      VARCHAR(15),
    wDirectCredit   CHAR(1),
    wIsDownLevel    CHAR(1),
    wIsCapital      CHAR(1),
    wIsCredit       CHAR(1),
    wAgentIdentity  VARCHAR(20)
)
AS
    BEGIN
        --CREATE TABLE #vAgentIdentityResult (
        --    wAgentCodeIn    VARCHAR(14) PRIMARY KEY,
        --    wShareLevel     INT,
        --    wAgentLevel     INT,
        --    wAgentType      VARCHAR(15),
        --    wDirectCredit   CHAR(1),
        --    wIsDownLevel    CHAR(1),
        --    wIsCapital      CHAR(1),
        --    wIsCredit       CHAR(1),
        --    wAgentIdentity  VARCHAR(20)
        --);

        DECLARE @vAgent TABLE (wAgentCodeIn VARCHAR(14) PRIMARY KEY);

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgent(wAgentCodeIn)
            SELECT tmp.wAgentCodeIn
            FROM (
                SELECT wAgentCodeIn = T.tmp.value('@wAgentCodeIn',  'VARCHAR(14)')
                FROM @pXML.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wAgentCodeIn, '') IS NOT NULL
            GROUP BY tmp.wAgentCodeIn;
        END

        DECLARE @vUplvAgent TABLE ( wAgentCodeIn VARCHAR(14) PRIMARY KEY );
        INSERT INTO @vUplvAgent
        VALUES ('1000010580'), ('1000010583'), ('1000032471'),
               ('1000046954'), ('1000048583'), ('1000049251'),
               ('1000053090'), ('1000056218'), ('2100010586'), 
               ('2300010585'), ('2500010584'), ('3000010603'),
               ('5000010578'), ('5000010579'), ('7000010604'),
               ('9500026109'), ('9500026147'), ('9500026162'),
               ('9500026193'), ('9500026194'), ('9500026250'),
               ('9500027060');

        DECLARE @vCreditTran TABLE( wAgentCodeIn VARCHAR(14) PRIMARY KEY, wCapitalAmt  NUMERIC(18, 4), wCreditAmt   NUMERIC(18, 4));
        INSERT INTO @vCreditTran(wAgentCodeIn, wCapitalAmt, wCreditAmt)
        SELECT  ct.wAgentCodeIn,
                wCapitalAmt = SUM(ct.wCapitalAmt + ct.wForeignCapitalAmt),
                wCreditAmt = SUM(ct.wCreditAmt + ct.wCreditCapitalAmt + ct.wCreditAmtYellow + ct.wCreditAmtForeign)
        FROM dbo.eCreditTran ct
        INNER JOIN @vAgent va ON va.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus = 'O'
        GROUP BY ct.wAgentCodeIn;

        /*************************************************************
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
	    *************************************************************/
        
        INSERT INTO @vAgentIdentityResult(
            wAgentCodeIn,
            wShareLevel,
	        wAgentLevel,
	        wAgentType,
	        wDirectCredit,
	        wIsDownLevel,
	        wIsCapital,
            wIsCredit,
	        wAgentIdentity
        )
        SELECT  A.wAgentCodeIn,
                A.wShareLevel,
	            A.wAgentLevel,
	            A.wAgentType,
	            A.wDirectCredit,
	            A.wIsDownLevel,
	            A.wIsCapital,
                B.wIsCredit,
	            B.wAgentIdentity
        FROM (
            SELECT  wAgentCodeIn  = ma.wAgentCodeIn,
                    wShareLevel   = ma.wShareLevel,
		            wAgentLevel   = ma.wAgentLevel,
		            wAgentType    = ma.wAgentType,
		            wDirectCredit = ma.wIsDirectCreditAcc,
                    wIsDownLevel  = IIF((lva.wIsShareGrp = 'Y' AND ma.wShareLevel = 1) OR vlva.wAgentCodeIn IS NOT NULL, 'N', 'Y'),
                    wIsCapital    = IIF(ct.wCapitalAmt > 0, 'Y', 'N'),
		            wIsCredit     = IIF(ct.wCreditAmt > 0, 'Y', 'N')
            FROM @vAgent va
            INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = va.wAgentCodeIn
	        LEFT JOIN dbo.mAgent lva ON lva.wAgentCodeIn = ma.wUpLvlAgentCodeIn
            LEFT JOIN @vUplvAgent vlva ON vlva.wAgentCodeIn = ma.wUpLvlAgentCodeIn
            LEFT JOIN @vCreditTran ct ON ct.wAgentCodeIn = va.wAgentCodeIn
        ) A
        OUTER APPLY (
          SELECT wIsCredit      = IIF(wAgentLevel <> 3, 'N', wIsCredit),
                 wAgentIdentity = CASE WHEN wAgentLevel <= 2 THEN '' 
                                       WHEN wIsCapital = 'Y' AND wShareLevel = 1 THEN 'SHARE' 
			                           WHEN wIsCapital = 'Y' AND wShareLevel = 2 THEN 'SEC_SHARE'
                                       WHEN wIsCredit  = 'Y' OR wDirectCredit = 'Y' THEN ( CASE WHEN wAgentLevel = 3 THEN  (CASE WHEN wAgentType = 'GAMBLERS' THEN 'CREDIT_GAMBLERS' ELSE 'CREDIT_AGENT' END) 
				                                                                                ELSE (CASE WHEN wAgentType = 'GAMBLERS' THEN 'SEC_CREDIT_GAMBLERS' ELSE 'SEC_CREDIT_AGENT' END) 
                                                                                    END)
			                           WHEN wIsDownLevel = 'N' THEN (CASE WHEN wAgentType = 'GAMBLERS' THEN 'GAMBLERS' ELSE 'AGENT' END)
			                           ELSE (CASE WHEN wAgentType = 'GAMBLERS' THEN 'SEC_GAMBLERS' ELSE 'SEC_AGENT' END) END
        ) B;

        RETURN;
    END
GO
