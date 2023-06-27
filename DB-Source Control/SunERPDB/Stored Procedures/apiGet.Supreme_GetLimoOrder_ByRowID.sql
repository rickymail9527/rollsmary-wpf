SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Supreme_GetLimoOrder_ByRowID]

    /*
	EXEC apiGet.Supreme_GetLimoOrder_ByRowID @pRowID = 1 -- bigint
	*/

	@pRowID			BIGINT

AS
BEGIN
    SET NOCOUNT ON;

	SELECT	sl.RowID,
			sl.RefNo,
			sl.AgentCodeIn,
			sl.DialCode,
			sl.Tel,
			ma.wCName AS CName,
			ma.wAgentCode_Display AS AgentCodeDisplay,
			sl.BookingDT,
			sl.PassengerNum,
			sl.Remark,
			sl.RecStatus,
			sl.OrderRid,
			sld.SeqNo,
			sld.PointName


			--(SELECT 
			--sld.PointName,
			--sld.Longitude,
			--sld.Latitude,
			--sld.SeqNo 
			--FROM dbo.SupremeLimoDtl sld  
			--WHERE sld.LimoRid = @pRowID ORDER BY sld.SeqNo FOR JSON PATH ) AS Detail
			
	FROM dbo.SupremeLimo sl
	INNER JOIN dbo.SupremeLimoDtl sld 
	ON sl.RowID = sld.LimoRid
	LEFT JOIN RollsMary.dbo.mAgent ma
	ON sl.ReqAgentCodeIn = ma.wAgentCodeIn
	WHERE 
	@pRowID = sl.RowID
	ORDER BY sld.SeqNo



END;


GO
