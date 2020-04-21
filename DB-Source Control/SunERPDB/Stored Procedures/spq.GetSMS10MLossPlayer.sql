SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMS10MLossPlayer]
(
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
    @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;
    
  --  DECLARE @sRtn TABLE
  --  (
		--TotalGifts INT,
		--SuggestCompAmtHKD NUMERIC(18, 4),
		--CRMCompAmtHKD NUMERIC(18, 4),
		--TotalEntertains INT,
		--TotalComplaints INT
  --  );
  --  SELECT *
  --  FROM @sRtn AS sr;
  --  RETURN;


    DECLARE @sTotalGifts INT = 0,
			@sSuggestCompAmount  NUMERIC(18, 4),
			@sCRMCompAmtHKD NUMERIC(18, 4),
			@sTotalEntertains INT = 0,
			@sTotalComplaints INT = 0;


	EXEC [RollsMary].[spq].[GetSuggestCompAmount] @pAgentCodeIn, NULL, @sSuggestCompAmount OUTPUT, NULL
	SELECT *
    INTO #sCurrCodeLst
    FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    SELECT TOP 1
        @sCRMCompAmtHKD = ISNULL(SUM(ISNULL(g.wAmount, 0) * ISNULL(ccl.wFxRate_Mth,1)),0),
        @sTotalGifts = ISNULL(SUM(   CASE
                                           WHEN g.wOriActionType IN ('', 'C', 'COMPLETE', 'EX', 'OPEN') THEN
                                               1
                                           WHEN g.wOriActionType IN ('REFUND', 'RF') THEN
                                               -1
                                           ELSE
                                               0
                                       END
                                   ),
                                0
                               )
    FROM CRM.dbo.eGift g
        LEFT JOIN #sCurrCodeLst ccl
            ON ccl.wCurrCode = g.wCurrCode
    WHERE g.wReqAgentCodeIn = @pAgentCodeIn
		  AND g.wType = '02'
          AND g.wStatus = 'A';

	SELECT
		@sTotalEntertains = COUNT(DISTINCT ctp.wContactTranRid)
	FROM
		CRM.dbo.eContactTranParticipant AS ctp WITH (NOLOCK)
	WHERE
		ctp.wAgentCodeIn = @pAgentCodeIn
	AND
		ctp.wStatus = 'A'

	SELECT
		@sTotalComplaints = COUNT(1)
	FROM
		CRM.dbo.eComplaint AS c WITH (NOLOCK)
	WHERE
		c.wAgentCodeIn = @pAgentCodeIn
	AND
		c.wStatus = 'A'
	AND
		c.wComplaintStatus <> 'CANCEL'

	SELECT
		@sTotalGifts AS TotalGifts,
		@sSuggestCompAmount AS SuggestCompAmtHKD,
		@sCRMCompAmtHKD AS CRMCompAmtHKD,
		@sTotalEntertains AS TotalEntertains,
		@sTotalComplaints AS TotalComplaints

	IF OBJECT_ID('tempdb..#sCurrCodeLst') IS NOT NULL
			DROP TABLE #sCurrCodeLst;
END;























GO
