
CREATE PROCEDURE [CRMspq].[GetCounter]
    (
      @pLineGrp NVARCHAR(10) ,
      @pCompNo INT ,
      @pName NVARCHAR(30) ,
      @pRoomID INT ,
      @pCountryCode CHAR(3) ,
      @pHotelRID BIGINT ,
      @pCurrCode VARCHAR(3) ,
      @pRemark NVARCHAR(500) ,
      @pSearchKey NVARCHAR(20)
    )
AS
    BEGIN

	/**
		Date: 2016-07-15
		版面: 工作場所管理、消費券記錄管理
	*/
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	--dbml
	/*
        DECLARE @RtnResult TABLE
            (
              RowID BIGINT ,
              wLineGrp NVARCHAR(10) ,
              wCompNo INT ,
              wName NVARCHAR(30) ,
              wRoomID INT ,
              wCountryCode CHAR(3) ,
              wHotelRID BIGINT ,
              wCurrCode VARCHAR(3) ,
              wRemark NVARCHAR(500) ,
              wSearchKey NVARCHAR(20) ,
              wUpdBy BIGINT ,
              wStatus CHAR(1)
            );

        SELECT  *
        FROM    @RtnResult;
        RETURN;
*/

    -- Insert statements for procedure here
        SELECT  mc.RowID ,
                mc.wCompNo ,
                mc.wName ,
                mc.wRoomID ,
                mc.wCountryCode ,
                mc.wHotelRID ,
                mc.wCurrCode ,
                mc.wRemark ,
                mc.wSearchKey ,
                mc.wUpdBy ,
                mc.wStatus
        FROM    dbo.mCRMCounter mc
        WHERE   ( @pLineGrp IS NULL
                  OR mc.wLineGrp = @pLineGrp
                )
                AND ( @pCompNo IS NULL
                      OR @pCompNo = '0'
                      OR @pCompNo = mc.wCompNo
                    )
                AND ( @pName IS NULL
                      OR @pName = ''
                      OR @pName = mc.wName
                    )
                AND ( @pRoomID IS NULL
                      OR @pRoomID = 0
                      OR @pRoomID = mc.wRoomID
                    )
                AND ( @pCountryCode IS NULL
                      OR @pCountryCode = ''
                      OR @pCountryCode = mc.wCountryCode
                    )
                AND ( @pHotelRID IS NULL
                      OR @pHotelRID = 0
                      OR @pHotelRID = mc.wHotelRID
                    )
                AND ( @pCurrCode IS NULL
                      OR @pCurrCode = ''
                      OR @pCurrCode = mc.wCurrCode
                    )
                AND ( @pRemark IS NULL
                      OR @pRemark = ''
                      OR @pRemark = mc.wRemark
                    )
                AND ( @pSearchKey IS NULL
                      OR @pSearchKey = ''
                      OR @pSearchKey = mc.wSearchKey
                    );

    END;