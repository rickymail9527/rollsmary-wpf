SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentTranLog] (
    /*
		exec [spq].[GetSMSAgentTranLog] '10000000012459'
	
	*/
    @pRowID   BIGINT  = '',
    @pIsUsrId CHAR(1) = 'N'
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
	   etl.wOperation,
	   etl.wDataCode,
	   ma.wAgentCodeIn,
	   ma.wAgentCode_Old,
	   ma.wCName AS wAgentCName,
	   CASE @pIsUsrId WHEN 'Y' THEN usr.wUsrId ELSE usr.wCName END AS wUpdBy,
	   CASE @pIsUsrId WHEN 'Y' THEN auth.wUsrId ELSE auth.wCName END AS wAuthBy,
	   mclg.wLineGrpCompCName AS wCompCName,
	   ISNULL(usr.wLineGrp, '') AS wLineGrp,
	   CASE WHEN ISNULL(usr.wLineGrp, '') = '' THEN 'N' ELSE 'Y' END AS wIsOtherLineGrp,
	   etl.wLogDesc,
	   ISNULL(etl.wUpdDt, '') AS wUpdDt
    FROM dbo.eTranLog AS etl
    INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = etl.wAgentCodeIn
    LEFT JOIN dbo.mUsr AS usr ON usr.RowID = etl.wUpdBy
    LEFT JOIN dbo.mUsr AS auth ON auth.RowID = etl.wAuthBy
    LEFT JOIN dbo.mCompanyLineGrp AS mclg ON mclg.wCompNo = etl.wCompNo
									AND mclg.wCageCodeIn = etl.wCageCodeIn
									AND mclg.wExpireYearMth = ''
									AND mclg.wHaveCounter = 1
									AND mclg.wLineGrp = ''
    WHERE etl.RowID = @pRowID;
END;





GO
