SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAddExpDetailsByPackageId]
    (
      @pAddExpStatus VARCHAR(3) ,
      @pPackageId BIGINT ,
      @pTravelPackageStatus VARCHAR(3) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pwLangCd VARCHAR(10) = 'en-gb'
    )
AS
    BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
        WITH    tResult
                  AS ( SELECT   b.wDebitDt AS wDebitDate ,
                                sc.wName AS wDebitServiceCounter ,
                                b.wDebitCounterRid ,
                                CASE WHEN @pwLangCd = 'en-gb'
                                     THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wDebitAccountName ,
                                b.wDebitAgentCodeIn AS wDebitAccount ,
                               '' AS wDebitClientName ,
                                b.wDebitCustomerRid AS wDebitClient ,
                                luphtc.wTitle AS PaymentMethodName ,
                                et.wName AS wExpenseTypeName ,
                                est.wName AS wExpenseSubtypeName ,
                                luphts.wTitle AS wStatusName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                b.RowID AS bookingRowID ,
                                b.wRefNo ,
                                b.wBookingType ,
                                b.wTravePkgRid ,
                                ae.RowID ,
                                ae.wOrderNo ,
                                ae.wBookingRid ,
                                ae.wExpenseType ,
                                ae.wExpenseSubtype ,
                                ae.wPaymentMethod ,
                                ae.wReceiptNo ,
                                ae.wExpAmt ,
                                ae.wTotalAmt ,
                                ae.wCost ,
                                ae.wCurrcode ,
                                ae.wIsUseBlackCard ,
                                ae.wRemark ,
                                ae.wSeqNo ,
                                ae.wCrtDt ,
                                ae.wCrtBy ,
                                ae.wUpdDt ,
                                ae.wUpdBy ,
                                ae.wBookingStatus ,
                                ae.wUnqualifiedRid
                       FROM     dbo.eAdditionalExpense ae
                                INNER JOIN dbo.eBooking b ON b.RowID = ae.wBookingRid
								INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = b.wDebitAgentCodeIn                                
                                INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = b.wTravePkgRid
                                INNER JOIN dbo.mExpenseType et ON et.RowID = ae.wExpenseType
                                LEFT JOIN dbo.mExpenseSubtype est ON est.RowID = ae.wExpenseSubtype                                
                                INNER JOIN dbo.mLookUp luphts ON luphts.wCode = ae.wBookingStatus
                                                              AND luphts.wType = 'ADDITIONAL_EXPENSES_STATUS'
                                                              AND luphts.wLangCd = @pwLangCd
                                LEFT JOIN dbo.mLookUp luphtc ON luphtc.wCode = ae.wPaymentMethod
                                                              AND luphtc.wType = 'PAYMENT_TYPE'
                                                              AND luphtc.wLangCd = @pwLangCd
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ae.wUpdBy
                                INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ae.wCrtBy
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid                                
                       WHERE    ( @pAddExpStatus = ''
                                  OR @pAddExpStatus IS NULL
                                  OR @pAddExpStatus = ae.wBookingStatus
                                )
                                AND ( @pPackageId = 0
                                      OR @pPackageId IS NULL
                                      OR @pPackageId = b.wTravePkgRid
                                    )
                                AND ( @pTravelPackageStatus = ''
                                      OR @pTravelPackageStatus IS NULL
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
            ORDER BY wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
    END;   

GO
