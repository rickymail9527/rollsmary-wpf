SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerInsuranceTran]
    (
		@PokaiAppRID VARCHAR(36),
		@PokerTranRid BIGINT=0
    )
AS 
    BEGIN	  
	
	DECLARE @sInsurancePendingCapitalAmt NUMERIC(18,4) 

	SELECT @sInsurancePendingCapitalAmt = SUM(ptc.Amount)
	FROM dbo.PokerTran pt 
	INNER JOIN dbo.PokerCentre AS ptc ON ptc.PokerTranRID = pt.RowID AND ptc.RecStatus = 'A' AND ptc.RecType = 'FILL'
	WHERE pt.RowID=@PokerTranRid  OR
		 pt.PokaiAppRID=@PokaiAppRID  OR 
		 (@PokaiAppRID='' AND  @PokerTranRid=0)
	GROUP BY ptc.PokerTranRID

	SELECT  pit.RowID ,	 				
			pit.SeqNo,
			pit.CapitalChipAmt,
			(CASE WHEN pit.RecStatus = 'A' THEN @sInsurancePendingCapitalAmt ELSE 0 END) AS PendingAmt,
			pit.BalChipAmt,
			pit.WinLossAmt,
			pit.StartDT,
			pit.EndDT,
			pit.RecStatus,
			pit.UpdBy,
			mu.wCName AS UpdByCName,
			pit.UpdDT,
			pit.CrtBy,
			pit.CrtTimestamp		
	FROM PokerTran pt 
	INNER JOIN dbo.PokerInsuranceTran pit ON pit.PokerTranRID=pt.RowID
	INNER JOIN RollsMary.DBO.mUsr mu ON mu.RowID=pit.UpdBy
	WHERE pt.RowID=@PokerTranRid  OR
	 pt.PokaiAppRID=@PokaiAppRID  OR 
	 (@PokaiAppRID=''AND  @PokerTranRid=0)
	ORDER BY pit.CrtTimestamp DESC
	 
		
    END;

	




GO
