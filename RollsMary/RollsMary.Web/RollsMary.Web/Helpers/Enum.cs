using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Web.Helpers {
    /// <summary>
    /// Rollex To Rollex Api enum
    /// </summary>
    public enum RollexApiType {
        ApiAgent,
        ApiIOUTran,
        ApiSpecialIOUTran,
        ApiRollTranDtl,
        ApiExpTran,
        ApiChipTran,
        ApiCapitalTran
    }

    public enum AgentSyncType {
        Default,
        PhotoOnly,
        AgentOnly
    }
}
