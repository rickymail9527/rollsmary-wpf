SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- ALTER date: <ALTER Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE FUNCTION [dbo].[fnGetDiffDigitAmt]
(	
	@pCurrCode varchar(3),
	@pAmount numeric(18,4)
)
RETURNS @sList TABLE 
(
	wDiffDigit int,
	wDiffBase int,
	wAmount numeric(18,4),
	wDiffAmt numeric(18,4)
)
AS
BEGIN

	--@@sDiffBase = 1 then do nth

	DECLARE @sDiffDigit int = 0 , @sDiffBase int = 1 , @sDiffAmt Numeric(18,4) = @pAmount

	SELECT @sDiffBase  = wValue FROM mSysTable mst WHERE mst.wItemCode = 'DIFFDIGITBASE' 

	SELECT @sDiffBase  = wValue FROM mSysTable mst WHERE mst.wItemCode = 'DIFFDIGITBASE_' + @pCurrCode 
	
	set @sDiffDigit = (len(@sDiffBase) * -1) + CASE WHEN LEFT(@sDiffBase,1) = 1 THEN 1 ELSE 0 END

	IF (@sDiffAmt > 0)
	BEGIN
		--正數
		SET @sDiffAmt = @sDiffAmt - ROUND(@sDiffAmt,@sDiffDigit,1)
		SET @sDiffAmt = CASE WHEN @sDiffAmt > @sDiffBase THEN @sDiffAmt - @sDiffBase ELSE @sDiffAmt END 
	END
	ELSE
	BEGIN
		--負數
		SET @sDiffAmt = ABS((ROUND(@sDiffAmt,@sDiffDigit,1) - @sDiffAmt))
		SET @sDiffAmt = CASE WHEN @sDiffAmt > @sDiffBase THEN @sDiffAmt - @sDiffBase ELSE @sDiffAmt END * -1
	END


	INSERT @sList
	SELECT @sDiffDigit,@sDiffBase,isnull(@pAmount-@sDiffAmt,0),isnull(@sDiffAmt,0)

	RETURN;	
END



GO
