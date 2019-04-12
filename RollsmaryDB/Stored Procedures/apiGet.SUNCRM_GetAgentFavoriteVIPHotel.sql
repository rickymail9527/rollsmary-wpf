SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentFavoriteVIPHotel]
    (
      /*
		SUN CRM 1.11 GetAgentFavoriteVIPHotel
	*/@pAgentCodeIn AS VARCHAR(14)
    )
AS
    BEGIN
	;
        WITH    cteAllRollTran
                  AS ( SELECT   RowID ,
                                wAgentCodeIn ,
                                wCompNo
                       FROM     arch.vwRollTran WITH ( NOLOCK )
                       UNION ALL
                       SELECT   RowID ,
                                wAgentCodeIn ,
                                wCompNo
                       FROM     dbo.eRollTran WITH ( NOLOCK )
                     ),
                cteCheckinCnt
                  AS ( SELECT TOP 5
                                ert.wAgentCodeIn ,
                                ert.wCompNo ,
                                COUNT(ert.wCompNo) AS wCheckin
                       FROM     cteAllRollTran ert
                       WHERE    ert.wAgentCodeIn = @pAgentCodeIn
                       GROUP BY ert.wAgentCodeIn ,
                                ert.wCompNo
                       ORDER BY COUNT(ert.wCompNo) DESC
                     ),
                cteCheckinSeq
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY cc.wCheckin DESC ) AS RowID ,
                                cc.* ,
                                mc.wCName
                       FROM     cteCheckinCnt cc
                                INNER JOIN dbo.mCompany mc ON cc.wCompNo = mc.wCompNo
                     ),
                cteHotelCnt
                  AS ( SELECT   ROW_NUMBER() OVER ( PARTITION BY wReqAgentCodeIn ORDER BY COUNT(*) DESC ) AS RowID ,
                                b.wReqAgentCodeIn ,
                                h.wName ,
                                COUNT(*) AS wCnt
                       FROM     CRM.dbo.eHotelCheckIn hci
                                INNER JOIN CRM.dbo.eBookingRoom br ON br.RowID = hci.wRoomBookingRid
                                INNER JOIN CRM.dbo.mHotel h ON h.RowID = br.wHotelRid
                                INNER JOIN CRM.dbo.eBooking b ON b.RowID = br.wBookingRid
                       WHERE    b.wReqAgentCodeIn = @pAgentCodeIn
                       GROUP BY b.wReqAgentCodeIn ,
                                h.wName
                     )
            SELECT  cs.wAgentCodeIn ,
                    MAX(CASE WHEN cs.RowID = 1 THEN cs.wCompNo
                             ELSE 0
                        END) AS wCompNo_R1 ,
                    MAX(CASE WHEN cs.RowID = 2 THEN cs.wCompNo
                             ELSE 0
                        END) AS wCompNo_R2 ,
                    MAX(CASE WHEN cs.RowID = 3 THEN cs.wCompNo
                             ELSE 0
                        END) AS wCompNo_R3 ,
                    MAX(CASE WHEN cs.RowID = 4 THEN cs.wCompNo
                             ELSE 0
                        END) AS wCompNo_R4 ,
                    MAX(CASE WHEN cs.RowID = 5 THEN cs.wCompNo
                             ELSE 0
                        END) AS wCompNo_R5 ,
                    MAX(CASE WHEN cs.RowID = 1 THEN cs.wCName
                             ELSE ''
                        END) AS wCName_R1 ,
                    MAX(CASE WHEN cs.RowID = 2 THEN cs.wCName
                             ELSE ''
                        END) AS wCName_R2 ,
                    MAX(CASE WHEN cs.RowID = 3 THEN cs.wCName
                             ELSE ''
                        END) AS wCName_R3 ,
                    MAX(CASE WHEN cs.RowID = 4 THEN cs.wCName
                             ELSE ''
                        END) AS wCName_R4 ,
                    MAX(CASE WHEN cs.RowID = 5 THEN cs.wCName
                             ELSE ''
                        END) AS wCName_R5 ,
                    MAX(CASE WHEN cs.RowID = 1 THEN cs.wCheckin
                             ELSE 0
                        END) AS wCheckin_R1 ,
                    MAX(CASE WHEN cs.RowID = 2 THEN cs.wCheckin
                             ELSE 0
                        END) AS wCheckin_R2 ,
                    MAX(CASE WHEN cs.RowID = 3 THEN cs.wCheckin
                             ELSE 0
                        END) AS wCheckin_R3 ,
                    MAX(CASE WHEN cs.RowID = 4 THEN cs.wCheckin
                             ELSE 0
                        END) AS wCheckin_R4 ,
                    MAX(CASE WHEN cs.RowID = 5 THEN cs.wCheckin
                             ELSE 0
                        END) AS wCheckin_R5 ,
                    MAX(CASE WHEN hc.RowID = 1 THEN hc.wName
                             ELSE ''
                        END) AS wHotelName_R1 ,
                    MAX(CASE WHEN hc.RowID = 2 THEN hc.wName
                             ELSE ''
                        END) AS wHotelName_R2 ,
                    MAX(CASE WHEN hc.RowID = 3 THEN hc.wName
                             ELSE ''
                        END) AS wHotelName_R3 ,
                    MAX(CASE WHEN hc.RowID = 4 THEN hc.wName
                             ELSE ''
                        END) AS wHotelName_R4 ,
                    MAX(CASE WHEN hc.RowID = 5 THEN hc.wName
                             ELSE ''
                        END) AS wHotelName_R5 ,
                    MAX(CASE WHEN hc.RowID = 1 THEN hc.wCnt
                             ELSE ''
                        END) AS wHotelCheckin_R1 ,
                    MAX(CASE WHEN hc.RowID = 2 THEN hc.wCnt
                             ELSE ''
                        END) AS wHotelCheckin_R2 ,
                    MAX(CASE WHEN hc.RowID = 3 THEN hc.wCnt
                             ELSE ''
                        END) AS wHotelCheckin_R3 ,
                    MAX(CASE WHEN hc.RowID = 4 THEN hc.wCnt
                             ELSE ''
                        END) AS wHotelCheckin_R4 ,
                    MAX(CASE WHEN hc.RowID = 5 THEN hc.wCnt
                             ELSE ''
                        END) AS wHotelCheckin_R5
            FROM    cteCheckinSeq cs
                    LEFT JOIN cteHotelCnt hc ON cs.wAgentCodeIn = hc.wReqAgentCodeIn
            GROUP BY cs.wAgentCodeIn;
	
    END;
GO
