SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE function [dbo].[fnGetCommRateInstantManila]
(
	-- select * from dbo.fnGetCommRateInstantManila()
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
	wCommRate_MI NUMERIC(18,6) default 0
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
		wCommRate_MI NUMERIC(18,6) default 0		   	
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
			  -- @sLocationGrp=wLvlAgentCodeIn, 
			   @sLocationGrp=wOptType, 
			   @sComboNo=wOptValue
		from mSettleInstantSet where wType ='LocationGrpSet' 

		insert into  @sLocationGrpLst (wDesc, wSettleType, wType, wLocationGrp, wComboNo )
			select a.item , b.item, c.item, d.item, e.item from dbo.fnSplitN(@sDesc,',') as a 
			   inner join dbo.fnSplit(@sSettleType, ',') as b on a.RowID=b.RowID
			   inner join dbo.fnSplit(@sType,  ',')  as c on a.RowID=c.RowID
			   inner join dbo.fnSplit(@sLocationGrp,  ',') as d on a.RowID=d.RowID
			   inner join dbo.fnSplit(@sComboNo, ',') as e on a.RowID=e.RowID

	set @sType =''
	set @sLocationGrp =''
	DECLARE grp_cursor CURSOR FOR
		SELECT wType, wLocationGrp
			From  @sLocationGrpLst
	OPEN grp_cursor;
	FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		insert into @sCompList (wCompNo, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI)
			Select		m.wCompNo, 
						cast(s.wOptValue as NUMERIC(18,6)), 0, 
						s.wValue as wPlayCode, 
						rtrim(ltrim(s.wOption)) as wChipCode, 
						--rtrim(ltrim(s.wLvlAgentCodeIn)) as wCurrCode 
						rtrim(ltrim(s.wOptType)) as wCurrCode,
						cast(s.wOtherValue as NUMERIC(18,6))
				from mCompany m
				cross join mSettleInstantSet s 
				where wStatus='A' and wLocationGrp=@sLocationGrp and
						s.wType=@sType and s.wItemCode='SYS'			
				order by wSortSeq	
		FETCH NEXT FROM grp_cursor INTO @sType, @sLocationGrp
	END;
	CLOSE grp_cursor;
	DEALLOCATE grp_cursor;

	insert into @sList (wLocationGrp, wCompNo, wCName, wCommRate, wDrinkRate, wPlayType, wChipCode, wCurrCode, wCommRate_MI)
		Select m.wLocationGrp, c.wCompNo, m.wCName, (wCommRate/10) as wCommRate, (wDrinkRate/10) as wDrinkRate,
				c.wPlayType, c.wChipCode, c.wCurrCode, (wCommRate_MI/10) as wCommRate_MI
			from @sCompList c 
			left join mCompany m on m.wCompNo=c.wCompNo order by m.wSortSeq 
	return
END






GO
