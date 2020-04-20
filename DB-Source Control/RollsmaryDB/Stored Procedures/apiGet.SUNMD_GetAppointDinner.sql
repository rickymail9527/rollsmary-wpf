SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetAppointDinner] (@pRefRID AS BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE (
	   wAgentCodeIn	  VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wAgentCName		  NVARCHAR(30),
	   wAgentNickName	  NVARCHAR(40),
	   wMDBossCName	  NVARCHAR(30),
	   wMDBossNickName	  NVARCHAR(40),
	   wAgentType		  VARCHAR(1),
	   wTheme			  NVARCHAR(3000),
	   wRemark		  NVARCHAR(MAX),
	   wRefRIDUpdUsrId	  BIGINT,
	   wRefRIDUpdUsrCName NVARCHAR(30)
    );
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    SELECT TOP 1
	   esd.RowID,
	   esd.wAgentCodeIn,
	   esd.wTheme,
	   esd.wRemark,
	   esd.wStatus,
	   esd.wCurDateTime,
	   esd.wUpdBy,
	   esd.wUpdDt,
	   ect.RowID AS wRefRIDUpdUsrId
    INTO #sSpecifyDinner
    FROM dbo.eSpecifyDinner AS esd
    LEFT JOIN CRM.dbo.eContactTran AS ect ON ect.wCategoryCd LIKE '%13%'
									AND ect.wContactStatus = 'FINISHED'
									AND esd.wCurDateTime <= ect.wDateFrom
    LEFT JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wContactTranRid = ect.RowID
											  AND ectp.wAgentCodeIn = esd.wAgentCodeIn
    WHERE esd.RowID = @pRefRID
    ORDER BY ect.wDateFrom;


    SELECT
	   ma.wAgentCodeIn,
	   ma.wAgentCode_Display,
	   ma.wCName AS wAgentCName,
	   ma.wNickName AS wAgentNickName,
	   ISNULL(ma2.wCName, '') AS wMDBossCName,
	   ISNULL(ma2.wNickName, '') AS wMDBossNickName,
	   IIF(ma.wAgentType = 'AGENT', 'A', 'P') AS wAgentType,
	   esd.wTheme,
	   esd.wRemark,
	   ISNULL(esd.wRefRIDUpdUsrId, 0) AS wRefRIDUpdUsrId,
	   ISNULL(mu.wCName, '') AS wRefRIDUpdUsrCName
    FROM #sSpecifyDinner AS esd
    INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = esd.wAgentCodeIn
    LEFT JOIN dbo.mAgent AS ma2 ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
							AND ma2.wAuthIdentity = 'MDBOSS'
							AND ma2.wType = 'AUTH'
							AND ma2.wStatus = 'A'
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = esd.wRefRIDUpdUsrId;


    IF OBJECT_ID('tempdb..#sSpecifyDinner') IS NOT NULL
	   DROP TABLE #sSpecifyDinner;
END;

GO
