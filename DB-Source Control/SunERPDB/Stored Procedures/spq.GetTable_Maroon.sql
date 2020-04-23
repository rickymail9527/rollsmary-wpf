SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTable_Maroon]
    /*
		版面: 場面ipad, 顯示所有枱編號 ([房號] + [枱號] + [使用狀態])

		exec [spq].[GetTable_Maroon] 10,'1000000001'
	*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14) 
AS
BEGIN

		

	SELECT	
			t.wTableCodeIn, 
			t.wCompNo, 
			t.wRoomCName, 
			t.wRoomEName, 
			t.wTableCName, 
			t.wTableEName, 
			cwts.wFollowBy ,
			m.wCName AS wFollowByCName,		
			ISNULL(tt.wBookingCount, 0) AS wBookingCount, 
			ISNULL(cwt.wCustomerCount, 0) AS wCustomerCount,
			CASE 
				WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 THEN 'OCC_TABLE'
				WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN 'OCCUPIED'
				WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN 'BOOKED'
				ELSE 'EMPTY' END wUsagedStatus,
			CASE 
				WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 THEN N'包枱'
				WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN N'使用中'
				WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN N'已預訂'
				ELSE N'閒置' END wUsagedStatusCName,
			/*
				OCC_TABLE	R 239	G 249	B 66
				OCCUPIED	R 125	G 177	B 89
				BOOKED		R 249	G 90	B 66
				EMPTY		R 195	G 195	B 192
			*/
			CASE
				WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 -- 包枱(紅)
					THEN 239
				WHEN ISNULL(cwt.wCustomerCount, 0)<>0 -- 使用中(紅)
					THEN 125
				 WHEN ISNULL(tt.wBookingCount, 0)<>0  -- 已預訂(紅)
					THEN 249
				 ELSE								  -- 閒置(紅)
					195
				 END wUsagedStatusColorRed,
			CASE 
				WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 -- 包枱(綠)
					THEN 249
				WHEN ISNULL(cwt.wCustomerCount, 0)<>0 -- 使用中(綠)
					THEN 177
				 WHEN ISNULL(tt.wBookingCount, 0)<>0  -- 已預訂(綠)
					THEN 90
				ELSE 								  -- 閒置(綠)
					195
				END wUsagedStatusColorGreen,
			CASE 
				WHEN ISNULL(cwt.wOccupiedCount, 0)<>0 -- 包枱(藍)
					THEN 66
				WHEN ISNULL(cwt.wCustomerCount, 0)<>0 -- 使用中(藍)
					THEN 89
				 WHEN ISNULL(tt.wBookingCount, 0)<>0  -- 已預訂(藍)
					THEN 66
				ELSE 								  -- 閒置(藍)
					192 
				END wUsagedStatusColorBlue

		FROM
			RollsMary.dbo.mTable t 
		LEFT JOIN
			(SELECT	wTableCodeIn, COUNT(*) AS wBookingCount
			 FROM RollsMary.dbo.eTableTran 
			 WHERE	wStatus = 'O'
			 GROUP BY wTableCodeIn
			) AS tt ON tt.wTableCodeIn = t.wTableCodeIn
		LEFT JOIN
			(SELECT	pts.TableRID AS wTableCodeIn, COUNT(*) AS wCustomerCount, SUM(CASE WHEN pts.OccupiedTable = 'Y' THEN 1 ELSE 0 END) AS wOccupiedCount
			FROM dbo.PitTran pt WITH (NOLOCK)
			INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
			WHERE pt.RecStatus = 'O'
			GROUP BY 	pts.TableRID
			) AS cwt ON t.wTableCodeIn = cwt.wTableCodeIn
		LEFT JOIN
			RollsMary.dbo.mCompany c ON c.wCompNo = t.wCompNo 
		LEFT JOIN RollsMary.dbo.eCustWinLossTableStaff AS cwts ON cwts.wTableRID = t.RowID AND  cwts.wStatus = 'O' 
		LEFT JOIN
			RollsMary.dbo.mUsr AS m ON cwts.wFollowBy = m.RowID	
		WHERE 
			(ISNULL(@pCompNo, 0) = 0 OR t.wCompNo = @pCompNo)
			AND (ISNULL(@pCageCodeIn,'') = '' OR t.wCageCodeIn = @pCageCodeIn)
			AND t.wStatus = 'O'

			
END




GO
