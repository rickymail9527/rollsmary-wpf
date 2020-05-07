SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlNotice_ByNoticeGrp]
(
	/*		
		版面: SUN APP 通報審批

		exec spq.GetCreditControlNotice_ByNoticeGrp '=bw5Rh'

	*/
	@pNoticeGrp			VARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 	
	@sNoticeGrp	    varchar(10) = @pNoticeGrp
	/*
    DECLARE @sRtnLst TABLE
    (
		RowID					BIGINT,
		CompNo					INT, 
		CageCodeIn				VARCHAR(14), 
		CrtTimestamp			DATETIME2(7),
    	AgentCodeIn				VARCHAR(14),
		NoticeGrp				VARCHAR(10),
        Notice					nvarchar(max), -- 通報紀錄
		NoticeDate				DATE,	-- 日期
		ApprovalRemark			NVARCHAR(1000), -- 核批備註
		ApprovalStatus			CHAR(1), -- 審批狀態
		ApprovedBy				BIGINT,
		ApproByCName			nvarchar(30), -- 審批人
		UpdBy					BIGINT,
		UpdByCName				nvarchar(30), -- 經手人
		UpdDT					DATETIME2(7),
		RecordCount			INT
        
	);
	SELECT * FROM @sRtnLst return
	--*/

		SELECT 
			ccn.RowID,
			ccn.CompNo,
			ccn.CageCodeIn,
			ccn.CrtTimestamp,
			ccn.AgentCodeIn,          
			ccn.NoticeGrp,
			ccn.Notice,
			ccn.NoticeDate,
			ccn.ApprovalRemark,
			ccn.ApprovalStatus,
			ccn.ApprovedBy,
			usr2.wCName AS ApproByCName,
			ccn.UpdBy,
			usr.wCName AS UpdByCName,
			ccn.UpdDT	   
		FROM dbo.CreditControlNotice ccn
		INNER JOIN RollsMary.dbo.mUsr usr
			ON ccn.UpdBy = usr.RowID  
		INNER JOIN RollsMary.dbo.musr usr2
			ON ccn.ApprovedBy = usr2.RowID 
		WHERE @sNoticeGrp = ccn.NoticeGrp
	
END



GO
