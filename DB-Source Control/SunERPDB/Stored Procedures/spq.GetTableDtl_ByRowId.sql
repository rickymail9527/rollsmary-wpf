SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTableDtl_ByRowId]
	@pRowId BIGINT
AS
BEGIN
	


	;WITH cteView
	AS
	(
		(
			SELECT        'BOOK' AS wType, t .wRoomCName, t .wTableCName, tt.RowID, tt.wCompNo, tt.wCustName, tt.wBookDateTime, tt.wBookDateTimeTo, tt.wTableCodeIn, tt.wStatus, tt.wRemark, tt.wCurrCode, 
							 tt.wFxRate, a.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, tt.wCurDateTime, tt.wUpdBy, tt.wUpdDt
			FROM            RollsMary.dbo.eTableTran tt LEFT JOIN
									RollsMary.dbo.mTable t ON tt.wTableCodeIn = t .wTableCodeIn LEFT JOIN
									 RollsMary.dbo.mAgent a ON tt.wAgentCodeIn = a.wAgentCodeIn
			WHERE        tt.wStatus = 'O')
			UNION 
			(SELECT        'WINLOSS' AS wType, t .wRoomCName, t .wTableCName, pt.RowID, rt.wCompNo, ISNULL(ma.wCName, ISNULL(ct.CustName,ptc.CustName)) AS wCustName, pt.CheckInDT AS wStartTime, pt.CheckOutDT AS wEndTime, CONVERT(VARCHAR(14),pts.TableRID) AS wTableCodeIn, '' , 
									  '' , pt.CurrCode AS wCurrCode, pt.FxRate AS wFxRate, a.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, NULL, pt.UpdBy AS wUpdBy, pt.UpdDT AS wUpdDt
			 FROM            dbo.PitTran pt LEFT JOIN 
									  dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')	INNER JOIN
									  dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A' LEFT JOIN
									  RollsMary.dbo.mTable t ON pts.TableRID = t .wTableCodeIn LEFT JOIN
									  RollsMary.dbo.eRollTran rt ON pt.RollTranNo = rt.wTranNo LEFT JOIN
									  RollsMary.dbo.mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT JOIN
									  dbo.Customer c ON ptc.ReferRID =c.RowID 	
									  LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
									  LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
							--		  RollsMary.dbo.mCustomer mc ON cwt.wCustomerRid = mc.RowID
			 WHERE        pts.TableRID IS NOT NULL AND pt.RecStatus = 'A' AND ISNULL(rt.wShowType,'') IN ('','BX','E'))
	)
	SELECT 
	   *
  FROM cteView WHERE RowID = @pRowId OR @pRowId IS NULL;

  
				
	
END





GO
