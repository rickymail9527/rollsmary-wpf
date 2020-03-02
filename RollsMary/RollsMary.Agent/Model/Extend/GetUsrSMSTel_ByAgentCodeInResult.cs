using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Agent.AgentService {
    public partial class GetUsrSMSTel_ByAgentCodeInResult {
        public string wCountryCodeAndDialCode {
            get {
                return string.Format("{0},{1}", wCountryCode, wDialCode);
            }
            set {
                if (value != null) {
                    string[] _strLst = value.Split(',');
                    if (_strLst.Length == 2) {
                        wCountryCode = _strLst[0];
                        wDialCode = _strLst[1];
                    }
                }
            }
        }
    }
}
