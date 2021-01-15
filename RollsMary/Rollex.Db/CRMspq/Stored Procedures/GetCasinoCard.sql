
CREATE PROCEDURE [CRMspq].[GetCasinoCard]
	-- exec CRMspq.GetCasinoCard 0, '',''
	(
		@pRowID BIGINT = 0,
		@pAgentCodeIn varchar(14)='',
		@pStatus varchar(1)='',
		@pLineGrp nvarchar(10)=''		
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	SELECT
	    m.RowID, 
		m.wAgentCodeIn,
		a.wAgentCode,
		a.wAgentCode_Old,
		a.wAgentCode_Display,
		a.wCName as wAgentCName,
		a.wEName as wAgentEName,
		m.wType, 
		t.wTitle as wTypeName,
		m.wRefRID,
		(case 
			when m.wType='CUST' then 
				cust.wCustCName 
			when m.wType='AUTH' then 
				auth.wCName +' - '+ isnull(luAuthId.wTitle,'')
			else '' 
		end) as wRefName,
		m.wCardTypeRID,
		l.wTitle as wCardTypeName,
		m.wCardNo, 		
		m.wRemark, 
		m.wStatus, 
		m.wLineGrp,
		m.wUpdBy, 
		m.wUpdDt, 
		u.wCName AS wUpdName		
	FROM 
		dbo.mCRMCasinoCard m
	INNER JOIN
		dbo.mAgent a on a.wAgentCodeIn=m.wAgentCodeIn
	LEFT JOIN
		dbo.mCustomer cust on cust.RowID=m.wRefRID and m.wType='CUST'
	LEFT JOIN
		dbo.mAgent auth on auth.wAgentCodeIn=m.wRefRID and m.wType='AUTH' and auth.wType='AUTH'
	LEFT JOIN 
		dbo.mUsr u ON u.RowID=m.wUpdBy 	
	LEFT JOIN 
		dbo.mCRMLookUp l on l.RowID=m.wCardTypeRID
	LEFT JOIN 
		dbo.mLookUp t on t.wCode=m.wType and t.wType='CRM_CARD_FOR'
	LEFT JOIN mLookUp luAuthId with (nolock)
		ON auth.wAuthIdentity = luAuthId.wCode
			AND luAuthId.wType = 'ACCT_AUTHTYPE'
			AND luAuthId.wActive = 'Y'
			and auth.wType='AUTH'
	WHERE 
		(m.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)		
		AND (ISNULL(@pLineGrp, '')='' or m.wLineGrp=@pLineGrp)		
		AND a.wType='AGENT'
		AND (a.wAgentCodeIn=@pAgentCodeIn or isnull(@pAgentCodeIn,'')='')
		AND	(a.wStatus =@pStatus or isnull(@pStatus,'')='')
	ORDER BY 
		m.wUpdDt desc

END