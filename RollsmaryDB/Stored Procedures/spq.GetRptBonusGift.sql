SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetRptBonusGift]
(
/*
	版面: 送禮報表
	Remark :	exec [spq].[GetRptBonusGift]	null,null,'',0,'',''
*/
	@pFDate DATETIME, 
	@pTDate DATETIME, 
	@pActionCodeIn VARCHAR(14), 
	@pCompNo INT, 
	@pType VARCHAR(20),
	@pLineGrp NVARCHAR(20)=''		--20170505  R#30577 加上wLineGrp處理
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pActionCodeIn = ISNULL(@pActionCodeIn,'');
	SET @pType = ISNULL(@pType,'');
	SET @pCompNo = ISNULL(@pCompNo,0);

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchBonusGift VARCHAR(1);

		SET @sTable = 'eBonusGift';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchBonusGift OUTPUT;	--varchar(1)

	;WITH
	cteAllBonusGift AS (
	   SELECT wCompNo, wAgentCodeIn, wType, wDate, wRollingToday, wChecked, wRemark FROM dbo.eBonusGift AS ebg
	   UNION ALL
	   SELECT wCompNo, wAgentCodeIn, wType, wDate, wRollingToday, wChecked, wRemark FROM arch.vwBonusGift AS vbg WHERE @sUseArchBonusGift = 'Y'
	), 
	cteBon AS (
		SELECT  bg.wCompNo, mc.wCName AS wCompCName, bg.wAgentCodeIn, ag.wAgentCode, ag.wCName,ag.wLineGrp,ag.wViewGrp, bg.wType, lu.wTitle, bg.wDate, ISNULL(bg.wRollingToday, 0) 
				AS wRollingToday, bg.wChecked, bg.wRemark
		FROM    cteAllBonusGift AS bg LEFT OUTER JOIN
				dbo.mAgent AS ag ON bg.wAgentCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
				dbo.mCompany AS mc ON bg.wCompNo = mc.wCompNo LEFT OUTER JOIN
				dbo.mLookUp AS lu ON bg.wType = lu.wCode AND lu.wType = 'BONUSGIFT_TYPE'	
	)
	SELECT vg.wCompNo,vg.wCompCName,vg.wAgentCodeIn,vg.wAgentCode,vg.wCName,vg.wType,vg.wTitle,vg.wDate,vg.wRollingToday,vg.wChecked,vg.wRemark
		--FROM dbo.vwBonusGift AS vg
		FROM cteBon AS vg
		WHERE (@pCompNo = 0 OR vg.wCompNo = @pCompNo)
			AND (@pActionCodeIn = '' OR vg.wAgentCodeIn = @pActionCodeIn)
			AND (@pFDate IS NULL OR vg.wDate>= @pFDate)
			AND	(@pTDate IS NULL OR vg.wDate<=@pTDate )
			AND	(@pType = '' OR vg.wType = @pType)
			AND (@pLineGrp = '' OR vg.wLineGrp = @pLineGrp OR vg.wViewGrp = @pLineGrp)	--20170505  R#30577 加上wLineGrp處理
END




GO
