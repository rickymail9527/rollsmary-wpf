SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_Freeze] (
	/*
		EXEC [spq].[GetCreditControl_Freeze] '1000010180', 'Y', 'Y'
	*/
	@pAgentCodeIn			VARCHAR(14),
    @pIncludeDownLine		CHAR(1) = 'N',
	@pIsFreezed				CHAR(1) = 'N'

)
AS
BEGIN
	SET NOCOUNT ON;


    /*
		CREATE TABLE #resultTable(

			CurrCode varchar(3),
			FreezeAmt numeric(18, 6),
			IOUAgentCodeIn varchar(14),
			AgentCode_Display nvarchar(30),
			CName nvarchar(50)
		)
		SELECT * FROM #resultTable
		RETURN;
	*/
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
			@sIncludeDownLine		CHAR(1) = @pIncludeDownLine,
			@sIsFreezed					CHAR(1) = @pIsFreezed
			
	-- 被凍
	IF @sIsFreezed = 'Y' BEGIN

		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn FROM Rollsmary.dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn FROM Rollsmary.arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock)
		), cteData AS (
			SELECT
			ectd.wCurrCode,
			SUM(ectd.wFreezeAmt - ectd.wSettleAmt) AS wFreezeAmt,
			ectd.wIOUAgentCodeIn
			FROM 
        		cteAllCapitalTranFreezeDtl ectd
			INNER JOIN
        		Rollsmary.dbo.mAgentLevel al ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
			WHERE
        		al.wLvlAgentCodeIn = @sAgentCodeIn
			AND
        		al.wExpireYearMth = ''
			AND 
				(ectd.wIOUAgentCodeIn = @sAgentCodeIn OR @sIncludeDownLine = 'Y')
			GROUP BY
        		ectd.wIOUAgentCodeIn ,ectd.wCurrCode
		)    
		SELECT ISNULL(cd.wCurrCode, '') AS  CurrCode,
               cd.wFreezeAmt AS FreezeAmt,
               cd.wIOUAgentCodeIn AS IOUAgentCodeIn,
			   m.wAgentCode_Display AS AgentCode_Display,
			   m.wCName AS CName
		FROM cteData cd
		INNER JOIN Rollsmary.dbo.mAgent m
			ON m.wAgentCodeIn = cd.wIOUAgentCodeIn
		WHERE
			cd.wFreezeAmt > 0
    END
    ELSE
	BEGIN
		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn, wAgentCodeIn FROM Rollsmary.dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOUAgentCodeIn, wAgentCodeIn FROM Rollsmary.dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		), cteData AS (
			SELECT
			ectd.wCurrCode,
			SUM((ectd.wFreezeAmt - ectd.wSettleAmt)) AS wFreezeAmt,
			ectd.wIOUAgentCodeIn
			FROM 
        		cteAllCapitalTranFreezeDtl ectd
			INNER JOIN
        		Rollsmary.dbo.mAgentLevel al ON ectd.wAgentCodeIn = al.wAgentCodeIn
			WHERE
        		al.wLvlAgentCodeIn = @sAgentCodeIn
			AND
        		al.wExpireYearMth = ''
			AND 
				(ectd.wAgentCodeIn = @sAgentCodeIn OR @sIncludeDownLine = 'Y')
			GROUP BY
        		ectd.wIOUAgentCodeIn ,ectd.wCurrCode
		)    
		SELECT ISNULL(cd.wCurrCode, '') AS  CurrCode,
               cd.wFreezeAmt AS FreezeAmt,
               cd.wIOUAgentCodeIn AS IOUAgentCodeIn,
			   m.wAgentCode_Display AS AgentCode_Display,
			   m.wCName AS CName
		FROM cteData cd
		INNER JOIN Rollsmary.dbo.mAgent m
			ON m.wAgentCodeIn = cd.wIOUAgentCodeIn
		WHERE
			cd.wFreezeAmt > 0

	END
    
    

    
    
END

GO
