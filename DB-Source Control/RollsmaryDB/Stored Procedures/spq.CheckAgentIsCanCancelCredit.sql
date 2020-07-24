SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckAgentIsCanCancelCredit]
(
	/*
		版面：2018-07-23 OP#20576,會計開戶條件，特批開戶需要有條件1轉碼數才可以取消批額

		用途：檢查是否可以取消批額

		exec [spq].[CheckAgentIsCanCancelCredit] '1000010181'
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTable							VARCHAR(50),
			@sCreateDate					VARCHAR(20),
			@sUseArchRollTran				VARCHAR(1),						
			@sAgentCreateCheckStartDateTime DATETIME2(7) = '2018-09-01 00:00:00',
			@sIsCanCancel					VARCHAR(1) = 'Y', --Y可以取消，N不可取消
			@sRollingQualifiedCnt			INT = 0

	CREATE TABLE #tmpCurrRate(
		wCurrCode	 VARCHAR(3),
		wToCurrCode  VARCHAR(3),
		wFxRate		 DECIMAL(18, 6)
	);

	IF EXISTS(SELECT 1
			  FROM dbo.mAgent ma WITH(NOLOCK)
			  INNER JOIN dbo.mAgentExt mae WITH(NOLOCK) ON mae.wAgentCodeIn = ma.wAgentCodeIn
			  WHERE ma.wType = 'AGENT' AND
					ma.wStatus IN ('A','I') AND
					ma.wAgentCodeIn = @pAgentCodeIn)
	BEGIN
		IF EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SPECIALCREATEACCT' AND wValue = 'Y')
		BEGIN
			SELECT @sAgentCreateCheckStartDateTime = CONVERT(DATETIME2,ISNULL(mst.wValue,'2018-09-01 00:00:00'))
			FROM dbo.mSysTable mst WITH(NOLOCK)
			WHERE mst.wItemCode = 'AGENTCREATECHECK_DATE'

			SELECT @sCreateDate = ma.wCreateDate
			FROM dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @pAgentCodeIn;

			IF(@sCreateDate >= @sAgentCreateCheckStartDateTime)
			BEGIN
				INSERT INTO #tmpCurrRate (wCurrCode, wToCurrCode, wFxRate)
				SELECT wCurrCode,wToCurrCode,wFxRate
				FROM dbo.fnGetCurrList_All('','','','')

				SET @sTable = 'eRollTran';
				EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
											@pDateTime = @sCreateDate, -- varchar(20)
											@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

				--判斷轉碼數
				;WITH cteRollTranDtl AS(
					SELECT RowID, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollDateTime FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK) WHERE ertd.wAgentCodeIn = @pAgentCodeIn
					UNION ALL
					SELECT RowID, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollDateTime  FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK) WHERE vrtd.wAgentCodeIn = @pAgentCodeIn AND @sUseArchRollTran = 'Y'
				),cteAgentRolling AS(
					SELECT ma.wAgentCodeIn,mc.wLocation,crtd.wCurrCode,SUM(crtd.wRolling) AS wRolling,
							(CASE mc.wLocation WHEN 'macau' THEN 'HKD'
												WHEN 'philippines' THEN 'PHP'
												WHEN 'cambodia' THEN 'USD' END) AS wToCurrCode
					FROM dbo.mAgent ma WITH(NOLOCK)
					INNER JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = ma.wCompNo
					INNER JOIN cteRollTranDtl crtd WITH(NOLOCK) ON crtd.wAgentCodeIn = ma.wAgentCodeIn
					WHERE crtd.wRollDateTime <= DATEADD(DAY,1,ma.wCreateDate) AND
							mc.wLocation IN ('macau','philippines','cambodia') AND
							crtd.wAgentCodeIn = @pAgentCodeIn
					GROUP BY ma.wAgentCodeIn,mc.wLocation,crtd.wCurrCode
				),cteRollingToCurrCode AS(
					SELECT crtd.wAgentCodeIn, crtd.wLocation, crtd.wToCurrCode, SUM(crtd.wRolling * tcr.wFxRate) AS wRollingAmt
					FROM cteAgentRolling crtd 
					LEFT JOIN #tmpCurrRate tcr ON tcr.wCurrCode = crtd.wCurrCode AND tcr.wToCurrCode = crtd.wToCurrCode
					GROUP BY crtd.wAgentCodeIn, crtd.wLocation, crtd.wToCurrCode
				),cteRollingQualified AS(
					SELECT crtc.wAgentCodeIn
					FROM cteRollingToCurrCode crtc
					WHERE (crtc.wLocation = 'macau' AND crtc.wRollingAmt >= 100000) OR
							(crtc.wLocation = 'philippines' AND crtc.wRollingAmt >= 500000) OR
							(crtc.wLocation = 'cambodia' AND crtc.wRollingAmt >= 10000)
					GROUP BY crtc.wAgentCodeIn
				)

				SELECT @sRollingQualifiedCnt = COUNT(1) FROM cteRollingQualified
		
				IF(@sRollingQualifiedCnt = 0)
				BEGIN
					SET @sIsCanCancel = 'N'
				END
			END

			
		END
	END


	SELECT @sIsCanCancel AS wIsCanCancel

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate
	

END
GO
