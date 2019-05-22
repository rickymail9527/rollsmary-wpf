
CREATE PROCEDURE [CRMspq].[GetPickUpPlace]
	-- exec spq.GetCRMPickUpPlace 0, '', ''
    (
      @pRowID BIGINT = 0 ,
      @pSearchKey NVARCHAR(20) = '' ,
      @pName NVARCHAR(30) = '',
	  @pLineGrp nvarchar(10)='' 
	)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;	

        SELECT  
			m.RowID ,
            m.wName ,
            m.wSearchKey ,
            m.wSortSeqNo ,
            m.wShipTicket ,
            m.wAirTicket ,
            m.wFlightBoarding ,
            m.wEntranceTicket ,
            m.wStatus ,
            m.wUpdBy ,
            m.wUpdDt ,
            u.wCName AS wUpdName             
        FROM    
			dbo.mCRMPickUpPlace m
        LEFT JOIN 
			mUsr u ON u.RowID = m.wUpdBy
        WHERE   
			( m.RowID = @pRowID
                OR ISNULL(@pRowID, 0) = 0
            )
            AND ( m.wSearchKey LIKE N'%' + @pSearchKey + N'%'
                    OR ISNULL(@pSearchKey, '') = ''
                )
            AND ( m.wName LIKE N'%' + @pName + N'%'
                    OR ISNULL(@pName, '') = ''
                )
			AND (ISNULL(@pLineGrp,'')='' 
					or m.wLineGrp =@pLineGrp
				)
        ORDER BY 
		m.wSortSeqNo; 

    END;