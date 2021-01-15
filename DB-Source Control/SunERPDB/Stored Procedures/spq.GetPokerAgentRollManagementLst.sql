SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec [spq].[GetRollingCenterLst] null,10,'1000000001','20171123','20180417','','',20,1
CREATE PROCEDURE [spq].[GetPokerAgentRollManagementLst]
    /*
		版面:一條龍管理 
	*/
    @pAgentCodeIn AS VARCHAR(14) = NULL,
    @pCompNo AS INT,
    @pStartDate AS DATETIME2,
    @pEndDate AS DATETIME2,
    @pRefNo AS VARCHAR(50),
    @pStatus AS CHAR(1),
    @pPageSize INT = 20,
    @pPageNum INT = 1,
    @pCurrCode VARCHAR(3),
    @pRefTranNo AS VARCHAR(15) 


AS
--DECLARE
--@pAgentCodeIn AS VARCHAR(14) = NULL,
--@pCompNo AS INT = 70,
--@pStartDate AS DATETIME2 = '2019-05-16 08:07:10',
--@pEndDate AS DATETIME2 = '2019-05-18 00:00:00',
--@pRefNo AS VARCHAR(50) = '',
--@pStatus AS CHAR(1) = '',
--@pShowOutStanding AS CHAR(1) = 'N', -- N = 全部, Y = 有資金來源未用
--@pPageSize INT = 20,
--@pPageNum INT = 1,
--@pCurrCode VARCHAR(3) = '',
--@pRefTranNo AS VARCHAR(15) = ''

BEGIN

    SET NOCOUNT ON;

	DECLARE
	@sAgentCodeIn AS VARCHAR(14),
	@sCompNo AS INT,
	@sStartDate AS DATETIME2,
	@sEndDate AS DATETIME2,
	@sRefNo AS VARCHAR(50),
	@sStatus AS CHAR(1),
	@sPageSize INT = 20,
	@sPageNum INT = 1,
	@sCurrCode VARCHAR(3),
	@sRefTranNo AS VARCHAR(15) 

    SET @sAgentCodeIn = ISNULL(@pAgentCodeIn, '');
    SET @sCompNo = ISNULL(@pCompNo, 0);
    SET @sStartDate = ISNULL(@pStartDate, '0001-01-01');
    SET @sEndDate = ISNULL(@pEndDate, '9999-12-31');
    SET @sRefNo = ISNULL(@pRefNo, '');
    SET @sStatus = ISNULL(@pStatus, 'A');
    SET @sPageSize = ISNULL(@pPageSize, 20);
    SET @sPageNum = ISNULL(@pPageNum, 1);
    SET @sCurrCode = ISNULL(@pCurrCode, '');
    SET @sRefTranNo = ISNULL(@pRefTranNo, '');

	WITH cteResponse AS
    (
        SELECT ptc.PokerCentreRID,
		       ptc.PokerAgentRollRID,
               ptc.AgentCodeIn,
               SUM(IIF(ptc.TranType = 'CR', 1, -1) * ect.wCashChip) AS Amount,
               ptc.RecType
        FROM dbo.PokerCentre                     AS ptc
        INNER JOIN RollsMary.dbo.eChipTran       AS ect
            ON ect.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.eTransferCentre AS etc
            ON etc.wGuid = ect.wGuid
        INNER JOIN RollsMary.dbo.mAgent          AS ma
            ON ma.wAgentCodeIn = ect.wAgentCodeIn
        WHERE ptc.RecType = 'ECHIP_B'
              AND ect.wIsInternal = 'N'
              AND ISNULL(etc.wRollBackGuid, '') = ''
        GROUP BY ptc.PokerCentreRID,
	             ptc.PokerAgentRollRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
		       ptc.PokerAgentRollRID,
               ptc.AgentCodeIn,
               SUM(IIF(ptc.TranType LIKE '%O%', 1, -1) * eit.wAmount) AS Amount,
               ptc.RecType
        FROM dbo.PokerCentre              AS ptc
        INNER JOIN RollsMary.dbo.eIOUTran AS eit
            ON eit.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.mAgent   AS ma
            ON ma.wAgentCodeIn = eit.wAgentCodeIn
        WHERE ptc.RecType = 'EIOU'
              AND ptc.TranType LIKE '%O%'
              AND eit.wIsVoid = 'N'
        GROUP BY ptc.PokerCentreRID,
		         ptc.PokerAgentRollRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
		       ptc.PokerAgentRollRID,
               ptc.AgentCodeIn,
               SUM(ptc.Amount) AS Amount,
               ptc.RecType
        FROM dbo.PokerCentre AS ptc
        WHERE ptc.RecType = 'CASH'
        GROUP BY ptc.PokerCentreRID,
		         ptc.PokerAgentRollRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
		       ptc.PokerAgentRollRID,
               ptc.AgentCodeIn,
               SUM(ptc.Amount) AS Amount,
               ptc.RecType
        FROM dbo.PokerCentre AS ptc
        WHERE ptc.RecType = 'NOCOMM'
        GROUP BY ptc.PokerCentreRID,
		         ptc.PokerAgentRollRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
		       ptc.PokerAgentRollRID,
               ptc.AgentCodeIn,
               SUM(IIF(ptc.TranType = 'CR', 1, -1) * ptc.Amount) AS Amount, -- 一條龍回POKER碼
               ptc.RecType
        FROM dbo.PokerCentre            AS ptc
        INNER JOIN RollsMary.dbo.mAgent AS ma
            ON ma.wAgentCodeIn = ptc.AgentCodeIn
        WHERE ptc.RecType = 'ECHIP_B'
              AND ptc.TranRefRID = 0
        GROUP BY ptc.PokerCentreRID,
		         ptc.PokerAgentRollRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
		       ptc.PokerAgentRollRID,
               ptc.AgentCodeIn,
               SUM(IIF(ptc.TranType LIKE '%O%', 1, -1) * ptc.Amount) AS Amount, -- 一條龍回POKER碼
               ptc.RecType
        FROM dbo.PokerCentre            AS ptc
        INNER JOIN RollsMary.dbo.mAgent AS ma
            ON ma.wAgentCodeIn = ptc.AgentCodeIn
        WHERE ptc.RecType = 'EIOU'
              AND ptc.TranRefRID = 0
        GROUP BY ptc.PokerCentreRID,
		         ptc.PokerAgentRollRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
    ),
	cteResponseV2 AS(
	SELECT ( ISNULL(SUM(IIF(cr.RecType = 'ECHIP_B', cr.Amount, 0)), 0) +                                                               -- 存卡
           ISNULL(SUM(IIF(cr.RecType = 'EIOU', cr.Amount, 0)), 0)   +                                                                    -- 出M
           ISNULL(SUM(IIF(cr.RecType = 'CASH', cr.Amount, 0)), 0)   +                                                                       -- 現金
           ISNULL(SUM(IIF(cr.RecType = 'NOCOMM', cr.Amount, 0)), 0)  ) AS Capital,
		   IIF(ISNULL(SUM(IIF(cr.RecType = 'CASH', cr.Amount, 0)), 0) != 0 OR ISNULL(SUM(IIF(cr.RecType = 'ECHIP_B', cr.Amount, 0)), 0) != 0, N'現金','') + 
		   IIF( (ISNULL(SUM(IIF(cr.RecType = 'CASH', cr.Amount, 0)), 0) != 0 OR ISNULL(SUM(IIF(cr.RecType = 'ECHIP_B', cr.Amount, 0)), 0) != 0) AND (ISNULL(SUM(IIF(cr.RecType = 'EIOU', cr.Amount, 0)), 0) != 0) , ', ','') + 
		   IIF(ISNULL(SUM(IIF(cr.RecType = 'EIOU', cr.Amount, 0)), 0) != 0,'Marker','') + 
		   IIF( (ISNULL(SUM(IIF(cr.RecType = 'EIOU', cr.Amount, 0)), 0) != 0) AND (ISNULL(SUM(IIF(cr.RecType = 'NOCOMM', cr.Amount, 0)), 0) != 0) , ', ','') + 
		   IIF(ISNULL(SUM(IIF(cr.RecType = 'NOCOMM', cr.Amount, 0)), 0) != 0,N'免佣','') AS RecType,
		   
		   cr.PokerAgentRollRID,cr.AgentCodeIn
   FROM cteResponse cr
    GROUP BY 
		     cr.PokerAgentRollRID,
             cr.AgentCodeIn
	),

	pardata AS(
	SELECT 	par.RowID,
		ma.wAgentCodeIn AS AgentCodeIn,
	    ma.wAgentCode_Display AS AgentCode_Display,
		ma.wCageCodeIn AS CageCodeIn, 
		ma.wCName AS CName, 
		par.RollingCentreRefNo, 
		par.RollingCentreBatchGuid,
		par.CompNo, 
		ISNULL(cr.RecType,'') AS RecType,
	    ISNULL(cr.Capital,0) AS Capital,
	    --ISNULL(ptc.TotalAmount,0) AS Capital,
		par.WinLossAmt, 
		par.CurrCode AS CurrCode, 
		par.CurrCode AS SettleCurrCode, 
		par.RecStatus, 
		par.StartDT, 
		par.UpdDT
	FROM PokerAgentRoll AS par 
		INNER JOIN RollsMary.dbo.mAgent AS ma 
			ON ma.wAgentCodeIn = par.AgentCodeIn
		LEFT JOIN PokerAgentRollRatio AS poar 
			ON par.RowID = poar.RowID
		LEFT JOIN cteResponseV2             AS cr
        ON cr.PokerAgentRollRID = par.RowID
        AND cr.AgentCodeIn = par.AgentCodeIn
	/*	LEFT JOIN (
			SELECT pc.PokerAgentRollRID,		
			   pc.AgentCodeIn,
					   ISNULL(eiou.Amount,0) AS EiouAmt,
					   ISNULL(cash.Amount,0) AS CashAmt,
					   ISNULL(eb.Amount,0) AS EBAmt,
					   (ISNULL(cash.Amount,0) + ISNULL(eb.Amount,0)) EB_CashAmount,
					   ISNULL(nocomm.Amount,0) AS NocommAmt,
					   (ISNULL(eiou.Amount,0) + ISNULL(cash.Amount,0) + ISNULL(eb.Amount,0) + ISNULL(nocomm.Amount,0)) AS TotalAmount,
					   IIF(ISNULL(cash.Amount,0) != 0 OR ISNULL(eb.Amount,0) != 0, N'現金','') + 
						IIF( (ISNULL(cash.Amount,0) != 0 OR ISNULL(eb.Amount,0) != 0) AND (ISNULL(eiou.Amount,0) != 0) , ', ','') + 
						IIF(ISNULL(eiou.Amount,0) != 0,'Marker','') + 
						IIF( (ISNULL(eiou.Amount,0) != 0) AND (ISNULL(nocomm.Amount,0) != 0) , ', ','') + 
						IIF(ISNULL(nocomm.Amount,0) != 0,N'免佣','') AS RecType
				FROM dbo.PokerCentre pc
				INNER JOIN dbo.PokerAgentRoll par 
					ON par.RowID=pc.PokerAgentRollRID
				LEFT JOIN (
					SELECT ptc.PokerAgentRollRID,
					   ptc.AgentCodeIn,
					   SUM(IIF(ptc.TranType LIKE '%O%', 1, -1) * eit.wAmount) AS Amount,
					   ptc.RecType
					FROM dbo.PokerCentre              AS ptc
						INNER JOIN RollsMary.dbo.eIOUTran AS eit
							ON eit.RowID = ptc.TranRefRID
						INNER JOIN RollsMary.dbo.mAgent   AS ma
							ON ma.wAgentCodeIn = eit.wAgentCodeIn
					WHERE ptc.RecType = 'EIOU'
						AND ptc.TranType LIKE '%O%'
						AND eit.wIsVoid = 'N'
						
				GROUP BY ptc.PokerAgentRollRID,
						 ptc.AgentCodeIn,
						 ptc.RecType
				) AS eiou ON eiou.PokerAgentRollRID = pc.PokerAgentRollRID AND eiou.AgentCodeIn = pc.AgentCodeIn
				LEFT JOIN (
					SELECT ptc.PokerAgentRollRID,
						   ptc.AgentCodeIn,
						   SUM(ptc.Amount) AS Amount,
						   ptc.RecType
					FROM dbo.PokerCentre AS ptc
					WHERE ptc.RecType = 'CASH'
			
					GROUP BY ptc.PokerAgentRollRID,
							 ptc.AgentCodeIn,
							 ptc.RecType
				) AS cash ON cash.PokerAgentRollRID = pc.PokerAgentRollRID AND cash.AgentCodeIn = pc.AgentCodeIn
				LEFT JOIN (
					SELECT ptc.PokerAgentRollRID,
						   ptc.AgentCodeIn,
						   SUM(ptc.Amount) AS Amount,
						   ptc.RecType
					FROM dbo.PokerCentre AS ptc
					WHERE ptc.RecType = 'ECHIP_B'
				
					GROUP BY ptc.PokerAgentRollRID,
							 ptc.AgentCodeIn,
							 ptc.RecType
				) AS eb ON eb.PokerAgentRollRID = pc.PokerAgentRollRID AND eb.AgentCodeIn = pc.AgentCodeIn
				LEFT JOIN(
					SELECT ptc.PokerAgentRollRID,
					   ptc.AgentCodeIn,
					   SUM(ptc.Amount) AS Amount,
					   ptc.RecType
				FROM dbo.PokerCentre AS ptc
				WHERE ptc.RecType = 'NOCOMM'
				
				GROUP BY ptc.PokerAgentRollRID,
						 ptc.AgentCodeIn,
						 ptc.RecType
				) AS nocomm ON nocomm.PokerAgentRollRID = pc.PokerAgentRollRID AND nocomm.AgentCodeIn = pc.AgentCodeIn
				GROUP BY pc.PokerAgentRollRID,
					pc.AgentCodeIn,
					pc.CurrCode,
				    eiou.Amount,
					cash.Amount,
					eb.Amount,
					nocomm.Amount
		) AS ptc
			ON ptc.PokerAgentRollRID = par.RowID AND ptc.AgentCodeIn = par.AgentCodeIn */
		WHERE (
			@sCompNo = 0 OR 
			par.CompNo = @sCompNo
		) AND (
			@sAgentCodeIn = '' OR 
			par.AgentCodeIn = @sAgentCodeIn
		) AND ( 
			par.StartDT >= @sStartDate 
			AND par.StartDT <= @sEndDate
		) AND (
			@sRefNo = '' OR
			par.RollingCentreRefNo = @sRefNo
		) AND (
			@sStatus = '' OR 
			par.RecStatus = @sStatus
		) AND ( 
			@sCurrCode = '' OR
			par.CurrCode = @sCurrCode
		) AND (
			@sRefTranNo = '' OR
			par.RollingCentreRefNo LIKE @sRefTranNo + '%'
		)

	), rc AS (SELECT COUNT(1) AS RecordCount
        FROM pardata pd)

	SELECT pd.*,
           rc.RecordCount
    FROM pardata pd, rc
	ORDER BY pd.UpdDT DESC OFFSET @sPageSize * (@sPageNum - 1) ROWS FETCH NEXT @sPageSize ROWS ONLY;

END;
GO
