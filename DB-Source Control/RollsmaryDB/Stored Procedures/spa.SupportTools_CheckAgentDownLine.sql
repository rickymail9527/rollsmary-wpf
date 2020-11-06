SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SupportTools_CheckAgentDownLine]
 /*
  版面： 系統支援工具 -->停用戶口
  2020-06-23_10:55:00 Fix  系統支援工具Bug 假設A係B既下線，A己經停用左，而家要停用埋B，工具會提示有下線不能停用
  */
	@pAgentCodeIn varchar(14),
	@pEffYearMth VARCHAR(6) = '',
	@pCheckDnLv CHAR(1) = '',
	@pPreview CHAR(1) = '',
	----@pUpdBy BIGINT
	@pDnLine VARCHAR(1) OUTPUT,
	@pRtn int output,
	@pErrMessage nvarchar(2000) OUTPUT

/*
  DECLARE @pDnLine VARCHAR(1) = 'Y', @pRtn INT, @pErrMessage NVARCHAR(2000);
EXEC spa.SupportTools_CheckAgentDownLine @pAgentCodeIn='8000011083', -- varchar(14)
    @pEffYearMth='202006', -- varchar(6)
    @pCheckDnLv='Y', -- char(1)
    @pPreview='Y', -- char(1)
    @pDnLine=@pDnLine OUTPUT, -- varchar(1)
    @pRtn=@pRtn OUTPUT, -- int
    @pErrMessage=@pErrMessage OUTPUT -- nvarchar(2000)
SELECT @pErrMessage AS Msg;

*/
 
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	Create table #sTmpLevelList (
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20), 
		wAgentCode_Old	NVARCHAR(20),
		wAgentCName	nvarchar(30),
		wLvlAgentCodeIn varchar(14)
	);
	---------------------------------------------------------------------------------------
	DECLARE @sBase INT, @sAgentCodeIn varchar(14), @sAgentCode_Old NVARCHAR(20),
			@sSettleStartDateTime DATETIME2, @sSettleEndDateTime DATETIME2, @sSettleYear VARCHAR(4), @sSettleMth VARCHAR(2), @sSettleYearMth VARCHAR(6),
			@sRtn INT, @sErrMessage NVARCHAR(2000)

	Set @sBase = 10000;

	IF (@pAgentCodeIn != '') BEGIN
		SELECT @sAgentCodeIn=wAgentCodeIn, @sAgentCode_Old=wAgentCode_Old 
		FROM mAgent WHERE wType='AGENT' AND wStatus In ('A', 'I') AND wAgentCodeIn=@pAgentCodeIn
	END
	
	SELECT @sSettleStartDateTime = msp.wStartDateTime, @sSettleEndDateTime = msp.wEndDateTime,
	@sSettleYear = msp.wYear, @sSettleMth = msp.wMonth  , @sSettleYearMth = msp.wYear + msp.wMonth
	FROM dbo.eCompShift ecs
	INNER JOIN dbo.mSettlePeriod msp 
	ON msp.wCompNo = ecs.wCompNo
	AND ecs.wDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0

	SET @pEffYearMth = CASE WHEN ISNULL(@pEffYearMth,'') = '' THEN @sSettleYear + @sSettleMth ELSE @pEffYearMth END

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pEffYearMth ,4)
	SELECT @sMonth = RIGHT(@pEffYearMth, 2)

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pEffYearMth, '01'))

	---------------------------------------------------------------------------------------
	---- Checking
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn, '')
	IF (@sAgentCodeIn = '' OR　(SELECT count(*) FROM mAgent WHERE wAgentCodeIn=@sAgentCodeIn And wType='AGENT' And wStatus IN ('A', 'I')) != 1) BEGIN		
		SET @pRtn = 1
		SET @pErrMessage = 'Agent Not Found by AgentCodeIn : ' + @sAgentCodeIn
		RAISERROR (@pErrMessage, 11, 1);
		GOTO spExit;
	END

	---------------------------------------------------------------------------------------
	IF (@pCheckDnLv = 'Y')
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT 
			vs.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old,
			--(CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END),
			a.wCName, vs.wLvlAgentCodeIn
		FROM
			dbo.fnGetLevelListWithFilter(null, @pEffYearMth, 'N', 'N','',@sAgentCodeIn,0,'N') vs 
			inner join dbo.mAgent a on a.wAgentCodeIn = vs.wAgentCodeIn
			WHERE a.wStatus IN('A', 'I') --2020-06-23_10:55:00 Fix  系統支援工具Bug 假設A係B既下線，A己經停用左，而家要停用埋B，工具會提示有下線不能停用
	END
	ELSE 
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT 
			a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old,
			--(CASE WHEN isnull(a.wAgentCode_Old,'')='' THEN a.wAgentCode ELSE a.wAgentCode_Old END),
			a.wCName, a.wUpLvlAgentCodeIn
		FROM 
			dbo.mAgent a
		Where a.wAgentCodeIn = @sAgentCodeIn
	END

	IF(SELECT COUNT(*) FROM #sTmpLevelList stll) > 1 BEGIN
		SET @pDnLine = 1
	END
	ELSE
	BEGIN
		SET @pDnLine = 0
	END
	
	--/*
	------------------------------------------------	
	IF(@pPreview = 'Y')
	BEGIN
		BEGIN TRY
		--SELECT * FROM #sAgentRec
		--SELECT * FROM #sAgentRec INNER JOIN #sTmpLevelList ON #sAgentRec.wAgentCodeIn = wLvlAgentCodeIn
			SELECT * FROM #sTmpLevelList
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
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
	DROP TABLE #sTmpLevelList

END

GO