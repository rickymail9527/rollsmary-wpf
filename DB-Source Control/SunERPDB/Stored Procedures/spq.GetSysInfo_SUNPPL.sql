SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysInfo_SUNPPL]
AS
BEGIN
    SELECT 
		st.RowID,
        st.ItemCode,
        st.ItemDesc,
        st.ItemValue        
    FROM dbo.SysTable st
    WHERE ItemCode IN (
		'SUNPPL_MQ_URL',
		'SUNPPL_MQ_USER',
		'SUNPPL_MQ_PWD',
		'SUNPPL_MQ_VH'
	)
END;
GO
