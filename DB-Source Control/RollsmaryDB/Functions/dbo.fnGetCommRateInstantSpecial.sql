SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE function [dbo].[fnGetCommRateInstantSpecial]
(
	@pAgentCodeIn varchar(14),
	@pEffectYearMth varchar(6)
)
RETURNS
@sList Table
(
	wLocationGrp varchar(15),
	wCompNo int, 
	wCName nvarchar(30), 
	wCommRate NUMERIC(18,6) default 0,
	wDrinkRate	NUMERIC(18,6) default 0,
	wPlayType	varchar(10),
	wChipCode	varchar(10),
	wCurrCode	varchar(3),
	wCommRate_MI NUMERIC(18,6) default 0,
	wItemCode	VARCHAR(15)
)
AS
BEGIN
     DECLARE @sCompList  TABLE 
    (
    	wCompNo int,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wPlayType	varchar(10),
		wChipCode	varchar(10),
		wCurrCode	varchar(3),
		wCommRate_MI NUMERIC(18,6) default 0,
		wItemCode	 VARCHAR(15)		   	
    );

	DECLARE  @sLocationGrpLst TABLE
	(	
		wDesc		 NVARCHAR(30),
		wSettleType  VARCHAR(2)	,
		wType		 VARCHAR(15),
		wLocationGrp VARCHAR(15),
		wComboNo	 VARCHAR(5)	COLLATE Chinese_Taiwan_Stroke_CI_AS
	)

		declare @sSettleType varchar(200)
		declare @sLocationGrp varchar(200)
		declare @sDesc nvarchar(200)
		declare @sType varchar(200)
		declare @sComboNo varchar(200)
	
	
		select @sDesc=wDesc, 
			   @sSettleType=wValue, 
			   @sType=wOption, 
			   @sLocationGrp=wOptType, 
			   @sComboNo=wOptValue
		from mSettleInstantSet where wType ='LocationGrpSet' 

		insert into  @sLocationGrpLst (wDesc, wSettleType, wType, wLocationGrp, wComboNo )
			select a.item , b.item, c.item, d.item, e.item from dbo.fnSplitN(@sDesc,',') as a 
			   inner join dbo.fnSplit(@sSettleType, ',') as b on a.RowID=b.RowID
			   inner join dbo.fnSplit(@sType,  ',')  as c on a.RowID=c.RowID
			   inner join dbo.fnSplit(@sLocationGrp,  ',') as d on a.RowID=d.RowID
			   inner join dbo.fnSplit(@sComboNo, ',') as e on a.RowID=e.RowID

		insert into  @sLocationGrpLst (wDesc, wSettleType, wType, wLocationGrp, wComboNo )
		SELECT N'越南', 'VN', 'CommRateVietnam', 'viet01', '01'

		insert into  @sLocationGrpLst (wDesc, wSettleType, wType, wLocationGrp, wComboNo )
		SELECT N'柬埔寨', 'CB', 'CommRateCamb', 'camb01', '01'

	set @sType =''
	set @sLocationGrp =''
	DECLARE grp_cursor CURSOR FOR
		SELECT wType, wLocationGrp
			From  @sLocationGrpLst
	OPEN grp_cursor;
	FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		insert into @sCompList (wCompNo, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI, wItemCode)
			Select		m.wCompNo, 
						cast(s.wOptValue as NUMERIC(18,6)), 0, 
						s.wValue as wPlayCode, 
						rtrim(ltrim(s.wOption)) as wChipCode, 
						--rtrim(ltrim(s.wLvlAgentCodeIn)) as wCurrCode 
						rtrim(ltrim(s.wOptType)) as wCurrCode,
						cast(s.wOtherValue as NUMERIC(18,6)),
						s.wItemCode
				from mCompany m
				cross join mSettleInstantSet s 
				where wStatus='A' and wLocationGrp=@sLocationGrp and
						s.wType=@sType and s.wItemCode='SYS'			
				order by wSortSeq	
		FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp
	END;
	CLOSE grp_cursor;
	DEALLOCATE grp_cursor;

	insert into @sList (wLocationGrp, wCompNo, wCName, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI, wItemCode)
		Select m.wLocationGrp, c.wCompNo, m.wCName, (wCommRate/10) as wCommRate, (wDrinkRate/10) as wDrinkRate,
				c.wPlayType, c.wChipCode, c.wCurrCode, (wCommRate_MI/10) as wCommRate_MI, c.wItemCode
			from @sCompList c 
			left join mCompany m on m.wCompNo=c.wCompNo order by m.wSortSeq 

	;WITH cteManilaSetting AS (
		SELECT
			m.wCompNo,
			s.wItemCode,
			s.wValue as wPlayType, 
			rtrim(ltrim(SUBSTRING(s.wOption, 1, CHARINDEX(',', s.wOption)-1))) as wChipCode,
			rtrim(ltrim(SUBSTRING(s.wOption, CHARINDEX(',', s.wOption)+1, LEN(s.wOption)))) as wCurrCode,
			cast(s.wOptValue as NUMERIC(18,6)) AS wCommRate, 
			cast(s.wOtherValue as NUMERIC(18,6)) AS wCommRate_MI
		from mCompany m
		cross join mSettleInstantSet s 
		where wStatus='A' and wLocationGrp IN ('philip01', 'philip02') and
			s.wType='CommRateManila' and s.wItemCode='I'
			AND s.wLvlAgentCodeIn = @pAgentCodeIn
			AND s.wSettleType = 'MA')
	UPDATE c
	SET
		c.wCommRate = (cv.wCommRate/10),
		c.wCommRate_MI = (cv.wCommRate_MI/10),
		c.wItemCode = cv.wItemCode
	FROM cteManilaSetting cv
	INNER JOIN @sList c
		ON c.wCompNo = cv.wCompNo
		AND c.wChipCode = cv.wChipCode
		AND c.wCurrCode = cv.wCurrCode
		AND c.wPlayType = cv.wPlayType


	;WITH cteVietSetting AS (
		SELECT
			m.wCompNo,
			s.wItemCode,
			s.wValue as wPlayType, 
			rtrim(ltrim(SUBSTRING(s.wOption, 1, CHARINDEX(',', s.wOption)-1))) as wChipCode,
			rtrim(ltrim(SUBSTRING(s.wOption, CHARINDEX(',', s.wOption)+1, LEN(s.wOption)))) as wCurrCode,
			cast(s.wOptValue as NUMERIC(18,6)) AS wCommRate, 
			cast(s.wOtherValue as NUMERIC(18,6)) AS wCommRate_MI
		from mCompany m
		cross join mSettleInstantSet s 
		where wStatus='A' and wLocationGrp='viet01' and
			s.wType='CommRateVietnam' and s.wItemCode='I'
			AND s.wLvlAgentCodeIn = @pAgentCodeIn
			AND s.wSettleType = 'VN')
	UPDATE c
	SET
		c.wCommRate = (cv.wCommRate/10),
		c.wCommRate_MI = (cv.wCommRate_MI/10),
		c.wItemCode = cv.wItemCode
	FROM cteVietSetting cv
	INNER JOIN @sList c
		ON c.wCompNo = cv.wCompNo
		AND c.wChipCode = cv.wChipCode
		AND c.wCurrCode = cv.wCurrCode
		AND c.wPlayType = cv.wPlayType


	;WITH cteVietSetting AS (
		SELECT
			m.wCompNo,
			s.wItemCode,
			s.wValue as wPlayType, 
			rtrim(ltrim(SUBSTRING(s.wOption, 1, CHARINDEX(',', s.wOption)-1))) as wChipCode,
			rtrim(ltrim(SUBSTRING(s.wOption, CHARINDEX(',', s.wOption)+1, LEN(s.wOption)))) as wCurrCode,
			cast(s.wOptValue as NUMERIC(18,6)) AS wCommRate, 
			cast(s.wOtherValue as NUMERIC(18,6)) AS wCommRate_MI
		from mCompany m
		cross join mSettleInstantSet s 
		where wStatus='A' and wLocationGrp='camb01' and
			s.wType='CommRateCamb' and s.wItemCode='I'
			AND s.wLvlAgentCodeIn = @pAgentCodeIn
			AND s.wSettleType = 'CB')
	UPDATE c
	SET
		c.wCommRate = (cv.wCommRate/10),
		c.wCommRate_MI = (cv.wCommRate_MI/10),
		c.wItemCode = cv.wItemCode
	FROM cteVietSetting cv
	INNER JOIN @sList c
		ON c.wCompNo = cv.wCompNo
		AND c.wChipCode = cv.wChipCode
		AND c.wCurrCode = cv.wCurrCode
		AND c.wPlayType = cv.wPlayType

	return
END
GO
