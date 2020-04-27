SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetRptAgentCardCreditAmt] '','','','A'
CREATE PROCEDURE [spq].[GetRptAgentCardCreditAmt] 
/*
	版面: #消費信用額報表
	Remark :  
	exec [spq].[GetRptAgentCardCreditAmt] '','','','A',''
*/
@pAgentCodeIn VARCHAR(14),
@pHolderName  NVARCHAR(40),
@pCardNo      VARCHAR(50),
@pStatus      VARCHAR(1)   = 'A',
@pLineGrp	  VARCHAR(10)	--20170516 R#30577 加上wLineGrp處理
AS
     BEGIN
         SET NOCOUNT ON;
         DECLARE @vAgentCodeIn VARCHAR(14), @vHolderName NVARCHAR(40), @vCardNo VARCHAR(50), @vStatus VARCHAR(1);
         SET @vAgentCodeIn = @pAgentCodeIn;
         SET @vHolderName = @pHolderName;
         SET @vCardNo = @pCardNo;
         SET @vStatus = @pStatus;
         WITH cteAllACCreditTran AS (
		--   SELECT
		-- 	 vacct.wCreditAmt,
		-- 	 vacct.wCardCodeIn,
		-- 	 vacct.wYear,
		-- 	 vacct.wMonth,
		-- 	 vacct.wUpdDt,
		-- 	 vacct.wUpdBy
		--   FROM arch.vwAgentCardCreditTran AS vacct
		--   UNION ALL
		  SELECT
			 eacct.wCreditAmt,
			 eacct.wCardCodeIn,
			 eacct.wYear,
			 eacct.wMonth,
			 eacct.wUpdDt,
			 eacct.wUpdBy
		  FROM dbo.eAgentCardCreditTran AS eacct),
			 cteAccType
              AS (SELECT [wCode],
                         [wTitle]
                  FROM [RollsMary].[dbo].[mLookUp]
                  WHERE wType = N'AGENT_ACCT_TYPE'),
              cteMaxYearMth
              AS (SELECT acct.wCardCodeIn,
                         MAX(wYear + wMonth) AS wYearMth
                  FROM cteAllACCreditTran acct
                  GROUP BY acct.wCardCodeIn),
              cteHaveTempCredit
              AS (SELECT acct.wCardCodeIn,
                         acct.wCreditAmt AS wTempCreditAmt,
                         (acct.wYear + acct.wMonth) AS wTempExpireDate,
                         acct.wUpdDt AS wTempUpdDt,
                         tu.wCName AS wTempUpdCName,
						 tu.wUsrId AS wTempUsrId
                  FROM cteAllACCreditTran acct
                       LEFT JOIN mUsr tu WITH (NOLOCK) ON acct.wUpdBy = tu.RowID
                       INNER JOIN cteMaxYearMth md ON acct.wCardCodeIn = md.wCardCodeIn
                                                      AND (acct.wYear + acct.wMonth) = md.wYearMth),
              cteCaptial
              AS (SELECT ab.wAgentCodeIn
                  FROM [RollsMary].[dbo].[mAgentBal] ab
                  WHERE ab.wCapitalAmt > 0
                        OR ab.wForeignCapitalAmt > 0
                  GROUP BY ab.wAgentCodeIn),
              cteAgentBal
              AS (SELECT mab.wAgentCodeIn,
                         mab.wCurrCode,
                         SUM(mab.wMthInterestAmt) AS wMthInterestAmt,
                         wFxRate
                  FROM dbo.mAgentBal mab
                       LEFT JOIN
                  (
                      SELECT *
                      FROM dbo.fnGetCurrListByDate('', 'HKD', CAST(GETDATE() AS DATE))
                  ) rate ON mab.wCurrCode = rate.wCurr
                  WHERE mab.wMthInterestAmt <> 0
                  GROUP BY mab.wAgentCodeIn,
                           mab.wCurrCode,
                           wFxRate),
              cteData
              AS (SELECT ac.RowID,
                         a.wAgentCode,
                         a.wAgentCodeIn,
                         a.wAgentCode_Display,
                         act.wTitle AS wAccountType,
                         CASE
                             WHEN(cap.wAgentCodeIn IS NOT NULL)
                             THEN 'txtAgentLevel3'
                             ELSE 'txtAgent'
                         END AS wAgentType,
                         ISNULL(
                               (
                                   SELECT SUM(wMthInterestAmt * wFxRate)
                                   FROM cteAgentBal abl
                                   WHERE abl.wAgentCodeIn = a.wAgentCodeIn
                                   GROUP BY abl.wAgentCodeIn
                               ), 0) AS wMthInterestAmt,
                         a.wCName AS wAgentCName,
                         ac.wCardNo,
                         ac.wCardCodeIn,
                         (ac.wCName_Last + ac.wCName_First) AS wHolderName,
                         ac.wCName_Last,
                         ac.wCName_First,
                         ac.wEName_Last,
                         ac.wEName_First,
                         ac.wBirthDay,
                         ac.wType,
                         ac.wIdNo,
                         ac.wTelCountryCode,
                         '*' AS wTelNo, --ac.wTelNo , OP#35845
                         ac.wCreditAmt,
                         ac.wCreditType,
                         ac.wExpireDate,
                         ac.wRemark,
                         ac.wUpdBy,
                         u.wCName AS wUpdCName,
						 u.wUsrId,
                         ac.wUpdDt,
                         ISNULL(wTempCreditAmt, 0) AS wTempCreditAmt,
                         htc.wTempExpireDate AS wTempExpireDate,
                         htc.wTempUpdCName,
                         htc.wTempUpdDt,
						 htc.wTempUsrId
                  FROM mAgentCard ac
                       LEFT JOIN mAgent a ON a.wAgentCodeIn = ac.wAgentCodeIn
                       LEFT JOIN mLookup lu WITH (NOLOCK) ON lu.wType = 'CardType'
                                                             AND lu.wCode = ac.wType
                       LEFT JOIN mUsr u WITH (NOLOCK) ON ac.wUpdBy = u.RowID
                       LEFT JOIN cteAccType act ON act.wCode = a.wAccountType
                       LEFT JOIN cteCaptial cap ON cap.wAgentCodeIn = ac.wAgentCodeIn
                       LEFT JOIN cteHaveTempCredit htc ON ac.wCardCodeIn = htc.wCardCodeIn
                  WHERE(ac.wAgentCodeIn = @vAgentCodeIn
                        OR @vAgentCodeIn = '')
                       AND ac.wStatus = @vStatus
                       AND (ISNULL(@vHolderName, '') = ''
                            OR ac.wCName_Last + ac.wCName_First LIKE '%'+@vHolderName+'%')
                       AND (ISNULL(@vCardNo, '') = ''
                            OR ac.wCardNo = @vCardNo)
						AND ( @pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --20170516 R#30577 加上wLineGrp處理	
					),
              cteCnt
              AS (SELECT COUNT(cd.RowID) AS wRecordCount
                  FROM cteData cd)
              SELECT cd.*,
                     wRecordCount
              FROM cteData cd,
                   cteCnt cc
              ORDER BY cd.wCardNo;
     END;

GO
