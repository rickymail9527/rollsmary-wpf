
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================

CREATE PROCEDURE [CRMspq].[GetCRMLookUp]	
	/*
		exec CRMspq.GetCRMLookup 'RELATIONSHIP', 0
	*/
	 
	@pType varchar(15),	
	@pCode	varchar(36),
	@pRowID bigint=0,
	@pTitle nvarchar(50)='',
	@pActive varchar(1)='',
	@pLineGrp nvarchar(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	
	/**
		Date: 2016-08-09
		版面: 關係類別管理、證件類別管理、供應商管理、菜式類型管理、
		場館日誌類別管理、接收訊息方式管理、賭場卡類別管理、關係類別管理
        積分類型管理、約會議題類型管理、約會類別管理、證件簽發地管理、喜好類別選項設定、
		廳團管理、直升機票訂票地點管理
	*/
	
	
	SET NOCOUNT ON;

		--dbml
        --DECLARE @RtnResult TABLE
        --    (
        --      RowID BIGINT NOT NULL ,
        --      wType VARCHAR(15) NOT NULL ,
        --      wCode VARCHAR(36) NOT NULL ,
        --      wSeqNo SMALLINT NOT NULL ,
        --      wTitle NVARCHAR(50) NOT NULL ,
        --      wDescr NVARCHAR(500) NOT NULL ,
        --      wActive CHAR(1) NOT NULL ,
        --      wUpdBy BIGINT NOT NULL ,
        --      wUpdName NVARCHAR(40) NOT NULL ,
        --      wUpdCName NVARCHAR(30) NOT NULL ,
        --      wUpdDt DATETIME2(7) NOT NULL ,
        --      wUserLineGrp NVARCHAR(10) NOT NULL ,
        --      wParentCode VARCHAR(15) NOT NULL ,
        --      wCanEdit CHAR(1) NOT NULL ,
        --      wCanSelect CHAR(1) NOT NULL
        --    );

        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;


	SELECT	lp.RowID, 
			lp.wType, 
			lp.wCode, 
			lp.wSeqNo, 
			lp.wTitle, 
			lp.wDescr, 
			lp.wActive, 
			lp.wUpdBy,
			ISNULL(mu.wName,'') as wUpdName,  
			ISNULL(mu.wCName,'') as wUpdCName,  
			lp.wUpdDt, 
			lp.wUserLineGrp, 
			lp.wParentCode, 
			lp.wCanEdit, 
			lp.wCanSelect
	FROM 
		dbo.mCRMLookUp AS lp
	LEFT JOIN 
		dbo.mUsr AS mu ON lp.wUpdBy = mu.RowID
	WHERE 
		(ISNULL(@pType,'')='' OR lp.wType =@pType)
		and (isnull(@pRowID,0)=0 or lp.RowID =@pRowID)
		and (isnull(@pCode,'')='' or lp.wCode like '%'+@pCode +'%' )
		and (isnull(@pTitle,'')='' or lp.wTitle like '%'+@pTitle +'%' )
		and (isnull(@pActive,'')='' or lp.wActive =@pActive)
		and (isnull(@pLineGrp,'')='' or lp.wUserLineGrp =@pLineGrp)

END