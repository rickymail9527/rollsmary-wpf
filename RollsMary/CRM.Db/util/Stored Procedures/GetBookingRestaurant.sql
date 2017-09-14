CREATE PROCEDURE [util].[GetBookingRestaurant]
    (
      @pRefNo VARCHAR(30) ,
      @pFromDt DATETIME2 ,
      @pToDt DATETIME2 ,
      @pDebitCounterRid BIGINT ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pDebitDate DATE ,
      @pReqDeptCd VARCHAR(30) ,
      @pFollowUpDeptCd VARCHAR(30) ,
      @pTravelPackageRid BIGINT ,
      @pTravelPackageStatus VARCHAR(3) ,
      @pBookingRid BIGINT ,
      @pBookingStatus VARCHAR(5) ,
      @pSort VARCHAR(200) ,
      @pLangCd VARCHAR(10) ,
      @pPageSize INT ,
      @pPageNum INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
		  
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 
		
        SET @pRefNo = ISNULL(@pRefNo, '');
        SET @pFromDt = ISNULL(@pFromDt, CAST('1900-01-01' AS DATE));
        SET @pToDt = ISNULL(@pToDt, CAST('2099-12-31' AS DATE));  
		  
        SET @pDebitCounterRid = ISNULL(@pDebitCounterRid, 0);
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');		  
        IF @pDebitDate IS NOT NULL
            BEGIN
                SET @pFromDt = CAST(@pFromDt AS DATE);                                    
                SET @pToDt = CAST(DATEADD(dd, 1, @pToDt) AS DATE);                                  
            END;
        SET @pReqDeptCd = ISNULL(@pReqDeptCd, '');
        SET @pFollowUpDeptCd = ISNULL(@pFollowUpDeptCd, '');
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));
        SET @pPageSize = ISNULL(@pPageSize, 999);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        SET @pTravelPackageRid = ISNULL(@pTravelPackageRid, 0);
        SET @pTravelPackageStatus = ISNULL(@pTravelPackageStatus, '');
        SET @pBookingRid = ISNULL(@pBookingRid, 0);
           
        WITH    tResult
                  AS ( SELECT   erb.[RowID] ,
                                erb.[wBookingRid] ,
                                erb.[wRestaurantRid] ,
                                erb.[wNoOfPpl] ,
                                erb.[wBookingDt] ,
                                erb.[wDiningArea] ,
                                erb.[wRemark] ,
                                erb.[wCrtBy] ,
                                erb.[wCrtDt] ,
                                erb.[wUpdDt] ,
                                erb.[wUpdBy] ,
                                erb.wBookingStatus ,
                                eb.wDebitDt ,
                                eb.wRefNo ,
                                eb.wTravePkgRid ,
                                eb.wDebitCounterRid AS wDebitServiceCounter ,
                                eb.wReqDepartment AS wRequestedDepartment ,
                                eb.wReqCounterRid AS wRequestedServiceCounterid ,
                                eb.wDebitAgentCodeIn wDebitAccount ,
                                daAgent.wAgentCode_Display ,
                                eb.wDebitCustomerRid wDebitClient ,
                                CASE WHEN @pLangCd = 'en-gb'
                                     THEN dcAgent.wEName
                                     ELSE dcAgent.wCName
                                END AS wDebitClientName ,
                                eb.wDebitCounterRid ,
                                mrs.wName AS wRestName ,
                                sc.wName AS wDebitServiceCounterName ,
                                scr.wName AS requestedServiceCounter ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                raAgent.wAgentCode_Display AS wRequestedAccount ,
                                erb.wReserveName ,
                                erb.wReservePhoneNo ,
                                erb.wIsMinCharge ,
                                erb.wMinCharge ,
                                erb.wAcceptBTM ,
                                erb.wAdditionalExp
                       FROM     ( SELECT    *
                                  FROM      dbo.eBookingRestaurant
                                  WHERE     ( @pBookingRid < 1
                                              OR wBookingRid = @pBookingRid
                                            )
                                ) erb
                                INNER JOIN dbo.eBooking eb ON eb.RowID = erb.wBookingRid
                                LEFT JOIN dbo.eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter scr ON scr.RowID = eb.wReqCounterRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
                                LEFT JOIN [RollsMary].[dbo].[mAgent] raAgent ON raAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = erb.wUpdBy
                                INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = erb.wCrtBy
                                LEFT JOIN dbo.[mRestaurant] mrs ON mrs.RowID = erb.wRestaurantRid
                       WHERE    ( @pRefNo = ''
                                  OR @pRefNo = eb.wRefNo
                                )
                                AND ( @pFromDt <= erb.wBookingDt
                                      AND @pToDt >= erb.wBookingDt
                                    )
                                AND ( @pDebitCounterRid <= 0
                                      OR @pDebitCounterRid = eb.wDebitCounterRid
                                    )
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pReqDeptCd = ''
                                      OR @pReqDeptCd = eb.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = eb.wDeptFollwedCd
                                    )
                                AND ( @pBookingStatus = ''
                                      OR @pBookingStatus = erb.wBookingStatus
                                    )
                                AND ( @pTravelPackageRid <= 0
                                      OR @pTravelPackageRid = ebtp.RowID
                                    )
                                AND ( @pTravelPackageStatus = ''
                                      OR @pTravelPackageStatus = ebtp.wBookingStatus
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
            ORDER BY CASE WHEN CHARINDEX('|wRefNo_DESC|', @pSort) = 1
                          THEN tResult.wRefNo
                     END DESC ,
                    CASE WHEN CHARINDEX('|wRefNo|', @pSort) = 1
                         THEN tResult.wRefNo
                    END ,
                    CASE WHEN CHARINDEX('|wDebitDt_DESC|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDebitDt|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END ,
                    CASE WHEN CHARINDEX('|wBookingDt_DESC|', @pSort) = 1
                         THEN tResult.wBookingDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wBookingDt|', @pSort) = 1
                         THEN tResult.wBookingDt
                    END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
    FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
  
    END;