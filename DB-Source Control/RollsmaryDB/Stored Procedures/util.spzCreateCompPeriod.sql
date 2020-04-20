SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzCreateCompPeriod]
(	
	-- exec spzCreateCompPeriod 0, '2012', '', 'Y'
	-- exec spzCreateCompPeriod 0, '2013', '02', 'Y'
	@pCompNo int,
	@pYear varchar(4),
	@pMonth varchar(2),
	@pPreview nvarchar(1) ='Y'
)
AS
	SET NOCOUNT ON 
	Declare @sYear varchar(4), @sCurMonth varchar(2), @sCount int
	Declare @sDefaultMainCompNo int, @cCurCompNo int, @sDate datetime
	SET @sYear = @pYear;
	SET @sCount = 1;
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	---------------------------------------------------------------------------------------------
    DECLARE rec_cursor CURSOR FOR
		SELECT wCompNo FROM mCompany Where wStatus='A' And (@pCompNo=0 or wCompNo=@pCompNo) Order by wSortSeq
	OPEN rec_cursor;
	FETCH NEXT FROM rec_cursor INTO @cCurCompNo
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		SET @sCount = 1;
		WHILE @sCount <= 12
		BEGIN
			SET @sCurMonth = right('0' + Convert(varchar(2), @sCount),2);
			SET @sDate = CONVERT(date, @sYear + @sCurMonth + '13');		
			if (Select count(*) From mSettlePeriod Where wCompNo = @cCurCompNo And wStartDate <= @sDate And wEndDate >= @sDate) =0 begin
				if (@pMonth != '') begin
					if (@pMonth = @sCurMonth) begin
						if @pPreview = 'Y'
							Select 1, @sDefaultMainCompNo as wMainCompNo, @cCurCompNo as wCurCompNo, @pYear, @sCurMonth, @sDate, @sCount
						else
							exec spqGetCompPeriod @sDefaultMainCompNo, @cCurCompNo, @sDate, 'Y', 'Y'
					end
				end
				else begin					
					if @pPreview = 'Y'
						Select 2, @sDefaultMainCompNo as wMainCompNo, @cCurCompNo as wCurCompNo, @pYear, @sCurMonth, @sDate, @sCount
					else
						exec spqGetCompPeriod @sDefaultMainCompNo, @cCurCompNo, @sDate, 'Y', 'Y'
				end
			end
			SET @sCount += 1;
		END
		--------------------------------------------------------------------------------							
		FETCH NEXT FROM rec_cursor INTO @cCurCompNo
	END;
	CLOSE rec_cursor;
	DEALLOCATE rec_cursor;	





GO
