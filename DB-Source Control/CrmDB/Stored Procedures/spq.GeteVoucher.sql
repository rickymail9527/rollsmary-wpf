SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GeteVoucher] ( @pwBookingRid BIGINT )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
        SELECT  v.RowID ,
                v.wVoucherRid ,
                v.wVoucherNo ,
                v.wVoucherType ,
                v.wAmount ,
                msc.wName AS wServiceCounterName ,
                v.wCounterRid wServiceCounterRid ,
                v.wBookingRid ,
                ( CASE WHEN mclg.wLineGrpCompEName <> ''
                       THEN ISNULL(mclg.wLineGrpCompEName, '')
                       ELSE ISNULL(mclg.wLineGrpCompCName, '')
                  END ) AS wLineGrp ,
                v.wCurrCode ,
                v.wRemark ,
                v.wTicketType ,
                v.wSeqNo ,
                v.wStatus ,
                v.wCrtDt ,
                v.wCrtBy ,
                v.wUpdDt ,
                v.wUpdBy
        FROM    dbo.eVoucher v
                INNER JOIN dbo.eBooking eb ON eb.RowID = v.wBookingRid
                LEFT JOIN dbo.mVoucher m ON m.RowID = v.wVoucherRid
                LEFT JOIN dbo.mServiceCounter msc ON msc.RowID = m.wCounterRID
                LEFT JOIN [RollsMary].[dbo].mCompanyLineGrp mclg ON mclg.RowID = m.wCorporateRID
                                                              AND mclg.wExpireYearMth = ''
                                                              AND mclg.wLineGrp != ''
        WHERE   ( @pwBookingRid = ''
                  OR @pwBookingRid IS NULL
                  OR @pwBookingRid = v.wBookingRid
                );

    END;
GO
