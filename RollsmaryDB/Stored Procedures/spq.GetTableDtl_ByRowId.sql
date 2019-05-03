SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTableDtl_ByRowId]
	@pRowId bigint
AS
BEGIN
	;WITH cteView
	AS
	(
		(
			SELECT        'BOOK' AS wType, t .wRoomCName, t .wTableCName, tt.RowID, tt.wCompNo, tt.wCustName, tt.wBookDateTime, tt.wTableCodeIn, tt.wStatus, tt.wRemark, tt.wCurrCode, 
							 tt.wFxRate, a.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, tt.wCurDateTime, tt.wUpdBy, tt.wUpdDt
			FROM            eTableTran tt LEFT JOIN
									 mTable t ON tt.wTableCodeIn = t .wTableCodeIn LEFT JOIN
									 mAgent a ON tt.wAgentCodeIn = a.wAgentCodeIn
			WHERE        tt.wStatus = 'O')
			UNION 
			(SELECT        'WINLOSS' AS wType, t .wRoomCName, t .wTableCName, cwt.RowID, rt.wCompNo, isnull(mc.wCustCName, '') AS wCustName, cwt.wStartTime, cwt.wTableCodeIn, '', 
									  '', cwt.wCurrCode, cwt.wFxRate, a.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, NULL, cwt.wUpdBy, cwt.wUpdDt
			 FROM            eCustWinLossTran cwt LEFT JOIN
									  mTable t ON cwt.wTableCodeIn = t .wTableCodeIn LEFT JOIN
									  dbo.eRollTran rt ON cwt.wRollTranNo = rt.wTranNo LEFT JOIN
									  mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT JOIN
									  mCustomer mc ON cwt.wCustomerRid = mc.RowID
			 WHERE        cwt.wTableCodeIn IS NOT NULL AND cwt.wStatus = 'O' AND ISNULL(rt.wShowType,'') in ('','BX','E'))
	)
	SELECT 
	   *
  FROM cteView WHERE RowID = @pRowId OR @pRowId IS NULL;
END
GO
