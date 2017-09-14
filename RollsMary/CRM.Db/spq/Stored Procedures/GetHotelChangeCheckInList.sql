CREATE PROCEDURE [spq].[GetHotelChangeCheckInList]
    @pwLangCd VARCHAR(10) = 'en-GB' ,
    @pPageSize INT = 999 ,
    @pPageNum INT = 1 ,
    @pAction VARCHAR(10) = ''
AS
    BEGIN  
        SET NOCOUNT ON;  
        WITH    tResult
                  AS ( SELECT   CNG.RowID ,
                                CNG.wRoomBookingRid ,
                                agnt.wAgentCode_Display
	  --,CASE WHEN @pwLangCd = 'en-gb' THEN agnt.wEName ELSE agnt.wCName END AS DebitAccount
                                ,
                                HTL.wName ,
                                BH.wIsAgentHotel ,
                                LKPBEDTYP.wTitle AS wBedType ,
                                BR.wRoomNo ,
                                CAST(CNG.wUseExtraAllotment AS CHAR(1)) AS UseAgencyAllotment ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN USR.wName
                                     ELSE USR.wCName
                                END AS wReqStaff ,
                                LKPACTION.wTitle AS wAction ,
                                ALT.wName AS wAllotmentName ,
                                CNG.wDayOfStay ,
                                BR.wTotalAmount ,
                                CNG.wNewStartDate ,
                                CNG.wNewEndDate ,
                                CNG.wOrderNo ,
                                LUPPAYMENT.wTitle AS wPaymentMethod ,
                                CNG.wRequestDeptCd AS wReqDepartment ,
								CNG.wCrtDt ,
                                CNG.wUpdDt ,
                                LUPCUR.wTitle AS wCurrencyName ,
                                CASE WHEN @pwLangCd = 'en-gb'
                                     THEN mUpdUsr.wName
                                     ELSE mUpdUsr.wCName
                                END AS wUpdBy ,
                                EBK.wReqAgentCodeIn AS wAgentCodeIn ,
                                CONCAT(EBK.wRefNo, '-',
                                       REPLICATE('0',
                                                 3 - LEN(RTRIM(BR.wSeqNo)))
                                       + RTRIM(BR.wSeqNo)) AS wBookingNo ,
                                CNG.wAmountChange ,
                                LUPDEPT.wTitle AS wRequestedDepartment
                       FROM     ( SELECT    *
                                  FROM      dbo.eHotelChange (NOLOCK)
                                  WHERE     ( @pAction IS NULL
                                              OR @pAction = ''
                                              OR wAction = @pAction
                                            )
                                ) CNG
                                INNER JOIN dbo.eBookingRoom (NOLOCK) BR ON BR.RowID = CNG.wRoomBookingRid
                                                              AND BR.wStatus = 'A'
                                INNER JOIN dbo.eBookingHotel (NOLOCK) BH ON BH.RowID = BR.wHotelBookingRid
                                                              AND BR.wStatus = 'A'
                                INNER JOIN dbo.eBooking (NOLOCK) EBK ON EBK.RowID = BH.wBookingRid
                                INNER JOIN RollsMary.dbo.mAgent agnt ON agnt.wAgentCodeIn = EBK.wDebitAgentCodeIn
                                                              AND agnt.wType = 'AGENT'
                                LEFT JOIN dbo.mAllotmentGroup (NOLOCK) ALT ON ALT.RowID = BR.wAllotmentGroupRid
                                LEFT JOIN dbo.mLookUp (NOLOCK) LUPPAYMENT ON LUPPAYMENT.wCode = BR.wPaymentMethod
                                                              AND LUPPAYMENT.wType = 'PAYMENT_TYPE_HOTEL'
                                                              AND LUPPAYMENT.wLangCd = @pwLangCd
                                LEFT JOIN dbo.mLookUp (NOLOCK) LKPBEDTYP ON LKPBEDTYP.wCode = BR.wBedType
                                                              AND LKPBEDTYP.wType = 'BED_TYPE'
                                                              AND LKPBEDTYP.wLangCd = @pwLangCd
                                LEFT JOIN dbo.mLookUp (NOLOCK) LKPACTION ON LKPACTION.wCode = CNG.wAction
                                                              AND LKPACTION.wType = 'HOTEL_BOOKING_ACTION'
                                                              AND LKPACTION.wLangCd = @pwLangCd
                                INNER JOIN ( SELECT *
                                             FROM   [dbo].[mHotel] (NOLOCK)
                                           ) HTL ON HTL.RowID = BR.wHotelRid
                                LEFT JOIN dbo.mLookUp (NOLOCK) LUPCUR ON LUPCUR.wCode = CNG.wCurrCode
                                                              AND LUPCUR.wType = 'CURRENCY'
                                                              AND LUPCUR.wLangCd = @pwLangCd
                                LEFT JOIN dbo.mLookUp (NOLOCK) LUPDEPT ON LUPDEPT.wCode = CNG.wRequestDeptCd
                                                              AND LUPDEPT.wType = 'DEPARTMENT'
                                                              AND LUPDEPT.wLangCd = @pwLangCd
                                LEFT JOIN RollsMary.dbo.[mUsr] (NOLOCK) USR ON USR.RowID = CNG.wRequestStaffRid
                                LEFT JOIN RollsMary.dbo.[mUsr] (NOLOCK) mUpdUsr ON [mUpdUsr].RowID = CNG.[wUpdBy]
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