SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE PROCEDURE [dbo].[spqGetIOUNotTranByHour]
 (
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14) = null,
	@pFAgentCode	NVARCHAR(20) = NULL,
	@pTAgentCode	NVARCHAR(20) = NULL,
	@pHour			NUMERIC(18,4) = NULL,
 	@pLineGrp		NVARCHAR(10) = NULL
 )
 AS
 BEGIN
	DECLARE @sDate DATETIME
	
	SET @sDate = DATEADD(HOUR,@pHour * -1 , GETDATE())
	
 	IF @pFAgentCode = ''
	BEGIN
		SET @pFAgentCode = (SELECT MIN(wAgentCode) FROM mAgent)
	END
	IF @pTAgentCode = ''
	BEGIN
		SET @pTAgentCode = (SELECT MAX(wAgentCode) FROM mAgent)
	END
 
	SELECT 
    	RowID,wAgentCode AS rAgentCode,wAgentCodeIn AS rAgentCodeIn,wCName AS rCName,wEName AS rEName,wSex AS rSex 
    FROM 
    	mAgent 
	WHERE 
    	wAgentCodeIn NOT IN (SELECT b.wAgentCodeIn  FROM vwIOUTran b WHERE  b.wCompNo =@pCompNo AND wCurDateTime > @sDate)
	AND 
    	wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode 
    AND
		((@pLineGrp = '' AND wAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo,@pCageCodeIn))) OR wLineGrp = @pLineGrp)
 END




GO
