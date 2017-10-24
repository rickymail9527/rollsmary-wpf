-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================

CREATE PROCEDURE  [spq].[GetShowTicketPriceByBookingShowId] --19000000010029,19000000010038
	(
	    @wShowId BIGINT,
		@wBookingShowId BIGINT = NULL		
	)
	AS
-- sample call
-- exec [spq].[GetShowTicketPriceByBookingShowId] 0,10000000010118
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
   
	IF @wBookingShowId IS NOT NULL AND @wBookingShowId > 0
    BEGIN 
	SELECT
			 mstp.RowID
			,mstp.wShowRId
			,mstp.wTicketType
			,mstp.wAmount
			,mstp.wCost
			,mstp.wCurrCode
			,wQuantity = ISNULL(ebstd.wQuantity, 0)
			,wBookingShowRid = ebs.RowID
			,wShowTicketPriceRid = mstp.RowID
			,mstp.RowId AS wBookingShowTicketRid
			,ISNULL(ebstd.wAmount,0) AS wUpdatedAmount
			,ISNULL(ebstd.wCost,0) AS wUpdatedCost
			,mstp.wSeqNo
			,mstp.wCrtDt
			,mstp.wCrtBy
			,mstp.wUpdDt
			,mstp.wUpdBy
			FROM
				dbo.eBookingShow ebs
			INNER JOIN
				dbo.mShowTicketPrice mstp ON ebs.wShowRid = mstp.wShowRid 
			LEFT JOIN 
				dbo.eBookingShowTicket ebstd ON ebstd.wBookingShowRid = ebs.RowID AND mstp.RowID = ebstd.wShowTicketPriceRid
			WHERE 
				ebs.RowID = @wBookingShowId
	END
		ELSE 
		IF @wBookingShowId IS NULL OR @wBookingShowId = 0
		BEGIN
			SELECT
				 mstp.RowID
				,mstp.wShowRId
				,mstp.wTicketType
				,mstp.wAmount
				,mstp.wCost
				,mstp.wCurrCode
				,0 as wQuantity	
				,CAST(0 AS bigint) as wBookingShowRid
				,mstp.RowID as wShowTicketPriceRid
				,CAST(0 AS bigint) AS wBookingShowTicketRid		
				,mstp.wSeqNo
				,mstp.wCrtDt
				,mstp.wCrtBy
				,mstp.wUpdDt
				,mstp.wUpdBy
				FROM
				dbo.mShowTicketPrice mstp 
				INNER JOIN dbo.mShow ms	ON ms.RowID = mstp.wShowRId
				-- LEFT JOIN dbo.eBookingShow ebs ON ebs.wShowId = ms.RowID -- AND ebs.RowID = @wBookingShowId
				-- LEFT JOIN dbo.eBookingShowTicketDtl ebstd ON ebstd.wBookingShowId = ebs.RowID AND ebstd.wShowTicketPriceId = mstp.RowID
				WHERE mstp.wShowRId = @wShowId
		END

END