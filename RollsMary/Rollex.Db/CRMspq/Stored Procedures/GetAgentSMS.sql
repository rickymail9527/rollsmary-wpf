



CREATE PROCEDURE [CRMspq].[GetAgentSMS]
    (
      @pAgentCodeIn VARCHAR(14) ,
      @pLineGrp VARCHAR(1)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	--dbml
        --DECLARE @RtnResult TABLE
        --    (
        --      RowId BIGINT NOT NULL ,
        --      wAgentCName NVARCHAR(30) NOT NULL ,
        --      wAgentName NVARCHAR(40) NOT NULL ,
        --      wAgentCodeIn VARCHAR(14) NOT NULL ,
        --      wStatus CHAR(1) NOT NULL ,
        --      wHasSMS CHAR(1) NOT NULL ,
        --      wHotel CHAR(1) NOT NULL ,
        --      wRoomExp CHAR(1) NOT NULL ,
        --      wRoomKey CHAR(1) NOT NULL ,
        --      wVehicle CHAR(1) NOT NULL ,
        --      wShip CHAR(1) NOT NULL ,
        --      wPlane CHAR(1) NOT NULL ,
        --      wHelicopter CHAR(1) NOT NULL ,
        --      wTicket CHAR(1) NOT NULL ,
        --      wRestaurant CHAR(1) NOT NULL ,
        --      wCheckIn CHAR(1) NOT NULL ,
        --      wOtherExp CHAR(1) NOT NULL ,
        --      wWarmReminder CHAR(1) NOT NULL
        --    );

        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;


    -- Insert statements for procedure here
        SELECT  mcass.RowID ,
                ma.wCName AS wAgentCName ,
                ma.wEName AS wAgentName ,
                mcass.wAgentCodeIn ,
                mcass.wStatus ,
                mcass.wHasSMS ,
                mcass.wHotel ,
                mcass.wRoomExp ,
                mcass.wRoomKey ,
                mcass.wVehicle ,
                mcass.wShip ,
                mcass.wPlane ,
                mcass.wHelicopter ,
                mcass.wTicket ,
                mcass.wRestaurant ,
                mcass.wCheckIn ,
                mcass.wOtherExp ,
                mcass.wWarmReminder
        FROM    dbo.mCRMAgentSMSSet mcass
                LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mcass.wAgentCodeIn
                                           AND ma.wStatus = 'A'
                                           AND ma.wType = 'AGENT'
        WHERE   ( @pAgentCodeIn IS NULL
                  OR @pAgentCodeIn = '0'
                  OR mcass.wAgentCodeIn = @pAgentCodeIn
                )
                AND ( @pLineGrp IS NULL
                      OR @pLineGrp = ''
                      OR ma.wLineGrp = @pLineGrp
                    );

    END;