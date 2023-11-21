SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentLabel_CF]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    /*
	DECLARE @sRtn TABLE
	(
		Category		 VARCHAR(50),
		LabelCode        VARCHAR(30),
		SeqNo            INT,
		LabelTitle       NVARCHAR(50),
		BackGroundColorA VARCHAR(20),
		BackGroundColorB VARCHAR(20),
		ForeGroundColor  VARCHAR(20)
	);
	SELECT * FROM @sRtn AS sr;
	RETURN;
	--*/

    CREATE TABLE #sRtn
    (
        Category         VARCHAR(50),
        LabelCode        VARCHAR(30),
        SeqNo            INT,
        LabelTitle       NVARCHAR(50),
        BackGroundColorA VARCHAR(20),
        BackGroundColorB VARCHAR(20),
        ForeGroundColor  VARCHAR(20)
    );

    -- Label
    BEGIN
        INSERT INTO #sRtn
        (
            Category,
            LabelCode,
            SeqNo,
            LabelTitle,
            BackGroundColorA,
            BackGroundColorB,
            ForeGroundColor
        )
        SELECT DISTINCT
               'CF_LABEL',
               mal.wLabelCode        AS LabelCode,
               mal.wSeqNo            AS SeqNo,
               mal.wLabelTitle       AS LabelTitle,
               mal.wBackGroundColorA AS BackGroundColorA,
               mal.wBackGroundColorB AS BackGroundColorB,
               mal.wForeGroundColor  AS ForeGroundColor
        FROM RollsMary.dbo.mAgentIdentity    AS mai
        INNER JOIN RollsMary.dbo.mAgentLabel AS mal
            ON mal.wLabelCode = mai.wType
               AND
               (
                   mal.wLabelCode <> 'EXP_BOSS_SPECIAL'
                   OR
                   (
                       mal.wLabelCode = 'EXP_BOSS_SPECIAL'
                       AND mal.wDepartmentCD = 'ROOM'
                   )
               )
        WHERE mai.wValue = 'Y'
              AND mai.wAgentCodeIn = @pAgentCodeIn
              AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' );
    END;

    -- 身份
    BEGIN
        INSERT INTO #sRtn
        (
            Category,
            LabelCode,
            SeqNo,
            LabelTitle,
            BackGroundColorA,
            BackGroundColorB,
            ForeGroundColor
        )
        SELECT 'OTHER',
               'AGENT_IDENTITY',
               999,
               agid.wTitle,
               '',
               '',
               ''
        FROM RollsMary.dbo.fnGetAgentIdentity(@pAgentCodeIn) AS fgai
        LEFT JOIN RollsMary.dbo.mLookUp                      AS agid
            ON agid.wType = 'AGENTIDENTITY'
               AND agid.wCode = fgai.wAgentIdentity;
    END;

    SELECT 
		   sr.Category,
		   sr.LabelCode,
           sr.SeqNo,
           sr.LabelTitle,
           sr.BackGroundColorA,
           sr.BackGroundColorB,
           sr.ForeGroundColor
    FROM #sRtn AS sr;

    DROP TABLE IF EXISTS #sRtn;
END;

GO
