SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentLatestCreditApplication]
(   
	@pSubRecType VARCHAR(30),
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;	DECLARE @sRtn TABLE
	(
		RowID             BIGINT,
		AppRID            BIGINT,
		SubRecType        VARCHAR(30),
		CanBeCancelled    INT,
		CanBeReviewed     INT,
		CanBeApproved     INT,
		CanBeResubmitted  INT,
		CreditTranRID     BIGINT,
		RefNo             VARCHAR(30),
		CreatedBy         BIGINT,
		CreatedByUsrID    VARCHAR(15),
		CreatedByName     NVARCHAR(118),
		AgentCodeIn       VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName        NVARCHAR(50),
		AgentEName        NVARCHAR(40),
		AgentNickName     NVARCHAR(40),
		RecStatus         CHAR(1),
		DtlRIDList        NVARCHAR(4000),
		MainTypeList      VARCHAR(8000),
		SubTypeList       VARCHAR(8000),
		CreditExpiryDate  DATE,
		AppliedAmt        DECIMAL(18, 4),
		CurrCode          VARCHAR(3),
		AppliedReason     NVARCHAR(MAX),
		ExaminedReason    NVARCHAR(MAX),
		ExaminedDt        DATETIME2(7),
		ExaminedBy        BIGINT,
		ExaminerName      NVARCHAR(30),
		DeptRemark        NVARCHAR(MAX),
		DeptDt            DATETIME2(7),
		DeptBy            BIGINT,
		DeptName          NVARCHAR(30),
		CrtTimestamp      DATETIME2(7),
		UpdDt             DATETIME2(7),
		UpdBy             BIGINT,
		UpdByName         NVARCHAR(30),
		AppliedBy         BIGINT,
		AppliedByUsrID    VARCHAR(15),
		AppliedByName     NVARCHAR(30),
		AppliedDt         DATETIME2(7),
		NoticeGrp         VARCHAR(10),
		AgentIdentityStr  NVARCHAR(50)
	);

	DECLARE @sRowID BIGINT;
	SELECT TOP 1 @sRowID = RowID FROM dbo.AgentApplication WHERE AgentCodeIn = @pAgentCodeIn AND RecStatus = 'M' AND SubRecType = @pSubRecType ORDER BY UpdDt desc;

	INSERT INTO @sRtn
	EXEC apiGet.SUN_GetCreditApplication @pRowID = @sRowID, -- bigint
	                                      @pUserID = NULL; -- bigint

	SELECT sr.RowID,
		   sr.AppRID,
		   sr.SubRecType,
		   sr.CanBeCancelled,
		   sr.CanBeReviewed,
		   sr.CanBeApproved,
		   sr.CanBeResubmitted,
		   sr.CreditTranRID,
		   sr.RefNo,
		   sr.CreatedBy,
		   sr.CreatedByUsrID,
		   sr.CreatedByName,
		   sr.AgentCodeIn,
		   sr.AgentCode_Display,
		   sr.AgentCName,
		   sr.AgentEName,
		   sr.AgentNickName,
		   sr.RecStatus,
		   sr.DtlRIDList,
		   sr.MainTypeList,
		   sr.SubTypeList,
		   sr.CreditExpiryDate,
		   sr.AppliedAmt,
		   sr.CurrCode,
		   sr.AppliedReason,
		   sr.ExaminedReason,
		   sr.ExaminedDt,
		   sr.ExaminedBy,
		   sr.ExaminerName,
		   sr.DeptRemark,
		   sr.DeptDt,
		   sr.DeptBy,
		   sr.DeptName,
		   sr.CrtTimestamp,
		   sr.UpdDt,
		   sr.UpdBy,
		   sr.UpdByName,
		   sr.AppliedBy,
		   sr.AppliedByUsrID,
		   sr.AppliedByName,
		   sr.AppliedDt,
		   sr.NoticeGrp
	FROM @sRtn AS sr;

END;
GO
