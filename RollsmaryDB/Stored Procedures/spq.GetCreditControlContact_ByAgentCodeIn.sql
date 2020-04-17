SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlContact_ByAgentCodeIn]
(
	@pAgentCodeIn			VARCHAR(14)
	/*
	EXEC [spq].[GetCreditControlContact_ByAgentCodeIn] '1000010180'
	EXEC [spq].[GetCreditControlContact_ByAgentCodeIn] '1000048722'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllCreditControlNotice AS (
		SELECT RowID, wAgentCodeIn, wDate FROM dbo.eCreditControlNotice AS eccn WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wDate FROM arch.vwCreditControlNotice AS vccn WITH (nolock)
	), cteCreditControlNotice AS 
	(
		SELECT eccn.wAgentCodeIn,
		MAX(wDate) AS wLastNoticeDate
		FROM cteAllCreditControlNotice AS eccn 
		WHERE eccn.wAgentCodeIn =@pAgentCodeIn
		GROUP BY eccn.wAgentCodeIn
	), cteAllCreditControlContact AS (
		SELECT RowID 
			,wSeq
			,wCompNo
			,wCageCodeIn
			,wCurDateTime
			,wDate
			,wShift
			,wPeriodCodeIn
			,wAgentCodeIn
			,wContactPersonRID
			,wRefNo
			,wType
			,wCallNo
			,wLocation
			,wIOURefNo
			,wResponse
			,wSolution
			,wRemark
			,wFollowDateTime
			,wAppointmentDate
			,wSolutionExpDate
			,wStatus
			,wIOUOutstanding
			,wIOUOutstandingF
			,wIOUOutstandingY
			,wIOUOverdue
			,wPenalty
			,wUpdBy
			,wUpdDt
			,wAppointmentStatus
			,wSolutionExtDay
			,wResponseStatus
			,wExpContactDate
			,wAppointmentDay
			,wIsNotice
			,wIsSolution
			,wIsFailSolution
			,wIsCreditContract
			,wIsCashCheckNotice
			,wIsCheckNotice
			,wIsPromissoryNote
			,wIsCheck
			,wCannotContactDate
		FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID
			,wSeq
			,wCompNo
			,wCageCodeIn
			,wCurDateTime
			,wDate
			,wShift
			,wPeriodCodeIn
			,wAgentCodeIn
			,wContactPersonRID
			,wRefNo
			,wType
			,wCallNo
			,wLocation
			,wIOURefNo
			,wResponse
			,wSolution
			,wRemark
			,wFollowDateTime
			,wAppointmentDate
			,wSolutionExpDate
			,wStatus
			,wIOUOutstanding
			,wIOUOutstandingF
			,wIOUOutstandingY
			,wIOUOverdue
			,wPenalty
			,wUpdBy
			,wUpdDt
			,wAppointmentStatus
			,wSolutionExtDay
			,wResponseStatus
			,wExpContactDate
			,wAppointmentDay
			,wIsNotice
			,wIsSolution
			,wIsFailSolution
			,wIsCreditContract
			,wIsCashCheckNotice
			,wIsCheckNotice
			,wIsPromissoryNote
			,wIsCheck
			,wCannotContactDate
		FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	)
	SELECT
		TOP 1
		eccc.RowID
		,eccc.wSeq
		,eccc.wCompNo
		,eccc.wCageCodeIn
		,eccc.wCurDateTime
		,eccc.wDate
		,eccc.wShift
		,eccc.wPeriodCodeIn
		,eccc.wAgentCodeIn
		,eccc.wContactPersonRID
		,eccc.wRefNo
		,eccc.wType
		,eccc.wCallNo
		,eccc.wLocation
		,dbo.fnUTC8Now() AS wContactDate
		,eccc.wIOURefNo
		,eccc.wResponse
		,eccc.wSolution
		,eccc.wRemark
		,eccc.wFollowDateTime
		,eccc.wAppointmentDate
		,eccc.wSolutionExpDate
		,eccc.wStatus
		,eccc.wIOUOutstanding
		,eccc.wIOUOutstandingF
		,eccc.wIOUOutstandingY
		,eccc.wIOUOverdue
		,eccc.wPenalty
		,eccc.wUpdBy
		,eccc.wUpdDt
		,eccc.wAppointmentStatus
		,eccc.wSolutionExtDay
		,eccc.wResponseStatus
		,eccc.wExpContactDate
		,CASE WHEN 
			(eccc.wResponseStatus!= 'ReceiveCall' AND eccc.wResponseStatus!= 'OtherPplReceiveCall' AND eccc.wResponseStatus!= 'TEXTREPLAY' ) 
		THEN 
			CASE WHEN eccc.wCannotContactDate IS NULL 
			THEN eccc.wCurDateTime ELSE eccc.wCannotContactDate END 
		ELSE 
			NULL		
		END AS wCannotContactDate
		,eccc.wAppointmentDay
		,eccc.wIsNotice,
		eccc.wIsSolution,
		eccc.wIsFailSolution,
		eccc.wIsCreditContract,
		eccc.wIsCashCheckNotice,
		eccc.wIsCheckNotice,
		eccc.wIsPromissoryNote,
		eccc.wIsCheck

		,wIOUOutstadningTTL = eccc.wIOUOutstanding + eccc.wIOUOutstandingF + eccc.wIOUOutstandingY
		,cccn.wLastNoticeDate
	FROM
		cteAllCreditControlContact AS eccc
		LEFT JOIN cteCreditControlNotice AS cccn ON cccn.wAgentCodeIn = eccc.wAgentCodeIn
	WHERE
    	eccc.wAgentCodeIn = @pAgentCodeIn
	ORDER BY wSeq DESC 
	
END


GO
