SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetManilaLocationGrp]
(
	/*
		Select * FROM  dbo.fnGetManilaLocationGrp()		
	*/


)
RETURNS @sRateList Table(
	wLocationGrp varchar(15)
)
AS
BEGIN
	----
	-- 33,34,36,37,38 (manila comp but 晨麗撲克王 no Rolling)
	INSERT @sRateList
	(
	    wLocationGrp
	)
	SELECT item FROM fnSplit((Select wValue from mSysTable Where wItemCode='MANILA_LOCGRP'), ',')
	RETURN;
END


GO
