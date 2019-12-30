SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [apiGet].[SUNMD_GetVIPLiveOnSiteRollTranList_Label] 10,0,''

CREATE PROCEDURE [apiGet].[SUNMD_GetVIPLiveOnSiteRollTranList_Label] (
	
	@pCompNo INT = 0,
	@pUsrId BIGINT,
	@pRollTranNo VARCHAR(20)
	

)


AS
BEGIN
	SET NOCOUNT ON

	----DBML
 /*
	DECLARE @rtn TABLE (
		wAgentCodeIn VARCHAR(14), 
		wCode VARCHAR(14),
		wType VARCHAR(14), 
		wDeptCode_CRM VARCHAR(14),
		wLabelTitle NVARCHAR(20)

		)

	SELECT *
	FROM @rtn r

	RETURN
	--*/

	--select * from mDepartment
	CREATE TABLE #sVIPAgent (
		wAgentCodeIn VARCHAR(14)
	 );
	
	


	 CREATE TABLE #sRollTran (  
		wAgentCodeIn VARCHAR(14),
		wTranNo VARCHAR(14),
		wInDateTime DATETIME2(7),
		wOutDateTime DATETIME2(7),
		wCompNo INT,
		wRollingKey DECIMAL(22, 4),
		wCurrCode varchar(3),
		wStatus CHAR(1)
		
	 );

	INSERT INTO #sVIPAgent
	EXEC [spq].[GetAgentFollowByDeptCode] 'HOUSEKEEPER'



	INSERT INTO #sRollTran
		SELECT rt.wAgentCodeIn,
			rt.wTranNo,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCompNo,
			rt.wRollingKey,
			rt.wCurrCode,
			rt.wStatus
		FROM eRollTran rt
		INNER JOIN #sVIPAgent md
		ON md.wAgentCodeIN = rt.wAgentCodeIn
		WHERE 
				(
				rt.wCompNo = @pCompNo
				OR ISNULL(@pCompNo, 0) = 0
				)
			AND (
				rt.wTranNo = @pRollTranNo
				OR ISNULL(@pRollTranNo , '') = ''
				)
			--AND	(
			--	rt.wAgentCodeIn = @pAgentCodeIn
			--	OR ISNULL(@pAgentCodeIn, '') = ''
			--	)
			--AND (
			--	rt.wStatus = 'O'
			--	--OR rt.wOutDateTime >= @sCurDateTimeLess2Hr
			--	)
	--END	
		

	;WITH cteLabel AS (
			SELECT mal.wLabelCode,
			mal.wSeqNo,
			mal.wBackGroundColorA,
			mal.wBackGroundColorB,
			mal.wLabelTitle,
			mal.wForeGroundColor
			
		FROM dbo.mAgentLabel mal
		WHERE mal.wDepartmentCD IN ('SYSTEM', 'HOUSEKEEPER')
	)
	SELECT DISTINCT rt.wAgentCodeIn, dp.wCode, dp.wDeptCode_CRM, mai.wType, wLabelTitle
	FROM #sRollTran rt
	INNER JOIN dbo.mAgentIdentity mai
	ON rt.wAgentCodeIn = mai.wAgentCodeIn
	INNER JOIN cteLabel ll ON
	mai.wType = ll.wLabelCode
	INNER JOIN mDepartment dp
	ON dp.RowID = mai.wDeptRid
	AND mai.wValue = 'Y'
	AND (dp.wCode ='HOUSEKEEPER' OR dp.wCode = 'DEVELOP')
	

	
	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	DROP TABLE #sRollTran
	IF OBJECT_ID('tempdb..#sVIPAgent') IS NOT NULL
	DROP TABLE #sVIPAgent
END





GO
