SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPokerTranCentreRequest]
/*
	   版面:POKER出碼確認
	   Remark: 修改時,SP要一齊改 [spq].[GetPokerTranCentreRequestByRowID]
	   EXEC [spq].[GetPokerTranCentreRequestByRowID] 10000002010460
	*/
(@pCompNo AS INT)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sReturnResult TABLE
    (
        RowID                  BIGINT,
        PokerTranRID           BIGINT,
        RefNo                  VARCHAR(20),
        AgentCode_Display      NVARCHAR(30),
        AgentCName             NVARCHAR(50),
        AgentCodeIn            VARCHAR(14),
		CardCode			   NVARCHAR(5),
        CompNo                 INT,
        CageCodeIn             VARCHAR(14),
        RecStatus              VARCHAR(10),    -- P = 待確認, O = 未完成
        RecType                VARCHAR(20),    -- 分類
        CurrCode               VARCHAR(3),
        Amount                 DECIMAL(18, 4), -- 要求出碼
        ChipAmt                DECIMAL(18, 4), -- 實際出碼
        CommAmt                DECIMAL(18, 4), -- 佣金
        FundChipBAmt           DECIMAL(18, 4), -- 已出卡錢
        FundIOUAmt             DECIMAL(18, 4), -- 已出M
        FundAmt                DECIMAL(18, 4), -- 已出本金
        FundDiff               DECIMAL(18, 4), -- 差額
        ReqChipBAmt            DECIMAL(18, 4),
        ReqIOUAmt              DECIMAL(18, 4),
        ReqCashAmt             DECIMAL(18, 4),
        ReqNoCommAmt           DECIMAL(18, 4),
        HasIVR                 CHAR(1),
        CrtBy                  BIGINT,
        CrtByCName             NVARCHAR(50),
        CrtTimestamp           DATETIME2(7),   -- 要求時間
        UpdBy                  BIGINT,
        UpdByCName             NVARCHAR(50),
        UpdDT                  DATETIME2(7),
        RollingCentreBatchGuid VARCHAR(30),
        RollingCentreRefNo     VARCHAR(30)
    );

    DECLARE @sIOUCommRate  NUMERIC(12, 6) = 0,
            @sCashCommRate NUMERIC(12, 6) = 0;

    SELECT @sIOUCommRate = CAST(st.wValue AS NUMERIC(12, 6)) / 100
    FROM RollsMary.dbo.mSysTable AS st
    WHERE st.wItemCode = 'POKER_IOU_COMMRATE';
    SELECT @sCashCommRate = CAST(st.wValue AS NUMERIC(12, 6)) / 100
    FROM RollsMary.dbo.mSysTable AS st
    WHERE st.wItemCode = 'POKER_CASH_COMMRATE';

  --  SELECT *
   -- FROM @sReturnResult AS srr
    --WHERE @pCompNo = 0;
    --RETURN;

    ;WITH cteCentreResponse AS
    (
        SELECT DISTINCT
               ptc.PokerCentreRID                                                                                                                                                       AS PokerCentreRID,
               SUM(IIF(ptc.TranType = 'CS', -1, 1) * IIF(ptc.RecType = 'ECHIP_B', ptc.Amount, 0))                                                                                       AS FundChipBAmt,
               SUM(IIF(ptc.TranType LIKE '%R%', -1, 1) * IIF(ptc.RecType = 'EIOU', ptc.Amount, 0))                                                                                      AS FundIOUAmt,
               SUM(IIF(ptc.TranType = 'CS', -1, 1) * IIF(ptc.RecType = 'ECHIP_B', ptc.Amount, 0)) + SUM(IIF(ptc.TranType LIKE '%R%', -1, 1) * IIF(ptc.RecType = 'EIOU', ptc.Amount, 0)) AS FundAmt
        FROM dbo.PokerCentre                    AS ptc
        LEFT JOIN RollsMary.dbo.eTransferCentre AS etc
            ON etc.wGuid = ptc.UUID
               AND ptc.RecType = 'ECHIP_B'
        LEFT JOIN RollsMary.dbo.eIOUTran        AS eit
            ON eit.RowID = ptc.TranRefRID
               AND ptc.RecType = 'EIOU'
        WHERE ptc.RecType IN ( 'EIOU', 'ECHIP_B' )
              AND
              (
                  (
                      ISNULL(etc.wRollBackGuid, '') = ''
                      AND ptc.RecType = 'ECHIP_B'
                  )
                  OR
                  (
                      ISNULL(eit.wIsVoid, 'N') = 'N'
                      AND ptc.RecType = 'EIOU'
                  )
              )
        GROUP BY ptc.PokerCentreRID
    ), ctePokerTranAgentRoll AS (
	 SELECT ptar.PokerAgentRollRID, MIN(ptar.PokerTranRID) AS PokerTranRID
	 FROM dbo.PokerCentre             AS ptc
    INNER JOIN dbo.PokerAgentRoll    AS par
        ON par.RowID = ptc.PokerAgentRollRID
    LEFT JOIN dbo.PokerTranAgentRoll AS ptar
        ON ptar.PokerAgentRollRID = ptc.PokerAgentRollRID
           AND ptar.RecStatus = 'A'
	GROUP BY ptar.PokerAgentRollRID
	)
    INSERT INTO @sReturnResult
    (
        RowID,
        PokerTranRID,
        RefNo,
        AgentCode_Display,
        AgentCName,
        AgentCodeIn,
		CardCode,
        CompNo,
        CageCodeIn,
        RecStatus,
        RecType,
        CurrCode,
        Amount,
        ChipAmt,
        CommAmt,
        FundChipBAmt,
        FundIOUAmt,
        FundAmt,
        FundDiff,
        ReqChipBAmt,
        ReqIOUAmt,
        ReqCashAmt,
        ReqNoCommAmt,
        HasIVR,
        CrtBy,
        CrtByCName,
        CrtTimestamp,
        UpdBy,
        UpdByCName,
        UpdDT,
        RollingCentreBatchGuid,
        RollingCentreRefNo
    )
    SELECT DISTINCT
           ptc.RowID,
           ptar.PokerTranRID,
           ISNULL(pt.RefNo, ''),
           ma.wAgentCode_Display,
           ma.wCName                                                                                 AS AgentCName,
           ptc.AgentCodeIn,
		   par.CardCode,
           ptc.CompNo,
           ptc.CageCodeIn,
           IIF(ptcr.PokerCentreRID IS NOT NULL, 'O', 'P')                                            AS RecStatus,
           ptc.RecType,
           ptc.CurrCode,
           ptc.Amount,
           ptc.ChipAmt,
           ptc.Amount - ptc.ChipAmt                                                                  AS CommAmt,
           --ptc.Amount - (ISNULL(ptcr.FundIOUAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), @sIOUCommRate, 0))
           --- (ISNULL(ptcr.FundChipBAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), @sCashCommRate, 0))                                                                                            AS ChipAmt,
           --(ISNULL(ptcr.FundIOUAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), @sIOUCommRate, 0)) + (ISNULL(ptcr.FundChipBAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), @sCashCommRate, 0)) AS CommAmt,
           ISNULL(ptcr.FundChipBAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)           AS FundChipBAmt,
           ISNULL(ptcr.FundIOUAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)             AS FundIOUAmt,
           ISNULL(ptcr.FundAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)                AS FundAmt,
           ptc.Amount - (ISNULL(ptcr.FundAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)) AS FundDiff,
           ptc.ReqChipBAmt,
           ptc.ReqIOUAmt,
           ptc.ReqCashAmt,
           ptc.ReqNoCommAmt,
           ptc.HasIVR,
           ptc.CrtBy,
		   crt.wCName,
           ptc.CrtTimestamp,
           ptc.UpdBy,
		   upd.wCName,
           ptc.UpdDT,
           par.RollingCentreBatchGuid,
           par.RollingCentreRefNo
    FROM dbo.PokerCentre             AS ptc
    INNER JOIN dbo.PokerAgentRoll    AS par
        ON par.RowID = ptc.PokerAgentRollRID
    LEFT JOIN ctePokerTranAgentRoll AS ptar
        ON ptar.PokerAgentRollRID = ptc.PokerAgentRollRID
    LEFT JOIN dbo.PokerTran          AS pt
        ON pt.RowID = ptar.PokerTranRID
    LEFT JOIN RollsMary.dbo.mAgent   AS ma
        ON ma.wAgentCodeIn = ptc.AgentCodeIn
    LEFT JOIN cteCentreResponse      AS ptcr
        ON ptcr.PokerCentreRID = ptc.RowID
	LEFT JOIN RollsMary.dbo.mUsr AS crt
		ON crt.RowID = ptc.CrtBy
	LEFT JOIN RollsMary.dbo.mUsr AS upd
		ON upd.RowID = ptc.UpdBy
    WHERE ptc.RecType IN ( 'FUND_IN' )
          AND ptc.RecStatus = 'A'
          --AND ptar.RecStatus = 'A'
          AND
          (
              ISNULL(@pCompNo, 0) = 0
              OR ptc.CompNo = @pCompNo
          );

    SELECT *
    FROM @sReturnResult AS srr
    ORDER BY srr.RecStatus,
             srr.CrtTimestamp;

END;

















GO
