


CREATE PROCEDURE [CRMspq].[GetWorkDiary]
    (
      @pDeptRID VARCHAR(20) ,
      @pLineGrp VARCHAR(1)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	--dbml
        --DECLARE @RtnResult TABLE
        --    (
        --      RowId BIGINT NOT NULL ,
        --      wDepartmentRID BIGINT NOT NULL ,
        --      wCompNo INT NOT NULL ,
        --      wParentRID BIGINT NOT NULL ,
        --      wChildRID BIGINT NOT NULL ,
        --      wAgentCodeIn VARCHAR(14) NOT NULL ,
        --      wRefNo VARCHAR(10) NOT NULL ,
        --      wDate DATETIME2(7) NOT NULL ,
        --      wBusinessContent NVARCHAR(100) NOT NULL ,
        --      wBusinessContentDescription NVARCHAR(400) NOT NULL ,
        --      wDescription NVARCHAR(400) NOT NULL ,
        --      wResident CHAR(1) NOT NULL
		--		wUpdBy	BIGINT	NOT NULL
		--		wUpdDt	DATETIME2(7)  NOT NULL
		--		wStatus	CHAR(1)	NOT NULL
        --    );

        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;


    -- Insert statements for procedure here
        SELECT  mcwd.RowID,
		mcwd.wDepartmentRID,
		md.wCode  AS wDeptCode,
		md.wCName AS wDeptCName,
		mcwd.wCompNo,
		mc.wCName AS wCompCName,
		mc.wEName AS wCompEName,
		mcwd.wParentRID,
		Parent.wCName AS wParentCName,
		Parent.wEName AS wParentEName,
		mcwd.wChildRID,
		Child.wCName AS wChildCName,
		Child.wEName AS wChildEName,
		mcwd.wAgentCodeIn,
		ma.wCName AS wAgentCName,
		mcwd.wRefNo,
		mcwd.wDate,
		mcwd.wBusinessContent,
		mcwd.wBusinessContentDescription,
		mcwd.wDescription,
		mcwd.wResident,
		mcwd.wUpdBy,
		mu.wCName AS wUpdByCName,
		mcwd.wUpdDt,
		mcwd.wStatus
        FROM dbo.mCRMWorkDiary mcwd
		LEFT JOIN dbo.mDepartment md ON md.RowID = mcwd.wDepartmentRID
		LEFT JOIN dbo.mCompany mc ON mc.wCompNo = mcwd.wCompNo
		LEFT JOIN dbo.mCRMParentChild Parent ON Parent.RowID = mcwd.wParentRID
		LEFT JOIN dbo.mCRMParentChild Child ON Child.RowID = mcwd.wChildRID
		LEFT JOIN dbo.mAgent ma ON ma.RowID = CAST(mcwd.wAgentCodeIn AS BIGINT)
		LEFT JOIN dbo.mUsr mu ON mu.RowID = mcwd.wUpdBy
		WHERE 
			md.wActive='A' AND (@pLineGrp='' or md.wUserLineGrp=@pLineGrp)
			AND mc.wStatus='A'
			AND Parent.wType = 'DAILYTASK' AND Parent.wStatus = 'A' AND Parent.wParentRID=0 
			AND Child.wType = 'DAILYTASK' AND Child.wStatus = 'A' AND Child.wParentRID = mcwd.wParentRID
			AND ma.wStatus = 'A' AND (@pLineGrp='' or ma.wLineGrp=@pLineGrp)
			AND mu.wStatus = 'ACTIVE' 
			AND (@pDeptRID = '' OR mcwd.wDepartmentRID = @pDeptRID);
    END;