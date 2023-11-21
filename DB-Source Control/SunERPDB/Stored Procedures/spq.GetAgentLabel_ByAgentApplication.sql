SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLabel_ByAgentApplication]
(@pRowID AS BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sRtn TABLE
	(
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

    SELECT DISTINCT
           mal.wLabelCode        AS LabelCode,
           mal.wSeqNo            AS SeqNo,
           mal.wLabelTitle       AS LabelTitle,
           mal.wBackGroundColorA AS BackGroundColorA,
           mal.wBackGroundColorB AS BackGroundColorB,
           mal.wForeGroundColor  AS ForeGroundColor
    FROM RollsMary.dbo.mAgentIdentity    AS mai
    INNER JOIN dbo.AgentApplication      AS aa
        ON aa.AgentCodeIn = mai.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mDepartment  AS md
        ON md.RowID = mai.wDeptRid
    INNER JOIN RollsMary.dbo.mAgentLabel AS mal
        ON mal.wLabelCode = mai.wType
           AND
           (
               mal.wDepartmentCD = md.wCode
               OR mal.wDepartmentCD = 'SYSTEM'
           )
    WHERE mai.wValue = 'Y'
          AND aa.RowID = @pRowID
          AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' );
END;

GO
