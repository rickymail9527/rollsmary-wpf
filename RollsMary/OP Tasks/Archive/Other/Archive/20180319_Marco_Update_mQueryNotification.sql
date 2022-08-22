-- change query from mQuickTranRequest to eSqlDependencyNotice
SELECT wLastestUpdateTime, * 
-- update q Set wObserveCmd='SELECT wRefRID as RowID from [dbo].[eSqlDependencyNotice] m', wExtraCondition='And wTableName=''mQuickTranRequest'''
from mQueryNotification q
Where wTableName in ('mQuickTranRequest')

