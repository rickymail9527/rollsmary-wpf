SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerInsuranceTran_ByInsTranRID]
    (
		@PokaiAppRID VARCHAR(36),
		@PokerInsTranRID BIGINT
    )
AS 
    BEGIN	  
	
	SELECT  pit.RowID ,	 				
			pit.SeqNo,
			pit.CapitalChipAmt,
			pit.SysBalChipAmt,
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
	FROM dbo.PokerInsuranceTran pit 
	INNER JOIN dbo.PokerTran AS pt ON pit.PokerTranRID = pt.RowID
	INNER JOIN RollsMary.DBO.mUsr mu ON mu.RowID=pit.UpdBy
	WHERE (pit.RowID = @PokerInsTranRID OR @PokerInsTranRID = 0) 
	AND ((pt.PokaiAppRID = @PokaiAppRID AND ((pit.RecStatus = 'A' AND @PokerInsTranRID = 0) OR pit.RowID = @PokerInsTranRID)) OR @PokaiAppRID = '')
		
    END;

	



GO
