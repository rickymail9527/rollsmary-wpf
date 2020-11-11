SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnAgentAccountTypeUpDownV4OtherLine]
(
/*
  新會籍V4 取得外線Line
  外線跟OP#34905  Created by Joe Au Yeung. Last updated on 2019-11-01 3:34 PM.
  引用的SP: [spa].[CalAgentAccountTypeUpDownV4]
  2020-06-04_12:02:16 引用這個fuction要注意 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle
  要用以下的寫法
  SELECT ma.wLineGrp,count(*)
	FROM dbo.mAgent ma
	LEFT JOIN #sOtherLine sol ON (ma.wLineGrp = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) AND ma.wShareGrp NOT IN('OJ')
	WHERE sol.wLineGrp IS NULL
	GROUP BY ma.wLineGrp;


  SELECT wLineGrp FROM [dbo].[fnAgentAccountTypeUpDownV4OtherLine]()
*/
)
RETURNS @sOtherLine TABLE (
	wLineGrp	NVARCHAR(10)
)
AS
BEGIN
    --2019-11-01_16:52:46 修改
	--OP updated on 2019-11-01 3:34 PM.
	/*
	F, O, Q, U, V, JZU, 外OW, 舊01N, 舊R, 舊S1708
		把所有外團, update 為 N01

		AAAAAL update 番, 用轉碼睇佢的層級. (跟身份)

		每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
	*/
    ---2019-10-31_20:02:43 P是屬於太陽城的,不屬於外線
	INSERT INTO @sOtherLine(wLineGrp)
	VALUES
		(N'F'),
		(N'O'),
		(N'Q'),
		(N'U'),
		(N'V'),
		(N'JZU'),
		(N'外OW'),
		(N'舊01N'),
		(N'舊R'),
		(N'舊S1708');

	RETURN;

END
GO
