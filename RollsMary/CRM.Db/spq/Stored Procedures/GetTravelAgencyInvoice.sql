CREATE PROCEDURE [spq].[GetTravelAgencyInvoice]--'1000033257','','',-1,''
    @pAgentCodeIn VARCHAR(14) ,
    @pStatus CHAR(1) ,
    @pHotelRid BIGINT = -1 ,
    @pTravelAgencyInvoiceRefNo NVARCHAR(20) = '' ,
    @pHotelBookingRid BIGINT = NULL ,
    @pTravelAgencyInvoiceRid BIGINT = NULL ,
    @pStartDateFrom DATETIME2 = NULL ,
    @pEndDateFrom DATETIME2 = NULL ,
    @pLangCd VARCHAR(10) = 'en-gb' ,
    @pPageSize INT = 999 ,
    @pPageNum INT = 1
AS
    BEGIN  
	-- SET NOCOUNT ON added to prevent extra result sets from  
	-- interfering with SELECT statements.  
        SET NOCOUNT ON;  
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;       
	-- Insert statements for procedure here  
        WITH    tResult
                  AS ( SELECT   TA.[RowID] ,
                                TA.[wHotelBookingRid] ,
                                HT.wBookingRid ,
                                TA.[wInvoiceNo] ,
                                daAgent.[wAgentCode_Display] ,
                                TA.[wTravelAgencyRid] ,
                                TA.[wHotelRid] ,
                                TA.[wStartDate] ,
                                TA.[wEndDate] ,
                                TA.[wDayOfStay] ,
                                TA.[wNumberOfRoom] ,
                                TA.[wRemark] ,
                                TA.[wBedType] ,
                                TA.[wPersonName] ,
                                MH.wName AS HotelName ,
                                TA.[wAgentCode] ,
                                EB.wRefNo ,
                                TA.[wStatus] ,
                                TA.[wCrtBy] ,
                                TA.[wCrtDt] ,
                                TA.[wUpdDt] ,
                                TA.[wUpdBy] ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCrtByName ,
                                lubt.wTitle AS wBedTypeName ,
                                mta.wName AS wTravelAgencyName ,
                                HT.wRegion ,
                                HT.[wRequestRid] AS wHotelRequestRid ,
                                HT.wQuantity ,
                                lhbs.wTitle AS wHotelRequestStatus
                       FROM     [dbo].[eTravelAgencyInvoice] TA
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = TA.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = TA.wCrtBy
                                INNER JOIN RollsMary.dbo.mAgent daAgent ON daAgent.wAgentCodeIn = TA.wAgentCode
                                INNER JOIN dbo.eBookingHotel HT ON HT.RowID = TA.wHotelBookingRid
                                INNER JOIN dbo.eBooking EB ON EB.RowID = HT.wBookingRid
                                LEFT JOIN eHotelRequest hr ON hr.RowID = HT.wRequestRid
                                LEFT JOIN dbo.mHotel MH ON MH.RowID = TA.wHotelRid
                                LEFT JOIN dbo.mTravelAgency mta ON mta.RowID = TA.wTravelAgencyRid
                                LEFT JOIN dbo.mLookUp lhbs ON lhbs.wCode = hr.wStatus
                                                              AND lhbs.wLangCd = @pLangCd
                                                              AND lhbs.wType = 'HOTEL_BOOKING_STATUS'
                                LEFT JOIN dbo.mLookUp lubt ON lubt.wCode = TA.wBedType
                                                              AND lubt.wLangCd = @pLangCd
                                                              AND lubt.wType = 'BED_TYPE'
                       WHERE    ( ISNULL(@pStatus, '') = ''
                                  OR @pStatus = TA.wStatus
                                )
                                AND ( ISNULL(@pTravelAgencyInvoiceRid, 0) < 1
                                      OR @pTravelAgencyInvoiceRid = TA.RowID
                                    )
                                AND ( ISNULL(@pHotelBookingRid, 0) < 1
                                      OR @pHotelBookingRid = TA.wHotelBookingRid
                                    )
                                AND ( ISNULL(@pAgentCodeIn, '') = ''
                                      OR @pAgentCodeIn = TA.wAgentCode
                                    )
                                AND ( ISNULL(@pHotelRid, -1) = -1
                                      OR @pHotelRid = TA.wHotelRid
                                    )
                                AND ( ISNULL(@pTravelAgencyInvoiceRefNo, '') = ''
                                      OR @pTravelAgencyInvoiceRefNo = TA.wInvoiceNo
                                    )
                                AND ( @pStartDateFrom IS NULL
                                      OR TA.wStartDate >= @pStartDateFrom
                                    )
                                AND ( @pEndDateFrom IS NULL
                                      OR TA.wEndDate >= @pEndDateFrom
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(1)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY wCrtDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );  
    END;