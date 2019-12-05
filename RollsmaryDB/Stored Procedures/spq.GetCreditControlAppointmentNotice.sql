SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAppointmentNotice]
	/*
		版面: 信貸通報機制 login Popup
	*/
    --EXEC [spq].[GetCreditControlAppointmentNotice]
AS
    BEGIN
	   SET NOCOUNT ON;

	   DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

	   WITH	 cteFxRate
			   AS (
				   SELECT
				    wCurr AS wCurrCode,
				    wToCurr AS wToCurrCode,
				    wFxRate,
				    'D' AS wRateType
				   FROM
				    dbo.fnGetCurrListByDate('', 'HKD', @sNow)
				 ),
			cteAllCreditControlContact 
				AS (
						SELECT RowID, wAgentCodeIn, wSeq, wFollowDateTime, wIsNotice, wSolutionExpDate, wContactDate, wPenalty, 
						wResponse, wSolution, wRemark, wAppointmentStatus, wUpdBy
						FROM dbo.eCreditControlContact AS eccc WITH (nolock)
						UNION ALL
						SELECT RowID, wAgentCodeIn, wSeq, wFollowDateTime, wIsNotice, wSolutionExpDate, wContactDate, wPenalty, 
						wResponse, wSolution, wRemark, wAppointmentStatus, wUpdBy
						FROM arch.vwCreditControlContact AS vccc WITH (nolock)
					),
			 cteDayPassed
			   AS (
				   SELECT
				    miou.wAgentCodeIn,
				    wDayPassed = MAX(CASE WHEN miou.wMType IN ( 'Y', 'F' )
									 THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
									 ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
								 END)
				   FROM
				    [RollsMary].[dbo].[mAgentIOU] miou
				    INNER JOIN cteAllCreditControlContact ccRecord
				    ON ccRecord.wAgentCodeIn = miou.wAgentCodeIn
				    INNER JOIN (
							  SELECT
								wAgentCodeIn,
								MAX(wSeq) AS wSeq
							  FROM
								cteAllCreditControlContact
							  GROUP BY
								wAgentCodeIn
							) ccLastRecord
				    ON ccLastRecord.wAgentCodeIn = ccRecord.wAgentCodeIn
					  AND ccLastRecord.wSeq = ccRecord.wSeq
				   WHERE
				    miou.wCheckOutDateTime IS NOT NULL
				    AND miou.wBadDebt = 'N'
				    AND ( ccRecord.wFollowDateTime = CAST(@sNow AS DATE)
						AND ccRecord.wIsNotice = '1' )
				    OR ccRecord.wSolutionExpDate = CAST(@sNow AS DATE)
				   GROUP BY
				    miou.wAgentCodeIn
				 ),
			 cteIOUOutstanding
			   AS (
				   SELECT
				    mai.wAgentCodeIn,
				    SUM(ISNULL(mai.wOutstanding, 0) * ISNULL(CASE	WHEN mai.wRateType = 'D' THEN scr.wFxRate
														ELSE mai.wFxRate
													END, 1)) AS Outstanding,
				    wMType = CASE WHEN mai.wMType = 'Y' THEN 'wIOUOutstandingY'
							   WHEN mai.wMType = 'F' THEN 'wIOUOutstandingF'
							   ELSE 'wIOUOutstanding'
						   END
				   FROM
				    dbo.mAgentIOU AS mai
				    LEFT JOIN cteFxRate scr
				    ON scr.wCurrCode = mai.wCurrCode
				    INNER JOIN cteAllCreditControlContact ccRecord
				    ON ccRecord.wAgentCodeIn = mai.wAgentCodeIn
				    INNER JOIN (
							  SELECT
								wAgentCodeIn,
								MAX(wSeq) AS wSeq
							  FROM
								cteAllCreditControlContact
							  GROUP BY
								wAgentCodeIn
							) ccLastRecord
				    ON ccLastRecord.wAgentCodeIn = ccRecord.wAgentCodeIn
					  AND ccLastRecord.wSeq = ccRecord.wSeq
				   WHERE
				    mai.wCheckOutDateTime IS NOT NULL
				    AND mai.wBadDebt = 'N'
				    AND ( ccRecord.wFollowDateTime = CAST(@sNow AS DATE)
						AND ccRecord.wIsNotice = '1' )
				    OR ccRecord.wSolutionExpDate = CAST(@sNow AS DATE)
				   GROUP BY
				    CASE WHEN mai.wMType = 'Y' THEN 'wIOUOutstandingY'
					    WHEN mai.wMType = 'F' THEN 'wIOUOutstandingF'
					    ELSE 'wIOUOutstanding'
				    END,
				    mai.wAgentCodeIn
				 ),
			 cteAgentIOUOutstanding
			   AS (
				   SELECT
				    wAgentCodeIn,
				    wIOUOutstanding = MAX(CASE cteIOUOutstanding.wMType
									   WHEN 'wIOUOutstanding' THEN cteIOUOutstanding.Outstanding
									   ELSE 0
									 END),
				    wIOUOutstandingY = MAX(CASE cteIOUOutstanding.wMType
									    WHEN 'wIOUOutstandingY' THEN cteIOUOutstanding.Outstanding
									    ELSE 0
									  END),
				    wIOUOutstandingF = MAX(CASE cteIOUOutstanding.wMType
									    WHEN 'wIOUOutstandingF' THEN cteIOUOutstanding.Outstanding
									    ELSE 0
									  END)
				   FROM
				    cteIOUOutstanding
				   GROUP BY
				    wAgentCodeIn
				 ),
			 cteAllIOUPenalty AS 
			 (
				SELECT RowID, wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurPenaltyHKD, wTotSettleAmtHKD FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
			 ),
			 cteAgentPenalty
			   AS (
				   SELECT
				    ip.wAgentCodeIn,
				    wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0))
				   FROM
				    cteAllIOUPenalty ip
				    INNER JOIN cteAllCreditControlContact ccRecord
				    ON ccRecord.wAgentCodeIn = ip.wAgentCodeIn
				    INNER JOIN (
							  SELECT
								wAgentCodeIn,
								MAX(wSeq) AS wSeq
							  FROM
								cteAllCreditControlContact
							  GROUP BY
								wAgentCodeIn
							) ccLastRecord
				    ON ccLastRecord.wAgentCodeIn = ccRecord.wAgentCodeIn
					  AND ccLastRecord.wSeq = ccRecord.wSeq
				   WHERE
				    ( ccRecord.wFollowDateTime = CAST(@sNow AS DATE)
					 AND ccRecord.wIsNotice = '1' )
				    OR ccRecord.wSolutionExpDate = CAST(@sNow AS DATE)
				   GROUP BY
				    ip.wAgentCodeIn
				 )
		  SELECT
			 ma.wAgentCode_Display,
			 ma.wCName,
			 wContactDate,
			 wIOUOutstadningTTL = iouo.wIOUOutstanding + iouo.wIOUOutstandingF + iouo.wIOUOutstandingY,
			 iouo.wIOUOutstanding,
			 iouo.wIOUOutstandingY,
			 iouo.wIOUOutstandingF,
			 wPenalty,
			 dp.wDayPassed,
			 wResponse,
			 wSolution,
			 ccRecord.wRemark,
			 wAppointmentStatus,
			 wUpdByCName = mu.wCName
		  FROM
			 cteAllCreditControlContact ccRecord
			 INNER JOIN (
					    SELECT
						  wAgentCodeIn,
						  MAX(wSeq) AS wSeq
					    FROM
						  cteAllCreditControlContact
					    GROUP BY
						  wAgentCodeIn
					  ) ccLastRecord
			 ON ccLastRecord.wAgentCodeIn = ccRecord.wAgentCodeIn
			    AND ccLastRecord.wSeq = ccRecord.wSeq
			 INNER JOIN dbo.mAgent ma
			 ON ccRecord.wAgentCodeIn = ma.wAgentCodeIn
			 INNER JOIN dbo.mUsr mu
			 ON ccRecord.wUpdBy = mu.RowID
			 INNER JOIN cteDayPassed dp
			 ON ccRecord.wAgentCodeIn = dp.wAgentCodeIn
			 INNER JOIN cteAgentIOUOutstanding iouo
			 ON ccRecord.wAgentCodeIn = iouo.wAgentCodeIn
			 INNER JOIN cteAgentPenalty pen
			 ON pen.wAgentCodeIn = ccRecord.wAgentCodeIn
		  WHERE
			 ( ccRecord.wFollowDateTime = CAST(@sNow AS DATE)
			   AND ccRecord.wIsNotice = '1' )
			 OR ccRecord.wSolutionExpDate = CAST(@sNow AS DATE);
              

    END;


GO
