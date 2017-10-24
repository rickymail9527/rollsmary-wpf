using RollsMary.Base.Model;

namespace RollsMary.Core.CoreService {
    public partial class GetAgentByTelNoResult {
        private ENUM_CISCO_TYPE __wCiscoType = ENUM_CISCO_TYPE.CALL_IN;

        public ENUM_CISCO_TYPE wCiscoType {
            get { return __wCiscoType; }
            set {
                __wCiscoType = value; RaisePropertyChanged("wCiscoType");
            }
        }

        public string wHasIVRPwd {
            get { return string.IsNullOrEmpty(wIVRPwd) ? "N" : "Y"; }
        }
    }
}
