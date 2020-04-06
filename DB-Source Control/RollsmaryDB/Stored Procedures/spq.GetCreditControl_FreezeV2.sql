SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_FreezeV2] (
	@pAgentCodeIn			VARCHAR(14),
    @pShowSubsidiary		CHAR(1) = 'N',
	@pIsFreezed				CHAR(1) = 'N'

	/*
		版面: 信貸監控v2 凍M Popup 
		EXEC [spq].[GetCreditControl_Freeze] '1000010180', 'N', 'N'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
    
	-- 被凍
	IF @pIsFreezed = 'Y' BEGIN

		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock)
		), cteData AS (
			SELECT
			ectd.wCurrCode,
			SUM(ectd.wFreezeAmt - ectd.wSettleAmt) AS wFreezeAmt,
			ectd.wIOUAgentCodeIn
			FROM 
        		cteAllCapitalTranFreezeDtl ectd
			INNER JOIN
        		dbo.mAgentLevel al ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
			WHERE
        		al.wLvlAgentCodeIn = @pAgentCodeIn
			AND
        		al.wExpireYearMth = ''
			AND 
				(ectd.wIOUAgentCodeIn = @pAgentCodeIn OR @pShowSubsidiary = 'D')
			GROUP BY
        		ectd.wIOUAgentCodeIn ,ectd.wCurrCode
		)    
		SELECT cd.wCurrCode ,
               cd.wFreezeAmt ,
               cd.wIOUAgentCodeIn,
			   m.wAgentCode_Display,
			   m.wCName
		FROM cteData cd
		INNER JOIN dbo.mAgent m
			ON m.wAgentCodeIn = cd.wIOUAgentCodeIn
		WHERE
			cd.wFreezeAmt > 0
    END
    ELSE
	BEGIN

		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn, wAgentCodeIn FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn, wAgentCodeIn FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		), cteData AS (
			SELECT
			ectd.wCurrCode,
			SUM((ectd.wFreezeAmt - ectd.wSettleAmt)) AS wFreezeAmt,
			ectd.wIOUAgentCodeIn
			FROM 
        		cteAllCapitalTranFreezeDtl ectd
			INNER JOIN
        		dbo.mAgentLevel al ON ectd.wAgentCodeIn = al.wAgentCodeIn
			WHERE
        		al.wLvlAgentCodeIn = @pAgentCodeIn
			AND
        		al.wExpireYearMth = ''
			AND 
				(ectd.wAgentCodeIn = @pAgentCodeIn OR @pShowSubsidiary = 'D')
			GROUP BY
        		ectd.wIOUAgentCodeIn ,ectd.wCurrCode
		)    
		SELECT cd.wCurrCode ,
               cd.wFreezeAmt ,
               cd.wIOUAgentCodeIn,
			   m.wAgentCode_Display,
			   m.wCName
		FROM cteData cd
		INNER JOIN dbo.mAgent m
			ON m.wAgentCodeIn = cd.wIOUAgentCodeIn
		WHERE
			cd.wFreezeAmt > 0
	END
    
    

    
    
END

GO
