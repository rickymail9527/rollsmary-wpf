SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPokerTranCentreResponse_ByRowID]
(
    /*
      版面：POKER出碼確認->修改
	  EXEC [spq].[GetPokerTranCentreResponse_ByRowID] 10000002010463

	  2019-04-26  加"TotSetAmt" 還款金額Column
   */
    @pPokerTranCentreRID AS BIGINT,
    @pAgentCodeIn AS        VARCHAR(14) = '',
	@pCardCode    AS NVARCHAR(5) ='',
    @pRecType               VARCHAR(20) = '',
    @pCompNo                INT = 0,
    @pCageCodeIn            VARCHAR(14) = ''
)
AS

--DECLARE @pPokerTranCentreRID AS BIGINT = 10000002010198

BEGIN
    SET NOCOUNT ON;

    DECLARE @sReturnResult TABLE
    (
        AgentCode_Old NVARCHAR(20),	
        AgentCodeIn   VARCHAR(14),
		CardCode      NVARCHAR(5),
        CurrCode      VARCHAR(3),
        TranType      VARCHAR(5),
        Amount        DECIMAL(18, 4),
        TotSetAmt     DECIMAL(18, 4), --2019-04-26  加"TotSetAmt" 還款金額Column
        RecType       VARCHAR(20),    -- EIOU, ECHIP_B
        IOURefNo      VARCHAR(15),
        TranRefRID    BIGINT,
        UUID          VARCHAR(30),
        IsVoid        CHAR(1)
    );

    WITH cteData AS
    (
        SELECT ma.wAgentCode_Old                                  AS AgentCode_Old,			 
               ma.wAgentCodeIn                                    AS AgentCodeIn,
			   par.CardCode,
               ect.wCurrCode                                      AS CurrCode,
               ect.wTranType                                      AS TranType,
               SUM(ect.wCashChip)                                 AS Amount,
               0.0                                                AS TotSetAmt, --2019-04-26  加"TotSetAmt" 還款金額Column
               ''                                                 AS IOURefNo,
               0                                                  AS TranRefRID,
               ptc.UUID                                           AS UUID,
               ptc.RecType,
               IIF(ISNULL(etc.wRollBackGuid, '') <> '', 'Y', 'N') AS IsVoid
        FROM dbo.PokerCentre                     AS ptc
        INNER JOIN dbo.PokerAgentRoll            AS par
            ON par.RowID = ptc.PokerAgentRollRID
        INNER JOIN RollsMary.dbo.eChipTran       AS ect
            ON ect.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.eTransferCentre AS etc
            ON etc.wGuid = ect.wGuid
        INNER JOIN RollsMary.dbo.mAgent          AS ma
            ON ma.wAgentCodeIn = ect.wAgentCodeIn
        WHERE ISNULL(@pPokerTranCentreRID, 0) = ptc.PokerCentreRID
              AND
              (
                  ISNULL(@pAgentCodeIn, '') = ''
                  OR ptc.AgentCodeIn = @pAgentCodeIn
              )
              AND ptc.RecType = 'ECHIP_B'
              AND ect.wIsInternal = 'N'
              AND par.RecStatus = 'A'
              AND
              (
                  ptc.CompNo = @pCompNo
                  OR ISNULL(@pCompNo, 0) = 0
              )
              AND
              (
                  ptc.CageCodeIn = @pCageCodeIn
                  OR ISNULL(@pCageCodeIn, '') = ''
              )
			  AND 
			  (par.CardCode=@pCardCode OR ISNULL(@pCardCode,'')='')
        GROUP BY ma.wAgentCode_Old,
				 par.CardCode,
                 ma.wAgentCodeIn,
                 ect.wCurrCode,
                 ect.wTranType,
                 ptc.RecType,
                 ptc.UUID,
                 IIF(ISNULL(etc.wRollBackGuid, '') <> '', 'Y', 'N')
        UNION
        --SELECT ma.wAgentCode_Old                                  AS AgentCode_Old,
        --       ma.wAgentCodeIn                                    AS AgentCodeIn,
        --       ect.wCurrCode                                      AS CurrCode,
        --       ect.wTranType                                      AS TranType,
        --       SUM(ect.wAmount)                                   AS Amount,
        --       0.0                                                AS TotSetAmt, --2019-04-26  加"TotSetAmt" 還款金額Column
        --       ''                                                 AS IOURefNo,
        --       0                                                  AS TranRefRID,
        --       ptc.UUID                                           AS UUID,
        --       ptc.RecType,
        --       IIF(ISNULL(etc.wRollBackGuid, '') <> '', 'Y', 'N') AS IsVoid
        --FROM dbo.PokerCentre                     AS ptc
        --INNER JOIN dbo.PokerAgentRoll            AS par
        --    ON par.RowID = ptc.PokerAgentRollRID
        --INNER JOIN RollsMary.dbo.eCapitalTran    AS ect
        --    ON ect.RowID = ptc.TranRefRID
        --INNER JOIN RollsMary.dbo.eTransferCentre AS etc
        --    ON etc.wGuid = ect.wGuid
        --INNER JOIN RollsMary.dbo.mAgent          AS ma
        --    ON ma.wAgentCodeIn = ect.wAgentCodeIn
        --WHERE ISNULL(@pPokerTranCentreRID, 0) = ptc.PokerCentreRID
        --      AND
        --      (
        --          ISNULL(@pAgentCodeIn, '') = ''
        --          OR ptc.AgentCodeIn = @pAgentCodeIn
        --      )
        --      AND ptc.RecType = 'HOLD_STORE'
        --      AND ect.wIsInternal = 'N'
        --      AND par.RecStatus = 'A'
        --GROUP BY ma.wAgentCode_Old,
        --         ma.wAgentCodeIn,
        --         ect.wCurrCode,
        --         ect.wTranType,
        --         ptc.RecType,
        --         ptc.UUID,
        --         IIF(ISNULL(etc.wRollBackGuid, '') <> '', 'Y', 'N')
        --UNION ALL
        SELECT ma.wAgentCode_Old,
               ma.wAgentCodeIn,
			   par.CardCode,
               eit.wCurrCode,
               eit.wTranType,
               eit.wAmount    AS Amount,
               eit.wTotSetAmt AS TotSetAmt, --2019-04-26  加"TotSetAmt" 還款金額Column
               eit.wRefNo     AS RefNo,
               ptc.TranRefRID,
               ptc.UUID       AS UUID,
               ptc.RecType,
               eit.wIsVoid    AS IsVoid
        FROM dbo.PokerCentre              AS ptc
        INNER JOIN dbo.PokerAgentRoll     AS par
            ON par.RowID = ptc.PokerAgentRollRID
        INNER JOIN RollsMary.dbo.eIOUTran AS eit
            ON eit.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.mAgent   AS ma
            ON ma.wAgentCodeIn = eit.wAgentCodeIn
        WHERE ISNULL(@pPokerTranCentreRID, 0) = ptc.PokerCentreRID
              AND
              (
                  ISNULL(@pAgentCodeIn, '') = ''
                  OR ptc.AgentCodeIn = @pAgentCodeIn
              )
              AND ptc.RecType = 'EIOU'
              AND ptc.TranType LIKE '%O%'
              AND par.RecStatus = 'A'
              AND
              (
                  ptc.CompNo = @pCompNo
                  OR ISNULL(@pCompNo, 0) = 0
              )
              AND
              (
                  ptc.CageCodeIn = @pCageCodeIn
                  OR ISNULL(@pCageCodeIn, '') = ''
              )
			    AND 
			  (par.CardCode=@pCardCode OR ISNULL(@pCardCode,'')='')
        UNION
        -- 退碼時Display借過的marker
        SELECT ma.wAgentCode_Old,
               ma.wAgentCodeIn,
			   par.CardCode,
               eit.wCurrCode,
               eit.wTranType,
               eit.wAmount    AS Amount,
               eit.wTotSetAmt AS TotSetAmt, --2019-04-26  加"TotSetAmt" 還款金額Column
               eit.wRefNo     AS RefNo,
               ptc.TranRefRID,
               ptc.UUID       AS UUID,
               ptc.RecType,
               eit.wIsVoid    AS IsVoid
        FROM dbo.PokerCentre              AS optc
        INNER JOIN dbo.PokerCentre        AS ptc
            ON ptc.PokerAgentRollRID = optc.PokerAgentRollRID
        INNER JOIN dbo.PokerAgentRoll     AS par
            ON par.RowID = ptc.PokerAgentRollRID
        INNER JOIN RollsMary.dbo.eIOUTran AS eit
            ON eit.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.mAgent   AS ma
            ON ma.wAgentCodeIn = eit.wAgentCodeIn
        WHERE (
                  ISNULL(@pPokerTranCentreRID, 0) = 0
                  OR @pPokerTranCentreRID = optc.RowID
              )
              AND
              (
                  ISNULL(@pAgentCodeIn, '') = ''
                  OR ptc.AgentCodeIn = @pAgentCodeIn
              )
              AND ptc.RecType = 'EIOU'
              --AND optc.RecType = 'FUND_OUT'
              AND par.RecStatus = 'A'
              AND @pRecType = 'FUND_OUT'
              AND
              (
                  optc.CompNo = @pCompNo
                  OR ISNULL(@pCompNo, 0) = 0
              )
              AND
              (
                  optc.CageCodeIn = @pCageCodeIn
                  OR ISNULL(@pCageCodeIn, '') = ''
              )
			    AND 
			  (par.CardCode=@pCardCode OR ISNULL(@pCardCode,'')='')
    )
    INSERT INTO @sReturnResult
    (
        AgentCode_Old,
        AgentCodeIn,
		CardCode,
        CurrCode,
        TranType,
        Amount,
        TotSetAmt,
        RecType,
        IOURefNo,
        TranRefRID,
        UUID,
        IsVoid
    )
    SELECT srr.AgentCode_Old,
           srr.AgentCodeIn,
		   srr.CardCode,
           srr.CurrCode,
           srr.TranType,
           srr.Amount,
           srr.TotSetAmt,
           srr.RecType,
           srr.IOURefNo,
           srr.TranRefRID,
           srr.UUID,
           srr.IsVoid
    FROM cteData AS srr;

    SELECT *
    FROM @sReturnResult AS srr;
END;
















GO
