-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================

CREATE PROCEDURE [spq].[GetShowTicketPriceByBookingShowId] --19000000010029,19000000010038
    (
      @pShowId BIGINT ,
      @pBookingShowId BIGINT = NULL		
	)
AS -- sample call
-- exec [spq].[GetShowTicketPriceByBookingShowId] 0,10000000010118
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
   
        IF ISNULL(@pBookingShowId, 0) > 0
            BEGIN 
                SELECT
                    mstp.RowID ,
                    mstp.wShowRid ,
                    mstp.wTicketType ,
                    wAmount = CASE WHEN ebs.wBookingStatus = 'P' THEN mstp.wAmount ELSE ebstd.wAmount END, -- P狀態下load最新票務，其他狀態load舊票務
                    wCost = CASE WHEN ebs.wBookingStatus = 'P' THEN mstp.wCost ELSE ebstd.wCost END,
                    mstp.wCurrCode ,
                    wQuantity = ISNULL(ebstd.wQuantity, 0) ,
                    wBookingShowRid = ebs.RowID ,
                    wShowTicketPriceRid = mstp.RowID ,
                    mstp.RowID AS wBookingShowTicketRid ,
                    ISNULL(ebstd.wAmount, 0) AS wUpdatedAmount ,
                    ISNULL(ebstd.wCost, 0) AS wUpdatedCost ,
                    mstp.wSeqNo ,
                    mstp.wCrtDt ,
                    mstp.wCrtBy ,
                    mstp.wUpdDt ,
                    mstp.wUpdBy
                FROM dbo.eBookingShow ebs
                INNER JOIN dbo.mShowTicketPrice mstp ON ebs.wShowRid = mstp.wShowRid
                LEFT JOIN dbo.eBookingShowTicket ebstd ON ebstd.wBookingShowRid = ebs.RowID AND mstp.RowID = ebstd.wShowTicketPriceRid
                WHERE ebs.RowID = @pBookingShowId
            END
        ELSE
            BEGIN
                SELECT
                    mstp.RowID ,
                    mstp.wShowRid ,
                    mstp.wTicketType ,
                    mstp.wAmount ,
                    mstp.wCost ,
                    mstp.wCurrCode ,
                    0 AS wQuantity ,
                    CAST(0 AS BIGINT) AS wBookingShowRid ,
                    mstp.RowID AS wShowTicketPriceRid ,
                    CAST(0 AS BIGINT) AS wBookingShowTicketRid ,
                    mstp.wSeqNo ,
                    mstp.wCrtDt ,
                    mstp.wCrtBy ,
                    mstp.wUpdDt ,
                    mstp.wUpdBy
                FROM dbo.mShowTicketPrice mstp
				INNER JOIN dbo.mShow ms ON ms.RowID = mstp.wShowRid
                WHERE mstp.wShowRid = @pShowId
            END
    END