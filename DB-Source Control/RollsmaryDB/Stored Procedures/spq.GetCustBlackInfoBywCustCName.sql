SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetCustBlackInfoBywCustCName]
(
   /*
    綜合理財/ 綜合借貸 如客人名稱名稱中客人黑名單時需要彈出提示並顯示 [出生日期] & [證件號碼] & [是否DICJ / 賭場 黑名單]
    EXEC [spq].[GetCustBlackInfoBywCustCName] N'小明'   
	*/
    @pCustCName AS		NVARCHAR(30)

)
AS
BEGIN
SET NOCOUNT ON
	  SELECT  ISNULL(mc.wBirthDate,'') AS wBirthDate ,
	          mc.wIDNo,
			  '' AS wCustType 
			  FROM  mCustBlackList mc
		      WHERE (mc.wCustCName = @pCustCName OR mc.wCustEName = @pCustCName) AND mc.wStatus='A'
END
GO
