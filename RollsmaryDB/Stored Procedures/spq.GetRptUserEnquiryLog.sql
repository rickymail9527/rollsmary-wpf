SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	用戶監察表
*/
CREATE PROCEDURE [spq].[GetRptUserEnquiryLog]
/*
	版面: 用戶監察表

	exec [spq].[GetRptUserEnquiryLog] '',null,null,'','',''
*/
	@pAgentCodeIn VARCHAR(14) , 
	@pFDate DATETIME = NULL , 
	@pTDate DATETIME = NULL, 
	@pUsrID VARCHAR(15) , 
	@pUsrName NVARCHAR(30) ,
	@pLineGrp NVARCHAR(10)		--20170504  R#30577 加上wLineGrp處理
AS
BEGIN
	DECLARE
	@sDbName AS 		VARCHAR(100),
	@sSql AS			NVARCHAR(MAX)
    
	SELECT @sDbName = db_name();

	SET NOCOUNT ON;
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pUsrID = ISNULL(@pUsrID,'');
	SET @pUsrName = ISNULL(@pUsrName,'');

	--SELECT ve.RowID,ve.wRecordType,ve.wComputerName,ve.wAgentCodeIn,ve.wPageName,ve.wDeptName,
	--		ve.wAction,ve.wImgType,ve.wDateTime,ve.wAgentCode,ve.wAgentCode_Display,ve.wUsrId,
	--		ve.wAgentName,ve.wUsrName,ve.wCompName,ve.wDept,ve.wLineGrp,ve.wMacAddress,ve.wActionDesc
	--FROM dbo.vwUserEnquiryLog AS ve	
	--WHERE (@pAgentCodeIn = '' OR ve.wAgentCodeIn = @pAgentCodeIn) AND
	--	  (@pFDate IS NULL OR ve.wDateTime >= @pFDate) AND
	--	  (@pTDate IS NULL OR ve.wDateTime <= @pTDate) AND
	--	  (@pUsrID = '' OR ve.wUsrID = @pUsrID) AND
	--	  (@pUsrName = '' OR ve.wUsrName = @pUsrName)

	--;WITH cteUserEnquiryLog AS (
	--	SELECT RowID, wRecordType, wComputerName, wAgentCodeIn, wPageName, wMacAddress, wActionDesc, wUserRID, wCompNo, wAction,
	--	wDateTime, wImgType
	--	FROM [RollsMary_Sync].dbo.eUserEnquiryLog AS euel WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wRecordType, wComputerName, wAgentCodeIn, wPageName, wMacAddress, wActionDesc, wUserRID, wCompNo, wAction,
	--	wDateTime, wImgType 
	--	FROM arch.vwUserEnquiryLog AS vuel WITH (nolock)
	--)
	--SELECT        ERL.RowID, ERL.wRecordType, ERL.wComputerName, ERL.wAgentCodeIn, ISNULL(ml_t.wTitle,ERL.wPageName) AS wPageName, ISNULL(ml_a.wTitle,ERL.wAction) AS wAction, ERL.wImgType, ERL.wDateTime, MA.wAgentCode, 
 --                   MA.wAgentCode_Display, MA.wCName AS wAgentName, MU.wCName AS wUsrName, MC.wCName AS wCompName, MU.wDept, MU.wUsrId, 
 --                   ML.wTitle AS wDeptName, MU.wLineGrp, ERL.wMacAddress, ERL.wActionDesc
	--FROM            cteUserEnquiryLog AS ERL LEFT OUTER JOIN
	--				dbo.mAgent AS MA ON ERL.wAgentCodeIn = MA.wAgentCodeIn LEFT OUTER JOIN
	--				dbo.mUsr AS MU ON ERL.wUserRID = MU.RowID LEFT OUTER JOIN
	--				dbo.mCompany AS MC ON ERL.wCompNo = MC.wCompNo LEFT OUTER JOIN
	--				dbo.mLookUp AS ML ON MU.wDept = ML.wCode AND ML.wUserLineGrp = MU.wLineGrp LEFT JOIN
	--				dbo.mLookUp AS ml_t ON ERL.wPageName = ml_t.wCode AND ml_t.wType = 'UserEnquiryType' LEFT JOIN
	--				dbo.mLookUp AS ml_a ON ERL.wAction = ml_a.wCode AND ml_a.wType = 'UserAction'
	--WHERE (@pAgentCodeIn = '' OR ERL.wAgentCodeIn = @pAgentCodeIn) AND
	--	  (@pFDate IS NULL OR ERL.wDateTime >= @pFDate) AND
	--	  (@pTDate IS NULL OR ERL.wDateTime <= @pTDate) AND
	--	  (@pUsrID = '' OR MU.wUsrID = @pUsrID) AND
	--	  (@pUsrName = '' OR MU.wCName = @pUsrName) AND 
	--	  (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp) --20170504  R#30577 加上wLineGrp處理

	SET @sSql = '
	;WITH cteUserEnquiryLog AS (
		SELECT RowID, wRecordType, wComputerName, wAgentCodeIn, wPageName, wMacAddress, wActionDesc, wUserRID, wCompNo, wAction,
		wDateTime, wImgType
		FROM ' + @sDbName + '_Sync.dbo.eUserEnquiryLog AS euel WITH (nolock)
	)
	SELECT        ERL.RowID, ERL.wRecordType, ERL.wComputerName, ERL.wAgentCodeIn, ISNULL(ml_t.wTitle, ERL.wPageName) AS wPageName, ISNULL(ml_a.wTitle,ERL.wAction) AS wAction, ERL.wImgType, ERL.wDateTime, MA.wAgentCode, 
                    MA.wAgentCode_Display, MA.wCName AS wAgentName, MU.wCName AS wUsrName, MC.wCName AS wCompName, MU.wDept, MU.wUsrId, 
                    ML.wTitle AS wDeptName, MU.wLineGrp, ERL.wMacAddress, ERL.wActionDesc
	FROM            cteUserEnquiryLog AS ERL LEFT OUTER JOIN
					dbo.mAgent AS MA ON ERL.wAgentCodeIn = MA.wAgentCodeIn LEFT OUTER JOIN
					dbo.mUsr AS MU ON ERL.wUserRID = MU.RowID LEFT OUTER JOIN
					dbo.mCompany AS MC ON ERL.wCompNo = MC.wCompNo LEFT OUTER JOIN
					dbo.mLookUp AS ML ON MU.wDept = ML.wCode AND ML.wUserLineGrp = MU.wLineGrp LEFT JOIN
					dbo.mLookUp AS ml_t ON ERL.wPageName = ml_t.wCode AND ml_t.wType = ''UserEnquiryType'' LEFT JOIN
					dbo.mLookUp AS ml_a ON ERL.wAction = ml_a.wCode AND ml_a.wType = ''UserAction''
	WHERE (''' + @pAgentCodeIn + ''' = '''' OR ERL.wAgentCodeIn = ''' + @pAgentCodeIn + ''') AND
		  (''' + ISNULL(CONVERT(VARCHAR(MAX),@pFDate,121),'') + ''' = '''' OR ERL.wDateTime >= ''' + ISNULL(CONVERT(VARCHAR(MAX),@pFDate,121),'') + ''') AND
		  (''' + ISNULL(CONVERT(VARCHAR(MAX),@pTDate,121),'') + ''' = '''' OR ERL.wDateTime <= ''' + ISNULL(CONVERT(VARCHAR(MAX),@pTDate,121),'') + ''') AND
		  (''' + @pUsrID + ''' = '''' OR MU.wUsrID = ''' + @pUsrID + ''') AND
		  (''' + @pUsrName + ''' = '''' OR MU.wCName = ''' + @pUsrName + ''') AND 
		  (''' + @pLineGrp + ''' = '''' OR ma.wLineGrp = ''' + @pLineGrp + ''' OR ma.wViewGrp = ''' + @pLineGrp + ''')
	'
	EXEC (@sSql)
END



GO
