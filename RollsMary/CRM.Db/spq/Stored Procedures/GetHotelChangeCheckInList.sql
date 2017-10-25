CREATE PROCEDURE [spq].[GetHotelChangeCheckInList]
    @pAction VARCHAR(10) = '',
    @pLangCd VARCHAR(10) = 'en-GB' ,
    @pPageSize INT = 999 ,
    @pPageNum INT = 1 
AS
    BEGIN  
        SET NOCOUNT ON;  
		IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        WITH    tResult
                  AS ( SELECT   CNG.RowID ,
                                CNG.wRoomBookingRid ,
                                agnt.wAgentCode_Display ,
                                HTL.wName ,
                                BH.wIsAgentHotel ,
								BR.wBedType ,
                                BR.wRoomNo ,
                                CAST(CNG.wUseExtraAllotment AS CHAR(1)) AS UseAgencyAllotment ,
                                CASE WHEN @pLangCd = 'en-gb' THEN USR.wName
                                     ELSE USR.wCName
                                END AS wReqStaff ,
								CNG.wAction  ,
                                ALT.wName AS wAllotmentName ,
                                CNG.wDayOfStay ,
                                BR.wTotalAmount ,
                                CNG.wNewStartDate ,
                                CNG.wNewEndDate ,
                                CNG.wOrderNo ,
								BR.wPaymentMethod  ,
                                CNG.wRequestDeptCd AS wReqDepartment ,
                                CNG.wCrtDt ,
                                CNG.wUpdDt ,
								CNG.wCurrCode ,
                                CASE WHEN @pLangCd = 'en-gb' THEN mUpdUsr.wName
                                     ELSE mUpdUsr.wCName
                                END AS wUpdBy ,
                                EBK.wReqAgentCodeIn AS wAgentCodeIn ,
                                CONCAT(EBK.wRefNo, '-', REPLICATE('0', 3 - LEN(RTRIM(BR.wSeqNo))) + RTRIM(BR.wSeqNo)) AS wBookingNo ,
                                CNG.wAmountChange ,
								 CNG.wRequestDeptCd  ,
                                CNG.wBookingRid
                       FROM     ( SELECT    *
                                  FROM      dbo.eHotelChange
                                  WHERE     ( ISNULL(@pAction, '') = '' OR wAction = @pAction)
                                ) CNG
                                INNER JOIN dbo.eBookingRoom BR ON BR.RowID = CNG.wRoomBookingRid
                                                                           AND BR.wStatus = 'A'
                                INNER JOIN dbo.eBookingHotel BH ON BH.RowID = BR.wHotelBookingRid
                                                                            AND BR.wStatus = 'A'
                                INNER JOIN dbo.eBooking EBK ON EBK.RowID = BH.wBookingRid
                                INNER JOIN RollsMary.dbo.mAgent agnt ON agnt.wAgentCodeIn = EBK.wDebitAgentCodeIn
                                LEFT JOIN dbo.mAllotmentGroup ALT ON ALT.RowID = BR.wAllotmentGroupRid
                                INNER JOIN ( SELECT *
                                             FROM   [dbo].[mHotel]
                                           ) HTL ON HTL.RowID = BR.wHotelRid
                                LEFT JOIN RollsMary.dbo.[mUsr] USR ON USR.RowID = CNG.wRequestStaffRid
                                LEFT JOIN RollsMary.dbo.[mUsr] mUpdUsr ON [mUpdUsr].RowID = CNG.[wUpdBy]
                     ),
                tCount
                  AS ( SELECT   COUNT(1) AS wRecordCount
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY tResult.wCrtDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
FETCH NEXT @pPageSize ROWS ONLY;

    END;