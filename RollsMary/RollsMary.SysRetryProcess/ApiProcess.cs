using RollsMary.SysRetryProcess.DataContext;
using RollsMary.SysRetryProcess.Helper;

namespace RollsMary.SysRetryProcess {
    public partial class ApiProcess {
        Infos.SysRetryProcessInfo __info = new Infos.SysRetryProcessInfo();
        public void CallApi(GetSysRetryProcessResult pData) {
            //先Check一下SysRetryProcessInfo裏面是否已經Done,如果是，則不執行

            try {
                //考慮修改為從New Table裏面Check.

                /*GetApiLog_ByRowIDResult _dbData = __info.GetApiLog_ByRowID(pData.RowID);
                if (_dbData == null || _dbData.wStatus != "O") {
                    LogUtil.Log(LogType.Fatal, pData);
                    return;
                }*/

                if (SysRetryProcessInfo.SysRetryProcessDoneList.ContainsKey(pData.RowID)) {
                    LogUtil.Log(LogType.Fatal, pData, "SysRetryProcessDoneList.ContainsKey");
                    pData.wStatus = 'R';
                    pData.wResponse = SysRetryProcessInfo.SysRetryProcessDoneList[pData.RowID];
                    __info.UpdateSysRetryProcess(pData);
                    return;
                }
            } catch (System.Exception _ex) {
                LogUtil.Log(LogType.Error, _ex, pData, "Error To CallApi");
            }
            //首先會到各自的keyType function找ApiName，如果找到，則run
            //去掉這個Log，因為在之前已經加了一次,  LogUtil.Log(LogType.Debug, pData);
            bool _isFind = false;
            if (pData.wType == SysRetryProcessType.RollsMary_to_OP) {
                CallApi_RollsMary_to_OP(pData, ref _isFind);
            } else if (pData.wType == SysRetryProcessType.OP_to_RollsMary) {
                CallApi_OP_to_RollsMary(pData, ref _isFind);
            }
        }

        private void CallApi_RollsMary_to_OP(GetSysRetryProcessResult pData, ref bool pIsFind) {
            if (pData.wProcessName.Replace("RollsMary_to_OP_", "") == ENUM_API_NAME.SetPlaceQuitRollTran.ToString()) {
                pIsFind = true;
                SetPlaceQuitRollTran(pData);
            } else if (pData.wProcessName.Replace("RollsMary_to_OP_", "") == ENUM_API_NAME.ERollTranRecordInsertXML.ToString()) {
                pIsFind = true;
                ERollTranRecordInsertXML(pData);
            } else if (pData.wProcessName.Replace("RollsMary_to_OP_", "") == ENUM_API_NAME.SetRollingTranDtl.ToString()) {
                pIsFind = true;
                SetRollingTranDtl(pData);
            } else if (pData.wProcessName.Replace("RollsMary_to_OP_", "") == ENUM_API_NAME.BindingOperateRefNo.ToString()) {
                pIsFind = true;
                BindingOperateRefNo(pData);
            }
        }

        private void CallApi_OP_to_RollsMary(GetSysRetryProcessResult pData, ref bool pIsFind) {
            if (pData.wProcessName.Replace("OP_to_RollsMary_", "") == ENUM_API_NAME.OP_SetExt_EOperateSettleProcess.ToString()) {
                pIsFind = true;
                OP_SetExt_EOperateSettleProcess(pData);
            } else if (pData.wProcessName.Replace("OP_to_RollsMary_", "") == ENUM_API_NAME.OP_SetExt_EOPTranDtlSection.ToString()) {
                pIsFind = true;
                OP_SetExt_EOPTranDtlSection(pData);
            }
        }
    }
}
