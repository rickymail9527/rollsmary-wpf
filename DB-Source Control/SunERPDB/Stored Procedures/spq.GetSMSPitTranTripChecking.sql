SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSPitTranTripChecking]
(
    /*
	DECLARE @pIsSend AS CHAR(1);
	EXEC spq.GetSMSPitTranTripChecking 80000000010124, '20181220120330933_8000_PIT', @pIsSend OUTPUT;
	SELECT @pIsSend;
*/
    @pRowID AS  BIGINT,
    @pUUID AS   VARCHAR(30),
    @pIsSend AS CHAR(1) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sCapital NUMERIC(18, 4),
            --@sAgentType VARCHAR(20),
            @sAgentCodeIn VARCHAR(14),
			@sLvl3AgentType VARCHAR(20);

    SELECT fgcla.wCurrCode,
           fgcla.wCName,
           fgcla.wEName,
           fgcla.wFxRate,
           fgcla.wFxRateDivide,
           fgcla.wFxRate_Mth,
           fgcla.wFxRateDivide_Mth,
           fgcla.wToCurrCode,
           fgcla.wCurrCodeAvailable
    INTO #sAllCurrList_TripChking
    FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    CREATE TABLE #sTmpPitTranCapital_TripChking
    (
		SeqNo           INT,
		RecType         VARCHAR(10),
		LeaveActionCode VARCHAR(10),
		LeaveAction     NVARCHAR(50),
		Amt             NUMERIC(18, 4),
		DisplayTypeCode VARCHAR(10),
		DisplayType     NVARCHAR(50),
		RecCat          VARCHAR(3)
    );

    --本場本金
    --BEGIN
    --    -- PitTran Capital List
    --    INSERT INTO #sTmpPitTranCapital_TripChking
    --    EXEC spq.GetSMSPitTranCapital @pPitTranRID = @pRowID, @pUUID = @pUUID;

    --    WITH cteCapital AS
    --    (
    --        SELECT SUM(stptc.Amt * sacl.wFxRate) AS wCapital
    --        FROM #sTmpPitTranCapital_TripChking AS stptc
    --        INNER JOIN dbo.PitTran              AS pt
    --            ON pt.RowID = @pRowID -- 只計本場獨立本金	
    --        INNER JOIN #sAllCurrList_TripChking AS sacl
    --            ON sacl.wCurrCode = pt.CurrCode
    --        WHERE stptc.RecCat = 'NEW'
    --              AND stptc.RecType = 'CAPITAL'
    --    )
    --    SELECT @sCapital = c.wCapital * 10000
    --    FROM cteCapital AS c;
    --END;

    SELECT @sAgentCodeIn = pt.AgentCodeIn
    FROM dbo.PitTran AS pt
    WHERE pt.RowID = @pRowID;

    --SELECT @sAgentType = ai.wAgentIdentity
    --FROM RollsMary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai;

	BEGIN
		SELECT @sLvl3AgentType = ma.wAgentType
		FROM RollsMary.dbo.mAgent            AS ma
		INNER JOIN RollsMary.dbo.mAgentLevel AS mal
			ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
		WHERE ISNULL(mal.wExpireYearMth, '') = ''
			  AND mal.wAgentLevel = 3
			  AND ma.wStatus <> 'T'
			  AND mal.wAgentCodeIn = @sAgentCodeIn;
	END

	--SELECT @pIsSend = IIF(/*@sCapital >= 1000000 AND */ @sAgentType IN ( 'GAMBLERS', 'CREDIT_GAMBLERS' ) AND ISNULL(ert.wTelbSessionID, '') = '', 'Y', 'N')
	SELECT @pIsSend = IIF(@sLvl3AgentType <> 'AGENT' AND ISNULL(ert.wTelbSessionID, '') = '', 'Y', 'N')
	FROM dbo.PitTran                   AS pt
	LEFT JOIN RollsMary.dbo.eRollTran AS ert
		ON ert.wTranNo = pt.RollTranNo
	WHERE pt.RowID = @pRowID;

    IF OBJECT_ID('tempdb..#sAllCurrList_TripChking') IS NOT NULL
        DROP TABLE #sAllCurrList_TripChking;
    IF OBJECT_ID('tempdb..#sTmpPitTranCapital_TripChking') IS NOT NULL
        DROP TABLE #sTmpPitTranCapital_TripChking;
END;







GO
