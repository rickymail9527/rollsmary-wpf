CREATE PROCEDURE [spq].[GetRptAgentLock]
	/*
		版面:二次授權報表
		exec [spq].[GetRptAgentLock] 0 ,'20150101','20160101',''
	*/

	@pCompNo INT = 0,
	@pFDate DATETIME,
	@pTDate DATETIME,
	@pActionCode VARCHAR(30),
	@pLineGrp	NVARCHAR(20)	--20170505  R#30577 加上wLineGrp處理
AS
BEGIN	
	SET NOCOUNT ON;
	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pActionCode = ISNULL(@pActionCode, '');
	
	/*
	Declare @Result TABLE(
		wCompNo INT,
		wCompCName NVARCHAR(30),
		wActionCode VARCHAR(80),
		wTitle NVARCHAR(50),
		wUpdDt DATETIME2(7),
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wCName NVARCHAR(30),
		wUpdBy BIGINT,
		wAuthID BIGINT,
		wAuthCName NVARCHAR(30),
		wRemark NVARCHAR(100),
		wUpdByCName NVARCHAR(30),
		wAuthUsrId VARCHAR(15),
		wUpdUsrId VARCHAR(15)	
	)
	Select * from @Result 
	RETURN;
	*/
	
	CREATE TABLE #GetRptAgentLock_Result (
		wCompNo INT,
		wCompCName NVARCHAR(30),
		wActionCode VARCHAR(80),
		wTitle NVARCHAR(50),
		wUpdDt DATETIME2(7),
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wCName NVARCHAR(30),
		wUpdBy BIGINT,
		wAuthID BIGINT,
		wAuthCName NVARCHAR(30),
		wRemark NVARCHAR(100),
		wUpdByCName NVARCHAR(30),
		wAuthUsrId VARCHAR(15),
		wUpdUsrId VARCHAR(15)	
	)

	;WITH cteAgentLock AS (
		SELECT   al.wCompNo, mc.wCName AS wCompCName, al.wActionCode, lu.wTitle, al.wUpdDt, al.wAgentCodeIn, ag1.wAgentCode, ag1.wCName,ag1.wLineGrp,ag1.wViewGrp, al.wUpdBy, 
		usr1.wCName AS wUpdByCName, al.wAuthID, usr2.wCName AS wAuthCName, ISNULL(al.wRemark, '') AS wRemark, al.wHasIVR
		FROM	dbo.eAgentLock AS al LEFT OUTER JOIN
				dbo.mLookUp AS lu ON lu.wType = 'AgentLockType' AND lu.wCode = al.wActionCode LEFT OUTER JOIN
				dbo.mAgent AS ag1 ON al.wAgentCodeIn = ag1.wAgentCodeIn LEFT OUTER JOIN
				dbo.mUsr AS usr1 ON al.wUpdBy = usr1.RowID LEFT OUTER JOIN
				dbo.mUsr AS usr2 ON al.wAuthID = usr2.RowID LEFT OUTER JOIN
				dbo.mCompany AS mc ON al.wCompNo = mc.wCompNo
		WHERE    (al.wAuthID IS NOT NULL)
	
	)
	INSERT INTO #GetRptAgentLock_Result
	SELECT va.wCompNo,va.wCompCName,va.wActionCode,va.wTitle,
			va.wUpdDt,va. wAgentCodeIn,va.wAgentCode,va.wCName,va.wUpdBy,
			va.wAuthID,va.wAuthCName,va.wRemark,va.wUpdByCName, u1.wUsrId, u2.wUsrId
		--FROM dbo.vwAgentLock AS va
		FROM cteAgentLock AS va
		INNER JOIN mUsr u1 ON u1.RowID = va.wAuthID
		INNER JOIN mUsr u2 ON u2.RowID = va.wUpdBy
		WHERE (@pCompNo= 0 OR va.wCompNo = @pCompNo) AND
			(@pFDate IS NULL OR va.wUpdDt >= @pFDate) AND
			(@pTDate IS NULL OR va.wUpdDt <= @pTDate) AND
			(@pActionCode = '' OR va.wActionCode = @pActionCode)AND
            (@pLineGrp = '' OR va.wLineGrp = @pLineGrp OR va.wViewGrp = @pLineGrp)	--20170505  R#30577 加上wLineGrp處理

	IF @pActionCode = 'BYPASS_IVR'
	BEGIN

		;WITH cteAgentLock AS (
			SELECT   al.wCompNo, mc.wCName AS wCompCName, al.wActionCode, lu.wTitle, al.wUpdDt, al.wAgentCodeIn, ag1.wAgentCode, ag1.wCName,ag1.wLineGrp,ag1.wViewGrp, al.wUpdBy, 
			usr1.wCName AS wUpdByCName, al.wAuthID, usr2.wCName AS wAuthCName, ISNULL(al.wRemark, '') AS wRemark, al.wHasIVR
			FROM	dbo.eAgentLock AS al LEFT OUTER JOIN
					dbo.mLookUp AS lu ON lu.wType = 'AgentLockType' AND lu.wCode = al.wActionCode LEFT OUTER JOIN
					dbo.mAgent AS ag1 ON al.wAgentCodeIn = ag1.wAgentCodeIn LEFT OUTER JOIN
					dbo.mUsr AS usr1 ON al.wUpdBy = usr1.RowID LEFT OUTER JOIN
					dbo.mUsr AS usr2 ON al.wAuthID = usr2.RowID LEFT OUTER JOIN
					dbo.mCompany AS mc ON al.wCompNo = mc.wCompNo
			WHERE    (al.wAuthID IS NOT NULL)
		)
		INSERT INTO #GetRptAgentLock_Result
		SELECT va.wCompNo,va.wCompCName,'BYPASS_IVR' AS wActionCode,N'跳過電話認證' AS wTitle,
				va.wUpdDt,va. wAgentCodeIn,va.wAgentCode,va.wCName,va.wUpdBy,
				va.wAuthID,va.wAuthCName,va.wTitle AS wRemark,va.wUpdByCName, u1.wUsrId, u2.wUsrId
		--FROM dbo.vwAgentLock AS va
		FROM cteAgentLock AS va
		INNER JOIN mUsr u1 ON u1.RowID = va.wAuthID
		INNER JOIN mUsr u2 ON u2.RowID = va.wUpdBy
		WHERE (@pCompNo= 0 OR va.wCompNo = @pCompNo) AND
			(@pFDate IS NULL OR va.wUpdDt >= @pFDate) AND
			(@pTDate IS NULL OR va.wUpdDt <= @pTDate) AND
			(va.wHasIVR = 1 AND ISNULL(va.wAuthID,'') != '' )AND
            (@pLineGrp = '' OR va.wLineGrp = @pLineGrp OR va.wViewGrp = @pLineGrp)	--20170505  R#30577 加上wLineGrp處理
	END


	SELECT * FROM #GetRptAgentLock_Result
	ORDER BY wUpdDt DESC
    
	IF OBJECT_ID('tempdb..#GetRptAgentLock_Result') IS NOT NULL
	DROP TABLE #GetRptAgentLock_Result
END






GO


