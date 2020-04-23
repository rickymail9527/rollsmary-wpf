using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Agent.AgentService {
    public partial class GetDocumentByRefRidResult {
        public bool IsEnabledDownLoad {
            get {
                if (wFileData != null && wFileData.ToArray().Length > 0) {
                    return true;
                }
                return false;
            }
        }
    }
}
