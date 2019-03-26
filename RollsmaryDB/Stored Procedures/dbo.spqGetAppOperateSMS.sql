SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAppOperateSMS] (
	-- Example: exec spqGetAppOperateSMS '1000010180', 20, 0
	@pAgentCodeIn varchar(14)
	,@pPageSize INT = 20
	,@pPageNumber INT = 0
	,@pSMSType NVARCHAR(50) = ''
	,@pDateFrom DATETIME2 = '0001-01-01'
	,@pDateTo DATETIME2 = '0001-01-01'
	,@pSmsRID BIGINT = 0
	)
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #tmp (
		RowID BIGINT
		,wAppReadStatus NVARCHAR(10)
		,wCompNo INT
		,wCageCodeIn varchar(14)
		,wDate DATETIME
		,wCurDateTime DATETIME2(7)
		,wShift VARCHAR(1)
		,wSendGrp NVARCHAR(1000)
		,wMessage NVARCHAR(4000)
		,wSendDateTime DATETIME
		,wType VARCHAR(30)
		,wLineGrp NVARCHAR(10)
		,wStatus VARCHAR(2)
		,wUpdBy BIGINT
		,wUpdDt DATETIME
		,wRelatedAgentCodeIn VARCHAR(1000)
		,wRoomId SMALLINT
		,wIsSentUpLvl VARCHAR(20)
		,wBatchNo VARCHAR(20)
		,wAgentLevel SMALLINT
		,wReferRid BIGINT
		,wGunterLogin NVARCHAR(30)
		,wGunterPassword NVARCHAR(30) PRIMARY KEY CLUSTERED (RowID)
		)

	IF ISNULL(@pSmsRID, 0) > 0
	BEGIN
		SELECT smsd.RowID
			,wAppReadStatus = (CASE WHEN smsd.wAppReadStatus = 'Y' THEN '' ELSE N'未讀' END)
			,sms.wCompNo
			,sms.wCageCodeIn
			,sms.wDate
			,sms.wCurDateTime
			,sms.wShift
			,sms.wSendGrp
			,sms.wMessage
			,sms.wSendDateTime
			,sms.wType
			,sms.wLineGrp
			,sms.wStatus
			,sms.wUpdBy
			,sms.wUpdDt
			,sms.wRelatedAgentCodeIn
			,sms.wRoomId
			,sms.wIsSentUpLvl
			,sms.wBatchNo
			,sms.wAgentLevel
			,sms.wReferRid
			,ISNULL(otd.wGunterLogin, '') AS wGunterLogin
			,ISNULL(otd.wGunterPassword, '') AS wGunterPassword
		FROM eSMSDtl smsd
		INNER JOIN eSMS sms
			ON smsd.wRefRowID = sms.RowID
		LEFT JOIN eOperateTranDtl otd
			ON sms.wReferRid = otd.RowID
		WHERE smsd.wAgentCodeIn = @pAgentCodeIn
			AND smsd.RowID = @pSmsRID
			AND smsd.wAppsID = 'RollexOperate'

		UPDATE smsd
		SET wAppReadStatus = 'Y'
		FROM eSMSDtl smsd
		INNER JOIN eSMS sms
			ON smsd.wRefRowID = sms.RowID
		WHERE smsd.wAgentCodeIn = @pAgentCodeIn
			AND smsd.RowID = @pSmsRID
			AND smsd.wAppsID = 'RollexOperate'
			AND smsd.wAppReadStatus != 'Y'
	END
	ELSE
	BEGIN
		INSERT INTO #tmp
		SELECT smsd.RowID
			,wAppReadStatus = (CASE WHEN smsd.wAppReadStatus = 'Y' THEN '' ELSE N'未讀' END)
			,sms.wCompNo
			,sms.wCageCodeIn
			,sms.wDate
			,sms.wCurDateTime
			,sms.wShift
			,sms.wSendGrp
			,sms.wMessage
			,sms.wSendDateTime
			,sms.wType
			,sms.wLineGrp
			,sms.wStatus
			,sms.wUpdBy
			,sms.wUpdDt
			,sms.wRelatedAgentCodeIn
			,sms.wRoomId
			,sms.wIsSentUpLvl
			,sms.wBatchNo
			,sms.wAgentLevel
			,eot.RowID as wReferRid
			,ISNULL(otd.wGunterLogin, '') AS wGunterLogin
			,ISNULL(otd.wGunterPassword, '') AS wGunterPassword
		FROM eSMSDtl smsd
		INNER JOIN eSMS sms
			ON smsd.wRefRowID = sms.RowID
		LEFT JOIN eOperateTranDtl otd
			ON sms.wReferRid = otd.RowID
		LEFT JOIN dbo.eOperateTran eot
			ON otd.wOperateTranRID = eot.RowID
		WHERE smsd.wAgentCodeIn = @pAgentCodeIn
			AND smsd.wAppsID = 'RollexOperate'
			AND (
				ISNULL(@pSMSType, '') = ''
				OR sms.wType = @pSMSType
				)
			AND (
				ISNULL(@pDateFrom, '0001-01-01') = '0001-01-01'
				OR sms.wCurDateTime >= @pDateFrom
				)
			AND (
				ISNULL(@pDateTo, '0001-01-01') = '0001-01-01'
				OR sms.wCurDateTime < DATEADD(DAY, 1, @pDateTo)
				)
		
		UNION ALL
		
		SELECT 0 AS RowID
			,'' AS wAppReadStatus
			,0 AS wCompNo
			,'1000000001' AS wCageCodeIn
			,GETDATE() AS wDate
			,DATEADD(YEAR, - 10, GETDATE()) AS wCurDateTime
			,1 AS wShift
			,'' AS wSendGrp
			,'' AS wMessage
			,GETDATE() AS wSendDateTime
			,'' AS wType
			,'' AS wLineGrp
			,'' AS wStatus
			,1000000 AS wUpdBy
			,GETDATE() AS wUpdDt
			,'' AS wRelatedAgentCodeIn
			,0 AS wRoomId
			,'' AS wIsSentUpLvl
			,'' AS wBatchNo
			,0 AS wAgentLevel
			,0 AS wReferRid
			,'' AS wGunterLogin
			,'' AS wGunterPassword

		SELECT *
		FROM #tmp
		ORDER BY wCurDateTime DESC OFFSET @pPageNumber * @pPageSize ROWS

		FETCH NEXT @pPageSize ROWS ONLY

		DROP TABLE #tmp
	END

	IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
		DROP TABLE #tmp
END



GO
