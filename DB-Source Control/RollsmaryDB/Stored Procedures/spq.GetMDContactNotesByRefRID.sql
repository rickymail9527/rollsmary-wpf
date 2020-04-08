SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDContactNotesByRefRID] (
    /*
	版面:	場面管理->客戶接待確認界面->MD駐場接觸
	Remark:
	exec [spq].[GetMDContactNotesByRefRID] 1000281124

*/

    @pRefRID BIGINT,
	@pRefTable VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

	--if exists(select * from sys.servers where name = N'RMDB-RLM-DB01' and [catalog] = 'Rollsmary') BEGIN
	--	exec [RMDB-RLM-DB01].[Rollsmary].[spq].[GetMDContactNotesByRollTranNo] @pRollTranNo
	--	Return;
	--END

    SELECT
	   md.RowID,
	   md.wRollTranNo,
	   md.wAgentType,
	   md.wContactRemark,
	   md.wOnSiteContactBy,
	   mu.wCName AS wOnSiteContactByCName,
	   md.wFollowBy,
	   mu2.wCName AS wFollowByCName,
	   md.wUpdBy,
	   mu3.wCName AS wUpdByCName,
	   md.wUpdDt,
	   md.wOnSiteRemark,
	   md.wAuthIdentity,
	   md.wMDAgentType 
    FROM dbo.eMDContactNotes AS md
    LEFT OUTER JOIN dbo.mUsr mu ON mu.RowID = md.wOnSiteContactBy
    LEFT OUTER JOIN dbo.mUsr mu2 ON mu2.RowID = md.wFollowBy
    LEFT OUTER JOIN dbo.mUsr mu3 ON mu3.RowID = md.wUpdBy
    WHERE md.wRefRID = @pRefRID
	AND md.wRefTable = @pRefTable
	;




END;












GO
