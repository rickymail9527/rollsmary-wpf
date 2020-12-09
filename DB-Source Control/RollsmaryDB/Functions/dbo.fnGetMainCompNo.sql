SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetMainCompNo]
(
	/*
		Select dbo.fnGetMainCompNo(-1, '')
		Select dbo.fnGetMainCompNo(15, '')
		Select dbo.fnGetMainCompNo(31, '')
		---
		Select dbo.fnGetMainCompNo(null, '')
		Select dbo.fnGetMainCompNo(null, 'aust01')
	*/
	@pLocationCompNo int,	-- -1 - find wMain=1 (eg. default is 10), other - find wMain=1 + wLocationGrp match
	@pLocationGrp varchar(15) = ''
)
RETURNS int
AS
BEGIN
	DECLARE @sMainCompNo AS int, @sLocationGrp as varchar(15)
	-- if CompNo=-1, use default LocationCompNo 'mac01'
	-- dbo.fnGetMainCompNo(-1, ''), dbo.fnGetMainCompNo(null, '')
	IF (@pLocationCompNo = -1 Or isnull(@pLocationGrp,'') = '') BEGIN
		SET @pLocationGrp ='mac01'
		SET @sMainCompNo = (Select top 1 wCompNo From mCompany Where wMain=1 And wLocationGrp=@pLocationGrp Order by wSortSeq)
	END
	ELSE BEGIN
		IF (@pLocationGrp != '') BEGIN	
			SET @sMainCompNo=(Select wCompNo From mCompany Where wMain=1 And wLocationGrp=@pLocationGrp)
			IF (@sMainCompNo is null) BEGIN
				SET @sMainCompNo = isnull((Select top 1 wCompNo From mCompany Where wLocationGrp=@pLocationGrp Order by wSortSeq),-1)
			END
		END
		ELSE BEGIN
			SET @sLocationGrp = isnull((Select wLocationGrp From mCompany Where wCompNo = @pLocationCompNo), '')
			SET @sMainCompNo = isnull((Select wCompNo From mCompany Where wMain=1 And wLocationGrp=@sLocationGrp), -1)
			---
			IF (@sMainCompNo = -1) BEGIN
				SET @sMainCompNo = @pLocationCompNo;
			END
		END
	END
	----
	RETURN @sMainCompNo;
END







GO
GRANT EXECUTE ON  [dbo].[fnGetMainCompNo] TO [acssupport]
GO
GRANT VIEW DEFINITION ON  [dbo].[fnGetMainCompNo] TO [acssupport]
GO
GRANT EXECUTE ON  [dbo].[fnGetMainCompNo] TO [ITUserSU]
GO
