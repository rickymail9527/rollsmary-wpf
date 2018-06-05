SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CRMspq].[GetAgentComment]
	@pAgentCodeIn	VARCHAR(14),
	@pType			VARCHAR(10), -- A: ALL, R: Request,	C: COMPLAINT
	@pLangCode		VARCHAR(10),
	@pDateFrom		DATETIME2,
	@pDateTo		DATETIME2,
	@pLocation		VARCHAR(20),
	@pCompNo		INT,
	@pErrCode		INT output,
	@pErrMsg		VARCHAR(200) output
AS
BEGIN

SET NOCOUNT ON;

	select 
	c.wTranDt wDate, c.wTranDt wTime, c.wType,typemlu.wTitle wTypeDesc ,
	c.wComplaintStatus, comStatusmlu.wTitle wComplaintStatusDesc ,wContent ,c.wCrtDt, c.wCrtBy,  uCrt.wCName wCrtCName,
	c.wUpdDt, c.wUpdBy, uUpd.wCName wUpdCName 
from CRM.dbo.eComplaint c
LEFT JOIN CRM.dbo.mLookUp typemlu on typemlu.wType = 'COMPLAINT_TYPE'
	 and c.wType = typemlu.wCode and typemlu.wLangCd = @pLangCode
LEFT JOIN CRM.dbo.mLookUp comStatusmlu on comStatusmlu.wType = 'COMPLAINT_STATUS' 
	and c.wComplaintStatus = comStatusmlu.wCode and comStatusmlu.wLangCd = @pLangCode
LEFT JOIN
	dbo.mUsr uCrt ON c.wCrtBy = uCrt.RowID
LEFT JOIN
	dbo.mUsr uUpd ON c.wUpdBy = uUpd.RowID
WHERE
		c.wAgentCodeIn = @pAgentCodeIn
	AND
		(@pType = 'A' OR c.wType = @pType)
	AND
		(c.wTranDt between @pDateFrom and @pDateTo)
	AND
		(c.wComplainCompNo = @pCompNo OR @pCompNo = 0)
	AND
		(c.wComplainLocation = @pLocation OR @pLocation = '')
	AND
		c.wStatus = 'A'
END
GO
