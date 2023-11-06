SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable_ByItemCodeCompNo]
(
    /*
		EXEC [spq].[GetSysTableValue_ByItemCodeCompNo] 'SUNPBX_Callerid', 10
	*/
    @pItemCode VARCHAR(50),
	@pCompNo		INT
)
AS
BEGIN
    SELECT 
		st.RowID,
        st.ItemCode,
        st.ItemDesc,
        st.ItemValue        
    FROM dbo.SysTable st
    WHERE ItemCode = @pItemCode
	AND st.CompNo = @pCompNo
END;
GO
