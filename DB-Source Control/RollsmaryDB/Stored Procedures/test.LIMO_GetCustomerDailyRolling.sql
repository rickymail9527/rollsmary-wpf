SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [test].[LIMO_GetCustomerDailyRolling]
    @pAgentId VARCHAR(14) = '',
    @pStartDateTime DATETIME2(7) 

	/*
	EXEC [apiGet].[LIMO_GetCustomerDailyRolling]'','2018-11-15 11:00:00' 
	EXEC [test].[LIMO_GetCustomerDailyRolling]'','2018-11-15 11:00:00' 
	*/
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

		--Limo sync SP @pStartDateTime should be update
		;With cteRolling AS (
		SELECT  ertd.wAgentCodeIn AS wAgentId,
				( ertd.wYear + ertd.wMonth ) AS wPeriod,
				DATEADD(MONTH,-1,( ertd.wYear + '-' +  ertd.wMonth + '-01' )) AS wLastMth,
				ertd.wDate AS wDate,
				ISNULL(SUM(ertd.wRollingHKD), 0) AS wHKDRolling,
				MAX(CASE WHEN ertd.wRollDateTime > ertd.wUpdDt THEN ertd.wUpdDt ELSE ertd.wRollDateTime end) AS wUpdDatetime
		FROM    dbo.eRollTranDtl ertd WITH (nolock)
				INNER JOIN dbo.eRollTran AS ert WITH (nolock) ON ertd.wTranNo = ert.wTranNo
		WHERE   ( ertd.wAgentCodeIn = @sAgentId
					OR @sAgentId = ''
				)
				AND (ertd.wRollDateTime > @sStartDateTime
					)
				AND ertd.wDate IS NOT NULL
				AND ( ertd.wYear + ertd.wMonth ) != ''
				AND @sStartDateTime >= @sDateLock
				AND ertd.wSettleInstantRefNo = ''
		GROUP BY ertd.wAgentCodeIn,
				ertd.wDate,
				( ertd.wYear + ertd.wMonth ),
				DATEADD(MONTH,-1,( ertd.wYear + '-' +  ertd.wMonth + '-01' ))
		)


		SELECT
		wAgentId,
		wPeriod,
		cr.wDate,
		wHKDRolling,
		wUpdDatetime,
		SUM(CASE WHEN cr.wDate >= rt.wInDateTime AND cr.wDate <= rt.wOutDateTime THEN 1 ELSE 0 END) AS  wRollHeadCnt,
		SUM(CASE WHEN DATEADD(MONTH,1,cr.wLastMth) <= rt.wInDateTime AND DATEADD(MONTH,2,cr.wLastMth) > rt.wInDateTime THEN 1 ELSE 0 END) AS wRollHeadCnt_Curr,
		SUM(CASE WHEN cr.wLastMth <= rt.wInDateTime AND DATEADD(MONTH,1,cr.wLastMth) > rt.wInDateTime THEN 1 ELSE 0 END) AS wRollHeadCnt_LastMth
		FROM cteRolling cr
		INNER JOIN dbo.eRollTran rt
		ON cr.wAgentId = rt.wAgentCodeIn
		AND rt.wInDateTime > cr.wLastMth
		GROUP BY wAgentId,wPeriod,cr.wDate,wHKDRolling,wUpdDatetime
		ORDER BY cr.wAgentId, cr.wPeriod, cr.wDate
    END;


GO
