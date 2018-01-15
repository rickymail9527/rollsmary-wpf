
CREATE PROCEDURE [spq].[GetPromotionSMSAgentByAgentCodeLst]
(
    @pAgentCode         NVARCHAR(MAX),
    @pRollingMthCnt     INT = 0,
    @pRollingAmountOver NUMERIC(18, 4) = 0,
    @pAgentType         VARCHAR(30) = '',
    @pAccountType       VARCHAR(5) = '',
    @pLangCd            VARCHAR(10) = 'en-GB'
)
AS
BEGIN
    SET NOCOUNT ON;	

	DECLARE @sYearMth VARCHAR(6);

	SET @pAgentCode = ISNULL(@pAgentCode, '');
	SET @pRollingMthCnt = ISNULL(@pRollingMthCnt, 0);
	SET @pRollingAmountOver = ISNULL(@pRollingAmountOver, 0);
	SET @pAgentType = ISNULL(@pAgentType, '');
	SET @pAccountType = ISNULL(@pAccountType, '');
	SET @pLangCd = ISNULL(@pLangCd, 'en-GB');
	SET @sYearMth = LEFT(CONVERT(VARCHAR(12), CONVERT(DATETIME, DATEADD(MONTH, -1 * @pRollingMthCnt, FORMAT(GETDATE(), 'yyyyMM') + '01'), 111), 112), 6);
	
	-- 扣數戶口（wAgentCode、wAgentCode_Old、wAgentCode_Display）
	WITH tAgentCode AS (
		SELECT DISTINCT
			wAgentCode = item,
			wAgentCode_Old = item,
			wAgentCode_Src = item,
			wAgentCode_Display = item
		FROM dbo.fnSplit(@pAgentCode, ',')
	),
	tAgentCodeIn AS (
		SELECT DISTINCT a.wAgentCodeIn
		FROM tAgentCode AS ac
		INNER JOIN RollsMary.dbo.mAgent AS a ON (a.wAgentCode = ac.wAgentCode OR a.wAgentCode_Old = ac.wAgentCode_Old OR a.wAgentCode_Display = ac.wAgentCode_Display)
		WHERE a.wStatus = 'A' AND a.wType NOT IN ('AUTH')
	),
	tRollingSum AS (
		SELECT
            abrm.wAgentCodeIn ,
            wRolling = SUM(abrm.wRollingHKD + abrm.wRollingInstantSettledHKD)
        FROM RollsMary.dbo.mAgentBalRollingMth AS abrm
		LEFT JOIN tAgentCodeIn AS aci ON aci.wAgentCodeIn = abrm.wAgentCodeIn
        WHERE aci.wAgentCodeIn IS NOT NULL AND (@pRollingMthCnt <= 0 OR abrm.wYearMth >= @sYearMth)
        GROUP BY abrm.wAgentCodeIn
	),
    tGroupByUpLvl AS (
		SELECT
			al.wLvlAgentCodeIn,
			wRolling = SUM(rs.wRolling)
		FROM tRollingSum AS rs
		INNER JOIN RollsMary.dbo.mAgentLevel AS al ON rs.wAgentCodeIn = al.wAgentCodeIn AND al.wExpireYearMth = ''
		INNER JOIN RollsMary.dbo.mAgent AS a ON a.wAgentCodeIn = al.wLvlAgentCodeIn AND a.wAgentLevel >= 3
		GROUP BY al.wLvlAgentCodeIn
		HAVING SUM(rs.wRolling) >= @pRollingAmountOver
	),
    tTelSMS AS (
		SELECT
			s.wAgentCodeIn ,
			wSMSTel = STUFF((SELECT ', ' + wDialCode + '-' + wTel
							FROM [RollsMary].[dbo].[eUsrSMSTel]
							WHERE wAgentCodeIn = s.wAgentCodeIn
							FOR XML PATH('')), 1, 2, '')
        FROM RollsMary.dbo.eUsrSMSTel AS s
        WHERE wType = 'AGENT' AND wSMSGrp = 'SMS_GRP_PROMO'
        GROUP BY wAgentCodeIn
	)
	
    SELECT
		a.wAgentCode,
		a.wAgentCode_Old,
		a.wAgentCodeIn,
		a.wAgentCode_Display,
		wName = CASE WHEN @pLangCd = 'en-GB' THEN a.wEName ELSE a.wCName END,
		a.wSex,
		a.wNickName,
		g.wRolling,
		sms.wSMSTel
    FROM RollsMary.dbo.mAgent AS a
	INNER JOIN tAgentCodeIn AS aci ON aci.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN tGroupByUpLvl AS g ON a.wAgentCodeIn = g.wLvlAgentCodeIn
	LEFT JOIN tTelSMS AS sms ON a.wAgentCodeIn = sms.wAgentCodeIn
    WHERE (@pAgentType = '' OR a.wAgentType = @pAgentType)
		AND (@pAccountType = '' OR a.wAccountType = @pAccountType)
    ORDER BY a.wAgentCode_Display
END