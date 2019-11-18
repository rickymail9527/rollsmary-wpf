SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SupportTools_CheckAgentAuthAccount]
	@pAgentCodeIn VARCHAR(14),
	@pEffYearMth VARCHAR(6) = '',
	@pPreview CHAR(1) = '',
	@pRtn INT OUTPUT,
	@pErrMessage NVARCHAR(2000) OUTPUT
	AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	Create table #sTmpAgentAuthAcc (
		RowID BIGINT NOT NULL,
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wAgentCode NVARCHAR(20) NOT NULL,
		wCName NVARCHAR(30) NOT NULL,
		wType NVARCHAR(20) NOT NULL, 
		wUpLvlAgentCodeIn VARCHAR(14) NOT NULL
	);
	---------------------------------------------------------------------------------------
	DECLARE @sBase INT, @sAgentCodeIn varchar(14),
			@sSettleStartDateTime DATETIME2, @sSettleEndDateTime DATETIME2, @sSettleYear VARCHAR(4), @sSettleMth VARCHAR(2), @sSettleYearMth VARCHAR(6),
			@sRtn INT, @sErrMessage NVARCHAR(2000)

	Set @sBase = 10000;

	IF (@pAgentCodeIn != '') BEGIN
		SELECT @sAgentCodeIn=wAgentCodeIn 
		FROM dbo.mAgent ma WHERE wAgentCodeIn=@pAgentCodeIn AND ma.wType='AGENT'
	END
	
	--SELECT @sSettleStartDateTime = msp.wStartDateTime, @sSettleEndDateTime = msp.wEndDateTime,
	--@sSettleYear = msp.wYear, @sSettleMth = msp.wMonth  , @sSettleYearMth = msp.wYear + msp.wMonth
	--FROM dbo.eCompShift ecs
	--INNER JOIN dbo.mSettlePeriod msp 
	--ON msp.wCompNo = ecs.wCompNo
	--AND ecs.wDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	--WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0

	--SET @pEffYearMth = CASE WHEN ISNULL(@pEffYearMth,'') = '' THEN @sSettleYear + @sSettleMth ELSE @pEffYearMth END

	--DECLARE @sYear VARCHAR(4)
	--DECLARE @sMonth VARCHAR(2)

	--SELECT @sYear = LEFT(@pEffYearMth ,4)
	--SELECT @sMonth = RIGHT(@pEffYearMth, 2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pEffYearMth, '01'))

	---------------------------------------------------------------------------------------
	---- Checking
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn, '')
	IF (@sAgentCodeIn = '' OR　NOT EXISTS (SELECT 1 FROM dbo.mAgent ma WHERE ma.wAgentCodeIn=@sAgentCodeIn AND ma.wType = 'AGENT'))  BEGIN		
		SET @pRtn = 1
		SET @pErrMessage = 'Agent Not Found by AgentCodeIn : ' + @sAgentCodeIn
		RAISERROR (@pErrMessage, 11, 1);
		GOTO spExit;
	END

	---------------------------------------------------------------------------------------
	INSERT INTO #sTmpAgentAuthAcc
	SELECT ma.RowID, ma.wAgentCodeIn, ma.wAgentCode, ma.wCName, ma.wType, ma.wUpLvlAgentCodeIn
	FROM dbo.mAgent ma
	WHERE ma.wType = 'AUTH' AND ma.wUpLvlAgentCodeIn = @sAgentCodeIn AND ma.wStatus = 'A'
	--IF (@pCheckDnLv = 'Y')
	--BEGIN
	--	INSERT INTO #sTmpLevelList
	--	SELECT 
	--		vs.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old,
	--		--(CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END),
	--		a.wCName, vs.wLvlAgentCodeIn
	--	FROM
	--		dbo.fnGetLevelListWithFilter(null, @pEffYearMth, 'N', 'N','',@sAgentCodeIn,0,'N') vs 
	--		inner join dbo.mAgent a on a.wAgentCodeIn = vs.wAgentCodeIn
	--END
	--ELSE 
	--BEGIN
	--	INSERT INTO #sTmpLevelList
	--	SELECT 
	--		a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old,
	--		--(CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END),
	--		a.wCName, a.wUpLvlAgentCodeIn
	--	FROM 
	--		dbo.mAgent a
	--	Where a.wAgentCodeIn = @sAgentCodeIn
	--END

	--IF(SELECT COUNT(*) FROM #sTmpLevelList stll) > 1 BEGIN
	--	SET @pDnLine = 1
	--END
	--ELSE
	--BEGIN
	--	SET @pDnLine = 0
	--END
	
	--/*
	------------------------------------------------	
	IF(@pPreview = 'Y')
	BEGIN
		BEGIN TRY
		--SELECT * FROM #sAgentRec
		--SELECT * FROM #sAgentRec INNER JOIN #sTmpLevelList ON #sAgentRec.wAgentCodeIn = wLvlAgentCodeIn
			SELECT * FROM #sTmpAgentAuthAcc
		END TRY
		BEGIN CATCH
			IF ISNULL(@pRtn, 0) = 0 BEGIN
				SET @pRtn = 3
			END
			SET @pErrMessage = ERROR_MESSAGE()
			
			SELECT @pRtn, @pErrMessage
		END CATCH
	END


spExit:
	IF OBJECT_ID('tempdb..#sTmpAgentTelbAcc') IS NOT NULL 
	DROP TABLE #sTmpAgentTelbAcc

END

GO
