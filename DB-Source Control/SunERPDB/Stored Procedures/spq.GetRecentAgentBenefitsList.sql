SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRecentAgentBenefitsList]
	@pAgentCodeIn	VARCHAR(14) = ''

	/*
	版面: 顯示禮遇清單
	OP: 35995 PitPad 客人有最近禮遇和訂務popup (禮遇部分)
	exec [spq].[GetRecentAgentBenefitsList] '4000029818'
	*/
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
    @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn;	

	/*
	DECLARE @sResult TABLE (
			AgentCodeIn VARCHAR(14) ,
			AgentCodeDisplay  NVARCHAR(50),
			ConditionValue VARCHAR(50) ,
			BenefitTypeName NVARCHAR(100) ,
			BenefitTypeIconUrl VARCHAR(500) ,
			CountUnused INT ,
			CountExchanging INT ,
			BGColor			VARCHAR(15),
			FontColor		VARCHAR(15), 
			UsedTime		DATETIME2(7)
	)
	--*/
	CREATE TABLE #sLabelColorList (		ConditionValue	VARCHAR(50) ,		BGColor			VARCHAR(15),
		FontColor		VARCHAR(15)	)	INSERT INTO #sLabelColorList ( ConditionValue ,
	                               BGColor ,
	                               FontColor )
	VALUES 
	( 'G01' , -- ConditionValue - varchar(50)
	'168,75,255' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G02' , -- ConditionValue - varchar(50)
	'255,231,152' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G03' , -- ConditionValue - varchar(50)
	'255,197,0' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G04' , -- ConditionValue - varchar(50)
	'238,238,238' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G05' , -- ConditionValue - varchar(50)
	'178,178,178' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'G06' , -- ConditionValue - varchar(50)
	'0,0,0' , -- BGColor - varchar(15)
	'255,255,255'   -- FontColor - varchar(15)
	),	( 'A01' , -- ConditionValue - varchar(50)
	'255,0,0' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'A02' , -- ConditionValue - varchar(50)
	'255,197,0' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'A03' , -- ConditionValue - varchar(50)
	'178,178,178' , -- BGColor - varchar(15)
	'0,0,0'   -- FontColor - varchar(15)
	),	( 'A04' , -- ConditionValue - varchar(50)
	'0,0,0' , -- BGColor - varchar(15)
	'255,255,255'   -- FontColor - varchar(15)
	),	( 'S01' , -- ConditionValue - varchar(50)
	'0,75,165' , -- BGColor - varchar(15)
	'255,255,255'   -- FontColor - varchar(15)
	),	( 'S02' , -- ConditionValue - varchar(50)
	'0,0,0' , -- BGColor - varchar(15)
	'255,255,255'   -- FontColor - varchar(15)
	)	SELECT 
		ab.AgentCodeIn ,
		ISNULL( ma.wAgentCode_Display, N'') AS AgentCodeDisplay, -- added on 25/03/2020,  #OP 36931  最近訂務及禮遇內容優化
		ab.ConditionValue ,
		ab.BenefitTypeName ,
		ab.BenefitTypeIconUrl ,
		ab.CountUnused ,
		ab.CountExchanging,
		ISNULL(slcl.BGColor, '') AS BGColor,
		ISNULL(slcl.FontColor, '') AS FontColor,
		ab.UsedTime
	FROM SUNERP_Warehouse.dbo.AgentBenefits ab
	LEFT JOIN #sLabelColorList slcl
	ON ab.ConditionValue = slcl.ConditionValue
	LEFT JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ab.AgentCodeIn
	WHERE  
		ab.AgentCodeIn = @sAgentCodeIn
		AND ((ab.CountUnused > 0 OR ab.CountUnused = -1 )
			OR (ab.CountExchanging > 0 OR CountExchanging = -1 ))
		AND ab.RecStatus = 'A';
	
	IF OBJECT_ID('tempdb..#sLabelColorList') IS NOT NULL 
		DROP TABLE #sLabelColorList

END;


GO
