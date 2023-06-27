SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMainCompNo]
(
	/*
		Declare @sResult int
		--exec dbo.spqGetMainCompNo -1, '', @sResult output	
		--exec dbo.spqGetMainCompNo 15, '', @sResult output
		--exec dbo.spqGetMainCompNo 31, '', @sResult output	
		--exec dbo.spqGetMainCompNo null, '', @sResult output
		exec dbo.spqGetMainCompNo null, 'aust01', @sResult output
		exec dbo.spqGetMainCompNo null, 'mac01', @sResult output
		select @sResult
	*/
	@pLocationCompNo	AS int,	-- -1 - find wMain=1 (eg. default is 10), other - find wMain=1 + wLocationGrp match
	@pLocationGrp		AS nvarchar(15) = '',
	@rtn				AS INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sMainCompNo AS int, @sLocationGrp as nvarchar(15)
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
	SET @rtn = isnull(@sMainCompNo,0);
END

GO
