SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fnSettleExcludeLineGrp]
(
	/*
		Select * from dbo.fnSettleExcludeLineGrp('', '201302','')
		Select * from dbo.fnSettleExcludeLineGrp('', '201302','mac01')		
		Select * from dbo.fnSettleExcludeLineGrp('', '201410','mac01')
		Select * from dbo.fnSettleExcludeLineGrp('', '201302','aust01')		
	*/
	@pLineGrp nvarchar(10),
	@pYearMth varchar(6),
	@pLocationGrp varchar(15)=''
)
RETURNS @sList TABLE
(
    wLineGrp NVARCHAR(10)
)
AS
BEGIN

	IF @pYearMth != '' begin
		INSERT INTO @sList(wLineGrp)
			SELECT item as wLineGrp FROM dbo.fnSplit(
						(select top 1 wSettleExcludeLineGrp 
							From mCompanyLineGrp g inner join mCompany c on c.wCompNo=g.wCompNo
							Where g.wLineGrp=@pLineGrp
								  And (g.wEffectYearMth <= @pYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @pYearMth))
								  And (@pLocationGrp='' Or c.wLocationGrp = @pLocationGrp)
						),',')
	end
	else begin
		INSERT INTO @sList(wLineGrp)
			SELECT item as wLineGrp FROM dbo.fnSplit(
					(select top 1 wSettleExcludeLineGrp 
						From mCompanyLineGrp g inner join mCompany c on c.wCompNo=g.wCompNo
						Where g.wLineGrp=@pLineGrp And g.wExpireYearMth =''
							  And (@pLocationGrp='' Or c.wLocationGrp = @pLocationGrp)						
					),',')
	end

    RETURN;
END


GO
GRANT SELECT ON  [dbo].[fnSettleExcludeLineGrp] TO [acssupport]
GO
GRANT VIEW DEFINITION ON  [dbo].[fnSettleExcludeLineGrp] TO [acssupport]
GO
