CREATE PROCEDURE [spq].[GetBookingTour]
 (
    @pBookingStatus  VARCHAR (5) = NULL,  
	@pLangCd VARCHAR(10) ='en-GB',  
	@pPageSize INT = 999,  
	@pPageNum INT = 1,
	@pBookingRefRid BIGINT = 0  
)
AS
    BEGIN  
	-- SET NOCOUNT ON added to prevent extra result sets from  
	-- interfering with SELECT statements.  
        SET NOCOUNT ON;  

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;      

        
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'zh-tw'));
        SET @pBookingRefRid = ISNULL(@pBookingRefRid, 0);
   
	-- Insert statements for procedure here  
        WITH    tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY bt.RowID ) AS wSeqNo 
                                ,bt.RowID  
                                ,bt.wBookingRid  
                                ,eb.wRefNo   
                                ,bt.wRegion   
                                ,bt.wTravelAgencyRid   
                                ,mta.wName AS wAgencyName  
                                ,bt.wOrderNo   
                                ,eb.wDebitDt   
                                ,bt.wStartDt   
                                ,bt.wEndtDt   
                                ,bt.wPaymentMethod   
                                ,bt.wPeriod   
                                ,bt.wReceiptNo   
                                ,bt.wExpenseAmt   
                                ,bt.wTotalAmt   
                                ,bt.wCost   
                                ,bt.wAdditionalExp   
                                ,bt.wCurrCode   
                                ,bt.wRemark   
                                ,bt.wStatus   
                                ,bt.wLang   
                                ,bt.wBookingStatus   
                                ,bt.wCrtBy   
                                ,bt.wCrtDt   
                                ,bt.wUpdBy   
                                ,bt.wUpdDt   
                                ,eb.wReqCounterRid AS requestedServiceCounterid  
                                ,eb.wDebitAgentCodeIn  
                                ,scr.wName AS requestedServiceCounter  
                                ,daAgent.wAgentCode_Display  
                                ,CASE WHEN @pLangCd = 'en-gb'
                                     THEN dcAgent.wEName
                                     ELSE dcAgent.wCName
                                END AS wDebitClientName  
                                ,sc.wName AS wDebitServiceCounterName  
                                ,CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName  
                                ,CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName  
                                ,bt.wIsUseBlackCard
                                ,eb.wReqDepartment
                       FROM     dbo.eBookingTourGuide bt
                                INNER JOIN dbo.eBooking eb ON eb.RowID = bt.wBookingRid
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = bt.wUpdBy
                                INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = bt.wCrtBy
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter scr ON scr.RowID = eb.wReqCounterRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
                                
                                LEFT JOIN dbo.mTravelAgency mta ON mta.RowID = bt.wTravelAgencyRid
                                
                       WHERE    ( @pBookingStatus = ''
                                  OR @pBookingStatus = bt.wBookingStatus
                                )
                                AND ( @pBookingRefRid = 0
                                      OR @pBookingRefRid = bt.wBookingRid
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;