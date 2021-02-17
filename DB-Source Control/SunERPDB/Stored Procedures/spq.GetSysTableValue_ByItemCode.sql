SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTableValue_ByItemCode]
(
    /*
		EXEC [spq].[GetSysTableValue_ByItemCode] 'LIMO_URL'
	*/
    @pItemCode VARCHAR(50)
)
AS
BEGIN
    SELECT 
		st.RowID,
        st.ItemCode,
        st.ItemDesc,
        st.ItemValue        
    FROM dbo.SysTable st
    WHERE ItemCode = @pItemCode;

END;
GO
