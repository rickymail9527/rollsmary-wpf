
create PROCEDURE [spq].[GetVisaCollection]
    (
       @pwBookingRid  bigint
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
       SELECT  
		etc.RowID,
		etc.wBookingRid,
		etc.wTicCollPoint,
		etc.wIsCollected,
		etc.wCollDate,
		etc.wCollStaff,
		etc.wCollRemark,
		etc.wSeqNo,
		etc.wCrtDt,
		etc.wCrtBy,
		etc.wUpdDt,
		etc.wUpdBy
        FROM    dbo.eVisaCollection etc         
		inner join dbo.eBooking eb on eb.RowID = etc.wBookingRid
		WHERE   
		( @pwBookingRid = ''
            OR @pwBookingRid IS NULL
            OR @pwBookingRid = etc.wBookingRid
        );

    END;