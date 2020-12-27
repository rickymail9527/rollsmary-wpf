using RollsMary.Queue.DataContext;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCFAgentChipInt(long pRebateApplicationRid, ref int? pErrCode, ref string pErrMsg) {
            long? _RecRowID = 0;
            GetRebateApplicationByRowIDResult _data = __info.GetRebateApplicationByRowID(pRebateApplicationRid);



            if (pErrMsg == "OK") {
                __info.SUN_SetAgentApplication(_data.AgentAppRowID, "REBATE_APP", "REBATE_APP", _data.ExaminedBy, _data.AgentCodeIn, 'M', null, null, "", 'U', false, 95, null, null, false, 0, ref pErrCode, ref pErrMsg);
            }
        }
    }
}
