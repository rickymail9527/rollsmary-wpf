-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[LIMO_GetCustomerDailyRolling]
    @pAgentId VARCHAR(14) = '',
    @pStartDateTime DATETIME2(7) 

	--EXEC [apiGet].[LIMO_GetCustomerDailyRolling]'',''
AS
    BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
        SET NOCOUNT ON;

        DECLARE @sAgentId VARCHAR(14),
            @sStartDateTime DATETIME2(7),
			@sDateLock DATETIME2(7) = DATEADD(MONTH,-3,dbo.fnUTC8Now()) -- Lock sp only can search 3 months ago.

        SET @sAgentId = ISNULL(@pAgentId,'');
        SET @sStartDateTime = CASE WHEN @pStartDateTime = '' THEN @sDateLock ELSE ISNULL(@pStartDateTime,@sDateLock) END;

        SELECT  ertd.wAgentCodeIn AS AgentId,
                ( ertd.wYear + ertd.wMonth ) AS Period,
                ISNULL(COUNT(DISTINCT ert.wInDateTime), 0) AS RollHeadCount,
                ertd.wDate AS Date,
                ISNULL(SUM(ertd.wRollingHKD), 0) AS HKDRolling,
                MAX(ertd.wRollDateTime) AS UpdDatetime
        FROM    dbo.eRollTranDtl ertd
                INNER JOIN dbo.eRollTran AS ert ON ertd.wTranNo = ert.wTranNo
        WHERE   ( ertd.wAgentCodeIn = @sAgentId
                  OR @sAgentId = ''
                )
                AND (ertd.wRollDateTime > @sStartDateTime
                    )
                AND ertd.wDate IS NOT NULL
                AND ( ertd.wYear + ertd.wMonth ) != ''
				AND @sStartDateTime >= @sDateLock
        GROUP BY ertd.wAgentCodeIn,
                ertd.wDate,
                ( ertd.wYear + ertd.wMonth )
        ORDER BY ertd.wAgentCodeIn,
                Period,
                Date;
    END;