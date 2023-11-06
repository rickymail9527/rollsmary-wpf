SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditWorkLog_ByRowID]
(
	/*		
		版面: 聯絡紀錄 - 信貸日誌 POPUP

		exec spq.GetCreditWorkLog_ByRowID 1

	*/
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 	
	@sRowID	    BIGINT = @pRowID
	
	/*
    DECLARE @sRtnLst TABLE
    (
		RowID					BIGINT,		
		CrtTimestamp			DATETIME2(7),
    	AgentCodeIn				VARCHAR(14),		
		RecDate					DATE,
		Remark					NVARCHAR(2000),
		RecStatus				CHAR(1),
		UpdBy					BIGINT,
		UpdByCName				NVARCHAR(30),
		UpdDT					DATETIME2(7)
        
	);
	SELECT * FROM @sRtnLst return
	--*/

	SELECT 
		cwl.RowID,
        cwl.CrtTimestamp,
        cwl.AgentCodeIn,
        cwl.RecDate,
        cwl.Remark,
        cwl.RecStatus,
        cwl.UpdBy,
		ISNULL(usr.wCName, N'') AS UpdByCName,
        cwl.UpdDT
	FROM dbo.CreditWorkLog cwl
	LEFT JOIN RollsMary.dbo.mUsr usr
		ON cwl.UpdBy = usr.RowID  
	WHERE cwl.RowID = @sRowID
	
END



GO
