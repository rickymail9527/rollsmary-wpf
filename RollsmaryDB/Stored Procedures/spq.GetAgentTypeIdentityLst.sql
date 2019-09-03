SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTypeIdentityLst]
	@pAgentCodeInXML AS XML
AS
BEGIN
	SET NOCOUNT ON;

	--ref: [dbo].[fnGetAgentIdentity]

	/*
	DECLARE @sAgentCodeInXML XML

	SET @sAgentCodeInXML = CONVERT(XML,N'
    <DataSet>
        <Record wAgentCodeIn="1000040778" />
        <Record wAgentCodeIn="1000040772" />
    </DataSet>
    ')

    EXEC [spq].[GetAgentTypeIdentityLst] @pAgentCodeInXML = @sAgentCodeInXML
	*/
	--DECLARE @result TABLE(
	--	wAgentCodeIn VARCHAR(14),
	--	wShareLevel INT,
	--	wAgentLevel INT,
	--	wIsCapital CHAR(1),
	--	wDirectCredit CHAR(1),
	--	wIsCredit CHAR(1),
	--	wAgentType VARCHAR(15),
	--	wIsDownLevel CHAR(1),
	--	wAgentIdentity VARCHAR(20)
	--)
	--SELECT * FROM @result
	

	---------------------------------------------------------------------------

	DECLARE @sDocHandle INT

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentCodeInXML

    SELECT
        *
    INTO
        #sDataSetAgentCode
    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
    WITH (
        wAgentCodeIn varchar(14)
    )

	---------------------------------------------------------------------------<

	/*
		SHARE					= 股東
		SEC_SHARE				= 二線股東
		GAMBLERS				= 玩家
		AGENT					= 代理
		CREDIT_GAMBLERS			= 批額玩家
		CREDIT_AGENT			= 批額代理
		SEC_GAMBLERS			= 二線玩家
		SEC_AGENT				= 二線代理
		SEC_CREDIT_GAMBLERS		= 二線批額玩家 << cancel 批額
		SEC_CREDIT_AGENT		= 二線批額代理 << cancel 批額
	*/

	;with cteAllAgent AS
	(
		SELECT ma.wAgentCodeIn AS wAgentCodeIn
			,ma.wShareLevel AS wShareLevel
			,ma.wAgentLevel AS wAgentLevel
			,ma.wAgentType AS wAgentType
			,(
				CASE
					WHEN (
							ma2.wIsShareGrp = 'Y'
							AND ma.wShareLevel = 1
							)
						OR ma.wUpLvlAgentCodeIn IN (
							'1000010580'
							,'1000010583'
							,'1000032471'
							,'1000046954'
							,'1000048583'
							,'1000049251'
							,'1000053090'
							,'1000056218'
							,'2100010586'
							,'2300010585'
							,'2500010584'
							,'3000010603'
							,'5000010578'
							,'5000010579'
							,'7000010604'
							,'9500026109'
							,'9500026147'
							,'9500026162'
							,'9500026193'
							,'9500026194'
							,'9500026250'
							,'9500027060'
							)
						THEN 'N'
					ELSE 'Y'
					END
				) AS wIsDownLevel
			,ma.wIsDirectCreditAcc AS wDirectCredit
		FROM dbo.mAgent ma
		LEFT JOIN dbo.mAgent ma2 ON ma2.wAgentCodeIn = ma.wUpLvlAgentCodeIn
		WHERE ma.wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sDataSetAgentCode
				)
	), cteAllCreditTran as (
		SELECT caa.wAgentCodeIn AS wAgentCodeIn
			,(
				CASE 
					WHEN SUM(ect.wCapitalAmt + ect.wForeignCapitalAmt) > 0
						THEN 'Y'
					ELSE 'N'
					END
				) AS wIsCapital
			,IIF(MAX(caa.wAgentLevel) <> 3, 'N', (
					CASE 
						WHEN SUM(ect.wCreditAmt + ect.wCreditCapitalAmt + ect.wCreditAmtYellow + ect.wCreditAmtForeign) > 0
							THEN 'Y'
						ELSE 'N'
						END
					)) AS wIsCredit
		FROM cteAllAgent caa
		JOIN dbo.eCreditTran ect ON ect.wAgentCodeIn = caa.wAgentCodeIn
			AND ect.wStatus = 'O'
		GROUP BY caa.wAgentCodeIn
	)
	SELECT 
		caa.wAgentCodeIn
		,caa.wShareLevel AS wShareLevel
		,caa.wAgentLevel AS wAgentLevel
		,ISNULL(cact.wIsCapital, 'N') AS wIsCapital
		,caa.wDirectCredit AS wDirectCredit
		,ISNULL(cact.wIsCredit, 'N') AS wIsCredit
		,caa.wAgentType AS wAgentType
		,caa.wIsDownLevel AS wIsDownLevel
		,(
			CASE 
				WHEN cact.wIsCapital = 'Y'
					AND caa.wShareLevel = 1
					THEN 'SHARE'
				WHEN cact.wIsCapital = 'Y'
					AND caa.wShareLevel = 2
					THEN 'SEC_SHARE'
				WHEN caa.wDirectCredit = 'Y'
					THEN (
							CASE 
								WHEN caa.wAgentType = 'GAMBLERS'
									THEN 'CREDIT_GAMBLERS'
								ELSE 'CREDIT_AGENT'
								END
							)
				WHEN cact.wIsCredit = 'Y'
					THEN (
							CASE 
								WHEN caa.wAgentLevel = 3
									THEN (
											CASE 
												WHEN caa.wAgentType = 'GAMBLERS'
													THEN 'CREDIT_GAMBLERS'
												ELSE 'CREDIT_AGENT'
												END
											)
								ELSE (
										CASE 
											WHEN caa.wAgentType = 'GAMBLERS'
												THEN 'SEC_CREDIT_GAMBLERS'
											ELSE 'SEC_CREDIT_AGENT'
											END
										)
								END
							)
				WHEN caa.wIsDownLevel = 'N'
					THEN (
							CASE 
								WHEN caa.wAgentType = 'GAMBLERS'
									THEN 'GAMBLERS'
								ELSE 'AGENT'
								END
							)
				ELSE (
						CASE 
							WHEN caa.wAgentType = 'GAMBLERS'
								THEN 'SEC_GAMBLERS'
							ELSE 'SEC_AGENT'
							END
						)
				END
			) AS wAgentIdentity
	FROM cteAllAgent caa
	LEFT JOIN cteAllCreditTran cact ON cact.wAgentCodeIn = caa.wAgentCodeIn

	--------------------------------------------------------------------------->

	EXEC sp_xml_removedocument @sDocHandle
END
GO
