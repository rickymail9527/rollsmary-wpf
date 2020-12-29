using RollsMary.Queue.DataContext;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCFAgentChipInt(long pRebateApplicationRid, ref int? pErrCode, ref string pErrMsg) {
            long? _RecRowID = 0;
            GetRebateApplicationByRowIDResult _data = __info.GetRebateApplicationByRowID(pRebateApplicationRid);

            if (!string.IsNullOrEmpty(_data.JsonContent)) {

                __info.ProcessHoldChipInt(_data.AgentAppRowID, _data.ExaminedBy ?? 0, _data.AgentCodeIn, _data.JsonContent, ref pErrCode, ref pErrMsg);

            }
        }
    }
}
