SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUDialDtl]
    @pRowID BIGINT
AS
BEGIN
    --exec [spq].[GetIOUDialDtl] 137

    SET NOCOUNT ON
    
    SELECT eioudd.RowID
        ,eioudd.wRefRID
        ,eioudd.wAgentCodeIn
        ,eioudd.wKey
        ,eioudd.wStatus
        ,eioudd.wUpdBy
        ,eioudd.wUpdDt
        ,ISNULL(ma.wType,'') AS wType
		,ma.wAgentCode_Display
		,CASE WHEN eioudd.wAgentCodeIn = 'DEVELOP' THEN N'市場部'
		 WHEN eioudd.wAgentCodeIn = 'CREDIT' THEN N'信貸部'
		 ELSE ma.wCName END AS wAgentCName
    FROM dbo.eIOUDialDtl eioudd
    LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eioudd.wAgentCodeIn
    WHERE eioudd.wRefRID = @pRowID
END
GO
