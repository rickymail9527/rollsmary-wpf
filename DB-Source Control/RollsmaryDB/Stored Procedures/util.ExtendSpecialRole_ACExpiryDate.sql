SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[ExtendSpecialRole_ACExpiryDate]
(	
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON 

	Create table #sRoleLst
    (
		wRoleCd varchar(15)
	);
	-------------------------------------------------------------------------
	/* 7日後到期的 特定權限組, 將ActionCode ExpiryDate 加3個月 */
	Insert into #sRoleLst
		Select wRoleCd from mrole where wTitle In (N'場面公關',N'馬尼拉電投',N'卡卡灣電投')

	-------------------------------------------------------------------------
	--Select wPwdExpiryDate, wACExpiryDate, * 
	Update u Set wACExpiryDate=CONVERT(DATE, DATEADD(MONTH, 3, GETDATE())) 
	from mUsr u
		inner join #sRoleLst r on r.wRoleCd=u.wRoleCd
	Where u.wStatus='ACTIVE' 
			And wACExpiryDate <= CONVERT(DATE, DATEADD(DAY, 7, GETDATE()))
END





GO
