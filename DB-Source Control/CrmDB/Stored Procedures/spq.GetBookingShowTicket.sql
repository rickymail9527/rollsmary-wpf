SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingShowTicket]
    (
      @pLangCd VARCHAR(10) ,
      @pBookingRefRid BIGINT ,
      @pPackageId BIGINT
    )
AS
    BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));       
        SET @pBookingRefRid = ISNULL(@pBookingRefRid, 0);
        SET @pPackageId = ISNULL(@pPackageId, 0);
		
		
        SET NOCOUNT ON;  
   
    -- Insert statements for procedure here  
        SELECT  ROW_NUMBER() OVER ( ORDER BY stb.RowID ) AS wSeqNo ,
                stb.[RowID] ,
                stb.[wBookingRid] ,
                eb.[wRefNo] ,
                stb.[wShowRid] ,
                stb.[wOrderNo] ,
                eb.[wDebitDt] ,
                stb.[wTravelAgencyRid] ,
                mta.wName AS wSupplier ,
                stb.[wShowDt] ,
                stb.[wCurrCode] ,
                stb.[wTotalQuantity] ,
                stb.[wTotalAmt] ,
                stb.[wExpenseAmt] ,
                stb.[wTotalCost] ,
                stb.[wPaymentMethod] ,
                stb.[wReceiptNo] ,
                ISNULL(stb.[wUseBlackCard], '') AS wUseBlackCard,
                stb.[wRemark] ,
                stb.[wStatus] ,
                stb.[wBookingStatus] ,
                stb.[wUnqualifiedRid] ,
                stb.[wCrtBy] ,
                stb.[wCrtDt] ,
                stb.[wUpdBy] ,
                stb.[wUpdDt] ,
                ISNULL(stb.[wHaveTicket], '') AS wHaveTicket ,
                stb.[wOtherName] ,
                ISNULL(stb.[wScalpedTicket], '') AS  wScalpedTicket,
                stb.wGetTicketTime ,
                ms.wName AS wShowName ,
                ISNULL(ms.wIsFullDay, '') AS wIsShowFullDay ,
                stb.wShowDt AS wShowPerformanceDate ,
                eb.wReqDepartment ,
                eb.wReqAgentCodeIn ,
                eb.wReqCounterRid AS wRequestedServiceCounterid ,
                eb.wDebitAgentCodeIn ,
                eb.wTravePkgRid ,
                MSC.wName AS wRequestedServiceCounter ,
                daAgent.wAgentCode_Display ,
                '' AS wDebitClientName ,
                SC.wName AS wDebitServiceCounterName ,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName
        FROM    dbo.eBookingShow stb
                INNER JOIN dbo.eBooking eb ON eb.RowID = stb.wBookingRid
                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                LEFT JOIN dbo.mShow ms ON ms.RowID = stb.wShowRid
                INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                LEFT JOIN dbo.mServiceCounter MSC ON MSC.RowID = eb.wReqCounterRid
                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = stb.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = stb.wCrtBy
                LEFT JOIN [dbo].[mTravelAgency] AS mta ON mta.RowID = stb.wTravelAgencyRid --供應商
        WHERE   ( @pBookingRefRid <= 0
                  OR @pBookingRefRid = stb.wBookingRid
                )
                AND ( @pPackageId <= 0
                      OR @pPackageId = eb.wTravePkgRid
                    );
		
    END;





GO
