SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerTran_ByRowID]
    (
		@PokaiAppRID VARCHAR(36),
		@PokerTranRid BIGINT=0
    )
AS 
    BEGIN	  
	


	SELECT  pt.RowID AS PokerTranRID,
			pt.RefNo,
			pt.PokaiAppRID,
			pt.GameType,
			pt.CompetitionRID,
			pt.CompNo,		
			mc.wCName AS CompCName,
			mc.wEName AS CompEName,
			pt.CageCodeIn,
			pt.TableType,
			pt.TableRID,
			mt.wTableCName AS TableCName,
			pt.CurrCode,
			pt.PokerDate,
			pt.StartDT,
			pt.EndDT,
			pt.BigBlind,
			pt.SmallBlind,
			pt.MinCapital,
			pt.EntryFee,
			pt.RecStage,
			pt.MinPlayer,
			pt.MaxPlayer,
			pt.PrivacyJoin,
			pt.PrivacyView,
			pt.Remark,
			pt.CrtBy,
			mu.wCName AS CrtByCName,
			pt.CrtTimestamp,
			pt.UpdBy,
			mu2.wCName AS UpdByCName,
			pt.UpdDT,
			mc.wLocation AS Location		 
	FROM PokerTran pt 
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
	INNER JOIN RollsMary.dbo.mTable mt ON mt.RowID=pt.TableRID
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=pt.CrtBy
	LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=pt.UpdBy	
	WHERE (pt.RowID=@PokerTranRid AND pt.RowID <>0)OR 
		  (pt.PokaiAppRID=@PokaiAppRID AND pt.PokaiAppRID<>'') OR 
		  (@PokaiAppRID='' AND @PokerTranRid=0)


	 
		
    END;

	



GO
