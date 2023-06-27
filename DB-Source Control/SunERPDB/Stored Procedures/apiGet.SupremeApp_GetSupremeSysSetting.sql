SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SupremeApp_GetSupremeSysSetting]
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT 
        st.ItemCode,
        st.ItemValue
	FROM dbo.SysTable st
	WHERE 
		st.ItemCode IN (
		'SUNSUPREME_MQ_URL',
		'SUNSUPREME_MQ_USER',
		'SUNSUPREME_MQ_PWD'
		)
END
GO
