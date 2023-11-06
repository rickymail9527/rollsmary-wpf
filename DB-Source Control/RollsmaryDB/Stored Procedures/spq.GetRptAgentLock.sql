SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentLock]
	/*
		版面:二次授權報表
		exec [spq].[GetRptAgentLock] 0 ,'20150101','20210101','',''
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchAgentLock VARCHAR(1);

		SET @sTable = 'eAgentLock';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchAgentLock OUTPUT;	--varchar(1)
	
	/*
	Declare @Result TABLE(
		wCompNo INT,
		wCompCName NVARCHAR(30),
		wActionCode VARCHAR(80),
		wTitle NVARCHAR(50),
		wUpdDt DATETIME2(7),
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wCName NVARCHAR(50),
		wUpdBy BIGINT,
		wAuthID BIGINT,
		wAuthCName NVARCHAR(30),
		wSkipAuthCName NVARCHAR(30),
		wRemark NVARCHAR(100),
		wUpdByCName NVARCHAR(30),
		wAuthUsrId VARCHAR(15),
		wSkipAuthUsrId VARCHAR(15),
		wUpdUsrId VARCHAR(15)	
	)
	Select * from @Result 
	RETURN;
	--*/
	
	CREATE TABLE #GetRptAgentLock_Result (
		wCompNo INT,
		wCompCName NVARCHAR(30),
		wActionCode VARCHAR(80),
		wTitle NVARCHAR(50),
		wUpdDt DATETIME2(7),
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wCName NVARCHAR(50),
		wUpdBy BIGINT,
		wAuthID BIGINT,
		wAuthCName NVARCHAR(30),
		wSkipAuthCName NVARCHAR(30),
		wRemark NVARCHAR(100),
		wUpdByCName NVARCHAR(30),
		wAuthUsrId VARCHAR(15),
		wSkipAuthUsrId VARCHAR(15),
		wUpdUsrId VARCHAR(15)	
	);

	;WITH cteAllAgentLock AS (
	   SELECT  
		  eal.wCompNo,
		  eal.wAuthID,
		  eal.wFinalAuthID,
		  eal.wActionCode,
		  eal.wUpdDt,
		  eal.wAgentCodeIn,
		  eal.wUpdBy,
		  eal.wRemark,
		  eal.wHasIVR
	   FROM dbo.eAgentLock AS eal
	   WHERE
			(eal.wFinalAuthID IS NOT NULL) AND
			(@pCompNo = 0 OR eal.wCompNo = @pCompNo) AND
			(@pFDate IS NULL OR eal.wUpdDt >= @pFDate) AND
			(@pTDate IS NULL OR eal.wUpdDt <= @pTDate) AND
			((@pActionCode = '' OR eal.wActionCode = @pActionCode) OR 
			(@pActionCode='BYPASS_IVR' AND eal.wHasIVR = 1 AND ISNULL(eal.wAuthID,'') != ''))
	   UNION ALL
	   SELECT  
		  val.wCompNo,
		  val.wAuthID,
		  val.wFinalAuthID,		  
		  val.wActionCode,
		  val.wUpdDt,
		  val.wAgentCodeIn,
		  val.wUpdBy,
		  val.wRemark,
		  val.wHasIVR
	   FROM arch.vwAgentLock AS val
	   WHERE
			@sUseArchAgentLock = 'Y' AND
			(val.wFinalAuthID IS NOT NULL) AND 
			(@pCompNo= 0 OR val.wCompNo = @pCompNo) AND
			(@pFDate IS NULL OR val.wUpdDt >= @pFDate) AND
			(@pTDate IS NULL OR val.wUpdDt <= @pTDate) AND
			(@pActionCode = '' OR val.wActionCode = @pActionCode OR
				(@pActionCode='BYPASS_IVR' AND val.wHasIVR = 1 AND ISNULL(val.wAuthID,'') != '')
			)
	),
	cteAgentLock AS (
		SELECT  al.wCompNo, 
				mc.wCName AS wCompCName, 
				al.wActionCode, 
				lu.wTitle, 
				al.wUpdDt,
				al.wAgentCodeIn, 
				ag1.wAgentCode, 
				ag1.wCName, 
				ag1.wLineGrp, 
				ag1.wViewGrp, 
				al.wUpdBy, 
				usr1.wCName AS wUpdByCName, 
				usr1.wUsrId as wUpdUsrId, 
				al.wFinalAuthID, 
				usr2.wCName AS wAuthCName, 
				usr2.wUsrId as wAuthUsrId,
				(CASE WHEN al.wHasIVR = 1 THEN usrskip.wCName ELSE '' END) AS wSkipAuthCName, 
				(CASE WHEN al.wHasIVR = 1 THEN usrskip.wUsrId ELSE '' END) as wSkipAuthUsrId,
				(CASE WHEN al.wActionCode = 'TRANSFERCENTRE_UPDATE' THEN '' ELSE ISNULL(al.wRemark, '') END) AS wRemark, 
				al.wHasIVR
		FROM	cteAllAgentLock AS al LEFT OUTER JOIN
				dbo.mLookUp AS lu ON lu.wType = 'AgentLockType' AND lu.wCode = al.wActionCode LEFT OUTER JOIN
				dbo.mAgent AS ag1 ON al.wAgentCodeIn = ag1.wAgentCodeIn LEFT OUTER JOIN
				dbo.mUsr AS usr1 ON al.wUpdBy = usr1.RowID LEFT OUTER JOIN
				dbo.mUsr AS usr2 ON al.wFinalAuthID = usr2.RowID LEFT OUTER JOIN
				dbo.mUsr AS usrskip ON al.wAuthID = usrskip.RowID LEFT OUTER JOIN
				dbo.mCompany AS mc ON al.wCompNo = mc.wCompNo
		WHERE (@pLineGrp = '' OR ag1.wLineGrp = @pLineGrp OR ag1.wViewGrp = @pLineGrp)	--20170505  R#30577 加上wLineGrp處理			
	)
	INSERT INTO #GetRptAgentLock_Result
		(
			wCompNo,
			wCompCName,
			wActionCode,
			wTitle,
			wUpdDt,
			wAgentCodeIn,
			wAgentCode,
			wCName,
			wUpdBy,
			wAuthID,
			wAuthCName,
			wSkipAuthCName,
			wRemark,
			wUpdByCName,
			wAuthUsrId,
			wSkipAuthUsrId,
			wUpdUsrId
		)
		SELECT va.wCompNo, 
				va.wCompCName, 
				va.wActionCode, 
				va.wTitle,
				va.wUpdDt, 
				va.wAgentCodeIn, 
				va.wAgentCode, 
				va.wCName, 
				va.wUpdBy,
				ISNULL(va.wFinalAuthID,''), 
				ISNULL(va.wAuthCName,''), 
				ISNULL(va.wSkipAuthCName,''), 
				va.wRemark,	
				ISNULL(va.wUpdByCName,''), 
				ISNULL(va.wAuthUsrId,''),
				ISNULL(va.wSkipAuthUsrId,''),
				ISNULL(va.wUpdUsrId,'')
			FROM cteAgentLock AS va

	-------------------------------------------------
	SELECT * FROM #GetRptAgentLock_Result
	ORDER BY wUpdDt DESC
    
	IF OBJECT_ID('tempdb..#GetRptAgentLock_Result') IS NOT NULL
	   DROP TABLE #GetRptAgentLock_Result;

END





GO
