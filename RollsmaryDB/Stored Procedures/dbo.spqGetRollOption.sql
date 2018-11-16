SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRollOption]
(
	/*
		exec dbo.spqGetRollOption ''
	*/
	--@pCompNo int,
	@pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
	/* For edmx
		declare @sRollOption Table
		(	
			wRowID int identity(1,1) primary key,		
			wOptType varchar(20),
			--wCompNo int, 
			wLocationGrp varchar(15),
			wCode nvarchar(20),
			wCName nvarchar(30),
			wEName nvarchar(40)
		);
		Select * from @sRollOption
	*/
    Create table #sRollOption
    (	
		wRowID int identity(1,1) primary key,		
        wOptType varchar(20),
		--wCompNo int, 
		wLocationGrp varchar(15),
		wCode nvarchar(20),
		wCName nvarchar(30),
		wEName nvarchar(40)
    );
	Create table #sLocCompList
    (	
        wCompNo int,
		wLocationGrp varchar(15),
    );

	-------------------------------------------------------------------------
	-- Get Company List
	Insert into #sLocCompList (wCompNo, wLocationGrp)
		Select m.wCompNo, m.wLocationGrp
			From mCompany m
		Where wStatus='A'
				--And (@pCompNo = 0 Or m.wCompNo = @pCompNo)
				And (@pLocationGrp = '' Or m.wLocationGrp = @pLocationGrp)
					
	-------------------------------------------------------------------------
	/*** Add 投注類型 (PLAYTYPE) ***/
	-- For All
	Insert into #sRollOption
		Select 'PLAYTYPE' as wOptType, '' as wLocationGrp, '' as wCode, N'(全部)' as wCName, N'ALL' as wEName
	-- Common Comp
	Insert into #sRollOption
		Select 'PLAYTYPE', c.wLocationGrp, '', N'(全部)', N'ALL'
			From #sLocCompList c
			Group by c.wLocationGrp
	-- For Special Comp (eg. Manila, Vietnam)
	Insert into #sRollOption
		Select 'PLAYTYPE', c.wLocationGrp, ml.wCode, ml.wTitle, ml.wTitle
			From #sLocCompList c
				Left Join dbo.fnGetCompRollMode() mc on mc.wCompNo=c.wCompNo AND mc.wSelectPlayType='1'
				Cross Join (Select * from mLookup Where wActive = 'Y' And wType = 'PLAYTYPE') ml
			Where mc.wCompNo is not null
			Group by c.wLocationGrp, ml.wSeqNo, ml.wCode, ml.wTitle			
			Order by ml.wSeqNo

	-------------------------------------------------------------------------
	/*** Add 碼類 (CHIP) ***/
	-- For All
	Insert into #sRollOption
		Select 'CHIP' as wOptType, '' as wLocationGrp, '' as wCode, N'(全部)' as wCName, N'ALL' as wEName
	-- Common Comp
	Insert into #sRollOption
		Select 'CHIP', c.wLocationGrp, '', N'(全部)', N'ALL'
			From #sLocCompList c
			Group by c.wLocationGrp
	-- More than 1 Chip
	Insert into #sRollOption
		Select 'CHIP', c.wLocationGrp, cp.wChipCode, cp.wCName, cp.wEName
			From #sLocCompList c
				Left Join mChip cp on cp.wCompNo=c.wCompNo AND cp.wStatus = 'A'
			Group by c.wLocationGrp, cp.wChipCode, cp.wCName, cp.wEName

	-------------------------------------------------------------------------
	/*** Add 貨幣 (CURR) ***/
	-- For All
	Insert into #sRollOption
		Select 'CURR' as wOptType, '' as wLocationGrp, '' as wCode, N'(全部)' as wCName, N'ALL' as wEName	
	-- Common Comp
	Insert into #sRollOption
		Select 'CURR', c.wLocationGrp, '', N'(全部)', N'ALL'
			From #sLocCompList c
			Group by c.wLocationGrp
	-- Show All available Currency	
	Declare @sLocationGrp varchar(15), @sCurrCodeAvailable varchar(1000)
	DECLARE rec_cursor CURSOR FOR
		Select c.wLocationGrp, 
				(Select wCurrCodeAvailable+',' as 'data()' From mCompany c1 Where c1.wLocationGrp=c.wLocationGrp for XML PATH(''))
			From mCompany c
			Group by wLocationGrp
	OPEN rec_cursor;
	FETCH NEXT FROM rec_cursor INTO @sLocationGrp, @sCurrCodeAvailable
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Insert into #sRollOption
			Select 'CURR', @sLocationGrp, item as wCurrCode, cu2.wCName, cu2.wEName From dbo.fnSplit(@sCurrCodeAvailable, ',') cu1
				Left Join mCurrency cu2 on cu2.wCurrCode=cu1.item
				Where item != ''
				Group by item, cu2.wCName, cu2.wEName
		------
		FETCH NEXT FROM rec_cursor INTO @sLocationGrp, @sCurrCodeAvailable
	END;
	CLOSE rec_cursor;
	DEALLOCATE rec_cursor;

	/*** Add 雙重身份 (CUSTTYPE) ***/
	-- For All
	Insert into #sRollOption
		Select 'CUSTTYPE' as wOptType, '' as wLocationGrp, '' as wCode, N'(全部)' as wCName, N'ALL' as wEName	
	-- Common Comp
	Insert into #sRollOption
		Select 'CUSTTYPE', c.wLocationGrp, N'', N'(全部)', N'ALL'
			From #sLocCompList c
			Group by c.wLocationGrp
	-- For 華克
	Insert into #sRollOption
		Select 'CUSTTYPE', c.wLocationGrp, N'Y', N'是', N'YES'
			From #sLocCompList c
			Where c.wLocationGrp ='kor01'
		UNION ALL
		Select 'CUSTTYPE', c.wLocationGrp, N'N', N'否', N'NO'
			From #sLocCompList c
			Where c.wLocationGrp ='kor01'
	-------------------------------------------------------------------------
	Select * from #sRollOption --Where wOptType='CUSTTYPE'
END



GO
