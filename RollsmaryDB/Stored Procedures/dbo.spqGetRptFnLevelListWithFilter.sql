SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptFnLevelListWithFilter null, '201307', 'N', 'N','','','0','N'
CREATE PROCEDURE [dbo].[spqGetRptFnLevelListWithFilter]
(
	@pShareDate datetime,
	@pYearMth varchar(6),
	@pShowBaseLevel varchar(1)='N',		-- Y/N (Y - show the base level wAgentLEvel=wLvlAgentLevel of mAgentLevel)
	@pBaseOnShareLevel varchar(1)='N',		-- 'Y' - use Share Level (eg. use for Rolling), 'N' - Show full Level (eg. use for marker)
    @pFilterAgentCodeIn varchar(14) = '',
    @pFilterLvlAgentCodeIn varchar(14) = '',
	@pRequestLevel			int,  -- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理
    @pIsSHRMode				VARCHAR(1) = 'N'  -- 彈弓手
)
AS
BEGIN
	SELECT * FROM dbo.fnGetLevelListWithFilter(@pShareDate,@pYearMth,@pShowBaseLevel,@pBaseOnShareLevel,@pFilterAgentCodeIn,@pFilterLvlAgentCodeIn,@pRequestLevel,@pIsSHRMode)
END


GO
